// Correlated predictor: indexes a table of 2-bit saturating counters using
// BOTH the branch's own PC (low 4 bits) and a global branch history register
// (last 4 outcomes across ALL branches, most-recent bit rightmost). The
// history register makes the index depend on runtime state, so -- unlike
// bimodal -- the table slot can't be resolved once at instrumentation time;
// it has to be computed fresh inside CondBranch every time it fires.
class CORRELATED {
public:
  CORRELATED();
  UINT64 References() const { return _references; };
  UINT64 Predicts() const { return _predicts; };
  UINT64 Mispredicts() const { return _references - _predicts; };
  VOID Activate() { INS_AddInstrumentFunction(Instruction, this); }

private:
  // 4 history bits + 4 PC bits = 8-bit index -> 256-entry table.
  enum { TABLESIZE = 256 };

  static VOID Instruction(INS ins, VOID *v);
  static VOID CondBranch(CORRELATED *co, VOID *ip, BOOL taken);

  INT8 _bpb[TABLESIZE];
  UINT64 _references, _predicts;
  UINT8 _global_hist;
};

inline CORRELATED::CORRELATED() {
  _references = 0;
  _predicts = 0;
  _global_hist = 0;
}

inline VOID CORRELATED::Instruction(INS ins, VOID *v) {
  CORRELATED *co = static_cast<CORRELATED *>(v);
  if (INS_IsBranchOrCall(ins) && INS_HasFallThrough(ins)) {
    INS_InsertPredicatedCall(ins, IPOINT_BEFORE, (AFUNPTR)CondBranch, IARG_PTR,
                             (void *)co, IARG_INST_PTR, IARG_BRANCH_TAKEN,
                             IARG_END);
  }
}

inline VOID CORRELATED::CondBranch(CORRELATED *co, VOID *ip, BOOL taken) {
  co->_references++;

  //  Snapshot the old global history and use it to find table index
  UINT8 global_hist = co->_global_hist;
  int index = (global_hist << 4 | (((ADDRINT)ip) & 0xF));

  // Read that index counter
  int history = co->_bpb[index] & 0x3;

  co->_predicts += (taken && history >= 2);
  co->_predicts += (!taken && history <= 1);

  // Advance the global history register: shift left, drop the oldest bit
  // (masked back to 4 bits), and shift the new outcome in on the right.
  global_hist = (global_hist << 1 | (taken ? 0x1 : 0x0)) & 0xF;

  // Saturating update of the table counter at the SAME index used above.
  INT8 delta = 0;
  if (taken && history < 3) {
    delta = 1;
  }
  if (!taken && history > 0) {
    delta = -1;
  }

  history += delta;
  co->_bpb[index] = history;
  co->_global_hist = global_hist;
}

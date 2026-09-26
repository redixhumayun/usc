// Static predictor: always predicts "taken", unconditionally, for every
// branch in the program. No per-branch or global state to maintain.
class ALWAYSTAKEN {
public:
  ALWAYSTAKEN();
  UINT64 References() const { return _references; };
  UINT64 Predicts() const { return _predicts; };
  UINT64 Mispredicts() const { return _references - _predicts; };
  VOID Activate() { INS_AddInstrumentFunction(Instruction, this); }

private:
  static VOID Instruction(INS ins, VOID *v);
  static VOID CondBranch(ALWAYSTAKEN *at, VOID *ip, BOOL taken);
  UINT64 _references, _predicts;
};

inline ALWAYSTAKEN::ALWAYSTAKEN() {
  _references = 0;
  _predicts = 0;
}

inline VOID ALWAYSTAKEN::Instruction(INS ins, VOID *v) {
  ALWAYSTAKEN *at = static_cast<ALWAYSTAKEN *>(v);
  if (INS_IsBranchOrCall(ins) && INS_HasFallThrough(ins)) {
    INS_InsertPredicatedCall(ins, IPOINT_BEFORE, (AFUNPTR)CondBranch, IARG_PTR,
                             (void *)at, IARG_INST_PTR, IARG_BRANCH_TAKEN,
                             IARG_END);
  }
}

inline VOID ALWAYSTAKEN::CondBranch(ALWAYSTAKEN *at, VOID *ip, BOOL taken) {
  at->_references++;

  // The prediction is always predicted taken
  if (taken) {
    at->_predicts += 1;
  }
}

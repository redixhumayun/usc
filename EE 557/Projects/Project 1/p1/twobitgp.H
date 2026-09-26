// 2-bit global predictor: a single 2-bit saturating counter shared by every
// branch in the program -- no indexing by PC at all, unlike bimodal.
class TWOBITGP {
public:
  TWOBITGP();
  UINT64 References() const { return _references; };
  UINT64 Predicts() const { return _predicts; };
  UINT64 Mispredicts() const { return _references - _predicts; };
  VOID Activate() { INS_AddInstrumentFunction(Instruction, this); }

private:
  static VOID Instruction(INS ins, VOID *v);
  static VOID CondBranch(TWOBITGP *gp, VOID *ip, BOOL taken);
  UINT64 _references, _predicts;
  UINT8 _state;
};

inline TWOBITGP::TWOBITGP() {
  _references = 0;
  _predicts = 0;
  _state = 0;
}

inline VOID TWOBITGP::Instruction(INS ins, VOID *v) {
  TWOBITGP *at = static_cast<TWOBITGP *>(v);
  if (INS_IsBranchOrCall(ins) && INS_HasFallThrough(ins)) {
    INS_InsertPredicatedCall(ins, IPOINT_BEFORE, (AFUNPTR)CondBranch, IARG_PTR,
                             (void *)at, IARG_INST_PTR, IARG_BRANCH_TAKEN,
                             IARG_END);
  }
}

inline VOID TWOBITGP::CondBranch(TWOBITGP *gp, VOID *ip, BOOL taken) {
  gp->_references++;

  // Score the prediction FIRST, using the shared counter as it stands before
  // this branch's update -- this is what was actually predicted.
  switch (gp->_state) {
  case 0:
  case 1:
    if (!taken) {
      gp->_predicts++;
    }
    break;
  case 2:
  case 3:
    if (taken) {
      gp->_predicts++;
    }
    break;
  default:
    //  print some error here
    break;
  }

  // THEN update the one shared counter for next time (saturating).
  if (taken && gp->_state < 3) {
    gp->_state += 1;
  } else if (!taken && gp->_state > 0) {
    gp->_state -= 1;
  }
}

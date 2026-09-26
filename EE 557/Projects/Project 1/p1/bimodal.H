/*BEGIN_LEGAL
Intel Open Source License

Copyright (c) 2002-2012 Intel Corporation. All rights reserved.

Redistribution and use in source and binary forms, with or without
modification, are permitted provided that the following conditions are
met:

Redistributions of source code must retain the above copyright notice,
this list of conditions and the following disclaimer.  Redistributions
in binary form must reproduce the above copyright notice, this list of
conditions and the following disclaimer in the documentation and/or
other materials provided with the distribution.  Neither the name of
the Intel Corporation nor the names of its contributors may be used to
endorse or promote products derived from this software without
specific prior written permission.

THIS SOFTWARE IS PROVIDED BY THE COPYRIGHT HOLDERS AND CONTRIBUTORS
``AS IS AND ANY EXPRESS OR IMPLIED WARRANTIES, INCLUDING, BUT NOT
LIMITED TO, THE IMPLIED WARRANTIES OF MERCHANTABILITY AND FITNESS FOR
A PARTICULAR PURPOSE ARE DISCLAIMED. IN NO EVENT SHALL THE INTEL OR
ITS CONTRIBUTORS BE LIABLE FOR ANY DIRECT, INDIRECT, INCIDENTAL,
SPECIAL, EXEMPLARY, OR CONSEQUENTIAL DAMAGES (INCLUDING, BUT NOT
LIMITED TO, PROCUREMENT OF SUBSTITUTE GOODS OR SERVICES; LOSS OF USE,
DATA, OR PROFITS; OR BUSINESS INTERRUPTION) HOWEVER CAUSED AND ON ANY
THEORY OF LIABILITY, WHETHER IN CONTRACT, STRICT LIABILITY, OR TORT
(INCLUDING NEGLIGENCE OR OTHERWISE) ARISING IN ANY WAY OUT OF THE USE
OF THIS SOFTWARE, EVEN IF ADVISED OF THE POSSIBILITY OF SUCH DAMAGE.
END_LEGAL */
class BIMODAL {
public:
  BIMODAL();
  UINT64 References() const { return _references; };
  UINT64 Predicts() const { return _predicts; };
  UINT64 Mispredicts() const { return _references - _predicts; };
  VOID Activate() { INS_AddInstrumentFunction(Instruction, this); }

private:
  enum { TABLESIZE = 4096, BUNDLESIZE = 16, MAXTHREADS = 100 };

  static VOID Instruction(INS ins, VOID *v);
  static VOID CondBranch(BIMODAL *bm, INT8 *branchHistory, VOID *ip,
                         BOOL taken);
  inline INT8 *HistAddress(INS ins);

  // Table of 2-bit saturating counters, indexed by branch PC. Laid out as a
  // 2D array purely so each 16-byte-aligned "bundle" of code gets its own
  // row, letting multiple distinct instructions that live inside the same
  // bundle land in different columns instead of colliding.
  INT8 _branchHistory[TABLESIZE][BUNDLESIZE];
  UINT64 _references, _predicts;
};

inline BIMODAL::BIMODAL() {
  _references = 0;
  _predicts = 0;
}

inline VOID BIMODAL::Instruction(INS ins, VOID *v) {
  BIMODAL *bm = static_cast<BIMODAL *>(v);
  if (INS_IsBranchOrCall(ins) && INS_HasFallThrough(ins)) {
    // Register CondBranch to fire every time this specific branch actually
    // executes. The table slot address is resolved once here (instrumentation
    // time, since it depends only on this branch's fixed PC) and baked in as
    // an argument, so CondBranch never has to recompute it at runtime.
    INS_InsertPredicatedCall(ins, IPOINT_BEFORE, (AFUNPTR)CondBranch, IARG_PTR,
                             (void *)bm, IARG_PTR, (void *)bm->HistAddress(ins),
                             IARG_INST_PTR, IARG_BRANCH_TAKEN, IARG_END);
  }
}

// Maps a branch's PC to its 2-bit counter slot. Row = which 16-byte code
// bundle the branch lives in; column = its byte offset within that bundle.
inline INT8 *BIMODAL::HistAddress(INS ins) {
  ADDRINT ip = INS_Address(ins) & 0x1F;
  return &(_branchHistory[(ip / BUNDLESIZE) % TABLESIZE][ip % BUNDLESIZE]);
}

inline VOID BIMODAL::CondBranch(BIMODAL *bm, INT8 *branchHistory, VOID *ip,
                                BOOL taken) {
  INT8 history;

  bm->_references++;

  // Read the counter's state before execution
  history = *branchHistory & 0x3;

  // Score the prediction against the real outcome using that old state.
  // history >= 2 means "predicted taken"; history <= 1 means "predicted
  // untaken"
  bm->_predicts += (taken && history >= 2);
  bm->_predicts += (!taken && history <= 1);

  // Then update the counter for next time: saturating increment toward 3 if
  // taken, saturating decrement toward 0 if not, so it never wraps past the
  // ends of the 2-bit range.
  INT8 delta = 0;
  if (taken && history < 3) {
    delta = 1;
  }
  if (!taken && history > 0) {
    delta = -1;
  }

  *branchHistory += delta;
}

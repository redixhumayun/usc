```{=latex}
\begin{center}
{\LARGE \textbf{EE 557 Project 1: Implement Branch Predictors with Pin Tool}}\\[8pt]
{\large University of Southern California}\\[4pt]
\textbf{Name:} Zaid Humayun \quad \textbf{Email:} zhumayun@usc.edu \quad \textbf{Student ID:} 8616060976
\end{center}
```

# Overview

This project implements four branch predictors as Pin instrumentation tools, benchmarked against a real `tar -czPf` run: a static **Always Taken** predictor, a **2-bit Global** predictor (one shared saturating counter for every branch), a **Bimodal** predictor (a 2-bit counter indexed by branch PC), and a **Correlated** predictor (a 2-bit counter indexed by branch PC concatenated with a 4-bit global branch history register).

# Branch Predictor Implementations

## (a) Always Taken

```{=latex}
\begin{Verbatim}[breaklines=true,breakanywhere=true,fontsize=\small,frame=single,tabsize=2]
inline VOID ALWAYSTAKEN::CondBranch(ALWAYSTAKEN *at, VOID *ip, BOOL taken) {
  at->_references++;

  // The prediction is always predicted taken
  if (taken) {
    at->_predicts += 1;
  }
}
\end{Verbatim}
```

## (b) 2-bit Global

```{=latex}
\begin{Verbatim}[breaklines=true,breakanywhere=true,fontsize=\small,frame=single,tabsize=2]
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
\end{Verbatim}
```

## (c) Bimodal

```{=latex}
\begin{Verbatim}[breaklines=true,breakanywhere=true,fontsize=\small,frame=single,tabsize=2]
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
\end{Verbatim}
```

## (d) Correlated

```{=latex}
\begin{Verbatim}[breaklines=true,breakanywhere=true,fontsize=\small,frame=single,tabsize=2]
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
\end{Verbatim}
```

# Execution and Results

The tool was built with `make bpred.test` and run against a real workload using:

```{=latex}
\begin{Verbatim}[breaklines=true,breakanywhere=true,fontsize=\small,frame=single]
pin -t bpred.so -- tar -czPf pin.tar.gz <pin-kit-directory>
\end{Verbatim}
```

```{=latex}
\begin{center}
\includegraphics[width=0.95\textwidth]{pin_execution_screenshot.png}
\end{center}
```

The resulting `bpred.out`:

```{=latex}
\begin{Verbatim}[breaklines=true,fontsize=\small,frame=single]
===== USC EE557 Fall 2026 - Project 1 =====
Name: Zaid Humayun
Email: zhumayun@usc.edu

Always Taken Predictor
Total Prediction: 1.01616e+07
Prediction Rate: 0.742306

2-bit Global Predictor
Total Prediction: 1.01616e+07
Prediction Rate: 0.789951

Bimodal Predictor
Total Prediction: 1.01616e+07
Prediction Rate: 0.889102

Correlated Predictor
Total Prediction: 1.01616e+07
Prediction Rate: 0.93453
=============================================
\end{Verbatim}
```

**Discussion.** Accuracy increases monotonically with predictor sophistication: the static Always Taken predictor (74.2%) is beaten by the single shared 2-bit Global counter (79.0%), which is beaten by the per-PC Bimodal predictor using the last 5 bits of branch PC as its 32-entry table index (88.9%), which is in turn beaten by the Correlated predictor (93.5%). Correlated's larger 256-entry table -- indexed by 4 bits of PC concatenated with a 4-bit global branch history register -- resolves more of Bimodal's PC aliasing (many distinct branches sharing one of only 32 counters) while also exploiting correlation between nearby branch outcomes, giving it the best accuracy of the four.

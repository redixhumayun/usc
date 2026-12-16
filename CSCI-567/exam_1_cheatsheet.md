## Generalization and Hoeffding (L1)

- **IID generalization:** Does the test score estimate performance on fresh samples from the same distribution? Keep test results out of model selection.
- **External validity (OOD):** Does benchmark performance carry over to the deployment population or context (e.g., a different hospital)?
- **Data contamination:** Training on test examples can inflate scores through memorization, even if the test set is evaluated only once.
- **Construct validity:** Does the task measure the claimed capability? A model can ace a reasoning benchmark by exploiting wording cues. A larger test set cannot fix this mismatch.
- **Test error is an unbiased estimate of $R(f)$ only if $f$ was fixed before the test set $T$ was drawn.** Then each loss on $T$ has mean $R(f)$. Training error is not unbiased ($f$ was fit to $S$).
- **Hoeffding** (standard form; $Z_i\in[0,1]$ iid, mean $\mu$): $P(|\bar Z-\mu|\ge\epsilon)\le 2e^{-2n\epsilon^2}$. This bounds the bad event (off by at least $\epsilon$).
- **Complementary form** (good event, "within $\epsilon$"): $P(|\bar Z-\mu|<\epsilon)\ge 1-2e^{-2n\epsilon^2}$.
- **Variations** (set the bound equal to $\delta$, then solve for what you need):
    - **Start:** $2e^{-2n\epsilon^2}=\delta$. Then "within $\epsilon$" holds with probability $\ge1-\delta$ (ex: $\delta=.05$ means 95%).
    - **Solve for $\epsilon$** (know $n,\delta$): $e^{-2n\epsilon^2}=\delta/2$, so $-2n\epsilon^2=\ln(\delta/2)$. Divide by $-2n$ (a negative): $\epsilon^2=-\ln(\delta/2)/(2n)=\ln(2/\delta)/(2n)$. Take the square root last: $\epsilon=\sqrt{\ln(2/\delta)/(2n)}$.
    - **Solve for $n$** (know $\epsilon,\delta$): $n\ge\ln(2/\delta)/(2\epsilon^2)$.
    - **Solve for $\delta$** (know $n,\epsilon$): $\delta=2e^{-2n\epsilon^2}$.
    - **Interval:** $\mu\in\bar Z\pm\epsilon$ with probability $\ge1-\delta$. $\bar Z$ is the observed value (no $\pm$); $\mu$ is the unknown true value.
    - **Scaling:** $\epsilon\propto1/\sqrt n$ (4x the data halves $\epsilon$).
    - **Examples** ($\delta=.05$, $\ln40=3.689$): $n=10^4$: $\epsilon=\sqrt{3.689/20000}\approx.0136$ (1.4 pts). $n=2000$: $\epsilon\approx.030$. Want $\epsilon=.01$: $n\ge3.689/.0002\approx18{,}445$.
- The 2 is a union bound over the two tails. **Union bound:** $P(\cup A_i)\le\sum P(A_i)$, valid for any events: independence is not required (overlapping or dependent events only make it looser).
- **Best of $m$ models on one test set:** $P(\text{any off by}>\epsilon)\le 2m\,e^{-2n\epsilon^2}$, so $n\ge\ln(2m/\delta)/(2\epsilon^2)$. $m$ enters only inside a log ($m=200$: $\ln(400/\delta)$; $\delta=\epsilon=.05$: 738 to 1797).
- **Adaptive overfitting:** measured = true + sampling noise; picking the best by test score keeps the luckiest noise, so it is optimistic. Coin ex: best of 1000 people with 10 flips of a fair coin: expect about 1 gets 10/10 (1000/1024), true $p=.5$. p-hacking is the mechanism.
- **Protocol:** train fits weights; validation picks hyperparameters ($\lambda$, $M$, $K$, $C$); test evaluates the one chosen model once.
- **Recht et al. (new ImageNet test set):** every model dropped; not sampling noise (n large, $\epsilon$ small); no adaptive-overfitting fingerprint: fit $acc_{new}=1.11\,acc_{orig}-20.2$, slope $>1$ (CI [1.07,1.19]), so better models do not gain less; cause is distribution shift (images harder, human control).

## Convexity and GD/SGD (L2)

- **Margin** $m=y\,w^\top x$. **0-1 loss** $\mathbf 1[m\le0]$: 1 on a mistake (or $m=0$), else 0. Not convex (step): $\ell(-1)=1,\ell(1)=0$ but $\ell(0)=1>\tfrac12$.
- **Convex test:** $g(\lambda u+(1-\lambda)v)\le\lambda g(u)+(1-\lambda)g(v)$; one counterexample proves non-convex.
- Convex + differentiable: $\nabla g(w)=0\Rightarrow$ global min ($g(v)\ge g(w)+\nabla g(w)^\top(v-w)$). Convex does not mean a minimizer exists ($e^x$).
- **Hessian test** (differentiable $g$, slide 10): $g$ is convex iff its Hessian $\nabla^2g(w)$ (matrix of second derivatives) is **PSD everywhere**: $v^\top\nabla^2g(w)\,v\ge0$ for all $v$. Check by writing $v^\top Hv$ as a sum of squares. Ex MSE (slide 16): $\nabla^2\hat R=\frac1nX^\top X$, so $v^\top X^\top Xv=\|Xv\|^2\ge0$: convex for every dataset. Ex logistic (slide 48): $\nabla^2\hat R=\frac1nX^\top SX$ with $S=\mathrm{diag}(\sigma_i(1-\sigma_i))$, so $v^\top X^\top SXv=\sum_i\sigma_i(1-\sigma_i)(x_i^\top v)^2\ge0$: convex. Convex means GD has no bad local minima.
- **GD** $w\leftarrow w-\eta\nabla g$; small $\eta$: $g(w-\eta\nabla g)\approx g-\eta\|\nabla g\|^2$. Large $\eta$ can overshoot.
- **Step size, 1D quadratic** $f=\frac12aw^2$: one step is $w\leftarrow(1-\eta a)w$. Converges iff $|1-\eta a|<1$, i.e. $0<\eta<2/a$ (strict: at $2/a$ the multiplier is $-1$ and $w$ bounces forever). Best $\eta=1/a$ (multiplier 0). Too small: slow; between $1/a$ and $2/a$: overshoots but converges; above $2/a$: diverges. Linear regression: need $\eta<2/\lambda_{\max}\!\left(\frac1nX^\top X\right)$ (HW1: $\eta=1.3$ diverged, $.5$ best).
- **SGD:** one-example gradient $g_I$ is unbiased, $E[g_I]=g=\frac1n\sum_ig_i$ (an average, not a sum), but not equal to $g$ at each step. **Noise** $\sigma^2=\frac1n\sum_i\|g_i-g\|^2=E\|g_I-g\|^2$. **Mini-batch** of $B$ (independent draws): $E[\hat g_B]=g$, $E\|\hat g_B-g\|^2=\sigma^2/B$ (cross terms vanish by independence; doubling $B$ halves the noise). Ex: $g_i=2,4,6,12$: $g=6$, $\sigma^2=14$; $B=2$: 7; $B=7$: 2.
- **Cost** (in example-gradients): GD $n$ per step (one full pass), SGD 1, mini-batch $B$. 10 GD steps $=10n$ $=10n$ SGD steps. SGD curves are jagged since $g_I\ne g$; with constant $\eta$ it never settles (individual $g_i\ne0$ at the optimum; larger $\eta$, more jitter, too large diverges). HW1 ($n=1000$): GD 20 steps (20 passes) risk .1175; SGD 1000 steps (1 pass) risk .238 ($\eta=.01$).

## Perceptron (L2)

- **Loss** $[-m]_+=\max(0,-m)$, $m=y\,w^\top x$. Subgradient: $-yx$ on a mistake, 0 if correct. SGD with $\eta=1$ gives the update.
- **Mistake means $m\le0$: a tie ($m=0$) counts as a mistake**, so from $w=0$ the first point always updates. Update $w\leftarrow w+y\,x$ (multiply by the label $y$). If $m>0$: no change. New margin $=m+\|x\|^2$.
- **Trace rules:** update immediately and check the next point with the new $w$. Stop after a full pass with no update (a pass containing an update does not count).
- **Separable:** exists $w$ with $y_nw^\top x_n>0$ for all $n$. Terminates iff separable; XOR (diagonal classes) cycles forever.
- **Novikoff:** unit $u$ with $y_nu^\top x_n\ge\gamma$ ($\gamma$ = smallest margin), $R=\max\|x_n\|=\max\sqrt{x_1^2+x_2^2}$: at most $(R/\gamma)^2$ mistakes. No $n$ in the bound (adding points can change $R,\gamma$). Unchanged if all $x\to2x$ ($R,\gamma$ both double).
- Stops at the first separator found: depends on the **order** of the points (and init); **not** max-margin (loss is 0 for every $m>0$, nothing prefers one separator).
- **Order matters:** $A=(1,2),B=(2,1)$ ($y{=}{+}1$), $C=(-1,-1)$ ($y{=}{-}1$): order A, B, C ends at $(1,2)$; order B, A, C ends at $(2,1)$.

## Logistic Regression (L2)

- **Check the label convention first.** The problem uses either $y\in\{0,1\}$ or $y\in\{-1,+1\}$. Convert: $y_{\pm1}=2y_{01}-1$. Every equation below is tagged **[0/1]** or **[-1/+1]**; the model and the MLE idea apply to both.
- **Model (both conventions):** score $z=w^\top x$; predicted probability $p=\sigma(z)=P(\text{positive class}\mid x)$, $\sigma(z)=\frac1{1+e^{-z}}\in(0,1)$. $\sigma(0)=.5$, $\sigma(-z)=1-\sigma(z)$, $\sigma'=\sigma(1-\sigma)$. Values: $\sigma(\pm2)\approx.881,.119$; $\sigma(\pm6)\approx.998,.002$.
- **MLE (both conventions):** choose $w$ to maximize the likelihood of the observed labels, then take $-\ln$ so it becomes a loss to minimize. "Logistic loss", "binary cross-entropy" and "negative log-likelihood" are all names for this one loss.
- **[0/1] labels** ($y\in\{0,1\}$, $p=\sigma(w^\top x)$):
    - **Loss:** $\ell=-y\ln p-(1-y)\ln(1-p)$. $y{=}1$ gives $-\ln p$; $y{=}0$ gives $-\ln(1-p)$. Ex $y{=}1$: $p=.9$ costs .105, $p=.1$ costs 2.30.
    - **Gradient:** per example $(p-y)\,x$; over the data $\frac1nX^\top(\sigma(Xw)-y)$. "(prediction $-$ label) $\times$ feature".
    - **Update:** $w\leftarrow w-\eta\,(p-y)\,x$.
- **[-1/+1] labels** ($y\in\{-1,+1\}$, margin $m=y\,w^\top x$):
    - **Loss:** $\ln(1+e^{-m})=-\ln\sigma(m)$, always $>0$.
    - **Gradient:** per example $-y\,\sigma(-m)\,x$, where $\sigma(-m)=1-\sigma(m)\in(0,1)$.
    - **Update:** $w\leftarrow w+\eta\,y\,\sigma(-m)\,x$. Compare Perceptron [-1/+1]: $w\leftarrow w+\eta\,y\,x$ on mistakes only. Here the weight $\sigma(-m)$ is soft: near 1 when badly wrong ($m$ very negative), near 0 when confidently right.
- **Same loss, two notations** (at $z=2$): positive example: [0/1] $-\ln\sigma(2)=.127$, [-1/+1] $\ln(1+e^{-2})=.127$. Negative example: [0/1] $-\ln(1-\sigma(2))=2.13$, [-1/+1] $\ln(1+e^{2})=2.13$. The gradients agree too.
- **Shape:** [0/1] loss vs $p$ (figure below): $y{=}1$ is $-\ln p$, huge near $p=0$ and 0 at $p=1$; $y{=}0$ is the mirror image. Confident and wrong costs a lot. [-1/+1] loss vs $m$: smooth, convex, positive, flattens toward 0 as $m\to\infty$, roughly slope $-1$ for very negative $m$ (green curve in the loss-shapes figure, SVM section).

```{=latex}
\begin{center}
\begin{tikzpicture}[x=4.6cm,y=0.62cm]
  \draw[->,gray] (0,0) -- (1.06,0) node[right] {\scriptsize $p$};
  \draw[->,gray] (0,0) -- (0,3.3) node[above] {\scriptsize loss};
  \foreach \t/\l in {0.5/.5,1/1} \draw[gray] (\t,0.06) -- (\t,-0.06) node[below] {\tiny \l};
  \foreach \t in {1,2,3} \draw[gray] (-0.012,\t) -- (0.012,\t) node[left=2pt] {\tiny \t};
  \draw[blue!70!black,thick,domain=0.05:0.995,samples=60,smooth] plot ({\x},{-ln(\x)});
  \draw[red!70!black,thick,domain=0.005:0.95,samples=60,smooth] plot ({\x},{-ln(1-\x)});
\end{tikzpicture}

{\scriptsize {\color{blue!70!black}\textbf{y=1: $-\ln p$}} \ \ {\color{red!70!black}\textbf{y=0: $-\ln(1-p)$}}\par}
\end{center}
```

- **Convex** (Hessian PSD, see the Convexity section); no closed form (setting the gradient to 0 has no algebraic solution), so use GD/SGD. On separable data the loss $\to0$ along $cw_0$ but is $>0$ at every finite $w$: no finite minimizer (fix: $\ell_2$ penalty, or hinge/SVM).

## OLS, Bias-Variance (L2, L3)

- **OLS:** $\min\frac1{2n}\sum(w^\top x_i-y_i)^2$, $w=(X^\top X)^{-1}X^\top y$. Needs $X^\top X$ invertible; singular if columns dependent or $d>n$.
- **Poly regression:** $\phi(x)=(1,x,\dots,x^M)$, nonlinear in $x$, linear in $w$.
- **Error** $=\text{bias}^2+\text{variance}+\sigma^2$. Bias: gap between average fit and truth (model class limit). Variance: spread of fits across training samples. $\sigma^2$: label noise, independent of model.
- More $M$: bias down, variance up. More data: variance down, bias unchanged. Train MSE non-increasing in $M$ (nested classes); test error U-shaped.

## Ridge, Lasso, MAP (L3)

- **Ridge ($\ell_2$ penalty):** $\hat R+\frac\lambda2\|w\|_2^2$, $w=(X^\top X+n\lambda I)^{-1}X^\top y$. Always invertible for $\lambda>0$ (eigenvalues $\ge n\lambda$). Larger $\lambda$: smaller $\|w\|$; $\lambda\to0$ OLS; $\lambda\to\infty$ $w\to0$. Shrinks, never exactly 0.
- **Lasso ($\ell_1$ penalty):** $\hat R+\lambda\|w\|_1$. No closed form ($|w|$ not differentiable at 0); coordinate descent / soft-threshold; gives exact zeros (diamond corners).
- **$\ell_1$ vs $\ell_2$ penalty.** $\|w\|_2^2=\sum_jw_j^2$ (Ridge), $\|w\|_1=\sum_j|w_j|$ (Lasso). Ex $w=(3,-4)$: $\|w\|_2^2=25$, $\|w\|_1=7$.

```{=latex}
\begin{center}
\scriptsize
\begin{tabular}{@{}lll@{}}
 & \textbf{Ridge ($\ell_2$)} & \textbf{Lasso ($\ell_1$)} \\
\hline
penalty & $\frac\lambda2\sum_jw_j^2$ & $\lambda\sum_j|w_j|$ \\
constraint region & circle & diamond \\
weights & shrunk, never 0 & exact zeros \\
pull on $w_j$ & $\lambda w_j$ & $\lambda\,\mathrm{sign}(w_j)$ \\
closed form & yes & no \\
\end{tabular}
\end{center}
```

- **Pull:** the $\ell_2$ pull $\lambda w_j$ weakens as $w_j\to0$, so small weights survive. The $\ell_1$ pull has constant size $\lambda$ however small $w_j$ is, so it can push a weight all the way to 0.
- **Why exact zeros (geometry):** grow the loss contours (circles or ellipses around the unconstrained best $w$) until they first touch the constraint region. They touch a **circle** at a generic point (both coordinates nonzero); they touch a **diamond** at a **corner**, which lies on an axis ($w_j=0$). In the figure the black dot is the solution: ridge at $(.96,.28)$, lasso at the corner $(1,0)$.

```{=latex}
\begin{center}
\begin{tikzpicture}[scale=0.55]
  \begin{scope}
    \draw[gray,->] (-1.3,0) -- (2.7,0); \draw[gray,->] (0,-1.3) -- (0,1.5);
    \draw[blue!70!black,thick] (0,0) circle (1);
    \draw[red!70!black] (1.7,0.5) circle (0.772);
    \fill[red!70!black] (1.7,0.5) circle (1.5pt);
    \fill (0.959,0.282) circle (2.2pt);
    \node[font=\scriptsize] at (0.7,-1.75) {ridge: circle};
  \end{scope}
  \begin{scope}[xshift=3.3cm]
    \draw[gray,->] (-1.3,0) -- (2.7,0); \draw[gray,->] (0,-1.3) -- (0,1.5);
    \draw[blue!70!black,thick] (1,0) -- (0,1) -- (-1,0) -- (0,-1) -- cycle;
    \draw[red!70!black] (1.7,0.5) circle (0.860);
    \fill[red!70!black] (1.7,0.5) circle (1.5pt);
    \fill (1,0) circle (2.2pt);
    \node[font=\scriptsize] at (0.7,-1.75) {lasso: diamond};
  \end{scope}
\end{tikzpicture}
\end{center}
```
- **MAP:** Gaussian prior $w\sim N(0,\tau_w^2I)$ + Gaussian noise gives Ridge, $\tau_w^2=\mathrm{Var}[\epsilon]/(n\lambda)$. Narrow prior = large $\lambda$.
- **Validation error vs $\lambda$ is U-shaped:** small $\lambda$ overfits, large $\lambda$ underfits; pick the minimum on validation.

## Kernels (L4)

- **Gram matrix** $K_{ij}=\kappa(x_i,x_j)$. **Mercer:** symmetric and PSD for every finite point set. PSD means $c^\top Kc\ge0$ for all $c$, equivalently all eigenvalues of $K$ are $\ge0$.
- **Valid:** find $\phi$ with $\kappa=\phi(x)^\top\phi(x')$ (then $c^\top Kc=\|\Phi^\top c\|^2$), or use closure (sums, products, nonneg scaling). **Invalid:** one counterexample.
- **Closure rules** (slide 16): if $\kappa_1,\kappa_2$ are valid and $a,b\ge0$, then $a\kappa_1+b\kappa_2$ is valid, and the pointwise product $\kappa_1\kappa_2$ is valid.
- **Building blocks:** $x^\top x'$ (features $\phi(x)=x$) and the constant $1$ (feature $\phi(x)=1$) are valid kernels.
- **Ex:** $(x^\top x'+1)^d$ is valid for every integer $d\ge1$: $x^\top x'+1$ is a sum of two valid kernels, and the power is a product of $d$ copies of it (for $d=1$ in 1D the features are $(x,1)$).
- $(x^\top x')^2$ in 2D: $\phi=(x_1^2,x_2^2,\sqrt2x_1x_2)$ (check $x=(1,2),x'=(3,4)$: 121). $xx'+1$: $\phi=(x,1)$.
- $-(x-x')^2$ invalid: points 1,2 give $K=\begin{bmatrix}0&-1\\-1&0\end{bmatrix}$, $c=(1,1)$: $c^\top Kc=-2<0$.
- **Primal vs dual ridge in feature space** ($\Phi$ is the $n\times\tilde d$ matrix whose rows are $\phi(x_i)^\top$):
    - **Primal** (solve for the weights $w$ directly): $w^\star=(\Phi^\top\Phi+n\lambda I_{\tilde d})^{-1}\Phi^\top y$. Inverts a $\tilde d\times\tilde d$ matrix, cost $O(\tilde d^3)$. Predict $f(x)=w^{\star\top}\phi(x)$, which needs $\phi$. Use when $\tilde d$ is small compared with $n$.
    - **Dual** (solve for $\alpha$, one coefficient per training point): $\alpha^\star=(\Phi\Phi^\top+n\lambda I_n)^{-1}y$, then $w^\star=\Phi^\top\alpha^\star$. Inverts an $n\times n$ matrix, cost $O(n^3)$, independent of $\tilde d$. Since $\Phi\Phi^\top=K$: $\alpha^\star=(K+n\lambda I)^{-1}y$ and $f(x)=\sum_i\alpha_i\kappa(x,x_i)$. This is **kernel ridge regression**; it never forms $\phi$. Use when $\tilde d$ is huge or infinite (RBF).
    - **Why they agree:** $(\Phi^\top\Phi+n\lambda I)^{-1}\Phi^\top=\Phi^\top(\Phi\Phi^\top+n\lambda I)^{-1}$ (slide 7).
- **Representer theorem** (slide 8): for any loss with an $\ell_2$ penalty, $\hat R(w)+\frac\lambda2\|w\|^2$, some minimizer is $w^\star=\Phi^\top\alpha=\sum_i\alpha_i\phi(x_i)$, in the span of the training features.
    - **Proof** (slide 9), step 1: split any $w=w_\parallel+w_\perp$, with $w_\parallel\in\mathrm{span}\{\phi(x_i)\}$ and $w_\perp$ perpendicular to that span.
    - Step 2: the loss ignores $w_\perp$: $w^\top\phi(x_i)=w_\parallel^\top\phi(x_i)$, because $w_\perp^\top\phi(x_i)=0$.
    - Step 3: the penalty only gets worse: $\|w\|^2=\|w_\parallel\|^2+\|w_\perp\|^2\ge\|w_\parallel\|^2$ (Pythagoras).
    - Step 4: replacing any minimizer by $w_\parallel$ does at least as well, so some minimizer has $w_\perp=0$.

## Double Descent, Implicit Reg. (L4)

- **Double descent** = test error vs the number of parameters (model size), in three parts:
    - **Below the threshold** (#params $<n$): the classical U-shape. Test error falls, bottoms out, then rises as the model starts fitting noise.
    - **At the interpolation threshold** (#params $=n$, i.e. $\tilde d+1=n$ with the bias counted): the model can *just barely* fit the training data exactly. Test error **spikes** here, the worst point on the whole curve.
    - **Past the threshold** (#params $>n$): test error **descends a second time** for the min-norm interpolant (what GD from $w=0$ finds); in the lecture demo it ends far below the spike.
    - The threshold is where the number of parameters first equals the number of training points ($n$).
- **GD from $w=0$** on underdetermined least squares gives the **min-norm interpolant** (iterates stay in span of data). Nonzero init: off-span part never changes, so the answer depends on init. Ex: $\Phi=[1,1],y=2$: from $(0,0)$ get $(1,1)$; from $(4,0)$ get $(3,-1)$.
- Interpolants do **not** all generalize equally.

## SVM and Losses (L5, L2)

- **Loss shapes in the margin** $m=y\,w^\top x$ (figure below): **0-1** is a step ($1$ for $m\le0$, else 0). **Perceptron** $\max(0,-m)$ is 0 for all $m>0$. **Hinge** $\max(0,1-m)$ is 0 only for $m\ge1$. **Logistic** $\ln(1+e^{-m})$ is smooth, positive everywhere, and drops toward 0 as $m\to\infty$ (plotted scaled by $1/\ln2$ so it equals 1 at $m=0$). Convex: Perceptron, hinge, logistic; not 0-1. Hinge and scaled logistic upper-bound 0-1; Perceptron does not (at $m=-.5$ it is .5).

```{=latex}
\begin{center}
\begin{tikzpicture}[x=0.92cm,y=0.78cm]
  \draw[->,gray] (-2.7,0) -- (2.7,0) node[right] {\scriptsize $m$};
  \draw[->,gray] (0,-0.1) -- (0,2.75) node[above] {\scriptsize loss};
  \foreach \t in {-2,-1,1,2} \draw[gray] (\t,0.05) -- (\t,-0.05) node[below] {\tiny $\t$};
  \draw[gray] (-0.05,1) -- (0.05,1) node[right] {\tiny 1};
  \begin{scope}
    \clip (-2.6,-0.15) rectangle (2.6,2.6);
    \draw[green!50!black,thick,domain=-2.6:2.6,samples=60,smooth] plot ({\x},{ln(1+exp(-\x))/ln(2)});
    \draw[blue!70!black,thick] (-2.6,3.6) -- (1,0) -- (2.6,0);
    \draw[orange!85!black,thick] (-2.6,2.6) -- (0,0) -- (2.6,0);
    \draw[black,thick] (-2.6,1) -- (0,1);
    \draw[black,thick] (0,0) -- (2.6,0);
  \end{scope}
  \fill[black] (0,1) circle (1.6pt);
  \draw[black,fill=white] (0,0) circle (1.6pt);
\end{tikzpicture}

{\scriptsize {\color{black}\textbf{0-1}} \ {\color{orange!85!black}\textbf{Perceptron}} \ {\color{blue!70!black}\textbf{hinge}} \ {\color{green!50!black}\textbf{logistic}}\par}
\end{center}
```

- **Hinge** $[1-m]_+$: exactly 0 for $m\ge1$. **Logistic** $\log(1+e^{-m})$: $>0$ for every $m$.
- **Hard margin:** $\min\frac12\|w\|^2$ s.t. $y_i(w^\top x_i+b)\ge1$. Margin width $1/\|w\|$. Support vectors have margin exactly 1; removing non-SVs changes nothing ($\alpha_i=0$).
- **Soft margin:** $\frac12\|w\|^2+C\sum\xi_i$, $y_i(w^\top x_i+b)\ge1-\xi_i,\xi_i\ge0$. Large $C$: violations costly, near hard margin, narrow margin. Small $C$: wide margin, tolerates mistakes. SVM = hinge $+\frac\lambda2\|w\|^2$, $\lambda=1/(Cn)$.
- **Logistic, separable data:** scale $w=cw_0$: every margin $\to\infty$, loss $\to0$ but $>0$ at every finite $w$. Proof: if $w^\star$ minimizes, $L=\hat R(w^\star)>0$; some $c$ gives $\hat R(cw_0)<L$; contradiction. No finite minimizer.
- **Remedies:** (1) add $\frac\lambda2\|w\|^2$: strictly convex, unique finite minimizer balancing margin and norm. (2) Hinge/SVM: zero loss reachable at finite $w$; hinge alone has many zero-loss minimizers, $\ell_2$ picks smallest norm = max-margin hyperplane. (3) Early stopping GD: direction approaches max-margin.

## PCA (L6)

- Center the data. $\Sigma=\frac1n\sum x_ix_i^\top$: diagonal = variances, off-diagonal = average product of two features (covariance), symmetric. It is covariance, not correlation, so units matter.
- Variance along unit $v$ is $v^\top\Sigma v$; for an eigenvector it equals $\lambda$. **PC1 = eigenvector with the largest eigenvalue**; PC2 is perpendicular to it. Captured + dropped $=\mathrm{tr}(\Sigma)=\sum\lambda_j$. Explained fraction $=\lambda_1/\sum_j\lambda_j$.
- **Steps by hand (2D):** (1) subtract each feature's mean. (2) $\Sigma[j,k]=\frac1n\sum_i x_{ij}x_{ik}$. (3) eigenvalues from $\lambda^2-\mathrm{tr}(\Sigma)\lambda+\det\Sigma=0$; check sum $=$ trace, product $=$ det. (4) eigenvector: solve $(\Sigma-\lambda I)v=0$, divide by its length so $\|v\|=1$. (5) projection: coordinate $v^\top x$ (one number); shadow point $(v^\top x)\,v$ (a 2D point).
- **Reconstruction error:** mean squared distance from each point to its shadow $=$ sum of the dropped eigenvalues. Keep all components: error 0. Judge compression by dropped / total.
- **Worked ex:** $(3,1),(-3,-1),(1,3),(-1,-3)$: $\Sigma=\begin{bmatrix}5&3\\3&5\end{bmatrix}$, $\lambda=8,2$ (sum 10 = trace, product 16 = det). PC1 $=(1,1)/\sqrt2$, keeps $8/10$. For $(3,1)$: coordinate $4/\sqrt2=2\sqrt2$, shadow $2\sqrt2\cdot(1,1)/\sqrt2=(2,2)$, lost part has squared length 2 $=\lambda_2$. PC2 $=(1,-1)/\sqrt2$: shadow of $(3,1)$ is $(1,-1)$, and $(2,2)+(1,-1)=(3,1)$.
- **Standardize first** (variance carries units). Height mm (sd 100), weight kg (sd 10), corr .6: $\Sigma=\begin{bmatrix}10^4&600\\600&100\end{bmatrix}$, PC1 $\approx(.998,.060)$, $\lambda\approx10036$ (99%) is a units artifact; weight in grams flips it. Standardized: $\begin{bmatrix}1&.6\\.6&1\end{bmatrix}$, PC1 $=(.707,.707)$, $\lambda=1.6$.
- PCA minimizes perpendicular distances to the line and uses no label; regression minimizes vertical distances. PCA finds only linear subspaces. Scree plot / elbow picks how many components.

## K-means (L6)

- **Objective:** $\sum_i\|x_i-\mu_{z_i}\|^2$ (squared distance, no square root). **Lloyd:** assign each point to its nearest center; move each center to its cluster mean (mean of x's and mean of y's separately); stop when assignments stop changing.
- **Never increases** the objective: assign step, each point is same or closer; update step, the mean minimizes the sum of squares for a fixed group. Converges, but to a **local** minimum. Ex: points 0,.1,5,5.1,10,10.1, init centers 0,.1,5 stops at $\approx25$ vs best $\approx.015$. Fixes: K-means++ seeding, restarts.
- **Choosing K by held-out objective fails:** adding a center only brings points closer, so it is non-increasing in $K$ (0 at $K=n$) and picks the largest $K$. Ex: train 1,2,3,10,11,12, held-out 1.4,2.6,10.4,11.6: $K=1$: 82.44, $K=2$: 1.44, $K=6$: .64. Supervised validation works because held-out labels are not fit, so error rises (U-shape). Use the elbow for K-means.
- **Supervised** has labels $y$ (ridge, logistic, SVM); **unsupervised** has only $x$ (K-means, GMM, PCA).

## GMM and EM (L6)

- **GMM** = Gaussian Mixture Model: data is a blend of $K$ bell curves. Story: draw $Z\sim\mathrm{Categorical}(\pi)$, then $x\mid Z{=}k\sim N(\mu_k,\Sigma_k)$. Density: $p(x)=\sum_k\pi_kN(x;\mu_k,\Sigma_k)$. **EM** = Expectation-Maximization: fits models with a hidden variable by alternating two steps.

```{=latex}
\begin{center}
\scriptsize
\begin{tabular}{@{}l p{1.75in}@{}}
$K$ & number of clusters \\
$Z$ ($z_i$) & hidden label: which cluster made point $i$ \\
$\pi_k$ & weight: fraction of data from cluster $k$; $\pi_k\ge0$, $\sum_k\pi_k=1$ \\
$\mu_k$ & center (mean) of cluster $k$ \\
$\Sigma_k$ & covariance: shape and spread of cluster $k$ ($\sigma^2$ in 1D) \\
$\sigma^2 I$ & round: same variance in every direction, no stretch \\
$r_{ik}$ & responsibility $P(z_i{=}k\mid x_i)$, a soft label; $\sum_kr_{ik}=1$ \\
$N_k$ & $\sum_ir_{ik}$: effective number of points in cluster $k$ \\
\end{tabular}
\end{center}
```

- **Chicken and egg:** knowing $Z$ makes fitting easy (group means); knowing the parameters makes labeling easy (which curve is likelier). EM alternates.
- **E-step** (parameters fixed): $r_{ik}=\dfrac{\pi_kN(x_i;\mu_k,\Sigma_k)}{\sum_j\pi_jN(x_i;\mu_j,\Sigma_j)}$.
- **M-step** (responsibilities fixed): $N_k=\sum_ir_{ik}$, $\pi_k=N_k/n$, $\mu_k=\frac1{N_k}\sum_ir_{ik}x_i$, $\Sigma_k=\frac1{N_k}\sum_ir_{ik}(x_i-\mu_k)(x_i-\mu_k)^\top$. A point with $r_{ik}=.5$ counts half-weight in cluster $k$'s update.
- **Hard vs soft EM.** *Hard:* E-step commits each point to its single most likely cluster ($r_{ik}\in\{0,1\}$, $z_i=\arg\max_k\pi_kN(x_i;\mu_k,\Sigma_k)$); M-step is ordinary MLE on the labeled groups ($\pi_k$ = fraction labeled $k$, $\mu_k$ = group mean, $\Sigma_k$ = group covariance). *Soft:* E-step keeps the full posterior $r_{ik}\in[0,1]$; M-step uses the responsibility-weighted averages above. Hard commits even when unsure; soft keeps the uncertainty. The E/M formulas above are soft EM.
- **Log-likelihood** $\sum_i\log\sum_k\pi_kN(x_i;\mu_k,\Sigma_k)$ scores how well all clusters together explain all the data; higher is better (can be positive). EM never decreases it, but only reaches a **local** optimum; start from K-means centers or use restarts.
- **Choosing $K$:** held-out likelihood works for a GMM (an overfit component with $\Sigma_k\to0$ on one point scores badly on held-out data), unlike K-means.

## K-means vs EM (L6)

- **K-means = hard EM** with $\pi_k=1/K$ and $\Sigma_k=\sigma^2I$ (all three; soft EM with the same restrictions is not K-means): then $\log\pi_kN(x;\mu_k,\sigma^2I)=\text{const}-\|x-\mu_k\|^2/2\sigma^2$, so most likely cluster $=$ nearest center, and refitting a center is taking the mean.
- With **different shapes** this breaks: nearest center $\ne$ most likely cluster. Ex: centers $-4$ (round, $\sigma^2{=}1.5$) and $4$ (variance 9 along $x$), point at $-0.5$: nearer center 1 (3.5 vs 4.5), but about 10x more likely from cluster 2.


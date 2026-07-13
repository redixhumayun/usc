## Master Theorem

- **Setup**: $T(n) = aT(n/b) + f(n)$. Compare $f(n)$ against $n^{\log_b a}$.
- **Case 1**: $f(n) = O(n^{\log_b a - \epsilon})$ for some $\epsilon>0$ $\Rightarrow$ $T(n) = \Theta(n^{\log_b a})$.
- **Case 2 (generalized)**: $f(n) = \Theta(n^{\log_b a}\log^k n)$, $k \ge 0$ $\Rightarrow$ $T(n) = \Theta(n^{\log_b a}\log^{k+1} n)$. ($k=0$ = vanilla case 2.)
- **Case 3**: $f(n) = \Omega(n^{\log_b a + \epsilon})$ for some $\epsilon>0$, **and** regularity $af(n/b)\le cf(n)$ for some $c<1$, large $n$ $\Rightarrow$ $T(n)=\Theta(f(n))$.
- **Fast classification**: let $h(n) = f(n)/n^{\log_b a}$.
  - $h(n)$ behaves like $n^{\delta}$ (genuine power of $n$) $\Rightarrow$ real polynomial gap $\Rightarrow$ case 1 or 3.
  - $h(n)$ is only a log-power term ($\log^k n$, $\log\log n$, constant) $\Rightarrow$ no polynomial gap $\Rightarrow$ generalized case 2.
- **$\epsilon$ is existential, not a free choice**: need *some* $\epsilon>0$ that works. If none works in either direction (only a log-factor gap, no polynomial gap), that's the signal for generalized case 2, not "try a smaller $\epsilon$."
- **Comparing $\log_b(a)$ to integer $k$ without decimals**: exponentiate -- compare $a$ vs $b^k$ directly.
- **Regularity condition -- don't spot-check one $n$**: fix a constant $c<1$ (e.g. $1/2$), solve for threshold $N$ s.t. inequality holds for all $n\ge N$.
  - Exponential $f(n)$ (e.g. $2^n$): ratio $af(n/b)/f(n)$ still depends on $n$ $\Rightarrow$ derive explicit threshold $N$.
  - Pure-power $f(n)$ (e.g. $n^{k}$): ratio is a fixed constant, independent of $n$ $\Rightarrow$ holds outright or not at all, no threshold needed.
- **Master theorem does NOT apply** if: multiple distinct recursive terms (e.g. $T(n)=T(n/2)+T(n/4)+n$), or $a<1$.

## Growth-Rate / Ordering Quick Hacks

- **Core rule**: $\log n = o(n^\epsilon)$ for *any* fixed $\epsilon>0$, however small. A genuine polynomial gap always beats any number of stacked log factors.
- **Nested logs**: $\log(h(n)) = o(h(n))$ for any $h(n)\to\infty$. So $\log\log n = o(\log n)$, $\log\log\log n = o(\log\log n)$, etc. -- each extra log layer is strictly smaller order.
- **"Take log of both sides"** to compare tower functions (e.g. $n^{\log n}$ vs $n\log n$): take $\log_2$ of each, compare results (monotonic $\Rightarrow$ preserves order).
  - $\log_2(n^{\log n}) = (\log n)^2$
  - $\log_2(n\log n) = \log n + \log\log n$
- **Gotcha on the log-of-both-sides trick**: if the ratio of the *logged* versions tends to a constant $c\ne1$, the original functions are **not** $\Theta$ of each other -- a constant multiplier on an unbounded quantity (e.g. $\sqrt2\cdot\log n$ vs $\log n$) creates an ever-growing gap, which becomes a genuine polynomial separation once exponentiated back. Only conclude $\Theta$ of the originals when the ratio of logs $\to 1$.
- **Simplify on sight**: $2^{\log_2 n} = n$. Don't leave it in exponent form.
- **$\log(n!) = \Theta(n\log n)$** -- proof by bounding:
  - upper bound: $n! \le n^n$ (every factor $\le n$)
  - lower bound: $n! \ge (n/2)^{n/2}$ (top half of the $n$ factors are each $\ge n/2$)
  - both give $\Theta(n\log n)$ after taking logs.
- **General ratio test**: $\lim_{n\to\infty} f(n)/g(n)$ -- $\to 0 \Rightarrow f=o(g)$; $\to\infty \Rightarrow f=\omega(g)$; finite nonzero $\Rightarrow f=\Theta(g)$.

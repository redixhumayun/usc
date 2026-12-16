## L7: Forward pass and backpropagation

- **Learned features:** each hidden unit computes a weighted sum plus a bias, then applies an activation. Stacking affine layers alone still gives one affine map. Nonlinear activations let the network learn features for the final linear predictor.
- **Forward pass (slide convention):** $W_{ij}$ connects input $i$ to output $j$. Start at $x^0=x$; at layer $l$, cache $z^l=(W^l)^\top x^{l-1}+b^l$ and $x^l=g(z^l)$. A layer with $d$ inputs and $k$ outputs has $dk+k$ parameters.
- **Start backward at the loss:** $\delta^l=\partial\ell/\partial z^l$ measures the effect of nudging each pre-activation. For linear output and half squared error, $\delta^{\rm out}=\hat y-y$. For softmax cross-entropy it is predicted probabilities minus the one-hot label.
- **Derive one step back (one hidden neuron feeding one linear output).** Forward: $x^l=g(z^l)$, $\hat y=z^{l+1}=W^{l+1}x^l+b^{l+1}$, $\ell=\tfrac12(\hat y-y)^2$. Follow the same path backward by the chain rule:
  $\displaystyle \delta^l=\frac{\partial\ell}{\partial\hat y}\frac{\partial\hat y}{\partial x^l}\frac{\partial x^l}{\partial z^l}=(\hat y-y)W^{l+1}g'(z^l)$.
  The three factors are the output delta, the outgoing weight, and the local activation slope.
- **Several neurons:** each outgoing edge from $i$ to $j$ contributes $W^{l+1}_{ij}\delta^{l+1}_j$ to $\partial\ell/\partial x_i^l$. Add these paths, then differentiate $x_i^l=g(z_i^l)$: $\delta_i^l=(\sum_j W^{l+1}_{ij}\delta_j^{l+1})g'(z_i^l)$. For the whole layer, $\delta^l=(W^{l+1}\delta^{l+1})\odot g'(z^l)$; $\odot$ multiplies each neuron's sum by its own slope.
- **Parameter gradients:** $\partial\ell/\partial W^l_{ij}=x_i^{l-1}\delta_j^l$ and $\partial\ell/\partial b_j^l=\delta_j^l$. Update weights after computing the gradients.
- **Cost:** for $L$ dense layers of width $K$, each pass costs $O(LK^2)$. Caching activations lets one backward pass compute all weight gradients. Nudging each parameter and rerunning the model would cost $O(L^2K^4)$.

## Activations and gradient flow

- **Sigmoid:** $g(z)=1/(1+e^{-z})$. Its slope is $g'(z)=e^{-z}/(1+e^{-z})^2=g(z)(1-g(z))$. Reuse the forward activation $x^l$: the slope is $x^l(1-x^l)$, at most $1/4$.
- **Tanh:** $g(z)=(e^z-e^{-z})/(e^z+e^{-z})$. Its slope is $g'(z)=4/(e^z+e^{-z})^2=1-g(z)^2$. Reuse $x^l$: the slope is $1-(x^l)^2$, at most 1. Both sigmoid and tanh saturate for large $|z|$.
- **ReLU:** $g(z)=\max(0,z)$. For $z<0$ the constant branch has slope 0; for $z>0$ the branch $g(z)=z$ has slope 1. At the kink the derivative is undefined; use 0 in the lecture's backward pass.
- **Leaky ReLU:** $g(z)=\max(\alpha z,z)$ for $0<\alpha<1$. The negative branch $\alpha z$ has slope $\alpha$; the positive branch $z$ has slope 1. The sign of $x^l$ identifies the branch away from zero. At zero choose a convention.

```{=latex}
\begin{center}
\begin{tikzpicture}[x=.57cm,y=.49cm,font=\scriptsize]
\draw[->,gray] (-4.25,0)--(4.35,0) node[right] {$z$};
\draw[->,gray] (0,-1.25)--(0,4.35) node[left] {$g(z)$};
\foreach \x in {-4,-2,2,4} \draw (\x,.08)--(\x,-.08) node[below] {\x};
\foreach \y in {-1,1,2,4} \draw (-.08,\y)--(.08,\y) node[left] {\y};
\draw[blue!80!black,thick,domain=-4:4,samples=65] plot (\x,{1/(1+exp(-\x))});
\draw[orange!85!black,thick,domain=-4:4,samples=65] plot (\x,{(exp(2*\x)-1)/(exp(2*\x)+1)});
\draw[green!45!black,line width=1.4pt] (-4,0)--(0,0)--(4,4);
\draw[violet,thick,dashed] (-4,-.4)--(0,0)--(4,4);
\node[anchor=west,blue!80!black] at (-4.3,-1.9) {Sigmoid};
\node[anchor=west,orange!85!black] at (-1.9,-1.9) {Tanh};
\node[anchor=west,green!45!black] at (-.25,-1.9) {ReLU};
\node[anchor=west,violet] at (1.5,-1.9) {Leaky ($\alpha=.1$)};
\end{tikzpicture}
\end{center}
```

- **Vanishing gradients.** Early layers receive tiny gradients and learn slowly. This occurs when successive weights and activation slopes repeatedly shrink the backward signal; saturated sigmoid or tanh units have slopes near zero. Use scale-aware initialization and activations with healthy slopes (e.g., ReLU on its positive branch). Residual connections provide a shorter gradient path.
- **Exploding gradients.** Early layers can receive huge gradients, causing unstable updates or numerical overflow. This occurs when successive weight transformations repeatedly amplify the backward signal. Use scale-aware initialization to control amplification. If a gradient's norm exceeds a threshold, clip it by rescaling the whole gradient before the update; this caps its size while preserving its direction.
- **Saddle or minimum?** At a stationary point examine Hessian eigenvalues. Mixed signs imply a saddle; all positive imply a strict local minimum. Zero eigenvalues can make the test inconclusive. Flat regions near saddles slow training; mini-batch noise or accumulated momentum can move the iterate through them.

## Optimizers and regularization

- **SGD:** step against a mini-batch gradient $g_t$. In a narrow valley the steep direction limits the stable step size, so steps can zigzag across the valley and make slow progress along it.
- **Momentum:** $v_t=\rho v_{t-1}+g_t$, $w\leftarrow w-\eta v_t$. Gradients alternating across the valley cancel; gradients pointing down the valley add. **RMSProp:** track a moving average of $g_t^2$ coordinatewise; divide each gradient by its running root-mean-square plus a small stabilizer.
- **Adam:** track moving averages $m_t$ of $g_t$ and $v_t$ of $g_t^2$. Starting both at zero biases early estimates toward zero; correct each by dividing by $1-\beta^t$ with its own decay rate. Step by $-\eta\hat m_t/(\sqrt{\hat v_t}+\epsilon)$. **AdamW:** compute moments from data gradients and shrink weights separately by $1-\eta\lambda$. Putting the L2 penalty inside Adam would scale its effect differently across coordinates.
- **Generalization:** weight decay shrinks weights; label-preserving augmentation trains on transformed examples; dropout randomly disables units during training. With inverted dropout, scale surviving activations by the inverse keep probability and use all units at test time. For early stopping, retain the checkpoint with best validation loss: training loss can keep falling after validation loss turns upward.

## L8: Ensembles and variance

- **Wisdom of crowds:** average $B$ predictions with equal variance $\sigma^2$ and pairwise correlation $\rho$. The mean has variance $\sigma^2[\rho+(1-\rho)/B]$. Independent errors give $\sigma^2/B$; identical errors give no gain. Averaging leaves a shared bias in place.
- **Bagging:** draw $n$ examples with replacement for each model. Fit independently, then average predictions or vote. Fully grown trees are sensitive to changes in the training sample (high variance), so bagging stabilizes their predictions. A one-split stump tends to underfit (high bias), so boost stumps to build a more flexible model.
- **Random forest:** bag trees and offer each split a random subset of features. Different trees can use different strong predictors, lowering error correlation.

## Boosting: learn what the ensemble missed

- **AdaBoost** uses sequential weighted votes for labels $y_i\in\{-1,+1\}$. Start with uniform example weights $w_i$. Fit a stump; sum the weights of its mistakes to get $\epsilon$. Its vote is $\alpha=\tfrac12\ln((1-\epsilon)/\epsilon)$. Multiply mistaken examples' weights by $e^{\alpha}$ and correct ones by $e^{-\alpha}$; normalize. Predict $\mathrm{sign}(\sum_b\alpha_b h_b(x))$. At error $1/2$ the vote is zero.
- **Gradient boosting:** let $F$ be the current prediction. For each example compute $g_i=-\partial L(y_i,F_i)/\partial F_i$. Fit the next weak learner $h$ to these targets; update $F\leftarrow F+\nu h$. For half squared loss, $g_i=y_i-F_i$: an underprediction needs a positive correction. With a regression stump each side of the split predicts its mean residual.
- **Deck example:** for noisy $\sin x$, each stump adds a step of height $0.3$ times its fitted correction. Steps accumulate into a curve. Extra rounds can fit noise; select the number of rounds and learning rate on validation data. XGBoost adds regularization and uses loss curvature when scoring tree splits.
- **Neural ensembles:** deep ensembles average predictions across independently trained networks. A model soup averages compatible weights from related fine-tuned models for one forward pass. A mixture of experts learns a router that selects a few experts per input.

## Learning representations from unlabeled data

- **Semi-supervised:** use a few labeled examples plus unlabeled ones. **Unsupervised:** infer structure from unlabeled examples (e.g., clusters). **Generative:** learn a distribution you can sample. For a mixture, draw a component using its mixture weight, then draw a fresh point from its fitted distribution.
- **Self-supervised pretraining** builds targets from the input. **Transfer** reuses the resulting representation on another task: freeze the encoder and train a classifier, or fine-tune the encoder too. A linear probe tests what a linear classifier can recover from frozen features.
- **BERT:** hide selected tokens and predict their identities using left and right context. **SimCLR:** make two augmented views of one image a positive pair; train their embeddings to be similar relative to views of other images. The choice of augmentations specifies what should count as the same object.

## Language models and attention

- **Self-supervision:** the data supply their own targets. For a language model, each prefix is an input and the actual next token is its label. Minimize average $-\log p_\theta(x_t\mid x_{<t})$; assigning more probability to the observed token lowers loss. Sample a token, append it, and repeat to generate text.
- **RNN:** $h_t=f_\theta(h_{t-1},x_t)$. Each step uses the same weights. To answer a later question about word 81, the final hidden state must retain that word's identity and position through all intervening updates.
- **Transformer:** keeps a representation at each position. A token's query describes what it seeks; a key describes what a position matches; a value carries the information to mix. All three are learned projections of token representations. Positional information lets the model distinguish word 81 from the same word elsewhere.
- **Compute attention for position $i$:** score position $j$ by $s_{ij}=q_i^\top k_j/\sqrt{d_k}$. Softmax over $j$ gives nonnegative weights $w_{ij}$ that sum to 1. Output $o_i=\sum_j w_{ij}v_j$. Each head has its own query/key/value projections; concatenate head outputs and project back to the model dimension.
- **Causal mask:** allow $j\le i$ and set scores for $j>i$ to $-\infty$ before softmax. Those future tokens get weight zero, so changing them leaves the output at position $i$ unchanged.
- **Architecture:** an attention layer mixes tokens; a shared feed-forward network transforms each token separately. Residual connections and layer normalization support stacking. Encoder-only models can use both directions; decoder-only language models use a causal mask. Cross-attention in an encoder-decoder takes queries from the decoder and keys/values from the encoder.
- **Sequence tradeoff:** a fixed-order Markov model estimates next-token probabilities from counts; long contexts are sparse. RNNs share weights but process tokens sequentially. Full attention allows parallel processing of known tokens and a direct path between positions, at the cost of $T^2$ pairwise scores for length $T$. Generation still proceeds one new token at a time.

## L10: Scaling laws and training compute

- $N$ = parameters, $D$ = training tokens, $C$ = training FLOPs. A fitted power law $L\propto N^{-\alpha}$ appears straight on log-log axes with slope $-\alpha$. Multiplying $N$ by $s$ multiplies loss by $s^{-\alpha}$ in the measured regime when other resources suffice. Kaplan's $\alpha=.076$ gives $10^{-.076}\approx.84$: ten times the parameters buys about 16% lower loss.
- **Budget constraint:** dense training costs roughly $C=6ND$. At fixed compute, doubling parameters halves the tokens you can process. A small model lacks capacity; an oversized one gets too few tokens to train well.
- **Compute-optimal split:** model loss as $L=E+A/N^\alpha+B/D^\beta$. $E$ is irreducible loss. Substitute $D=C/(6N)$ and minimize: $\alpha A/N^\alpha=\beta B/D^\beta$. The fitted optimum grows model size and token count at roughly equal rates: approximately double both with four times the compute.
- **Compute-optimal training: model size vs. training tokens.** Kaplan favored increasing model size faster than data. Chinchilla (70B parameters, 1.4T tokens) outperformed Gopher (280B, 300B) at similar compute. At inference the smaller model also costs fewer FLOPs per token.
- **Double descent** varies model capacity at fixed data: test error can peak near the point where training error first reaches zero and then fall again. A compute-optimal scaling curve follows the best model/data allocation as the budget grows. The curves answer different questions.

## In-context learning and emergent abilities

- **In-context learning:** give the model a task and zero, one, or several solved examples in its prompt; it conditions its answer on that context with fixed weights. Fine-tuning takes gradient steps on examples and changes the weights for future prompts.
- **Apparent emergence:** a skill can improve smoothly while a benchmark score jumps. For a $k$-token answer with independent per-token correctness $p$, expected fraction correct is $p$; probability of exact match is $p^k$. For $k=30$, moving from $.90$ to $.99$ raises exact match from about 4% to 74%. Re-score the same outputs with partial credit to test whether the apparent threshold depends on the metric.

## L11: Reinforcement learning

- In state $s$, draw action $a$ from policy $\pi_\theta(a\mid s)$ and observe reward $r$ for that action. Data depend on the policy. Two difficulties: unexplored actions give no feedback; a reward gives no derivative through the environment. This lecture scores one decision at a time.

## Bandits and exploration

- $K$ arms, unknown fixed means $\mu_i$. Only the chosen arm's sample mean changes: after its $n$th pull, $\hat\mu_i\leftarrow\hat\mu_i+(r-\hat\mu_i)/n$.
- **Regret counts missed expected reward.** Gap $\Delta_i=\max_j\mu_j-\mu_i$. After $T$ pulls, $R_T=\sum_i n_i(T)\Delta_i$. Sublinear expected regret means $E[R_T]/T\to0$. Linear regret means a persistent average cost.
- **Greedy can lock in.** Bernoulli arms with means .70 and .55: first pulls give 0 and 1 with probability $.30(.55)=.165$. Pure greedy then keeps pulling the worse arm; its sample mean stays positive.
- **$\epsilon$-greedy:** with probability $\epsilon$ draw uniformly from all arms; otherwise take the highest estimated mean. Unique leader gets probability $1-\epsilon+\epsilon/K$. Every arm keeps getting sampled for fixed $\epsilon>0$, but exploration has a lasting cost.
- **Lecture example:** means $(.30,.40,.50,.55,.70)$ give average gap $.21$. After learning the best arm, $\epsilon=.1$ costs $.1(.21)=.021$ per round. Larger $\epsilon$ can win early; smaller $\epsilon$ can win over a longer horizon.

## Policy gradient and REINFORCE

- **Policy:** softmax scores $\theta_i$ give $p_i=e^{\theta_i}/\sum_j e^{\theta_j}$. **Objective:** maximize $J=E[r]=\sum_i p_i\mu_i$. Here $a\sim\pi_\theta$ means draw one arm. The expectation averages over draws and payouts.
- **Where the log comes from:** $\nabla p_i=p_i\nabla\log p_i$. Hence $\nabla J=\sum_i p_i\mu_i\nabla\log p_i=E[r\nabla\log p_a]$. Sampling supplies the outer weights $p_i$; a single observed reward estimates $\mu_a$.
- **One update:** sample $a$, observe $r$, ascend $\theta\leftarrow\theta+\eta r\nabla\log p_a$. For softmax, $\partial\log p_a/\partial\theta_i=\mathbf 1[i=a]-p_i$. Use the old probabilities for all coordinates.
- **Check:** $p_A=p_B=.5$, scores zero, pull A, $r=2$, $\eta=.1$. New scores $(.1,-.1)$, so $p_A=1/(1+e^{-.2})\approx.55$.

## Baseline and entropy

- **Softmax REINFORCE with baseline:** $\Delta\theta=\eta(r(a)-b(s))(e_a-p)$ and $\theta\leftarrow\theta+\Delta\theta$. Here $e_a$ is the one-hot vector for sampled action $a$ and $p$ is the old probability vector. A below-baseline reward decreases the chosen action's probability.
- **Why the mean gradient stays the same:** at a fixed state, an action-independent baseline contributes $b\sum_i p_i\nabla\log p_i=b\nabla\sum_i p_i=0$. A good baseline reduces variation between sampled updates.
- **Keep exploring:** maximize $J+\beta H(p)$, where $H(p)=-\sum_i p_i\log p_i$ ranges from 0 (certain) to $\log K$ (uniform). Too little entropy can lock in a lucky arm; too much keeps choosing worse arms.

## Language models and rewards

- Prompt $x$ is the state; a complete response $y$ is one action. Its probability is the product of token probabilities, so $\nabla\log\pi(y\mid x)=\sum_t\nabla\log\pi(y_t\mid x,y_{<t})$. One response-level advantage weights the whole sum. Pretraining uses observed text; RL scores the model's own samples.
- **PPO (Proximal Policy Optimization):** Reuse a batch of scored responses for several updates. Once a good response has already become much more likely, PPO stops rewarding further increases on that example.
- **RLVR (reinforcement learning with verifiable rewards):** A checker scores the response, e.g., whether a math answer is correct or code passes tests. That score supplies the reward.
- **GRPO (Group Relative Policy Optimization):** Sample several answers to one prompt. Favor answers scoring above the group average and discourage those below it. Tied scores give no learning signal.

## L12: Model safety and reward hacking

- **Goodhart's law.** A proxy can predict success until optimizing it rewards a shortcut. In CoastRunners, collecting bonuses usually earns a boat points as it races. Circling back to collect them repeatedly earns points even if the boat never finishes. Exploiting that gap is **reward hacking**.
- **RLHF.** A reward model learns to predict human preferences from comparisons. Optimizing its score can amplify its mistakes. A KL penalty makes it costly for the learned policy to move far from the reference policy.
- **Hallucination.** For “Dr. Okafor was born in ___,” a model can predict a plausible city from similar sentences even if it has no evidence for that person's birthplace. An **intrinsic** hallucination contradicts the source. An **extrinsic** one adds a claim the source cannot verify.
- **Safety evaluation.** Red-teaming deliberately searches for inputs that expose failures a fixed test set might miss. Training-data extraction can reveal private training text. **Test:** prompt with the opening words of distinctive training passages. Compare each generated continuation with its source. A long verbatim match beyond the prompt is evidence of memorization.

## What activation probes measure

- Freeze the trained network. Use one layer's activations as inputs to a classifier (the **probe**) trained to predict a label such as part of speech. High accuracy shows that the probe can read the information from that layer. Establishing that the original model uses it requires further evidence.
- **Selectivity** = real-task accuracy minus control-task accuracy. Give each word type a fixed random label for the control. Two probes scored about 97% on real part-of-speech labels. The MLP also scored 92.8% on random labels, whereas the linear probe scored 71.2%. The linear probe's larger gap gives stronger evidence that its success reflects the representation.

## Autoencoders and sparse features

- An encoder maps an input activation vector $x$ to feature strengths $h$. A decoder combines those features to reconstruct the input as $\hat{x}$. Reconstruction error measures what the code lost.
- **Superposition.** Multiple features can share the same activation dimensions, so one neuron can respond to several unrelated patterns (**polysemantic**). A sparse autoencoder can learn more feature directions than there are input dimensions. An $\ell_1$ penalty on $h$ encourages each input to use only a few.
- A **monosemantic** feature responds to one interpretable pattern. In the lecture example, one learned feature activated strongly on Arabic-script tokens.

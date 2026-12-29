# The Enforceability of Distinction

**Paper 1 of the [Admissibility Physics Framework](https://admissibilityphysics.com)**, by Ethan S. Brooke

[Paper, version 6.4 (PDF)](paper/Paper_1_Enforceability_of_Distinction_v6.4.pdf) · [Technical Supplement, version 10.8 (PDF)](paper/Paper_1_Enforceability_of_Distinction_Supplement_v10.8.pdf) · [Proofs in Lean 4](Lean/README.md) · [For reviewers](REVIEWERS_GUIDE.md)

[![Check the proofs](https://github.com/Ethan-Brooke/APF-Paper-1-The-Enforceability-of-Distinction/actions/workflows/build.yml/badge.svg)](https://github.com/Ethan-Brooke/APF-Paper-1-The-Enforceability-of-Distinction/actions/workflows/build.yml)

To distinguish two things is one task, and to keep them distinguished is another, which has a price. A notch in a tally stick, a bit in a memory and the mark left by an instrument are records in this sense. Each maintains a distinction, and each uses a part of a limited supply. The paper determines what follows from this, for any system that holds records.

## What is assumed

1. **Finite budget.** What is held at one time never has a price above a fixed number *C*.
2. **Least cost.** Every additional record raises the price by at least a fixed amount *ε* > 0.

Where a theorem needs a further condition, the theorem states it. The most important one is **persistence**: no available operation removes a record. This is a condition on the operations that are available, and not a law of nature. A record can be undone in principle, if everything that carries it is returned to its initial condition.

## What follows

- **The number of records.** At most *C*/*ε* records are held at the same time.
- **An order of events.** If records persist, a change in which a record is made cannot be undone, and records put events in an order without the use of a clock. The price of a record plays no part in this.
- **The number of steps that cannot be undone.** With persistence, at most *C*/*ε* steps of a history make a record. If, in addition, there is a way back whenever an operation makes no record, all other steps can be undone.
- **Reversal is local.** A run that is confined to a region is undone there exactly when the region is as the run had left it. What has happened elsewhere is of no consequence.
- **Correction fills a memory.** A reversible correction that restores a system after every history of *N* possible disturbances requires a memory with at least 2<sup>*N*</sup> conditions, and this bound is attained.
- **Shared records.** Answers that two parties draw from one shared record satisfy Bell's inequality, which is violated in experiments.

![The price of what is held rises by at least epsilon at each step that makes a record, and never exceeds C](figures/steps.png)

*A history under persistence. The line shows the price of what is held. It rises by at least ε at every step that makes a record (heavy arrows) and never exceeds C. If there is a way back whenever no record is made, all other steps can be undone.*

![Order of events in a small system](figures/order_of_events.png)

*The order of events in a small system. A frame contains the conditions in which the same records are held. Of two conditions of which each holds a record that the other lacks, neither is later.*

## A case that can be measured

For a film of magnetic grains the assumptions can be worked out in numbers. Budget and cost are volumes. The values are written once, the film is left alone, and it is read once. Let the grains reverse independently according to the law of Arrhenius and Néel, with an attempt time of a nanosecond, and let *N* two-valued records be read correctly after ten years, all of them with a probability of 99 %.

| Volume for each record, in units of *k*<sub>B</sub>*T*/*K* | |
|---|---|
| Least value for every way of writing and reading, error-correcting codes included | 44 |
| An explicit code, for each of 5 × 10<sup>13</sup> records | 48.7 |
| One grain for each record, in the same film | 76 |

Here *K* is the energy of anisotropy per volume. A film that kept its records under these conditions with less than 44 units for each would show that one of the premises is wrong.

## What is not shown

- The two assumptions are not derived. The second is the stronger one, and whether it holds in general is open.
- No least cost is given that would hold in every setting.
- Quantum mechanics is not derived. A finite model shows that the assumptions are consistent. It is no evidence that nature satisfies them.

## What is in this repository

| | |
|---|---|
| [`paper/`](paper) | The paper and its Technical Supplement, with the LaTeX source |
| [`Lean/`](Lean) | The formal proofs. The [guide](Lean/README.md) lists every numbered result with its formal counterpart |
| [`REVIEWERS_GUIDE.md`](REVIEWERS_GUIDE.md) | What rests on which assumption, where the argument can be attacked, and what has not been formalized |

All numbered results of the paper have been verified in Lean, except Theorem 13(c), which is due to Arthur Fine and is cited.

## Checking the proofs

Install Lean as described at [lean-lang.org/install](https://lean-lang.org/install/), download this repository, open a terminal in its folder, and run

```
lake exe cache get
lake build
```

The first command fetches Mathlib, the library on which the proofs rest. The second checks every proof, which takes about a minute on a machine with Mathlib in place. At the end the axioms behind the 111 results named in the supplement are listed. Only the three that are standard in Lean should occur: `propext`, `Classical.choice` and `Quot.sound`. The same check runs on GitHub whenever a file changes.

A proof in Lean shows that a conclusion follows from the stated definitions. Whether the definitions describe the world has to be judged by reading them.

## The foundations of the series

| Paper | Title | Subject |
|---|---|---|
| **1** | **The Enforceability of Distinction** | What it takes to hold a record, and what cannot be undone |
| [5](https://github.com/Ethan-Brooke/APF-Paper-5-Quantum-Structure-in-Finite-Systems) | [Quantum Structure in Finite Systems](https://github.com/Ethan-Brooke/APF-Paper-5-Quantum-Structure-in-Finite-Systems) | Which conditions lead to the formalism of quantum mechanics |
| [13](https://github.com/Ethan-Brooke/APF-Paper-13-The-Minimal-Admissibility-Core) | [The Minimal Admissibility Core](https://github.com/Ethan-Brooke/APF-Paper-13-The-Minimal-Admissibility-Core) | The assumptions of Papers 1 and 5 in one list, which is consistent and of which none can be omitted |
| [50](https://github.com/Ethan-Brooke/A-Finite-Foundation-For-Quantum-Mechanics) | [A Finite Foundation for Quantum Mechanics from Bits and Records](https://github.com/Ethan-Brooke/A-Finite-Foundation-For-Quantum-Mechanics) | One finite model, constructed from pairs of bits and records |

Paper 1 can be read without the others. The model of Paper 50 satisfies its assumptions, which shows that they are consistent. An illustrated introduction to the series is at [admissibilityphysics.com](https://admissibilityphysics.com), and all papers are listed in its [Reading Room](https://admissibilityphysics.com/reading-room.html).

## Citation

> E. S. Brooke, *The Enforceability of Distinction*, APF Paper 1, version 6.4, 2026. [doi:10.5281/zenodo.18439200](https://doi.org/10.5281/zenodo.18439200)
>
> E. S. Brooke, *The Enforceability of Distinction. Technical Supplement*, version 10.8, 2026. [doi:10.5281/zenodo.19714957](https://doi.org/10.5281/zenodo.19714957)

These DOIs lead to the newest version. Each version also has a DOI of its own, which is given on its page.

## Authorship and licenses

The ideas, the questions and the interpretations are Ethan S. Brooke's. The Lean files, the proofs and the greater part of the text were produced by the language models Claude (Anthropic) and Codex (OpenAI) under his direction.

No outside expert has reviewed the work yet. Corrections and questions are welcome at brooke.ethan@gmail.com.

The paper and its supplement are © 2026 Ethan S. Brooke, under the Creative Commons Attribution 4.0 license ([CC BY 4.0](https://creativecommons.org/licenses/by/4.0/)). The Lean files are under the [Apache License 2.0](LICENSE).

Earlier editions of the paper, and the code that belonged to them, are superseded. They are kept in the branch [`earlier-editions`](https://github.com/Ethan-Brooke/APF-Paper-1-The-Enforceability-of-Distinction/tree/earlier-editions).

# For reviewers: Paper 1

This page states what each result of *The Enforceability of Distinction* rests on, where the argument can be attacked, and how the formal statements differ from the text. The numbers refer to the [paper](paper/Paper_1_Enforceability_of_Distinction_v6.4.pdf), version 6.4. In the [Technical Supplement](paper/Paper_1_Enforceability_of_Distinction_Supplement_v10.8.pdf) the theorems have the same numbers with the prefix S.

## What rests on what

| Result | Finite budget | Least cost | Persistence (K1) | Return (K2) | Further conditions |
|---|:---:|:---:|:---:|:---:|---|
| Number of records, Theorem 1(b), (c) | • | •\* | | | |
| States and budgets of parts, Theorem 4 | | | | | (L1)–(L3) |
| A record is not undone; order of events, Theorem 5(a), (c) | | | • | | |
| What can be undone, Theorem 5(b), (d) | | | • | • | |
| Cost of a change, Theorem 6(a) | • | • | • | | |
| Undone exactly when free of cost, Theorem 6(b) | • | • | • | • | |
| Number of steps that make a record, Theorem 7(a) | • | • | • | | |
| Number of irreversible steps, Theorem 7(b) | • | • | • | • | |
| Records made and released, Theorem 7(c) | • | •\* | | | |
| Least volume of a magnetic film, Section 6 | | | | | law of reversal |
| Reversal is local, Theorems 8 and 9 | | | | | an inverse exists |
| Correction requires a memory, Theorems 10, 11(a), (b) | | | | | it is one-to-one |
| Number of corrections, Theorem 11(c) | • | •\* | | | it is one-to-one |
| Bell's inequality, Theorem 13 | | | | | |

\* A least cost for the whole of what is held, which is a weaker condition, is sufficient.

## Where the argument can be attacked

1. **The least cost.** Assumption 2 does not follow from Assumption 1, not even if every record has a positive cost (Section 2.2). It is the stronger of the two. Memories that are refreshed are a place to look for a counterexample (Section 6.5): if only the energy for refreshing is counted, the assumption fails, and it is not known whether the complete cost has a positive lower bound.
2. **The unit of counting.** The readers, which determine what counts as one record, are fixed before anything is counted (Section 2.1). Without this the number of conditions that can be distinguished is not bounded (Section 3.1).
3. **Persistence.** It is a property of a stock of operations. An observer with more operations may be able to undo what is irreversible here, and the order of events is then a different one (Section 5.1). A device whose records decay, however slowly, does not satisfy it if the decay is counted among the operations (Section 6.4).
4. **Return.** It fails where two conditions become one and nothing is left that can be read, as in friction (Section 5.4). Theorem 7(b) does not apply to such systems.
5. **The film.** The law of reversal, the independence of the grains and their two stable directions are assumptions. Grains that influence one another are not covered. The bound concerns holding records and not writing them (Section 6.3).
6. **Bell's inequality.** The choice of the questions is assumed to be independent of the shared record (Section 8). The violation in experiments does not follow from the assumptions of the paper and is not evidence for or against a finite budget.
7. **Novelty.** Many of the individual results are elementary or known in another form, among them those on the correction of disturbances and on shared records. The contribution lies in obtaining them from one short list of assumptions, in stating at each step which of them is used, and in the bounds for the film.

## What would contradict it

- A film of independent grains with two stable directions that kept its records for ten years at less than 44 *k*<sub>B</sub>*T*/*K* for each, under the conditions of Section 6, would show that one of the premises of that section is wrong.
- A bounded system in which the number of lasting records grows without limit at a fixed supply would contradict Assumption 1, if each record has at least a fixed price.
- Records that remain readable while the cost of a further one tends to zero would contradict Assumption 2.

## The formal proofs

The [guide to the Lean files](Lean/README.md) lists the formal counterpart of every result. Appendix D of the supplement prints definitions and statements for comparison with the text. The formal statements differ from it in some details.

- The price is a real number for every finite set, and a value above *C* takes the place of an infinite price.
- In Theorem 5 the operations are a relation between conditions, and in Theorem 13 the answers are truth values that stand for 1 and −1.
- In Propositions D and E the volumes and barriers are given in units of *k*<sub>B</sub>*T*/*K* and *k*<sub>B</sub>*T*. In Proposition F the probabilities are those of finitely many outcomes.
- In Proposition I(a) the disturbance is written as two steps, and in (b) as any number of steps.

**Not formalized.** Theorem 13(c) is cited. Examples S4 and S8 and the remarks between the numbered results have been verified by hand only. Shannon's theorem and the existence of the code of Section 6.3 are cited, and the values 47.5, 48.7 and 76 have been computed by ordinary programs. The two lower bounds for the film are proved with all numbers in them.

## Contact

No outside expert has reviewed the work yet. Corrections and questions are welcome at brooke.ethan@gmail.com or as an [issue](https://github.com/Ethan-Brooke/APF-Paper-1-The-Enforceability-of-Distinction/issues) in this repository.

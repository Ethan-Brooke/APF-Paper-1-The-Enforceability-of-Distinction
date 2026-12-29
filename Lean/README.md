# Paper 1: the formal proofs

This folder contains formal proofs of the numbered results of *The Enforceability of Distinction* and its Technical Supplement in the proof assistant Lean 4.

The `.lean` files are those of the archive `Paper_1_Lean_files_v10.5.zip`, which is published with the supplement ([doi:10.5281/zenodo.19714957](https://doi.org/10.5281/zenodo.19714957)), without change.

## The results and their formal counterparts

The numbers are those of the [Technical Supplement](../paper/Paper_1_Enforceability_of_Distinction_Supplement_v10.8.pdf), version 10.8. In the paper the theorems have the same numbers without the prefix S. The names are informal, and every statement has a short explanation beside it.

| Result | What it states | Formal counterpart |
|---|---|---|
| **Definition S1** | Which records are held in a condition, and what is made and released if a value is moved | [`held`](WhichRecordsAreHeld.lean#L16), [`can_be_decided`](WhichRecordsAreHeld.lean#L30), [`kept_exactly_when`](WhichRecordsAreHeld.lean#L22), [`moved_or_kept`](WhichRecordsAreHeld.lean#L54), [`the_readers_go_along`](WhichRecordsAreHeld.lean#L42) |
| **Assumption 2** | The least cost, as a definition | [`Floor`](WhatCannotBeUndone.lean#L33) |
| **Theorem S1** | Every additional record is paid for. At most *C*/*ε* records are held at the same time, and *n* two-valued records distinguish at most 2<sup>*n*</sup> conditions | [`each_new_record_is_paid`](WhatCannotBeUndone.lean#L36), [`theorem1`](WhatCannotBeUndone.lean#L51)<br>[`how_many_can_be_told_apart`](WhatAChangeCosts.lean#L19)<br>[`counted_on_the_whole`](ToGoOnItHasToForget.lean#L24), [`the_whole_does_not_give_each`](ToGoOnItHasToForget.lean#L28) |
| **Theorem S2** | Least costs of two tasks add if their ways can be combined freely and costs add. A task does not become more expensive if a part of it is omitted | [`least_costs_add`](ThingsApart.lean#L97)<br>[`forgetting_never_costs_more`](WhatAChangeCosts.lean#L68) |
| **Theorem S3** | If the price depends only on the number of records and prices of separate sets add, *n* records cost *n* times as much as one | [`theorem3`](WhatCannotBeUndone.lean#L65) |
| **Theorem S4** | Conditions under which the states and the budget of a whole are those of its parts | [`told_apart_at_a_part`](ThingsApart.lean#L27), [`the_parts_settle_the_whole`](ThingsApart.lean#L54), [`the_whole_is_the_parts`](ThingsApart.lean#L61), [`budgets_add`](ThingsApart.lean#L77), [`least_costs_add`](ThingsApart.lean#L97), [`one_part_at_a_time`](ThingsApart.lean#L130), [`the_bill_changes_there`](ThingsApart.lean#L136), [`a_budget_each`](ThingsApart.lean#L118) |
| **Theorem S5** | If records persist, a change in which one is made cannot be undone, and “later” is a strict partial order | [`records_stay`](WhatCannotBeUndone.lean#L91), [`a_new_record_is_not_undone`](WhatCannotBeUndone.lean#L97), [`undone_exactly_when`](WhatCannotBeUndone.lean#L101), [`later_is_an_order`](WhatCannotBeUndone.lean#L111), [`later_or_undone`](WhatCannotBeUndone.lean#L117)<br>[`later_is_no_way_back`](HowManyAltogether.lean#L61) |
| **Theorem S6** | A change that makes a record costs at least *ε*. If there is a way back whenever none is made, a change can be undone exactly when it is free of cost | [`what_a_change_costs`](WhatAChangeCosts.lean#L43), [`undone_exactly_when_it_is_free`](WhatAChangeCosts.lean#L57) |
| **Theorem S7** | At most *C*/*ε* steps of a history make a record. If records are released, the number made is limited by the number released | [`steps_that_make_a_record`](WhereRecordsAreMade.lean#L20), [`and_there_are_no_others`](WhereRecordsAreMade.lean#L42)<br>[`the_steps_that_cannot_be_undone`](WhatCannotBeUndone.lean#L148), [`after_the_last`](WhatCannotBeUndone.lean#L174)<br>[`to_go_on_it_has_to_forget`](ToGoOnItHasToForget.lean#L55), [`steps_counted_on_the_whole`](ToGoOnItHasToForget.lean#L74) |
| **Theorem S8** | A run confined to a region is undone there exactly when the region is as the run had left it | [`HeldTo.both`](TimeReversalIsLocal.lean#L38), [`time_reversal_is_local`](TimeReversalIsLocal.lean#L54), [`the_rest_is_left`](TimeReversalIsLocal.lean#L65), [`at_scale`](TimeReversalIsLocal.lean#L68) |
| **Theorem S9** | After *n* rounds a part is restored if nothing at a distance of at most *n* steps was changed | [`after_rounds`](TimeReversalIsLocal.lean#L88), [`brought_back_after_rounds`](TimeReversalIsLocal.lean#L97) |
| **Theorem S10** | A reversible correction leaves different disturbances in different conditions of the memory | [`to_put_right_takes_a_record`](TimeReversalIsLocal.lean#L110), [`not_without_a_record`](TimeReversalIsLocal.lean#L115) |
| **Theorem S11** | To correct every history of *N* possible disturbances, a memory needs at least 2<sup>*N*</sup> conditions, and this is attained | [`the_keeper_holds_the_story`](TimeReversalIsLocal.lean#L127), [`a_finite_budget_puts_right_only_so_many`](TimeReversalIsLocal.lean#L153), [`and_that_many_it_does`](TimeReversalIsLocal.lean#L167), [`the_story_can_be_read`](TimeReversalIsLocal.lean#L188) |
| **Theorem S12** | A change at one part is not undone by operations on another | [`not_from_here`](WhatCannotBeUndone.lean#L204), [`not_told_apart_not_brought_back`](WhatCannotBeUndone.lean#L191) |
| **Theorem S13** | Answers from one shared record satisfy \|*S*\| ≤ 2, and the answer of one party does not depend on the question to the other. Part (c), due to Fine, is cited | [`on_one_record`](OneSharedRecord.lean#L38), [`from_one_record_at_most_two`](OneSharedRecord.lean#L43), [`from_one_record_no_signal`](OneSharedRecord.lean#L64) |
| **Theorem S14** | The strip model satisfies the assumptions and conditions, with *C* = 2*nε* | [`the_floor`](TheStripsMeetIt.lean#L31), [`the_budget`](TheStripsMeetIt.lean#L36), [`runs_reach`](TheStripsMeetIt.lean#L25), [`kept_and_reversible`](TheStripsMeetIt.lean#L42), [`what_cannot_be_undone_here`](TheStripsMeetIt.lean#L51), [`the_strips_are_parts`](TheStripsMeetIt.lean#L72)<br>[`a_test_of_one_strip`](TheMarkCanBeRead.lean#L36) |
| **Proposition A** | How many conditions differ in which records are held or in their values | [`how_many_altogether`](HowManyAltogether.lean#L22), [`and_that_many`](HowManyAltogether.lean#L39), [`one_record_each`](HowManyAltogether.lean#L54) |
| **Proposition B** | The same for states in place of conditions | [`operations_act_on_states`](BackToTheState.lean#L22), [`not_back_to_the_state`](BackToTheState.lean#L31), [`back_to_the_state_exactly_when`](BackToTheState.lean#L36) |
| **Proposition C** | An operation that permutes the finitely many conditions at which it makes no record has a way back from each. One that makes a lasting record takes two conditions to one | [`where_there_is_a_way_back`](WhereRecordsAreMade.lean#L55), [`one_to_one_makes_no_record`](WhereRecordsAreMade.lean#L88), [`a_record_merges_two`](WhereRecordsAreMade.lean#L99), [`with_no_end_of_conditions`](WhereRecordsAreMade.lean#L104) |
| **Proposition D** | The film: the least volume for every way of writing and reading, at least 44 units for each record | [`no_reader_does_better`](AFloorForEveryWay.lean#L39)<br>[`no_reader_does_better_in_a_field`](AFieldDoesNotHelp.lean#L24)<br>[`what_a_grain_gives_at_any_time`](WhatAGrainIsWorth.lean#L33), [`every_way_costs_at_any_time`](WhatAGrainIsWorth.lean#L246), [`at_least_44_each`](WhatAGrainIsWorth.lean#L274) |
| **Proposition E** | The film: the bound for many records | [`one_moment`](AsNearAsACodeCanCome.lean#L20), [`a_moment_of_a_grain`](AsNearAsACodeCanCome.lean#L122), [`for_every_order`](AsNearAsACodeCanCome.lean#L170), [`as_near_as_a_code_can_come`](AsNearAsACodeCanCome.lean#L218)<br>[`what_a_grain_carries`](WhatAGrainIsWorth.lean#L230), [`many_records`](WhatAGrainIsWorth.lean#L301) |
| **Proposition F** | While no grain reverses, the film follows the system in which records persist | [`as_long_as_nothing_disturbs`](AsLongAsNothingDisturbs.lean#L45), [`none_occurs`](AsLongAsNothingDisturbs.lean#L19) |
| **Proposition G** | What two parties can reproduce if one is told the question and the answer of the other | [`with_a_note`](OneSharedRecord.lean#L78) |
| **Proposition H** | Whether a bit of the model is recorded can be recognized without making a record | [`not_at_once`](TheMarkCanBeRead.lean#L59), [`a_record_can_be_read`](TheMarkCanBeRead.lean#L44), [`a_record_is_what_lasts`](TheMarkCanBeRead.lean#L55), [`all_conditions_of_a_strip`](TheMarkCanBeRead.lean#L67) |
| **Proposition I** | The model corrects disturbances by exchanges of strips, no fixed sequence corrects more often, and the bound on irreversible steps is attained | [`one_round`](TheModelCorrects.lean#L24), [`after_a_history`](TheModelCorrects.lean#L53), [`the_model_corrects`](TheModelCorrects.lean#L63), [`queries_in_a_row`](TheModelCorrects.lean#L76), [`the_bound_is_reached`](TheModelCorrects.lean#L88)<br>[`what_each_pair_carries`](NoMoreThanTheMemory.lean#L45), [`no_more_than_the_memory`](NoMoreThanTheMemory.lean#L72), [`it_is_the_model`](NoMoreThanTheMemory.lean#L122) |
| **Proposition J** | Records held at *m* places number at most *mC*/*ε* | [`more_than_one_is_needed`](WhatCannotBeUndone.lean#L58) |
| **Example S1** | Without a least cost that is the same for all records there is no limit to their number | [`without_a_least_cost`](OneSharedRecord.lean#L122) |
| **Example S2** | Questions that are answered from records already held require no further record | [`questions_that_go_by_the_records`](WhatAChangeCosts.lean#L26) |
| **Example S3** | What fails if the operation leads out of this set of conditions | [`it_has_to_stay_among`](WhereRecordsAreMade.lean#L73) |
| **Example S5** | Two bits, each set to the opposite of the other: updated together the loop is reversible, one after the other it is not | [`in_step_it_goes_back_and_out_of_step_it_does_not`](TimeReversalIsLocal.lean#L212) |
| **Example S6** | A correlation that is undone from one side | [`a_copy_changes_nothing_here`](WhatCannotBeUndone.lean#L228), [`a_correlation_undone_from_one_side`](WhatCannotBeUndone.lean#L232), [`what_does_the_work`](WhatCannotBeUndone.lean#L236) |
| **Example S7** | Order | [`the_last_one_wins`](OneSharedRecord.lean#L115) |
| **Example S9** | A shared amplifier | [`one_amplifier`](OneSharedRecord.lean#L132) |
| **Example S10** | Demands that cannot be met together | [`three_coats_and_two_hooks`](OneSharedRecord.lean#L119) |
| **Example S11** | One budget for two parts | [`one_budget_for_both`](ThingsApart.lean#L148) |
| **Example S12** | A test of both parts | [`a_test_of_both`](OneSharedRecord.lean#L129) |
| **Example S13** | A cost of the combination | [`a_bill_for_the_two_together`](ThingsApart.lean#L158) |
| **Example S14** | A correlation is not a property of the parts | [`a_correlation_is_not_in_the_parts`](ThingsApart.lean#L152) |

## The files

The supplement refers to a file by its letter. The first nineteen files of the list below contain 134 theorems.

| File | Letter | Contents |
|---|:---:|---|
| [`WhatCannotBeUndone`](WhatCannotBeUndone.lean) | W | Theorems S1, S3, S5, S7 and S12, Proposition J |
| [`WhatAChangeCosts`](WhatAChangeCosts.lean) | C | Theorems S1(c), S2(b) and S6 |
| [`ThingsApart`](ThingsApart.lean) | A | Theorems S2(a) and S4 |
| [`ToGoOnItHasToForget`](ToGoOnItHasToForget.lean) | G | Theorems S1(d) and S7(c) |
| [`WhereRecordsAreMade`](WhereRecordsAreMade.lean) | P | Theorem S7(a) and (b), Proposition C |
| [`TimeReversalIsLocal`](TimeReversalIsLocal.lean) | T | Theorems S8 to S11 |
| [`OneSharedRecord`](OneSharedRecord.lean) | O | Theorem S13(a) and (b), Proposition G, small examples |
| [`HowManyAltogether`](HowManyAltogether.lean) | H | Proposition A |
| [`BackToTheState`](BackToTheState.lean) | S | Proposition B |
| [`WhichRecordsAreHeld`](WhichRecordsAreHeld.lean) | B | Which records are held in a condition, and what an observer can decide |
| [`AsLongAsNothingDisturbs`](AsLongAsNothingDisturbs.lean) | D | Proposition F, histories of a system that is disturbed at random |
| [`AFloorForEveryWay`](AFloorForEveryWay.lean) | E | Ways of holding records on magnetic grains, and what any reader can recover |
| [`AFieldDoesNotHelp`](AFieldDoesNotHelp.lean) | F | A constant field along the axis of a grain does not weaken the bound |
| [`AsNearAsACodeCanCome`](AsNearAsACodeCanCome.lean) | L | Proposition E, first part: a bound by what the grains carry in Shannon's sense |
| [`WhatAGrainIsWorth`](WhatAGrainIsWorth.lean) | V | Propositions D and E with their numbers, for any holding time and attempt time |
| [`TheStripsMeetIt`](TheStripsMeetIt.lean) | M | Theorem S14 |
| [`TheMarkCanBeRead`](TheMarkCanBeRead.lean) | K | Proposition H |
| [`TheModelCorrects`](TheModelCorrects.lean) | R | Proposition I(a) and (c) |
| [`NoMoreThanTheMemory`](NoMoreThanTheMemory.lean) | N | Proposition I(b) |
| [`SimpleDirect`](SimpleDirect.lean), [`MinimalPage`](MinimalPage.lean) |  | The definition of the strip model, copied without change from the published files of Paper 50 ([doi:10.5281/zenodo.25728918](https://doi.org/10.5281/zenodo.25728918)) |
| [`Checked`](Checked.lean) |  | Prints the axioms used by the 111 results named in the supplement |

## Building

Install Lean as described at [lean-lang.org/install](https://lean-lang.org/install/), open a terminal in the main folder of this repository, and run

```
lake exe cache get
lake build
```

The versions of Lean (4.33.1) and of the library Mathlib are fixed in `lean-toolchain` and `lake-manifest.json`. `Checked` lists the axioms behind 111 results. Only `propext`, `Classical.choice` and `Quot.sound` occur, which are standard in Lean. Two warnings about unused names come from `MinimalPage` and have no effect.

## What a formal proof shows

It shows that a conclusion follows from the definitions in the files. Whether the definitions express what is meant physically has to be judged by reading them. Appendix D of the supplement prints definitions and statements for comparison. In the section on magnetic grains, the law by which grains reverse and their independence are assumptions, and the two lower bounds are what is proved from them, with all numbers in them.

## Author and license

The conceptual framework, the questions and the interpretations are due to Ethan S. Brooke. The Lean code was written by the language models Claude (Anthropic) and Codex (OpenAI) under his direction. The files are under the [Apache License 2.0](../LICENSE).

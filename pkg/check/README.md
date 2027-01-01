# check

The search of seirei-tla. It takes a model that `model` bound and explores its states breadth-first with one worker. The counts, the verdict, the behavior and the exit status are those of TLC 1.8.0 at [`tlaplus/tlaplus@7695719`](https://github.com/tlaplus/tlaplus/tree/76957193632dfd942458f266b907ed32d591e4fd).

```blood
provide { std.sys.Host, eval.World.Live, MyListener } {
    let bound = model.bind(sema.load("specs/Root.tla", [])?, settings)?
    let summary = check.run(mut bound, check.Options { folder: "/tmp/states" })?
    dbg(summary.counts.distinct)
}
```

- `run` evaluates the assumptions, generates the initial states, explores the rest and checks the postconditions. It returns a `Summary` with the exit status, the code behind it, the counts and the behaviors. It fails only with an `IoError`.
- `Listener` is a service with one operation, `report`. It gets each `Event` when it happens. This package prints nothing. What the specification prints goes to `eval.World`, in the order that TLC has.
- `Options.folder` must not exist yet. `run` creates it for the states that do not fit in memory, and removes it.
- `exit_status` gives the status for a code. `code.blood` names the codes.

## What is checked

| Part of the model | Where it has to hold |
|---|---|
| Assumptions | Before anything else |
| Invariants | In each new state, and each time that a constraint cuts a state |
| Initial properties | In each initial state |
| Action properties | In every step, also to a known state |
| Deadlock | A state has to have a next one. A next state that a constraint cuts counts. |
| Postconditions | At the end, and once more after a violation, where the result changes nothing |
| `_POSSIBLE` | Somewhere. A predicate on states has to hold in a state inside of the constraints, and one on steps in such a step. It is checked with the postconditions, before the others. |

A state outside of a constraint is generated, but it is not distinct and nothing is explored from it. An action constraint cuts a step in the same way.

A predicate of `_POSSIBLE` is evaluated where the constraints are, after those of the user. The register `"s:_possible"` counts how often each one held, and the specification can read it. A predicate that never held is reported with the code 2780, its name and its place, after the counts are printed.

`run` refuses a model with a temporal property, `VIEW`, `SYMMETRY` or `_PERIODIC`. The event has the code 2156 and names the construct, and the status is 255. Fairness in the specification matters only for a temporal property, and `_RL_REWARD` only for a simulation, so neither changes anything here.

## How a run ends

| Status | Reason |
|---|---|
| 0 | Nothing is wrong, or `TLCSet("exit", TRUE)` ended the search |
| 10 | An assumption or a postcondition is false or has no value, or a predicate of `_POSSIBLE` never held |
| 11 | Deadlock |
| 12 | Invariant |
| 13 | Property of the initial states, or action property |
| 14 | `Assert` in the next-state relation, or in a constraint or an action property of a step |
| 75 | Another error there, and every error in an initial state. Also a next state without a value for some variable, and a state without a fingerprint. |
| 76 | Error in an invariant |
| 255 | Error of an operator that TLC has in Java, such as `Head(1)`, in the same places as 14. Also an initial state without a value for some variable, and everything that is refused. |

After an evaluation error TLC generates the next states of the same state again, to learn which expressions were around it. That second pass decides the status, and it can add distinct states. So an error in an invariant is a 76 if the state is known by then, and a 75 if a constraint cuts the state. `replay` does the same.

## Behaviors

Only the fingerprint of a state is kept, with the place of the state before it. To show a behavior, `trace.blood` generates the initial states and the next states again, and follows the fingerprints. What a `Print` or a `TLCSet` does in the specification happens again then, as in TLC.

An `ALIAS` is evaluated for each step that is shown. Its value can be a record, whose fields keep their order, or a function on strings. With any other value the variables are shown. If it fails, the state gets the field `_ALIASEvalError` with the message.

`Options.verify_traces` evaluates the initial predicate and the next-state relation on each behavior that was reported. That uses neither the search nor its fingerprints. If the specification does not allow a behavior, the run ends with 255.

## Behaviors inside of the specification

| Operator | Value |
|---|---|
| `TLCExt!CounterExample` | In a postcondition after a violation, the graph of its behavior: a record with the sets `action` and `state`. A state is a pair of its number and the record that is shown for it, after the `ALIAS`. Everywhere else the sets are empty. After the first violation of a run the record also has the field `console`, which is false. |
| `TLCExt!ToTrace(graph)` | The states of a `CounterExample` as a sequence. Anything else is an error, also a record with the same fields. |
| `TLCExt!Trace` | The states from an initial one to the one that the expression looks at, as records. It works in every place. The module of TLC 1.8.0 does not define this operator any more, but TLC still has code for it. So it only works with a file `TLCExt.tla` of the user that defines it, as in TLC. |
| `TLCExt!PickSuccessor(e)` | True where TLC answers alone: if the next state is known or not complete, and if `e` is true. Where TLC asks a person, it fails with an error that says so. |

Only a model that uses `Trace` pays for it: the search then keeps the bytes of every distinct state in memory. For 160,000 small states that took 20 MiB and 30 % more time, with one `Trace` in the last state. Each use decodes all states of the behavior, so `Trace` in an invariant takes time for the number of states times their depth.

The modules that export a behavior, such as `_JsonTrace`, are made of these operators. A model can extend one of them and use its operator as a postcondition.

## Random numbers

The random numbers of the initial states start from the seed. Those for the next states of a state start from the seed and the fingerprint of that state, as in TLC. So the same states come up again for a behavior. The fingerprints are not those of TLC, so `RandomElement` and `Randomization` give other values in the next-state relation than there. In an assumption and in the initial states they give the same ones, unless a constant definition has a random value too.

## Facts

| `TLCGet` | Value |
|---|---|
| `"level"` | The level of the state that the expression looks at. An initial state has 1. It is 0 in the initial predicate, an assumption and a postcondition. In the next-state relation it is that of the state before, and `TLCGet("level")'` that of the next one. The next state of an `ENABLED` always has 1. `TLCEval(TLCGet("level"))` is 1 everywhere, because TLC evaluates a constant expression once and in an empty state. The same goes for a definition that replaces a constant, and for the bound of an `\E` where the next-state relation is split into actions. |
| `"generated"`, `"distinct"`, `"queue"`, `"diameter"`, `"duration"` | The counts at this moment, and the seconds since the start |
| `"stats"`, `"config"`, `"spec"` | Records with the same fields as in TLC. `install` is an empty string. |
| `"action"` | The record of an unnamed action without a place. TLC has another one only when it simulates or debugs. |
| `"all"`, `"all:named"` | The registers of `TLCSet`, from `eval` |
| `"revision"` | Refused. It describes a build of TLC. |

Before the search the counts are undefined, which a constant definition can notice. An assumption sees them as 0.

## Differences from TLC

`oracle/compare.sh` compares the command with TLC on the models of the [corpus](corpus/README.md). Each run there gives the same answer, apart from these. `oracle/runs.py` names each of them, and any other difference fails the comparison.

| Case | TLC | Here |
|---|---|---|
| A violation with `-continue` | It ends with 0 and says that no error has been found | The status of the first violation, unless a later error has another one. The message of success is missing. |
| `TLCGet("revision")` | A record about the build of TLC | An error that names it, because there is no such build here |
| A `POSTCONDITION` that is the constant `TRUE` or `FALSE` | It runs, and then fails or takes no notice | `model` refuses it with 151 |
| A state of a behavior does not come up when the states are generated again, because its values do not compare, or because the next-state relation reads a count or a register | It reports 2123 and a bug of its own, 2128. If it can print the state, it ends with 1 and without counts. | It reports 2123 and shows the state. The run ends as after any other error. |
| A next state without a value for some variable, with `-continue` | An index out of bounds | The same message code, and a text that says what is wrong |
| The operand of an arithmetic operator is no number | The message of a Java class cast | A message about the operand |
| A message about an error | It can have a Java exception, the signature of a Java method, and the marks of `-tool` around it | Only the message |
| The list in the messages 2103 and 2147 | Every expression around the error | The calls around the error, and the expression itself |
| A mistake in the configuration, codes 2230, 2232 and 2233 | A text without a place | A text with its place |
| The variables of a state, and the warnings about several variables | In the order of a Java hash table | In the order of the module |

These are not in the corpus:

| Case | TLC | Here |
|---|---|---|
| `Trace` for the second time in the same state, from level 3 on | States are missing, because TLC loses track of its current state | The same value as the first time |
| `Trace` where the initial predicate or the next-state relation prints something | TLC generates the states again for each `Trace`, and they print again | They print once |
| `Trace` in an `ALIAS`, in the last state of some behaviors, such as one that a constraint cut | An index out of bounds | The value |
| `PickSuccessor` in an invariant, a constraint or an incomplete step | A null pointer, although the comment in `TLCExt` says that it is true | True |
| `AssertError` with `-tool`, for an error with a code | False, because TLC puts the marks of `-tool` into the text that it compares | True, as in TLC without `-tool` |
| `ToString` of a state from `Trace`, `CounterExample` or `_TLCState` | The variables in the order of a Java hash table | In the order of the module |
| An error inside a set, a tuple or an operator in Java, such as `2 \in {1, "a"}` or `Cardinality({1, "a"})` | The second report has the code 2147 if the values that do not compare are parts of a value, and 2103 if an operator in Java compares them | 2147 if a set cannot be sorted, else 2103. The status is 75 for both. |
| A state with values nested more than 1000 levels deep | It goes on | An error that names the limit, with 255 |
| `TLCGet("action")` in a definition that replaces a constant | The record of an unnamed action | An error that names it |
| A warning about an `EXCEPT` outside the domain, and the other warnings of an evaluation | Printed | Nothing |
| `RandomElement` in a constant definition | Starts from the seed, and what comes later goes on from there | Starts from 0, because `model` evaluates those before it knows a seed. The assumptions and the initial states start from the seed again, so their random values differ from those of TLC. |
| A constant that the configuration replaces with a definition that prints | Prints once less | Prints once more |

The differences of [`model`](../model/README.md#differences-from-tlc) and [`eval`](../eval/README.md#differences-from-tlc) apply too.

## Files

| File | Content |
|---|---|
| `check.blood` | `run` and the order of its parts |
| `initial.blood`, `step.blood` | The initial states, the next states, and the second pass after an error |
| `trace.blood`, `alias.blood` | Behaviors, postconditions, and how a state is shown |
| `run.blood` | The state of a search, and how an error is noted |
| `facts.blood` | What `TLCGet`, `Trace` and `CounterExample` answer |
| `counterexample.blood` | The graph for `CounterExample` |
| `verify.blood` | `Options.verify_traces` |
| `degrees.blood` | How many new states the explored ones led to |
| `event.blood`, `code.blood` | Events, codes and statuses |

## What later parts have to connect

- **Command line ([#22](https://github.com/seirei-app/seirei-tla/issues/22)).** `-dumpTrace` is a postcondition from one of the export modules, with its constant for the file. TLC evaluates the postconditions of the command line first, then those of `_POSSIBLE`, then those of the configuration. `-loadTrace` is a constraint and a `VIEW` from `_TLCTrace` or `_JsonTrace`, so it also needs #23.
- **Symmetry and `VIEW` ([#23](https://github.com/seirei-app/seirei-tla/issues/23)).** `Board.keep` has to get the state that was generated, not the one that stands for it. `value_in` asks for the fingerprint of a next state for `PickSuccessor`, which has to be the same as that in `visit`.
- **Liveness ([#24](https://github.com/seirei-app/seirei-tla/issues/24)).** `counterexample_of` makes a graph without a loop. For a lasso TLC adds one more action, from the last state to the one where the loop starts, with the action that closes it. For stuttering that is the last state itself. There TLC leaves out the `ALIAS`, and checks the postconditions with this graph right after it printed the behavior.
- **Simulation ([#26](https://github.com/seirei-app/seirei-tla/issues/26)).** `TLCDefer` is true and never evaluates its operand here. A simulation evaluates it once it has chosen the next state, in that step. `Trace` comes from the walk itself, and each of its records starts with the field `_action`. `PickSuccessor` knows no states. `TLCCache` keeps the value of an expression on states as long as the state exists, while here it evaluates the expression twice, as TLC does in this kind of search. The random numbers do not start over in each state.
- **Several workers.** `_Counts` adds up the registers of all workers, and here there is only one. `Board` is shared, and holds what one worker looks at.

## Tests

`corpus_tests.blood` runs every model of the [corpus](corpus/README.md) twice, without and with `-continue`, and compares the status, the counts, the codes of the messages, the behaviors and the output with the recorded answer of TLC. It needs no Java. `check_tests.blood` has the cases that TLC cannot answer, such as what is refused.

To compare the texts of the messages too, or random models, use the command and a Java 21 runtime:

```sh
blood build seirei_tla.main -o seirei-tla
oracle/compare.sh path/to/tla2tools.jar corpus -- ./seirei-tla check
oracle/random.sh path/to/tla2tools.jar FIRST_SEED COUNT -- ./seirei-tla check
```

Parts of this package are ported from [tlaplus](https://github.com/tlaplus/tlaplus) under the MIT license. See [THIRD-PARTY-NOTICES.md](../../THIRD-PARTY-NOTICES.md) and the notice in each file.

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

A state outside of a constraint is generated, but it is not distinct and nothing is explored from it. An action constraint cuts a step in the same way.

`run` refuses a model with a temporal property, `VIEW`, `SYMMETRY`, `_PERIODIC` or `_POSSIBLE`. The event has the code 2156 and names the construct, and the status is 255. Fairness in the specification matters only for a temporal property, and `_RL_REWARD` only for a simulation, so neither changes anything here.

## How a run ends

| Status | Reason |
|---|---|
| 0 | Nothing is wrong, or `TLCSet("exit", TRUE)` ended the search |
| 10 | An assumption or a postcondition is false or has no value |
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

An `ALIAS` is evaluated for each step that is shown. If it fails, the state gets the field `_ALIASEvalError` with the message.

`Options.verify_traces` evaluates the initial predicate and the next-state relation on each behavior that was reported. That uses neither the search nor its fingerprints. If the specification does not allow a behavior, the run ends with 255.

## Random numbers

The random numbers of the initial states start from the seed. Those for the next states of a state start from the seed and the fingerprint of that state, as in TLC. So the same states come up again for a behavior. The fingerprints are not those of TLC, so `RandomElement` in the next-state relation gives other values than there.

## Facts

| `TLCGet` | Value |
|---|---|
| `"level"` | The level of the state that the expression looks at. An initial state has 1. It is 0 in the initial predicate, an assumption and a postcondition. In the next-state relation it is that of the state before, and `TLCGet("level")'` that of the next one. |
| `"generated"`, `"distinct"`, `"queue"`, `"diameter"`, `"duration"` | The counts at this moment, and the seconds since the start |
| `"stats"`, `"config"`, `"spec"` | Records with the same fields as in TLC. `install` is an empty string. |
| `"action"` | The record of an unnamed action without a place. TLC has another one only when it simulates or debugs. |
| `"all"`, `"all:named"` | The registers of `TLCSet`, from `eval` |
| `"revision"` | Refused. It describes a build of TLC. |

Before the search the counts are undefined, which a constant definition can notice. An assumption sees them as 0.

## Differences from TLC

| Case | TLC | Here |
|---|---|---|
| A violation with `-continue` | It ends with 0 and says that no error has been found | The status of the first violation, unless a later error has another one. There is no `Success`. |
| A next state without a value for some variable, with `-continue` | It reports an index out of bounds of its own and the same behavior three times | The behavior comes once. The status and the counts are the same. |
| An error while the last state of a behavior is generated again | A message about a Java exception | `A state of the behavior did not come up when the states were generated again.` |
| The texts of the codes 1000, 2103, 2104, 2105, 2115 and 2147 | Name a Java exception, or a call stack | Say the same in other words, and list fewer expressions |
| A comparison with `Nat` in the fingerprint of an initial state | Code 2147 | Code 2103. The status is 75 for both. |
| `RandomElement` in a constant definition | Starts from the seed | Starts from 0, because `model` evaluates those before it knows a seed |
| The average outdegree after a run, code 2268 | Printed | Nothing |
| A count above 2147483647 in `TLCGet` | An overflow error, except in `"stats"` | 2147483647 |

The differences of [`model`](../model/README.md#differences-from-tlc) and [`eval`](../eval/README.md#differences-from-tlc) apply too. In particular, the variables of a state come in the order of the module.

## Files

| File | Content |
|---|---|
| `check.blood` | `run` and the order of its parts |
| `initial.blood`, `step.blood` | The initial states, the next states, and the second pass after an error |
| `trace.blood`, `alias.blood` | Behaviors, postconditions, and how a state is shown |
| `run.blood` | The state of a search, and how an error is noted |
| `facts.blood` | What `TLCGet` answers |
| `verify.blood` | `Options.verify_traces` |
| `event.blood`, `code.blood` | Events, codes and statuses |

## Tests

`recorded_tests.blood` has models with the whole answer of TLC: status, counts, behaviors, messages and output. `check_tests.blood` compares each of them, and evaluates the specification on each behavior. Its other tests are written by hand.

Parts of this package are ported from [tlaplus](https://github.com/tlaplus/tlaplus) under the MIT license. See [THIRD-PARTY-NOTICES.md](../../THIRD-PARTY-NOTICES.md) and the notice in each file.

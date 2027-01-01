# check

The search of seirei-tla. It takes a model that `model` bound and explores its states breadth-first with one worker. The counts, the verdict, the behavior and the exit status are those of TLC 1.8.0 at [`tlaplus/tlaplus@7695719`](https://github.com/tlaplus/tlaplus/tree/76957193632dfd942458f266b907ed32d591e4fd).

```blood
provide { std.sys.Host, eval.World.Live, MyListener } {
    let bound = model.bind(sema.load("specs/Root.tla", [])?, settings)?
    let summary = check.run(mut bound, check.Options { folder: "/tmp/states" })?
    dbg(summary.counts.distinct)
}
```

- `run` evaluates the assumptions, generates the initial states, explores the rest, and checks the temporal properties and the postconditions. It returns a `Summary` with the exit status, the code behind it, the counts and the behaviors. It fails only with an `IoError`.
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
| Temporal properties | In every behavior that meets the fairness and the other temporal conjuncts of the `SPECIFICATION`, see [Temporal properties](#temporal-properties) |
| Postconditions | At the end, and once more after a violation, where the result changes nothing |

A state outside of a constraint is generated, but it is not distinct and nothing is explored from it. An action constraint cuts a step in the same way.

`run` refuses a model with `VIEW`, `SYMMETRY`, `_PERIODIC` or `_POSSIBLE`. The event has the code 2156 and names the construct, and the status is 255. `_RL_REWARD` matters only for a simulation, so it changes nothing here. Without a temporal property nothing looks at the fairness, as in TLC.

## How a run ends

| Status | Reason |
|---|---|
| 0 | Nothing is wrong, or `TLCSet("exit", TRUE)` ended the search |
| 10 | An assumption or a postcondition is false or has no value |
| 11 | Deadlock |
| 12 | Invariant, or a temporal property that a finite beginning violates |
| 13 | Property of the initial states, action property, or temporal property |
| 14 | `Assert` in the next-state relation, or in a constraint or an action property of a step |
| 75 | Another error there, and every error in an initial state. Also a next state without a value for some variable, and a state without a fingerprint. |
| 76 | Error in an invariant |
| 77 | The constants alone make the temporal properties true, as in `<>[]TRUE => TRUE`. This looks through the operators of logic only, so `<>TRUE` is checked and gives 0. |
| 255 | Error of an operator that TLC has in Java, such as `Head(1)`, in the same places as 14. Also an initial state without a value for some variable, and everything that is refused. Every error in a temporal property but an `Assert`, which has 14, and a check that runs into its limit. |

After an evaluation error TLC generates the next states of the same state again, to learn which expressions were around it. That second pass decides the status, and it can add distinct states. So an error in an invariant is a 76 if the state is known by then, and a 75 if a constraint cuts the state. `replay` does the same.

## Temporal properties

`model` divides the formulas into predicates on states and on steps, and [`temporal`](../temporal/README.md) decides them. This package connects the two with the search.

1. Before anything runs, each definition gets a number, and each property gets an automaton for the question whether the assumptions of the specification imply it. A property that is too large is refused here with the code 2156.
2. After a state is explored, the search evaluates every predicate in it and in each of its steps that is inside of the constraints, and writes them to a [`store.Graph`](../store/README.md#behavior-graph). It compares the subscript of `<<A>>_v` first, and evaluates `A` only if that changes. It does not evaluate the next-state relation itself, because each step satisfies it, unless the modules print or store something.
3. Some violations show in a finite beginning, as for `x = 0 => [](x # 2)`. The search for one goes along and ends the run with 12. TLC also looks for it in a state where it has just found another violation, and so does this package. Then the first one decides the status.
4. At the end the whole graph is read back, and the run ends with 13 if a behavior violates a property. The same happens on the states so far whenever the progress is reported, if the graph has grown by more than 10 % and the checks took at most 20 % of the time. Only explored states count there, so a violation is real.

Every state has a stuttering step. So `<>(x = 2)` needs fairness, and a violation by stuttering comes with a warning if the specification has none.

**No behavior is reported on the word of the search.** Its states are generated again from their fingerprints, every predicate is evaluated again, and `temporal.holds`, which shares nothing with the automaton, decides which properties are violated. If that confirms no violation, or if the fairness does not hold, the run ends with 255 and says that nobody knows the answer. That can happen if a property depends on `TLCGet`, `TLCSet` or `RandomElement`, whose value can change from one evaluation to the next. Otherwise it is a mistake in seirei-tla.

**Limits.** `Options.temporal_limits` bounds the work for the automaton of a property and for a search of the graph, see [`temporal`](../temporal/README.md#cost-and-limits). Beyond the first limit the property is refused. Beyond the second one the last check ends the run with 255, unless another property is violated.

**Memory.** While the search runs, the graph takes `Options.graph_memory` and 16 bytes or more for the place of each state. A check has the whole graph in memory. A model with 500,000 states, 1,000,000 steps, two fairness conditions and `[]<>p` took 5.0 seconds and 463 MB, and 1.8 seconds and 286 MB without them. TLC took 7.0 seconds for it with one worker. This is one run each, of a release build on a shared 10-core Linux computer.

## Behaviors

Only the fingerprint of a state is kept, with the place of the state before it. To show a behavior, `trace.blood` generates the initial states and the next states again, and follows the fingerprints. What a `Print` or a `TLCSet` does in the specification happens again then, as in TLC.

An `ALIAS` is evaluated for each step that is shown. Its value can be a record, whose fields keep their order, or a function on strings. With any other value the variables are shown. If it fails, the state gets the field `_ALIASEvalError` with the message.

A behavior without an end has the event `Stuttering` or `BackToState` after its states. The `ALIAS` of its last state sees the state that comes next, which is the same one or the one that it goes back to.

`Options.verify_traces` evaluates the initial predicate and the next-state relation on each behavior that was reported, also on the step back. That uses neither the search nor its fingerprints, and prints nothing. If the specification does not allow a behavior, the run ends with 255.

## Random numbers

The random numbers of the initial states start from the seed. Those for the next states of a state start from the seed and the fingerprint of that state, as in TLC. So the same states come up again for a behavior. The fingerprints are not those of TLC, so `RandomElement` in the next-state relation gives other values than there.

## Facts

| `TLCGet` | Value |
|---|---|
| `"level"` | The level of the state that the expression looks at. An initial state has 1. It is 0 in the initial predicate, an assumption and a postcondition. In the next-state relation it is that of the state before, and `TLCGet("level")'` that of the next one. The next state of an `ENABLED` always has 1. `TLCEval(TLCGet("level"))` is 1 everywhere, because TLC evaluates a constant expression once and in an empty state. The same goes for a definition that replaces a constant, and for the bound of an `\E` where the next-state relation is split into actions. |
| `"generated"`, `"distinct"`, `"queue"`, `"diameter"`, `"duration"` | The counts at this moment, and the seconds since the start |
| `"stats"`, `"config"`, `"spec"` | Records with the same fields as in TLC. `install` is an empty string. |
| `"action"` | The record of an unnamed action without a place. TLC has another one only when it simulates or debugs. |
| `"all"`, `"all:named"` | The registers of `TLCSet`, from `eval` |
| `"-Dtlc2.tool.impl.Tool.cdot"` | `"true"`. TLC evaluates `A \cdot B` only with this property of Java, and here it always works. The states between `A` and `B` count as generated, as in TLC. |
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
| A temporal property that is violated | One of its many counterexamples, which depends on the order of a hash table. Each message names all properties that this one violates. | Another one, often shorter. So the names can differ if there are several properties. |
| The number of branches in 2212, and of states in 2192 | Of the disjuncts of the formula, and of the pairs of a state and a node of the tableau | Of the properties, and of the states |
| Temporal properties after `TLCSet("exit", TRUE)` | It says that it checks the complete state space, also if states are left | It says that it checks the current one |
| A finite beginning that violates a property, with `-continue` | It crashes with 255. After a deadlock in the same state it finds that one again. | The run ends with 12, or with the status of what came before |
| A temporal formula that is refused, 2213, or always true, 2253 | A text with the place only | It also says why |
| A part of a predicate that mentions no variable and has no value, as in `<>(x = 1 /\ 1 = "a")` | An error before it starts | An error in the first state that needs the value. The status is 255 for both. |
| `TLCGet("level")` in the bound of an `\E` where the next-state relation is split | 1, so TLC can report a behavior that the specification does not allow | The same, but `verify_traces` finds that the specification does not allow it |

These are not in the corpus:

| Case | TLC | Here |
|---|---|---|
| An error inside a set, a tuple or an operator in Java, such as `2 \in {1, "a"}` or `Cardinality({1, "a"})` | The second report has the code 2147 if the values that do not compare are parts of a value, and 2103 if an operator in Java compares them | 2147 if a set cannot be sorted, else 2103. The status is 75 for both. |
| A state with values nested more than 1000 levels deep | It goes on | An error that names the limit, with 255 |
| `TLCGet("action")` in a definition that replaces a constant | The record of an unnamed action | An error that names it |
| A warning about an `EXCEPT` outside the domain, and the other warnings of an evaluation | Printed | Nothing |
| An error in `A` of `[A]_v` or `<<A>>_v` in a step that does not change `v` | It can evaluate `A` there | Nothing evaluates it |
| An error in a predicate of a temporal property that another predicate next to it makes irrelevant | Its tableau can leave the predicate out in such a state | It is an error, because each predicate is evaluated in each state |
| The warning that a violation by stuttering may come from missing fairness | It depends on the disjunct of the negated formula that was found | It depends on the whole property. So a property that joins several parts can have the warning where TLC has none, or the other way around. |
| An action below another temporal operator than `[]<>` or `<>[]`, and `<=>` between temporal formulas | Refused, 2214 and 2213 | Checked |
| `RandomElement` in a constant definition | Starts from the seed | Starts from 0, because `model` evaluates those before it knows a seed |

The differences of [`model`](../model/README.md#differences-from-tlc) and [`eval`](../eval/README.md#differences-from-tlc) apply too.

## Files

| File | Content |
|---|---|
| `check.blood` | `run` and the order of its parts |
| `initial.blood`, `step.blood` | The initial states, the next states, and the second pass after an error |
| `liveness.blood` | The predicates and automata of the temporal properties |
| `watch.blood` | The behavior graph: its labels, and the checks during the search and at the end |
| `lasso.blood` | Behaviors that violate a temporal property: how they are generated again, judged and reported |
| `trace.blood`, `alias.blood` | Behaviors, postconditions, and how a state is shown |
| `run.blood` | The state of a search, and how an error is noted |
| `facts.blood` | What `TLCGet` answers |
| `verify.blood` | `Options.verify_traces` |
| `degrees.blood` | How many new states the explored ones led to |
| `event.blood`, `code.blood` | Events, codes and statuses |

## Tests

`corpus_tests.blood` runs every model of the [corpus](corpus/README.md) twice, without and with `-continue`, and compares the status, the counts, the codes of the messages, the behaviors and the output with the recorded answer of TLC. It needs no Java. `check_tests.blood` has the cases that TLC cannot answer, such as what is refused, and `temporal_tests.blood` those about temporal properties. These are the formulas that TLC refuses, the limits, the checks while the search runs, with a clock that the test moves, and a behavior that the second look does not confirm.

To compare the texts of the messages too, or random models, use the command and a Java 21 runtime:

```sh
blood build seirei_tla.main -o seirei-tla
oracle/compare.sh path/to/tla2tools.jar corpus -- ./seirei-tla check
oracle/random.sh path/to/tla2tools.jar FIRST_SEED COUNT -- ./seirei-tla check
oracle/random.sh --live --keep FOLDER path/to/tla2tools.jar FIRST_SEED COUNT -- ./seirei-tla check
oracle/lassos.sh path/to/tla2tools.jar FOLDER -- ./seirei-tla check
```

The last one lets TLC judge every counterexample to a temporal property that the command reports.

Parts of this package are ported from [tlaplus](https://github.com/tlaplus/tlaplus) under the MIT license. See [THIRD-PARTY-NOTICES.md](../../THIRD-PARTY-NOTICES.md) and the notice in each file.

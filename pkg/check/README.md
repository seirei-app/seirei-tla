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
- `Options.dump`, `trace_files` and `load_traces` write and read [files](#files-of-a-run).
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

An `ALIAS` is evaluated for each step that is shown. Its value can be a record, whose fields keep their order, or a function on strings. With any other value the variables are shown. If it fails, the state gets the field `_ALIASEvalError` with the message.

`Options.verify_traces` evaluates the initial predicate and the next-state relation on each behavior that was reported. That uses neither the search nor its fingerprints. If the specification does not allow a behavior, the run ends with 255.

`Trace.texts` gives the variables of each state of `Summary.traces` as TLA+ expressions.

## Files of a run

### States

`Options.dump` writes the states while the search finds them, as `-dump` does:

```blood
check.Options { dump: .Some(check.Dump { path: "states.dot", format: .Dot(check.DotOptions { action_labels: true }) }), ..options }
```

| Format | Content |
|---|---|
| `.Plain` | `State 1:` and the variables, for each distinct state in the order in which the search finds it |
| `.Dot(options)` | The graph for Graphviz, with a node for each distinct state and an edge for each step |

| `DotOptions` | Word after `dot,` | Effect |
|---|---|---|
| `colorize` | `colorize` | A color for each action, and a legend if there are several |
| `action_labels` | `actionlabels` | The name and the arguments of the action at each edge |
| `snapshot` | `snapshot` | A whole graph in `NAME_snapshot.dot` after each step |
| `constrained` | `constrained` | Also the steps that a constraint cuts, and those where a conjunct after the last assignment is false. The edge names the place of the formula, and the state is yellow. |
| `strict` | `strict` | One edge for two states at most |
| `stuttering` | `stuttering` | Nothing yet. TLC draws these edges only while it checks a temporal property. |

A node shows the `ALIAS`, as far as that needs no next state, and its tooltip the variables. With `only_changes` a node shows what changed since the state before it. The plain format ignores both.

`dump_path` adds the ending `.dump` or `.dot`. A path that starts with `METADIR`, which is `${metadir}`, is in `Options.folder`. A file that cannot be opened is an `IoError` before the search starts.

### Behaviors

Each `TraceFile` in `Options.trace_files` gets the behavior of a violation, as with `-dumpTrace`. The file holds the record `[counterexample |-> CounterExample, vars |-> ...]`, where `CounterExample` is that of `TLCExt`: numbered states, and the steps between them with the name, the place and the arguments of the action.

| Format | Content |
|---|---|
| `.Json` | What the operator `JsonSerialize` writes. A set is an array, and a model value is a string. |
| `.Tlc` | The binary format of TLC, compressed with gzip. TLC reads the file with `-loadTrace tlc`. |

TLC writes these files with postconditions, and the same rules hold here:

- There is a file for a violation of an invariant or a property and for a deadlock. There is none after an evaluation error or without a violation.
- An `ALIAS` decides the fields, but not for a violation in an initial state.
- With `goes_on` the violations of invariants and action properties give no file. The first deadlock does.
- `after` says how many postconditions of the model come before the file. After one that is false nothing else is written.
- A file that cannot be written is an error of a postcondition, 2405. It does not change the status of a violation.

### Following a behavior

With `Options.load_traces` the search explores only states that agree with a file, as with `-loadTrace`. In each state it compares the variables that `vars` lists and the specification has. The level belongs to the fingerprint, so a state can come up again at another level. After the end of the file every state agrees.

- JSON has no sets and no model values. Comparing a set with the array that came from it is an error, with the status 75. The binary format has no such problem.
- A file that is missing or broken is an error in the first state, with the status 75.
- With several files a state has to agree with all of them.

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
| `"revision"` | Refused. It describes a build of TLC. |

Before the search the counts are undefined, which a constant definition can notice. An assumption sees them as 0.

## Differences from TLC

`oracle/compare.sh` compares the command with TLC on the models of the [corpus](corpus/README.md). Each run there gives the same answer, apart from these. `oracle/runs.py` names each of them, and any other difference fails the comparison.

| Case | TLC | Here |
|---|---|---|
| A violation with `-continue` | It ends with 0 and says that no error has been found | 12 or 13, the status of the first violation, unless a later error has another one. Every output format of the command has the same one. The message of success is missing. |
| `TLCGet("revision")` | A record about the build of TLC | An error that names it, because there is no such build here |
| A `POSTCONDITION` that is the constant `TRUE` or `FALSE` | It runs, and then fails or takes no notice | `model` refuses it with 151 |
| A state of a behavior does not come up when the states are generated again, because its values do not compare, or because the next-state relation reads a count or a register | It reports 2123 and a bug of its own, 2128. If it can print the state, it ends with 1 and without counts. | It reports 2123 and shows the state. The run ends as after any other error. |
| A next state without a value for some variable, with `-continue` | An index out of bounds | The same message code, and a text that says what is wrong |
| The operand of an arithmetic operator is no number | The message of a Java class cast | A message about the operand |
| A message about an error | It can have a Java exception, the signature of a Java method, and the marks of `-tool` around it | Only the message |
| The list in the messages 2103 and 2147 | Every expression around the error | The calls around the error, and the expression itself |
| A mistake in the configuration, codes 2230, 2232 and 2233 | A text without a place | A text with its place |
| The variables of a state, and the warnings about several variables | In the order of a Java hash table | In the order of the module |

The files have these differences. [`files`](files/README.md) has the cases.

| Case | TLC | Here |
|---|---|---|
| The names of the nodes in a graph | Its fingerprints | Ours. So two graphs are the same only up to the names of the nodes. |
| The order of the states in `{rank = same; ...}` and of the actions in the legend | That of a Java hash table | That of the search |
| The variables in a node, and the fields of a state in JSON | In the order of a Java hash table | In the order of the module |
| `-dump` and a violation in an initial state | The file is cut off or empty | The file is whole |
| `${metadir}` after a run without an error | The folder is deleted with the file | The file stays, alone in the folder |
| `-dumpTrace json` and an initial state without a value for some variable | An empty file | No file |
| A string outside of ASCII in `-dumpTrace tlc` | It keeps one byte of each character, and reads another string later | An error that names the string |
| `-loadTrace` with a broken file, where `Init` has no state or a constraint cuts all of them | It succeeds | An error, with 255 |
| `-loadTrace` with a file that is broken only after the last state that is compared | It succeeds | An error |
| `-loadTrace json` with more than 128 arrays and objects inside each other, which `-dumpTrace json` can write | Accepted | An error that names the limit. `tlc` takes 1000 levels. |
| `-loadTrace json` with single quotes, comments or other text that is not JSON | Accepted | An error |
| The messages about a file | The text of a Java exception, and the expressions in its modules | The path, the reason, and the place in the file |

These are not in the corpus:

| Case | TLC | Here |
|---|---|---|
| An error inside a set, a tuple or an operator in Java, such as `2 \in {1, "a"}` or `Cardinality({1, "a"})` | The second report has the code 2147 if the values that do not compare are parts of a value, and 2103 if an operator in Java compares them | 2147 if a set cannot be sorted, else 2103. The status is 75 for both. |
| A state with values nested more than 1000 levels deep | It goes on | An error that names the limit, with 255 |
| `TLCGet("action")` in a definition that replaces a constant | The record of an unnamed action | An error that names it |
| A warning about an `EXCEPT` outside the domain, and the other warnings of an evaluation | Printed | Nothing |
| `RandomElement` in a constant definition | Starts from the seed | Starts from 0, because `model` evaluates those before it knows a seed |

The differences of [`model`](../model/README.md#differences-from-tlc) and [`eval`](../eval/README.md#differences-from-tlc) apply too.

## Files

| File | Content |
|---|---|
| `check.blood` | `run` and the order of its parts |
| `initial.blood`, `step.blood` | The initial states, the next states, and the second pass after an error |
| `trace.blood`, `alias.blood` | Behaviors, postconditions, and how a state is shown |
| `run.blood` | The state of a search, and how an error is noted |
| `facts.blood` | What `TLCGet` answers |
| `verify.blood` | `Options.verify_traces` |
| `dump.blood` | `Options.dump` |
| `counterexample.blood`, `replay.blood` | `Options.trace_files` and `Options.load_traces`. [`formats`](../formats/README.md) has the encodings. |
| `trace_text.blood` | What the specification for a behavior needs of it |
| `degrees.blood` | How many new states the explored ones led to |
| `event.blood`, `code.blood` | Events, codes and statuses |

## Tests

`corpus_tests.blood` runs every model of the [corpus](corpus/README.md) twice, without and with `-continue`, and compares the status, the counts, the codes of the messages, the behaviors and the output with the recorded answer of TLC. It needs no Java. `files_tests.blood` does the same for the [files](files/README.md), and `options_tests.blood` has the cases where we differ. `check_tests.blood` has the cases that TLC cannot answer, such as what is refused.

To compare the texts of the messages too, or random models, use the command and a Java 21 runtime:

```sh
blood build seirei_tla.main -o seirei-tla
oracle/compare.sh path/to/tla2tools.jar corpus -- ./seirei-tla check
oracle/random.sh path/to/tla2tools.jar FIRST_SEED COUNT -- ./seirei-tla check
```

Parts of this package are ported from [tlaplus](https://github.com/tlaplus/tlaplus) under the MIT license. See [THIRD-PARTY-NOTICES.md](../../THIRD-PARTY-NOTICES.md) and the notice in each file.

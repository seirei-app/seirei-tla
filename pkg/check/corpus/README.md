# Checking corpus

Small models, and what TLC 1.8.0 answers for each of them, recorded from the jar that [`oracle/runs.py`](../oracle/runs.py) pins. `oracle/record.sh` writes every `.out` and `.continue` file here. Edit the modules and the configurations, never the answers.

```sh
oracle/record.sh path/to/tla2tools.jar           # records again
oracle/record.sh --check path/to/tla2tools.jar   # fails if TLC says something else
```

Each takes about four minutes. `--only TEXT` takes only the cases with `TEXT` in their name.

## Cases

A case is a `.cfg`. A line `\* MODULE Other` names its module. Without it, the module has the name of the configuration. A line `\* OPTIONS -deadlock` adds options to the command.

| Cases | Number | Show |
|---|---|---|
| `Counts*` | 38 | Duplicates, loops, empty initial predicates, constraints, and what is checked in a state that they cut. In `CountsOrder*` every check prints, which shows their order. |
| `Verdicts*` | 53 | Each kind of violation, `CHECK_DEADLOCK`, `-deadlock`, and `POSTCONDITION` with and without a violation before it |
| `Errors*` | 192 | 17 classes of evaluation errors in 8 places, and 4 of the classes in 14 more situations, such as in a state that is cut |
| `States*` | 42 | States that lack a value, have no fingerprint, or do not come up again for a behavior |
| `Several*` | 24 | More than one violation or error in a run |
| `Traces*` | 58 | Names and places of actions, `ALIAS`, and `-difftrace` |
| `Facts*` | 48 | `TLCGet` of each name in each place, under a prime, in `TLCEval`, and in a definition that looks constant |
| `Levels*` | 32 | `TLCGet("level")` in `ENABLED`, under a prime, in values that are built later, where the next-state relation is split, and in constants |
| `Registers*` | 8 | Registers that `ASSUME`, `Init` and `Next` write. Printing a trace writes them again. |
| `Exit*` | 17 | `TLCSet("exit", TRUE)` in each place |
| `Values*` | 71 | How a value is written after it went through the queue of states |
| `Live*` | 137 | Temporal properties and fairness. The next table divides them. |

In `Errors*` the configuration replaces the operator `Bad`, and the error comes when `x` is 2. The last part of the name is the class, and the part before it is the place. Recursion without end is not a case, because its message depends on the size of the Java stack.

### Temporal properties

`Live.tla` is a counter modulo 3. `LivePair.tla` has a door and a counter, and its end needs strong fairness. `LiveRefines.tla` has fairness and properties inside of an `INSTANCE`, whose module is in the same file. `LiveErrors.tla` has evaluation errors, in the same way as `Errors.tla`.

| Cases | Number | Status | Show |
|---|---|---|---|
| `LiveForms*` | 25 | 0, 13 | `[]`, `<>`, `~>`, `WF_`, `SF_`, `[]<><<A>>_v`, `<>[][A]_v`, `\A` and `\E` over constant sets, `IF`, `LET`, labels, `ENABLED`, recursive operators and nesting. Most are violated by stuttering, and hold in the case of the same name with `Fair`. |
| `LiveSafety*` | 5 | 12, 13 | `[]P` and `[][A]_v` are violated by a behavior that is not fair, also as a conjunct of a temporal property |
| `LivePrefix*` | 11 | 0, 11, 12, 13 | A finite beginning violates the property. Without fairness the search ends there with 12, and with fairness it ends with 13 and a lasso. |
| `LiveMixed*` | 6 | 12, 13 | A finite beginning violates one part of a property whose other part needs steps or a cycle |
| `LiveMany*` | 4 | 0, 13 | Fourteen conditions `[]<>p`, as an assumption, as a premise and as the negation of a property |
| `LiveSpec*` | 10 | 0, 13 | Temporal conjuncts of the `SPECIFICATION` other than `WF_` and `SF_`, conjuncts that no behavior meets, and fairness without a property |
| `LiveConstant*` | 6 | 0, 12, 13, 77 | Formulas that their constants decide. Only some of them are a tautology for TLC (77). |
| `LiveRefused*` | 5 | 255 | `-+->`, `\EE`, `\AA`, `CASE`, and a bound that is not constant |
| `LivePair*` | 7 | 0, 13 | Weak and strong fairness, subscripts with a part of the variables, and several initial states |
| `LiveDeadlock*` | 2 | 11, 13 | A deadlock with a property, and without `CHECK_DEADLOCK` |
| `LiveCut*` | 6 | 0, 12, 13 | Constraints that cut the lasso. A fair action whose step is cut leaves no fair behavior. |
| `LiveNames*` | 6 | 12, 13 | Which of several properties are reported, next to invariants too |
| `LiveInstance*` | 5 | 0, 13 | Fairness and properties inside of an instance with a refinement mapping |
| `LiveContinue*` | 4 | 11, 12 | A liveness violation after an invariant violation or a deadlock, with `-continue` |
| `LiveErrors*` | 20 | 0, 13, 14, 255 | Evaluation errors in a state part, below `[]<>`, in an action, in `ENABLED`, in an initial state, in a fairness condition and in a constant part |
| `LiveTrace*`, `LivePost*` | 9 | 0, 12, 13 | `ALIAS`, `-difftrace` and `POSTCONDITION` |
| `LiveExit*`, `LivePrints*` | 4 | 0, 13 | `TLCSet("exit", ...)` and `PrintT` in a property |
| `LiveNoSpec*` | 2 | 13 | `INIT` and `NEXT` instead of a `SPECIFICATION` |

The status is that of the run without `-continue`. Two kinds of formulas are not in the corpus, because TLC refuses them and a checker need not do so. These are an action below another temporal operator than `[]<>` or `<>[]`, such as `<><<A>>_v` (2214), and `<=>` between temporal formulas (2213).

## Answers

`NAME.out` is the output of this command, without what changes from run to run:

```text
java ... tlc2.TLC -tool -workers 1 -noGenerateSpecTE -seed 1 -fp 0 -metadir DIR [OPTIONS] -config NAME.cfg MODULE.tla
```

`NAME.continue` is the answer with `-continue`. It is only there if it differs from `NAME.out`. The last line of both is `status` with the exit status.

The recorder drops:

- the messages 2262, 2187, 2401, 2185 and 2186, with the version, the computer and the times
- everything from the start to the end of the parser (2220 to 2219)
- dates, rates per minute, how long the check of temporal properties took, and the folder of the model
- each progress report (2200) but the last one, which comes right before the totals (2199). When `TLCSet("exit", TRUE)` wakes the main thread of TLC up, an extra report can come at any time.

Lines outside of messages are what `Print` and `PrintT` wrote. Lines before the message 2189 come from constant definitions and assumptions.

## Comparing a checker

```sh
oracle/compare.sh path/to/tla2tools.jar corpus -- path/to/checker check
```

This runs the checker with and without `-continue` on every case, with the arguments above, and compares each answer with the recorded one. No JVM starts for a case that has a record. It uses TLC itself for a case without a record, and for `--self` instead of a checker. It runs 3 cases at once unless `--jobs` says otherwise. Each run works on a copy of the models without the answers, and has 60 seconds (`--timeout`).

| Result | Meaning |
|---|---|
| `agree` | The reduced answers are the same. |
| `different` | They are not. The report shows the changed lines under `status`, `counts`, `depth`, `messages`, `trace`, `output` or `order`. `order` means that only the order of messages and output differs. |
| `unsupported` | The checker refused the model with an error message (class 1) of code 2156, and TLC did not. The report shows the reason. |
| `intended` | Every difference has a reason that `runs.py` names, and the summary counts each reason. The [README of the package](../README.md#differences-from-tlc) describes them. The fields of an `ALIAS` must keep their order, unless they include every variable. |

The exit status is 1 if there is a difference, and 2 for a wrong call. Only `different` counts as one. `--ignore 2255,2268` leaves messages out on both sides, and the summary names them. The summary also tells how often TLC ended with each status.

A violated temporal property has many counterexamples, and a checker may report another one than TLC. These differences are `intended`:

| Reason | What may differ |
|---|---|
| `another counterexample` | The states, the ending, and the names of the violated properties. The names have to be properties of the configuration in its order, so a single property has to have its name. Both answers have to be finite beginnings or both have to be lassos. The warning about stuttering (2257 or 2259) may differ if only one of them stutters, or if TLC divided the formula into several branches. |
| `number of branches` | The number in 2212 |
| `size of the behavior graph` | The numbers in 2192 |
| `TLC crashes after a finite violation` | With `-continue` TLC ends with 255 and an exception. 12 is right, without the exception and what follows it up to the totals. After a deadlock in the same state both have 11. |
| `temporal formula that is refused` | The text of 2213 and 2253, which can say why |
| `constant part of a predicate without a value` | TLC evaluates such a part before it starts and ends with 1000 or 2215. A checker can find the error when it needs the value, with 2103 and the same status 255. |
| `part of the state space after an exit` | After `TLCSet("exit", TRUE)` TLC calls the state space in 2192 complete although states are left on the queue. A checker should call it the current one. |
| `behavior of TLC that the specification does not allow` | The message of `--verify-trace` and its status 255, if TLC reports the same behavior. TLC takes `TLCGet("level")` for 1 in a bound where it splits the next-state relation. |
| `how often a property prints` | The number and the place of the printed lines, if the definition of a property has a `Print` or `PrintT`. The lines have to be the same. |

`compare.sh` looks only at the form of another counterexample. `lassos.sh` decides whether it is right.

## Judging counterexamples

```sh
oracle/lassos.sh path/to/tla2tools.jar corpus -- path/to/checker check
oracle/lassos.sh --only Live --self path/to/tla2tools.jar corpus
```

This runs the checker on every case with a property and lets TLC judge each counterexample to a temporal property. It writes a module that extends the one of the case and whose only behavior is the reported one. A finite beginning stutters after its last state. TLC runs twice on it:

1. The specification of the case is the property. So every step has to be a step of the next-state relation or a stuttering one, and the fairness and the other temporal conjuncts have to hold. The constraints have to hold too, and a step has to be one of the action that the report names, if that is an operator of the module without parameters.
2. The properties of the configuration are the properties. TLC has to name the same ones as the report.

It leaves `ALIAS` and `-difftrace` out, so that each state shows its variables. The exit status is 1 if a counterexample is rejected, and also if there is none. With `--self` it accepts all 83 counterexamples that TLC reports for the corpus.

## Random models


`oracle/random.sh` compares a checker on random models. The same seed always gives the same model:

```sh
oracle/random.sh path/to/tla2tools.jar 1000 200 -- path/to/checker check   # seeds 1000 to 1199
oracle/random.sh --keep folder path/to/tla2tools.jar 1042 1 -- path/to/checker check
```

With `--live` as the first option the models have temporal properties. They have 1 or 2 variables, 2 to 4 actions, and up to 3 fairness conditions, also on parts of an action and with subscripts that are not all variables. Some have constraints, an invariant, two properties, or a property that TLC checks without fairness.

```sh
oracle/random.sh --live --keep folder path/to/tla2tools.jar 1 1000 --jobs 4 -- path/to/checker check
oracle/lassos.sh --jobs 4 path/to/tla2tools.jar folder -- path/to/checker check
```

TLC takes about two minutes for 1,000 seeds with 4 jobs, if nothing else runs. This is what it says about the seeds 1 to 1000:

| Seeds | Verdict |
|---|---|
| 372 | A temporal property is violated: 291 by stuttering, 74 by a lasso that goes back, 7 by a finite beginning |
| 178 | The properties hold, and without the fairness one is violated |
| 300 | The properties hold for another reason |
| 118 | An invariant, a property of the initial states or an action property is violated |
| 32 | Deadlock |

## Tests of the scripts

`oracle/test.sh path/to/tla2tools.jar` checks that `compare.sh` finds planted differences of each kind, and that `lassos.sh` rejects planted counterexamples that are wrong. `oracle/fake.sh` is the checker that plants them.

## What the scripts need

Python 3 and a Java 21 runtime, as `java` on `PATH` or in `JAVA`. A JDK is not necessary.

Each run of TLC has a JVM of its own, because TLC keeps its state in static fields. Two things make that fast enough, and neither changes an answer. The JVMs share an archive of loaded classes. TLC's execution statistics are turned off in a home folder of its own, because their DNS query makes the JVM wait for 0.3 seconds at its end.

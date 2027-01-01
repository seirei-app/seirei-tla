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
| `Graph*` | 23 | `CounterExample` and `ToTrace` in postconditions, after each kind of violation and after `ALIAS` |
| `Possible*` | 21 | `_POSSIBLE` with states and steps, its counts, and what it does when a constraint cuts or a predicate fails |
| `Ext*`, `Random*`, `Pick*` | 24 | The operators of `TLCExt` and `Randomization` in a search |
| `Export*` | 9 | The modules that write a counterexample to a file. Each one reads its file again and prints it. |
| `Values*` | 71 | How a value is written after it went through the queue of states |

A line `\* COMMUNITY` is for a model that needs the community modules. To record it, give their jar with `--community path/to/CommunityModules-deps.jar`.

The folder [`own`](own) has modules with the names of some of TLC, as a user can have them, and 41 cases that use them. TLC goes by the names, and has Java code for operators that its own modules lack or hide: `TLCExt!Trace`, `Randomization!RandomSubsetSet`, and `_TLCState`. Record and compare it like the other one, with its path as the last argument.

In `Errors*` the configuration replaces the operator `Bad`, and the error comes when `x` is 2. The last part of the name is the class, and the part before it is the place. Recursion without end is not a case, because its message depends on the size of the Java stack.

## Answers

`NAME.out` is the output of this command, without what changes from run to run:

```text
java ... tlc2.TLC -tool -workers 1 -noGenerateSpecTE -seed 1 -fp 0 -metadir DIR [OPTIONS] -config NAME.cfg MODULE.tla
```

`NAME.continue` is the answer with `-continue`. It is only there if it differs from `NAME.out`. The last line of both is `status` with the exit status.

The recorder drops:

- the messages 2262, 2187, 2401, 2185 and 2186, with the version, the computer and the times
- everything from the start to the end of the parser (2220 to 2219)
- dates, rates per minute, and the folder of the model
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

The exit status is 1 if there is a difference, and 2 for a wrong call. Only `different` counts as one. `--ignore 2255,2268` leaves messages out on both sides, and the summary names them.

`oracle/random.sh` does the same for random models. The same seed always gives the same model:

```sh
oracle/random.sh path/to/tla2tools.jar 1000 200 -- path/to/checker check   # seeds 1000 to 1199
oracle/random.sh --keep folder path/to/tla2tools.jar 1042 1 -- path/to/checker check
```

`oracle/test.sh path/to/tla2tools.jar` checks that `compare.sh` finds planted differences of each kind. `oracle/fake.sh` is the checker that plants them.

## What the scripts need

Python 3 and a Java 21 runtime, as `java` on `PATH` or in `JAVA`. A JDK is not necessary.

Each run of TLC has a JVM of its own, because TLC keeps its state in static fields. Two things make that fast enough, and neither changes an answer. The JVMs share an archive of loaded classes. TLC's execution statistics are turned off in a home folder of its own, because their DNS query makes the JVM wait for 0.3 seconds at its end.

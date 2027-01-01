# seirei_tla

The command `seirei-tla`. The [README of the repository](../../README.md) shows how to run each command. This one is about `check`, and about what goes for all of them.

## Flags of `check`

`check` takes every flag that the argument parser of TLC 1.8.0 takes, with one dash or two. [FLAGS.md](FLAGS.md) says for each one what it does, or why it is refused. The tables in `flags.blood` are the only place that knows the flags: they read the command line, and make that page and the help.

- A mistake in the command line ends the run with 1 and the message 1102. The mistakes, their order and their texts are those of TLC.
- A flag that `check` cannot honor ends the run with 1 and the message 2156, before anything is read.
- `-h` and `-help` exit with 1, as in TLC. `--help` exits with 0.

### Trace exploration specifications

After a violation `check` writes a module that has only the behavior, and an `ALIAS` to add expressions to. It stands beside the root module, as `NAME_TTrace_SECONDS.tla`, with the behavior in the format of TLC in a `.bin` file. The last line of the output has its path. To run it:

```sh
seirei-tla check -config NAME_TTrace_SECONDS.tla NAME_TTrace_SECONDS.tla
```

As in TLC, no run writes one with `-noTE`, `-tool` or `-continue`, for a root module that is such a specification itself, or for a behavior of one state. `--format json` is for programs, so it goes with `-tool` here. `-generateSpecTE` asks for one in all of these cases but the last. [Its README](trace_spec/README.md) has the differences from TLC.

## Output

| Format | For |
|---|---|
| `--format text`, the default | People. Warnings and mistakes in the specification go to the error output. |
| `-tool` or `--format tool` | Programs that read the output of TLC. Each message has the code, the class and the marks of TLC. |
| `--format json` | Other programs. One document on the standard output at the end, and nothing around it. |

All three have the same verdict and the same exit status. In the JSON document `verdict` is one of these:

| Verdict | Meaning |
|---|---|
| `pass` | Nothing is wrong. `complete` is false if `TLCSet("exit", TRUE)` ended the run before every state was visited. |
| `fail` | The model is wrong, with a status from 10 to 14 |
| `error` | There is no answer: a mistake in the specification, the configuration or the command line, an error of an evaluation, or an internal error |
| `refused` | The model or a flag needs something that is not supported yet |

What the specification prints is in `output`, and the path of a trace exploration specification in `trace_spec`. [`schema/check-1.json`](schema/check-1.json) describes the whole document. A test validates the documents of every kind of run against it. A change that a reader could trip over gets a new `version` and a new schema.

`-suppressMessages` leaves messages out of every format, and changes neither the verdict nor the status.

### PlusCal

`check` compares the algorithm of every module that is not bundled with its translation. It warns with the codes 4803 to 4805 of TLC's parser. It also finds changes about which TLC stays silent, such as another fairness or `noDoneDisjunct`. [`pcal`](../../pkg/pcal/README.md) explains what counts. As in TLC, `-nowarning` does not hide these warnings, `-suppressMessages` does, and `-messagesAsErrors` ends the run with 150.

## Times

A run ends with the time of each phase. The JSON document has them in `time_us`, and the messages of `-tool` have only the time of the whole run, because TLC has no message for the phases.

| Phase | What it covers |
|---|---|
| `parse` | Reading the configuration and the modules, and looking for a stale translation |
| `semantics` | Names, levels, and fitting the configuration to the specification |
| `init` | The assumptions and the initial states |
| `search` | The other states, the postconditions and the behaviors |
| `liveness` | Temporal properties. It is 0 until they are supported. |
| `other` | The rest |

One clock changes hands between the phases, so they add up to the time of the run.

## Exit statuses

[The README of `check`](../../pkg/check/README.md#how-a-run-ends) explains the statuses from 0 to 76 and 255. The others are 1 for the command line, 77 for a property that quantifies over an empty set, 150 for a specification that the parser refuses, and 151 for a configuration.

The [corpus](corpus/README.md) has a case for every status that a model can give in TLC. TLC also names the statuses 152 and 153, and no model gives them: no code leads to 152, and only a class that runs TLC as a child process returns 153. `recorded/codes.tsv` has the status of every code from the pinned jar.

One difference is intended. After a violation with `-continue` TLC ends with 0. `check` ends with 12 or 13, in every format.

## Internal errors

A trap in BLOOD ends a program at once, with the status 101. So does a signal, such as the one for a stack overflow. That must not look like a verdict. Every command therefore runs in a child process, and the parent reports how it ended:

- After a trap or a deadly signal, the parent reports an internal error with the message 1000 and the status 255, in the format that was asked for. It removes the folder with states.
- The parent passes `SIGINT`, `SIGTERM`, `SIGHUP` and `SIGQUIT` on to the child. Then it removes the folder with states and ends by the same signal.
- The input of the child is a pipe from the parent. If the parent is killed, the child reads the end of the pipe, removes its folder and ends. No command reads the standard input, so it stays as it is for other programs.

## Differences from TLC

[`pkg/check`](../../pkg/check/README.md#differences-from-tlc) has those of a run. These are about the command line:

| Case | TLC | Here |
|---|---|---|
| A flag at the end without its argument, for `-inv`, `-invlevel` and `-dump`, `-simulate num=x`, and an empty word | An exception of Java, with the status 1 | The message 1102, with the status 1 |
| `-seed` or `-fp` is missing | A number at random | 0 |
| `-metadir` is missing | The folder `states` next to the module | The folder for temporary files |
| `-cleanup` | Deletes the whole folder `states` at the start | Every run removes its own folder at the end, with the flag and without it |
| `-dumpTrace` in a format that needs the CommunityModules | Works if it finds them | Ends with 2171 and 150 in any case |
| `-messagesAsErrors` with a warning about the model that is not raised here yet, such as 2144 about an `EXCEPT` outside of the domain | Ends the run if the warning comes up | Refused, with the status 1 |
| `-messagesAsErrors` with a warning about Java or the files of TLC, such as 2401 about the garbage collector | Can end the run | Has no effect, because there is nothing to warn about |
| The message about a code that is in both lists | It names a code of the parser | It has its number |
| A mistake in the specification or the configuration | The text of TLC | The same code and status, and a text with the place. `model` and `sema` list their own differences. |

## Tests

`corpus_tests.blood` replays what TLC answered, without Java. These need more:

```sh
oracle/record.sh --check path/to/tla2tools.jar   # fails if TLC says something else, needs a JDK
oracle/processes.sh path/to/seirei-tla           # traps, signals, a killed parent and the times of the phases
```

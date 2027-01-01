# Command line corpus

What TLC 1.8.0 answers for command lines, recorded from the jar that [`runs.py`](../../../pkg/check/oracle/runs.py) pins. `../oracle/record.sh` writes every `.out` file here, and the tables in `../recorded`. Edit `cases.json`, the modules and the configurations, never the answers.

```sh
../oracle/record.sh path/to/tla2tools.jar           # records again
../oracle/record.sh --check path/to/tla2tools.jar   # fails if TLC says something else
```

Each takes about 30 seconds and needs a JDK. Set `JAVA` if `java` has no compiler.

## Cases

Each entry of `cases.json` has a name and the arguments after `-tool -noGenerateSpecTE`. Two more fields are possible:

- `file` is a file that the run writes and that belongs to the answer.
- `continued` is the status that `check` gives where TLC ends with 0 after a violation with `-continue`. It is the only intended difference in a status.

| Cases | Show |
|---|---|
| `Status*` | One case for each exit status that a model can give |
| `Continue*` | The status after a violation with `-continue` |
| `Usage*` | The mistakes in a command line, and which one counts if there are two |
| `Print*`, `UserFile*`, `MaxSetSize*`, `Seed*` | `-terse`, `-userFile`, `-maxSetSize` and `-seed` |
| `Inv*`, `PostCondition*`, `Dump*`, `LoadTrace*` | The flags about formulas and files. `pkg/check/files` has many more. |
| `ConfigInModule`, `ConfigNotInModule` | `-config` with a module that holds its configuration |
| `*Warning*`, `Suppress*`, `Stale*` | `-nowarning`, `-suppressMessages` and `-messagesAsErrors` |
| `Bad*` | The code for each kind of mistake in a configuration |
| The others | Mistakes in the files, and flags that change nothing or little |

## Answers

`NAME.out` is the output without what changes from run to run, as in [the corpus of `check`](../../../pkg/check/corpus/README.md#answers). A line `parser: ` is what the parser said, apart from its progress. A line `file: ` comes from `file`. The last line is the exit status.

`../recorded/flags.tsv` has every flag that the argument parser compares with, from its byte code, and whether the case of the letters counts. `../recorded/codes.tsv` has the codes of TLC with their exit statuses, the names of the statuses, and the codes of the parser.

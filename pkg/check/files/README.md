# Files of a run

What TLC 1.8.0 does for the options `-dump`, `-dumpTrace`, `-loadTrace`, `-inv`, `-invlevel` and `-postCondition`, with the files that it writes. `cases.py` lists the cases, and the script writes everything that has the name of one. Edit `cases.py` and the modules, never the records.

```sh
../oracle/files.sh path/to/tla2tools.jar           # records again
../oracle/files.sh --check path/to/tla2tools.jar   # fails if TLC says something else
```

Each takes about 20 seconds.

| File | Content |
|---|---|
| `NAME.cfg` | The configuration. A line `\* MODULE` names the module, and each line `\* ARGUMENT` has one argument. `@` stands before a file that another case recorded. |
| `NAME.out` | The answer, reduced as in the [corpus](../corpus/README.md). The names that TLC makes up for a formula have a 0 for the time of day. |
| `NAME.dump`, `NAME.dot`, `NAME.snapshot.dot` | The states |
| `NAME.json`, `NAME.bin` | The behavior |
| `OursLonger.bin`, `OursKinds.bin` | What `seirei-tla` writes for `TraceLonger` and `TraceKinds`. TLC loads them in `LoadOurs` and `LoadOursKinds`, and answers as for its own. |
| The other `.json` files | Behaviors written by hand, some of them broken |

`files_tests.blood` runs every case and compares the status, the messages and each file:

- A graph has numbers for its nodes, by their first use, before it is compared. The states of a rank and the lines of the legend are sorted.
- JSON and the plain dump have to be the same text. The modules declare their variables in the order that TLC has for them.
- Two binary files have to hold equal values.

After a change to what we write in the binary format, run this, and then the script:

```sh
SEIREI_TLA_RECORD=1 blood test -k "the files that TLC read"
```

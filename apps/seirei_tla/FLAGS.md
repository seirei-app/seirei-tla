# Flags of `seirei-tla check`

The tables in `flags.blood` make this file, and a test compares them. Do not edit it. This writes it again:

```sh
SEIREI_TLA_WRITE_FLAGS=1 blood test apps/seirei_tla/flags_tests.blood -k FLAGS.md
```

## Flags of TLC

These are all the flags of the argument parser of TLC 1.8.0, with those that its help leaves out. Each one also works with two dashes. A flag that is refused ends the run with the status 1 and a message that says why.

| Flag | Argument | | |
|---|---|---|---|
| `-aril` | `N` | refused | Refused: `seirei-tla` does not simulate behaviors yet. |
| `-checkpoint` | `MINUTES` | supported in part | With 0, writes no checkpoints. That is also what happens without the flag. Anything else is refused: `seirei-tla` writes no checkpoints yet. |
| `-cleanup` |  | supported | Removes the folder with states at the end. Every run does that with its own folder, so the flag changes nothing. Folders of other runs and tools stay. |
| `-config` | `FILE` | supported | The configuration. Without it, the `.cfg` file next to the module. `.cfg` can be left out. |
| `-continue` |  | supported | Goes on after a violation of an invariant or an action property. The status still tells of the first one, where TLC ends with 0. |
| `-coverage` | `MINUTES` | refused | Refused: `seirei-tla` does not collect coverage yet. |
| `-deadlock` |  | supported | Does not check for deadlocks, whatever the configuration says. |
| `-debug` |  | refused | Refused: it prints the inner workings of TLC, and there is nothing like that here. |
| `-debugger` | `[nosuspend,nohalt,port=N]` | refused | Refused: `seirei-tla` has no debugger. |
| `-depth` | `N` | refused | Refused: `seirei-tla` does not simulate behaviors yet. |
| `-dfid` | `N` | refused | Refused: `seirei-tla` only searches breadth-first yet. |
| `-difftrace` |  | supported | Shows only the variables that changed in the states of a behavior. |
| `-dump` | `[dot[,colorize][,actionlabels][,snapshot][,constrained][,stuttering][,strict]] FILE` | supported in part | Writes every state to FILE, or the state graph for GraphViz with `dot`. `${metadir}` at the start of FILE stands for the folder with states. Anything else is refused: `class,NAME` loads a Java class, which `seirei-tla` cannot do. |
| `-dumpTrace`, in any case | `json\|tlc FILE` | supported in part | Writes the behavior of a violation to FILE. Give the flag once for each file. Anything else is refused: the formats `tla`, `tlcplain`, `tlcTESpec`, `tlcaction`, `dot` and `cbor` need operators of the CommunityModules that `seirei-tla` does not have yet. |
| `-fp` | `N` | supported | The polynomial for the fingerprints, from 0 to 130. It is 0 without the flag, where TLC picks one at random. |
| `-fpbits` | `N` | refused | Refused: `seirei-tla` keeps the fingerprints in one set, which has no parts. |
| `-fpmem` | `FRACTION` | refused | Refused: `seirei-tla` uses a fixed amount of memory for the fingerprints. |
| `-generate` | `[num=N][,file=FILE][,stats=basic\|full][,sched=rl\|rlaction]` | refused | Refused: `seirei-tla` does not simulate behaviors yet. |
| `-generateSpecTE` | `[nomonolith]` | supported | Writes a specification for the behavior of a violation, also with `-tool`, `--format json` and `-continue`, and for a module that is such a specification itself. |
| `-gzip` |  | refused | Refused: `seirei-tla` does not compress the states on disk. |
| `-h` |  | supported | Shows the help, and exits with 1 as TLC does. |
| `-help` |  | supported | The same as `-h`. |
| `-inv` | `FORMULA` | supported | Checks FORMULA as another invariant. It can use the names of the module. |
| `-invlevel` | `N` | supported | Checks the invariant `TLCGet("level") < N`. |
| `-lncheck` | `STRATEGY` | refused | Refused: `seirei-tla` does not check temporal properties yet. |
| `-loadTrace`, in any case | `json\|tlc FILE` | supported | Explores only the behavior in FILE, which `-dumpTrace` wrote. |
| `-maxSetSize` | `N` | supported | The most elements that a set may have when it is listed. It is 1000000 without the flag, and below 10 it acts like 10. |
| `-messagesAsErrors` | `CODE,...` | supported in part | Ends the run with an error at a warning with one of these codes. Anything else is refused: `seirei-tla` does not raise that warning yet, so it could not end the run. |
| `-metadir` | `FOLDER` | supported | Where states go that do not fit in memory. Without it, where the system has temporary files. |
| `-modelcheck` |  | supported | Explores every state. That is what `check` does anyway. |
| `-noGenerateSpecTE` |  | supported | Writes no specification for the behavior of a violation. |
| `-noGenerateSpecTEBin` |  | supported | Writes that specification without the file that has the behavior in the format of TLC. |
| `-noTE`, in any case |  | supported | The same as `-noGenerateSpecTE`. |
| `-noTEBin`, in any case |  | supported | The same as `-noGenerateSpecTEBin`. |
| `-nowarning` |  | supported | Shows no warnings, apart from those about PlusCal. It cannot be used together with `-suppressMessages`. |
| `-postCondition`, in any case | `MODULE!OPERATOR` | supported | Evaluates the operator of that module at the end, as a POSTCONDITION of the configuration. |
| `-recover` | `FOLDER` | refused | Refused: `seirei-tla` writes no checkpoints yet. |
| `-seed` | `N` | supported | Where `RandomElement` starts. It is 0 without the flag, where TLC picks a number at random. |
| `-simulate` | `[num=N][,file=FILE][,stats=basic\|full][,sched=rl\|rlaction]` | refused | Refused: `seirei-tla` does not simulate behaviors yet. |
| `-suppressMessages` | `CODE,...` | supported | Leaves out the messages with these codes. An error that decides the verdict stays. |
| `-teSpecOutDir` | `PATH` | supported | The folder for the specification of a behavior, or its file if PATH ends in `.tla`. |
| `-terse` |  | supported | Prints a set such as `SUBSET (1..3)` the way it is written, and not as its elements. |
| `-tool` |  | supported | Writes the messages of TLC's `-tool` mode, for programs that read those. The same as `--format tool`. |
| `-userFile` | `FILE` | supported | Writes what `Print` and `PrintT` show to FILE, and not to the output. |
| `-view` |  | refused | Refused: `seirei-tla` does not support VIEW yet. |
| `-workers` | `N` | supported in part | With 1, explores the states with one worker. That is also what happens without the flag. Anything else is refused: `seirei-tla` has only one worker yet. |

## Other flags

| Flag | Argument | | |
|---|---|---|---|
| `--format` | `text\|tool\|json` | supported | How the result is written: for people, as the messages of `-tool`, or as one JSON document. `schema/check-1.json` describes the document. |
| `--help` |  | supported | Shows the help, and exits with 0. |
| `--include` | `FOLDER` | supported | The same as `-I`. |
| `--verify-trace` |  | supported | Evaluates the specification on every behavior that was found, and fails with 255 if it does not allow one. |
| `-I` | `FOLDER` | supported | Looks for modules in this folder after the one of the module. Give it once for each folder. The folders of the variable `TLA_LIBRARY` come after these. |

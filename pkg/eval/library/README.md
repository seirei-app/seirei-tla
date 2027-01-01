# Library corpus

What TLC 1.8.0 answers for the modules beyond the standard ones, with release `202612160103` of the community modules. `oracle/record_library.sh` writes every `.answers` and `.names` file here. Edit the modules, never the answers. The formats are those of the [other corpus](../corpus/README.md).

The cases read and write files in the folder `files`. The recorder gives each module a copy of [`files`](files), and the replay keeps one in memory. TLC evaluates each case twice, at startup and when it is recorded, and so does the replay. Java and the replay see two environment variables only, `SEIREI_TEST` and `EMPTY`. The programs that `ProgramsRun.tla` starts are real in both.

`cast` names an operator whose operand has the wrong class for Java, and `crash` also stands for `IOExec(<<>>)`.

## Modules of the user

TLC goes by the names of the module and the operator, and so do we. If a module of the user has an operator with the name of one in Java, the parameters decide:

| The operator of the user | TLC | Here |
|---|---|---|
| It has the same parameters | The Java code counts, not the text | The same |
| It has another number of parameters | The text counts. But Java code that evaluates its operands itself, such as `AssertError` and `Serialize`, and that of TLC's own modules is applied, and fails. | The text counts for the same ones. The others are refused by name. |
| It has as many parameters, but an operator where Java takes a value, or the other way around | The Java code is applied, and fails | It is refused by name |
| The module gets it from another module, as with `EXTENDS JsonBase` in a `Json.tla` of the user | The Java code counts | The text counts, because the operator belongs to the other module |

## Graphs, numbers and drawings

The cases leave these differences out. `graph_differences_tests.blood` checks what happens here.

| Case | TLC | Here |
|---|---|---|
| `CausalOrder` of a log with concurrent events | It visits the nodes in the order of a Java hash table of fingerprints. Each run picks the polynomial of these at random unless `-fp` names one, so the order can differ from run to run. | It visits them in the order in which the log names them first. This is a causal order too. |
| `CausalOrder` of a log whose events depend on each other in a circle | A shorter log without these events | An error |
| `choose(n, k)` for a large `n`, such as `choose(65536, 2)` | The index into a table wraps around. That is an index out of bounds, or the number of another place. | The number, or an overflow error |
| `PointOnLine` where the distance of the ends does not fit into 32 bits | The distance wraps around | An overflow error |
| `ChiSquare` with a hexadecimal number as the level, such as `"0x1p-3"` | It reads the number | `Unsupported`, which names the number |
| `ChiSquare` with a level of 10^15 or more | The message groups the digits | The message shows the number without groups |
| `NodesOfDirectedMultiGraph` | It uses the layout algorithms of a Java library | Refused |
| `DotDiGraph(G, LAMBDA v : "a", LAMBDA e : "b")`, where the text of an operator is only a number or a string | It says that this is no operator | An answer |

TLC replaces `factorial` of `Combinatorics` with Java code, but never uses that, because `factorial` is a function and no operator. So it is evaluated from its text here too.

`TransitiveClosure.tla` is there because TLC replaces `Warshall` in any module with that name. No library has one.

## Sequences, sets and functions

These cases are not recorded, because TLC crashes or has a limit that it does not report. `collections_tests.blood` holds the answers here.

| Case | TLC | Here |
|---|---|---|
| `LongestCommonPrefix({"q_long", "q_"})`, where the first string in TLC's order is longer than another one | An index out of bounds | The prefix, as the text of the definition says |
| `FoldLeft(\cup, {}, s)`, `SelectInSeq(s, ~)`: an operator of the language as the operator to apply | A null pointer | An answer |
| `Quantify(S, LAMBDA x : "a")`, where the text of the operator is only a number or a string | A message about a Java class cast | The message for an operator that gives no boolean |
| `SelectInSeq(s, Len)`, where the operator gives no boolean and is one that TLC has in Java | The message shows the Java method | The message shows `<Operator Len>` |
| `FoldSet(Op, b, 5)`, `IsPrefix(1, <<1>>)`, `SetToSeq(5)` | A message about a Java class cast or a null pointer | `Unchecked`, with the operator, the operand and the place |
| `ReplaceAllSubSeqs("x", "", "😀")`, `LongestCommonPrefix({"😀", "😁"})`: a result with half of a character beyond `U+FFFF` | A string with that half | `Unsupported`, which names the operator |
| `SetToSeqs(S)` and `AllSubSeqs(s)` with more than 16,777,216 elements | It runs out of memory, or counts wrong beyond 32 bits | `SetTooLarge` |
| `IsInjective(f)` for 32 or more values that do not all compare | The message names the first two that the sort of Java meets | The message names two others |

## Text, files and programs

This is about `Json`, `CSV`, `CBOR`, `IOUtils`, `HTML`, `ShiViz` and the operators of `_TLCTrace` that read and write files.

| Files | What they hold |
|---|---|
| `tlc.bin`, `tlc.bin.gz` | Written by TLC with `IOSerialize` |
| `seirei.bin`, `seirei.bin.gz` | The same value, written by `seirei-tla`. TLC reads them in `FilesValues.tla`. |
| `trace.gz`, `trace.txt` | Written by TLC with `_TLCTraceSerialize`, and the value as TLC prints it |

`Json` has Java code in the jar of TLC and in that of the community modules. With both jars, TLC takes the second one. That reads `2147483648` as `-2147483648`, and `1.5` as `1`. TLC's own code refuses both, and that is what we follow and record.

Where we differ on purpose:

| Case | TLC | Here |
|---|---|---|
| `[exitValue, stdout, stderr]` where the specification mentions `stdout` before `exitValue` | The results share their names, and sorting one of them changes all others. So a later result can have the status in `stdout` and the output in `exitValue`. | Each result has its own names |
| A line with fewer columns than `CSVRead` has names. Empty columns at the end do not count, as in `a,,`. | A record that crashes TLC when something looks at it | An error that names the line |
| `CSVRead` with a delimiter that has a meaning in a regular expression, such as `.` or `\t` written as `\\t` | Splits by the regular expression | `Unsupported`. A `\` before a mark is fine, as in `\\.` and `\\|`. |
| `CSVWrite("%S", ..)` and `IOExecTemplate` with `%S` for text beyond ASCII, or a result of more than 67,108,864 bytes | An answer | `Unsupported` |
| Text that would end up with one half of a surrogate pair, as from `"\ud83d"` in JSON | Keeps the half | `Unsupported`, because no string here can hold it |
| `IOSerialize` of a string with characters beyond ASCII | Writes the lower half of each UTF-16 unit, and reads something else: `"é"` comes back as `"￩"` | `Unsupported`, for writing and for reading |
| The number of a string in a file of `IOSerialize`, and its place among the variables | From the table of this run | 0 and -1. TLC does not look at them when it reads a file. |
| `IOSerialize` of a function on an empty interval, as `[i \in 2..0 \|-> i]` | Writes the bounds `2` and `0` | Writes `2` and `1`. Both are read as `<<>>`. |
| A set in a file of `IODeserialize` that is marked as sorted | Believes it, although strings can have another order in this run. Then `=` and `\in` can go wrong. | Sorts it when something needs the order |
| A file of `IODeserialize` that is broken | A Java exception without a message, or no memory for a length that the file claims | An error that says what is wrong, and at which byte |
| A charset for `Serialize` and `Deserialize` other than UTF-8, US-ASCII and ISO-8859-1, and the open option `DELETE_ON_CLOSE` | Java knows more charsets, and has a record with an error for the names that it does not know | `Unsupported` |
| A value or a file for `Serialize` and `Deserialize` whose evaluation fails, as in `Serialize(1 \div 0, f, o)` | A record with the error in `stderr` | The error itself |
| `atoi` of digits that are not ASCII | A number | The error for a string that is no number |
| `IOEnvExec("" :> "x", ..)`, a variable without a name | Passes it on | `Unsupported` |
| A value whose JSON text needs more memory than Java has, as `ToJson(SUBSET (1..30))` | `Java heap space` | The error about a set with too many elements |
| The order of `IOEnv` among names that the specification does not mention | That of a Java hash table | That of the environment |
| `CBORSerialize` below something that is a file | The message has the absolute path | The path as the specification gives it |
| `FromCBOR` of a set with three or more elements where some cannot be compared | Names the first pair that it meets | Can name another pair |

A model value in a file of `IOSerialize` is only its number in the configuration file. Read the file with the same model values in the same order. Otherwise it stands for another model value, here and in TLC.

`_TLCTraceSerialize` and `_TLCTraceDeserialize` are local to `_TLCTrace`, so no case can name them. `transfer_tests.blood` replays what TLC wrote with them.

## TLCExt, Randomization and _Possible

`Ext*`, `Random*` and `Possible*` are the cases for these. What needs a search is in the [corpus of the checker](../../check/corpus/README.md).

The same seed gives the same random sets as in TLC. So `RandomSets.tla` compares them one by one, and `random_tests.blood` checks for every seed what the module promises.

| Case | TLC | Here |
|---|---|---|
| `TLCCache(e, Nat)`, where the second operand is a set without end | A Java class cast | The error that `TLCCache(Nat, 1)` has too, which names the set |
| `TLCCache(1, {TRUE})`, where the first operand is a number or a string as written | It crashes | The value |
| `TLCCache(e, k)` in a module that is instantiated twice, where `e` has a constant of the module | The instances share what is remembered, so the second one can get the value of the first | Each has its own value |
| `AssertError` with a text that starts like a message about a Java method | Compares it with the signature of the method | An error that says so, because there is no such method here |
| `AssertError("..", e)`, where this tool refuses `e` or reaches one of its own limits | `e` has a value, or another error | The error of `e` |
| `TLCEvalDefinition("Nat")`, and the other definitions without parameters that TLC replaces with Java code | The value of the text, which is only there for the parser: `{}` | The value that the name has: `Nat` |
| `TLCFP` of a model value that `TLCModelValue` made | A number that depends on everything that TLC read before | Another number |
| A `TLCCache`, `AssertError`, `TLCDefer`, `TLCEvalDefinition` or `PickSuccessor` that is passed on as an operator, as in `Apply(TLCCache, 1, 2)` | Applied, or an error that TLC calls its own bug if Java code applies it | An error that names it |
| A probability such as `"0x1p-1"` for `RandomSubsetSet` | Java reads hexadecimal numbers | An error that names it |
| `RandomSubset(k, S)`, where `k` is larger than the set | Draws `k` times, and the set drops the duplicates | The same set, without the extra draws |

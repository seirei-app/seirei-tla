# pcal

Translates PlusCal algorithms to TLA+. The result is the one of `pcal.trans`, byte for byte, with the same checksums.

```blood
let report = pcal.translate_file("Queue.tla", pcal.parse_flags(["-termination"])?)?
for warning in report.warnings { dbg(warning.text) }
```

`translate_file` puts the translation into the module, keeps the module from before as `.old`, and writes a `.cfg` file. The module is the last file that it writes, and it changes in one step. After an error, the module is as it was. A `.cfg` file without write permission stays as it is, and the report says so.

- `translate_source` does the same for text and writes nothing.
- `update_config` gives the text of the `.cfg` file. It keeps every line from `\* Add statements after this line.` on, and it adds no `SPECIFICATION Spec` when you have your own.
- `divergence` tells whether the algorithm or its translation has changed since the last translation, and `Divergence.warning` has the text for it. See below.

A translation that you changed by hand is replaced, with a warning. A second translation changes nothing.

### A translation that is out of date

`divergence` compares the two checksums, as TLC does. The one of the algorithm has to be the one of the translator, and it does not see every change:

- It is the same for every `--fair algorithm`.
- It leaves out some steps inside an `if` or `either` that is inside another one.

So `divergence` also translates the algorithm again, and it compares the result with the old translation. The place of the algorithm, the line width, comments and spaces do not count, unless a space moves something into or out of a junction list. The order of the variables does not count either, because it changed in June 2024. TLC itself stays silent about the changes that only this comparison finds.

A flag of the command line leaves no trace in the file, which has these effects:

- A fairness that comes only from the command line, such as `-wf`, `-nof` or `-termination`, counts as a change. The translation looks as if the author had deleted an option or a `fair` since then. Put the option into the file to avoid the warning.
- `-lineWidth` never counts. `-noDoneDisjunct` does not count either, and so nothing tells that a `noDoneDisjunct` was deleted from the file. TLC then reports a deadlock where the algorithm ends.
- `-label` and `-labelRoot` do not count in a `--fair algorithm`. Another algorithm that needs `-label` counts as changed, as it does for TLC.

An algorithm that this package refuses counts as changed, also when the translator accepts it.

To turn off a check, write `\in STRING` in place of `= "..."` in the `BEGIN TRANSLATION` line. After a translation was changed by hand, or when its check is off, only the checksum of the algorithm counts. So then a changed `--fair algorithm` gives no warning about the algorithm.

## The tree

`parse` gives only the tree of the algorithm. The p-syntax and the c-syntax give the same one.

```blood
if pcal.parse(source)? is .Some(algorithm) {
    for label in algorithm.added_labels {
        dbg(label.name)
    }
}
```

`parse` takes the bytes of a `.tla` file and gives `.None` when it has no `--algorithm` or `--fair algorithm`. In the tree that it returns:

- Every macro call is expanded. A statement from a macro has its place in the macro and the place of the call.
- Every step has its label. `added_labels` lists the labels that the author left out, and the rule that asks for each one.
- An expression is a list of tokens with a row and a column, so that junction lists stay aligned after a macro expansion. The package does not parse TLA+.
- `translation` has the lines of an earlier translation. `parse` skips the text between them.
- `warnings` has what the translator reports before it goes on, such as a wrong option in the file.

A file that it refuses fails with one `pcal.Error`. `"$error"` gives a message such as `5:2: this statement needs a label, because it is the first one of its body`. When labels are missing, the message has one line for each of them. A column counts tabs as the translator does, so a tab goes to the next multiple of 8.

`parse` does not check that a label is unique, that the target of a `goto` or `call` exists, that a variable is declared, or that a step assigns to a variable only once. The translation does.

## Options

`parse_flags` reads the flags of a command line, and `Options` has the ones that change the algorithm or its translation.

```blood
let settings = pcal.parse_flags(["-label", "-nocfg"])?
let algorithm = pcal.parse(source, settings.options)?
```

An option in the file, such as `PlusCal options (-label -sf)`, wins over the same one in `Options`.

| Flag | In a file | Meaning |
|---|---|---|
| `-label` | `label` | Adds the missing labels in every algorithm |
| `-reportLabels` | No | The same, and the caller lists them |
| `-labelRoot NAME` | `labelRoot` | An added label is this name and a number |
| `-wf`, `-sf`, `-wfNext`, `-nof` | Without the dash too | The fairness |
| `-termination` | `termination` | Checks termination, with `-wf` when no fairness is chosen |
| `-noDoneDisjunct` | `noDoneDisjunct` | Leaves out the step that stutters at the end |
| `-version 1.N` | `version` | The version of PlusCal that the algorithm is written for |
| `-lineWidth N` | Only with the dash | The length that lines aim for, from 60 |
| `-nocfg`, `-noold` | Only with the dash | Writes no `.cfg` file, keeps no `.old` file |
| `-unixEOL` | No | Changes nothing, because every line ends in `\n` |

Without `-label`, a missing label is an error, except in an algorithm that has no process and no label at all.

A wrong option in a file gives a warning. Like the translator, `parse` keeps the options before it, ignores the rest and goes on. `1.12` counts as 1.120, which is older than 1.5, because the translator reads it that way. Only version 1.5 allows `fair` before the body of an algorithm without processes.

`-spec`, `-myspec`, `-spec2` and `-myspec2` are refused, on the command line and in a file. They write the syntax tree to `AST.tla` and run the model checker on a translator that is written in TLA+. The pinned `tla2tools.jar` does not have that module. With the module from the source, it translates an algorithm without processes and procedures, as one run of text without its layout, and it refuses every algorithm that has them. `-writeAST` and `-debug` are refused too, because they only show the syntax tree of `pcal.trans`.

## What it accepts

`parse` follows the PlusCal translator at [`tlaplus/tlaplus@7695719`](https://github.com/tlaplus/tlaplus/blob/76957193632dfd942458f266b907ed32d591e4fd/tlatools/org.lamport.tlatools/src/pcal/ParseAlgorithm.java), and it refuses every file that the parser of the translator refuses. Some of that can surprise:

- A prose line after the algorithm, in the same comment, cannot have an open quote.
- `\* --algorithm` starts an algorithm, and a mistake in the TLA+ outside the algorithm does not matter.
- A string in the algorithm has only printable ASCII characters, and a tab in it becomes spaces.
- `\hFF`, `\cong` and `S \T` are not tokens. `\h12`, `≅` and `S \ T` are.
- A macro argument cannot be shorter than its parameter when a line below is aligned with what follows the parameter.
- A word of PlusCal, such as `end`, can be the name of a variable. The names of the algorithm, of a macro and of its parameters can be any token, because the translation does not have them. Outside an expression, a string is the word in it, so `goto "Done"` is `goto Done`.

`parse` refuses these files, which the parser of the translator accepts:

| Source | Reason |
|---|---|
| A number, an operator or a reserved word of TLA+ as the name of a variable, a label, a procedure or a process | The translation is not TLA+, except where it leaves out the label |
| `x y := 2`, or a macro that assigns to a parameter whose argument is `x + 1` | The translation is not TLA+ |
| Text that TLA+ does not take for one token, such as `\b12`, `1_`, `\mod` or `x ? y` | The translation is not TLA+ |
| Calls of empty macros that are all of a `with` or of every branch of an `if` | The translation is not TLA+ |
| The same mistakes in a macro that nothing calls | They are mistakes, although the translation does not have the macro |
| `a: m()`, where the macro `m` is empty | The translator drops the label, and the next statement joins the step before it |
| Two parameters of a macro with the same name | The translator crashes as soon as the macro uses the name in an expression |
| An algorithm that ends after its comment does, or after the end of the file | The comment ends there for TLA+ too, and the translator refuses the file later |
| `spec` and `myspec` in a file | See above |
| Statements nested more than 500 deep | The tree is recursive, and a deeper one could use up the stack |

## What it translates

A translation refuses what the whole translator refuses, such as two assignments to one variable in a step. It also refuses these algorithms, for which the translator writes something of no use and reports success:

| Source | What the translator writes |
|---|---|
| An algorithm, a process or a procedure without statements, or a `while TRUE` around nothing but calls of empty macros | A definition without a formula, or a process that starts at the label `null` |
| `either x := 1; or m(); end either`, where the macro `m` is empty and no clause jumps | Nothing for the second clause, so the first one always runs |
| `if x then else skip; end if`, with an empty `then` and an `else` that changes nothing | An `IF` without a `THEN` |
| `call p(); return` in the procedure `p`, when `p` has no parameters | An empty item in a conjunction |
| An algorithm that goes on after the `*)` that ends its comment, on its first translation | A translation in the middle of the algorithm |
| A `.cfg` file that is not UTF-8 | The new module, and then it fails |

Two kinds of algorithms work here and crash the translator. One has a process with `=` that assigns to two parts of a procedure variable in one statement. The other has deeply nested statements, from about 20 levels on.

A form feed in an algorithm is a space here. The translator gives the word after it the place of the form feed, which shows in the message of an `assert`, and it does not see a `:` or `(` after one.

The files differ from those of the translator in their order and their permissions, and not in their text. We write the module last, keep its mode, and follow a symbolic link.

## Checks

Run these in `pkg/pcal` with BLOOD v0.0.29.

```sh
blood check
blood lint
blood test *_tests.blood
```

`oracle/compare.sh` runs the real translator on the same files and compares the trees. It covers:

- Every algorithm of a pinned `tlaplus/Examples` commit, the models that test the translator, and its structure corpus.
- Handwritten files for options, versions, tabs, old translations and comments.
- Every odd token and every odd name of a list, in each position.
- 1200 random algorithms in both syntaxes. Many of them have one mistake, and some have options, an old translation or prose around the algorithm.

It compares the row, the column and the place of every token, every label, every field that the translation needs, whether there is a warning, and the place of most errors. Each refusal that the translator's parser does not share must be one of the table above. Where the reason is that the translation is not TLA+, the script runs the whole translator, and it or SANY has to refuse the result.

The script needs a JDK 21, the pinned `tla2tools.jar`, and a checkout of `tlaplus/tlaplus` at the revision of that jar.

```sh
oracle/compare.sh path/to/Examples path/to/tlaplus path/to/tla2tools.jar
```

Each number after the jar picks 1200 other random algorithms, so `0 100000 200000` runs three ranges. `BLOOD` and `JAVA` name the two programs when the right ones are not on your `PATH`. The script checks the commits and the jar before it starts.

Three more scripts check the translation. The first two take the same arguments as `compare.sh`, and `translate.sh` takes only one number.

- `oracle/translate.sh` compares every line and both checksums for the same models with 12 sets of flags each, and for 1200 random algorithms in both syntaxes.
- `oracle/files.sh` compares every byte of the `.tla`, `.cfg` and `.old` files, and the result of `divergence`. Its `stale-*` cases are the changes that only we find.
- `oracle/states.sh` runs TLC on both translations of every algorithm in the Examples. The verdict, the number of states and the depth have to be equal. It takes the checkout of the Examples and the cache of `apps/oracle`, and then how many models run at once. It needs about 8 GB of memory for six.

```sh
oracle/states.sh path/to/Examples ~/.cache/seirei-tla/oracle 6
```

In `compare.sh`, the two sides refuse some files for different reasons, because such a file breaks more than one rule. The comparison counts and lists them. It fails when they are 2% of the random files or more.

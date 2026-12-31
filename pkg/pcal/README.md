# pcal

Parses PlusCal algorithms. The p-syntax and the c-syntax give the same tree.

```blood
if pcal.parse(source)? is .Some(algorithm) {
    for label in algorithm.added_labels {
        dbg(label.name)
    }
}
```

`parse` takes the bytes of a `.tla` file. It looks for `--algorithm` or `--fair algorithm` in the block comments of the module and in the text around the module, and it gives `.None` when neither is there. In the tree that it returns:

- Every macro call is expanded. A statement from a macro has its place in the macro and the place of the call.
- Every step has its label. `added_labels` lists the labels that the author left out, and the rule that asks for each one.
- An expression is a list of tokens with a row and a column, so that junction lists stay aligned after a macro expansion. The package does not parse TLA+.

A file that it refuses fails with one `pcal.Error`. `"$error"` gives a message such as `5:2: this statement needs a label, because it is the first one of its body`. When labels are missing, the message has one line for each of them.

The package does not translate the algorithm. It does not check that a label is unique, that the target of a `goto` or `call` exists, or that a variable is declared.

## Labels

A missing label is an error, except in an algorithm that has no process and no label at all. `Options { labels: .Added }` adds the missing labels in every algorithm, as `-label` and `-reportLabels` do. The caller prints `added_labels` to report them.

An option in the file, such as `PlusCal options (-label -sf)`, wins over the same one in `Options`.

## What it accepts

The parser follows the PlusCal translator at [`tlaplus/tlaplus@7695719`](https://github.com/tlaplus/tlaplus/blob/76957193632dfd942458f266b907ed32d591e4fd/tlatools/org.lamport.tlatools/src/pcal/ParseAlgorithm.java). Like the translator, it reads only the first algorithm of a file, and it refuses `--fair process`. The fairness of a process is `fair process` or `fair+ process`.

It differs from the translator in these places:

| Source | Translator | `pcal.parse` |
|---|---|---|
| `x := 1; with (v \in S) x := v` | Its label pass misses the second assignment, and it fails later | A missing label |
| `a := 1; call p(2)`, where `a` is a parameter or variable of `p` | The same | A missing label |
| `x := 1 \|\| x := 2` | Fails later | Refused |
| `return` in the main body of an algorithm with procedures | Fails later | Refused |
| A macro with an empty body, in the p-syntax | Drops the label of the call | Refused |
| A macro argument that is shorter than its parameter, with a line below that is aligned to its right | Refused | Accepted, and the line moves left |
| Two macro parameters with the same name | Crashes | Refused |
| `x y := 2`, or a macro that assigns to a parameter whose argument is `x + 1` | Accepted, and the translation is not TLA+ | Refused |
| `goto "Done"`, or a number or a reserved word such as `LAMBDA` or `fair` as a name | Accepted | Refused |
| A tab inside a string | Turns it into spaces | Kept |
| A wrong option in the file | Reports it and then translates the algorithm without it | Refused |
| `PlusCal options (version 1.5)` or older, `spec`, `myspec` | Uses the old rules, or another translator | Refused |
| Prose after the algorithm with an open quote | Refused | Accepted |
| `\* --algorithm`, in a line comment | Takes it for the start of the algorithm | Ignored |
| A mistake that the TLA+ lexer finds outside the algorithm | Ignored | Refused |
| `BEGIN TRANSLATION` without `END TRANSLATION` | Refused | Accepted |
| `\hFF`, or a string with characters that are not ASCII | Refused | Accepted |
| Statements nested more than 500 deep | No limit | Refused |

## Checks

Run these in `pkg/pcal` with BLOOD v0.0.29.

```sh
blood check
blood lint
blood test *_tests.blood
```

`oracle/compare.sh` runs the real translator on the same files and compares the trees. It covers every algorithm of a pinned `tlaplus/Examples` commit, the models that test the translator, its structure corpus, and 1200 random algorithms in both syntaxes. It compares the row, the column and the place of every token, every missing label, and the place of most errors. It then gives our labels to the translator, which has to accept them. It needs a JDK 21, the pinned `tla2tools.jar`, and a checkout of `tlaplus/tlaplus` at the revision of that jar.

```sh
oracle/compare.sh path/to/Examples path/to/tlaplus path/to/tla2tools.jar
```

A number after the jar picks other random algorithms. `BLOOD` and `JAVA` name the two programs when the right ones are not on your `PATH`. The script checks the commits and the jar before it starts.

The two sides refuse some files for different reasons, because such a file breaks more than one rule. The comparison counts and lists them. It fails when they are 2% of the random files or more.

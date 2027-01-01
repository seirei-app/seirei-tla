# Semantic corpus

The `.tla` files in `corpus` and `error_corpus` are exact copies of upstream files, so do not edit them.

- Source: <https://github.com/tlaplus/tlaplus>
- Commit: `76957193632dfd942458f266b907ed32d591e4fd`
- Path: `tlatools/org.lamport.tlatools/test/tla2sany/semantic`
- License: MIT, see [THIRD-PARTY-NOTICES.md](../../../THIRD-PARTY-NOTICES.md)

An error file has the code of its error in its name.

## Recorded answers

`corpus.cases` holds what SANY says about these files, and `quirks.cases` what it says about the small modules in `../oracle/quirks`, which are our own. Both are generated. `corpus_tests.blood` compares the package with them.

A case is a header line and a body. The header has tab-separated fields: the name, the verdict, the root file, the folders to search with `:` between them, and the length of the body in bytes. Paths start from `pkg/sema`. The verdict is `ok`, or the codes of the errors with commas between them. `syntax` stands for a syntax error and `internal` for a Java exception.

The body of an accepted case has three kinds of lines, which are sorted together. Only the files that are not bundled count.

| Line | Fields |
|---|---|
| A reference, also in a proof | Place of the use, kind, name, place of the declaration |
| `module` | Name, and `constant` when nothing in the module is above the constant level, or `other` |
| `level` | Module, name, level, parameters and free symbols of a definition, a named theorem or a named assumption in the scope of the module |

For `Op!1`, the kind `selection` gives the place where the selected expression starts. A level is 0 for constant, 1 for state, 2 for action and 3 for temporal.

`;` separates the parameters in a `level` line, and `-` stands for none. Each has five fields with commas between them:

1. The highest level that its argument can have.
2. `1` when the level of the argument counts in the level of the result.
3. `1` when equal arguments give equal results, which SANY calls a Leibniz parameter.
4. For an operator parameter, one digit for each of its own parameters: the level that the argument must accept there.
5. `j/k` when the argument `j` is passed to parameter `k` of this operator parameter, with `+` between several.

The free symbols are six lists with `;` between them, which hold SANY's `levelParams`, `levelConstraints`, `argLevelConstraints`, `argLevelParams`, `allParams` and `nonLeibnizParams`. Positions count from 0.

The body of a refused case has one line for each error: the code, the range, and `proof` when it is in a proof, a `USE` or a `HIDE`. An error without a place has `-`.

A place is `module:line:column`. A range is `module:line:column-line:column`, and both ends belong to it.

## Update

Copy the `.tla` files of the new commit here, change the commit above and in `../../syntax/oracle/sany.sh`, and run this in `pkg/sema`. It needs a JDK 21 and the `tla2tools.jar` of that commit.

```sh
oracle/record.sh path/to/tla2tools.jar
```

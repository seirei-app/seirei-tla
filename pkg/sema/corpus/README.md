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

| Verdict | One line of the body | Fields |
|---|---|---|
| `ok` | One reference from a file that is not bundled | Place of the use, kind, name, place of the declaration |
| Other | One error | Code, place, and `proof` when it is in a proof, a `USE` or a `HIDE` |

A place is `module:line:column`. For `Op!1`, the kind `selection` gives the place where the selected expression starts.

## Update

Copy the `.tla` files of the new commit here, change the commit above and in `../../syntax/oracle/sany.sh`, and run this in `pkg/sema`. It needs a JDK 21 and the `tla2tools.jar` of that commit.

```sh
oracle/record.sh path/to/tla2tools.jar
```

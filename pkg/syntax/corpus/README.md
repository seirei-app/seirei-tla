# TLA+ syntax corpus

The `.txt` files here are exact copies of upstream files, so do not edit them. The one exception is `sany-shapes.txt`, which is generated.

- Source: <https://github.com/tlaplus/tlaplus>
- Commit: `76957193632dfd942458f266b907ed32d591e4fd`
- Path: `tlatools/org.lamport.tlatools/test/tla2sany/corpus`
- License: MIT, see [THIRD-PARTY-NOTICES.md](../../../THIRD-PARTY-NOTICES.md)

The cases were first written for the [tree-sitter grammar of TLA+](https://github.com/tlaplus-community/tree-sitter-tlaplus).

## Format

A case is a name between two `===|||` lines, a module, a `---|||` line and the tree that the corpus expects. An `:error` line below the name says that the module must be refused.

We do not read the expected trees. `sany-shapes.txt` holds what SANY's parser makes of each case: its verdict, and its tree as an S-expression. `corpus_tests.blood` compares our parser with that file. Where SANY and the corpus disagree, SANY wins, and the file shows both verdicts. `malformed` means that SANY's parser accepts the case but builds a tree that means nothing. We refuse those.

## Update

Copy the `.txt` files of the new commit here, change the commit above and in `oracle/sany.sh`, and run this in `pkg/syntax`. It needs a JDK 21 and the `tla2tools.jar` of that commit.

```sh
oracle/corpus.sh path/to/tla2tools.jar
```

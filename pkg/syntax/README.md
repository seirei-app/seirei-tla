# syntax

The TLA+ front end of `seirei-tla`. It holds the lexer.

```blood
let lexed = syntax.lex(source)?
for token in lexed.tokens {
    dbg(token.kind)
}
```

`lex` takes the bytes of a file and returns two lists, `tokens` and `trivia`. Their spans cover every byte of the file exactly once. Comments are trivia, so a PlusCal parser can read an algorithm from the span of its `BlockComment`. A file that cannot be lexed fails with one `syntax.Error`, which holds the kind, the line, the column and the bytes to blame.

## What it accepts

The lexer follows the token rules of SANY, the reference TLA+ parser, at [`tlaplus/tlaplus@7695719`](https://github.com/tlaplus/tlaplus/blob/76957193632dfd942458f266b907ed32d591e4fd/tlatools/org.lamport.tlatools/javacc/tla%2B.jj) (1.8.0). Every spelling of an operator gives the same token kind, so `/\`, `\land` and `∧` are all `Operator.And`.

It differs from SANY in these places:

| Source | SANY | `syntax.lex` |
|---|---|---|
| `1.5` | `1`, `.` and `5`, which its parser joins | One `Decimal` |
| `-\|-` | An internal token that no module can use | `-\|` then `-` |
| `x./\` and `x.\/` | One token that its grammar never accepts | `x`, `.` and the operator |
| A `\*` comment at the end of the file | Error | A comment |
| A file that ends right after a nested `(*`, or after its `*)`, with the outer comment open | The comment and the rest of the module are dropped without an error | `UnterminatedComment` |
| Malformed UTF-8 in a string | Replaced with `U+FFFD` | `InvalidUtf8` |
| A later module after the first one closes | Ignored | Lexed, so an error there fails the file |

## Checks

Run these in `pkg/syntax` with BLOOD v0.0.29. `blood test` does not type-check functions that no test calls, so `blood check` is not optional.

```sh
blood check
blood lint
blood test
```

`oracle/compare.sh` lexes every module of a pinned `tlaplus/Examples` commit. It then compares line, column, kind and text with the tokens of SANY's own token manager, for those modules, for every spelling in SANY's operator table, and for 3000 generated files. It needs a JDK 21 and the `tla2tools.jar` of that revision.

```sh
oracle/compare.sh path/to/Examples path/to/tla2tools.jar
```

`BLOOD` and `JAVA` name the two programs when the right ones are not on your `PATH`. The script checks both revisions before it starts. A plain `blood test` does not include this comparison.

## Compiler version

`package.blood` has no `toolchain` field. BLOOD v0.0.29 accepts that field in a member package only when there is no `workspace.blood` above it, so the pin belongs in the root `workspace.blood`.

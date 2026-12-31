# syntax

The TLA+ front end of `seirei-tla`. It holds the lexer, the parser and the printer.

```blood
let ast = syntax.parse(source)?
let module = ast.nodes.modules[ast.root.index.to_u64()]
for unit in ast.nodes.units.items(module.units) {
    dbg(unit)
}
```

`parse` takes the bytes of a file and returns an `Ast` of its first module. Every node is `Copy` and refers to other nodes by index, so `items` reads a list from the pool that holds it. The locations are in `ast.locations`, beside the nodes, so two files that differ only in layout have equal `nodes`. `ast.print()` gives TLA+ text that parses to equal `nodes`.

A source that is not a module fails with one `syntax.ParseError`, which holds the kind, the line, the column and the bytes to blame. Print it to get a message such as ``2:12: `=>` and `=>` need parentheses to show which one binds first``.

`parse` checks syntax only. It does not load other modules, resolve names or check levels.

## Tokens

`lex` takes the bytes of a file and returns two lists, `tokens` and `trivia`. Their spans cover every byte of the file exactly once. Comments are trivia, so a PlusCal parser can read an algorithm from the span of its `BlockComment`. A file that cannot be lexed fails with one `syntax.Error`, which holds the kind, the line, the column and the bytes to blame.

## What the lexer accepts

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

## What the parser accepts

The parser follows the grammar of SANY at the same commit. It accepts and refuses what SANY's parser does, before SANY resolves any name.

It refuses these sources, which SANY's parser accepts:

| Source | SANY | `syntax.parse` |
|---|---|---|
| `[a]` with no function before it, `<<a, b>>_v` and `<<>>_v` | Trees with a missing or an extra part | Error |
| `\b1.5` and `\b1 . \o7` | One decimal, which stops a later phase with a `NumberFormatException` | Error |
| `A!f(x) :: e` | A label with a path for a name | Error |
| `WF_f(a)(WF_g(z))` and `WF_f(a)([A]_g(z))` | The subscript loses `(a)` and becomes `f(z)` | Error. Write `WF_(f(a))(...)`. |
| `WF_v!@(a)(b)` and `[A]_v!@(a)` | `@` with arguments, which no later phase accepts | Error |
| `[A]_f(a)` in a bulleted list, with its `)` not to the right of the bullet | Accepted, because the tree has no `(a)` whose place could be checked | `NotIndented`, as for `f(a)` |
| A tree that is too deep | Accepted up to the stack size of the JVM | `TooDeep`, see [Limits](#limits) |
| 4 GiB or more | Not tested | `SourceTooLarge` |

In `[A]_f(x)`, SANY's tree drops `(x)`. We keep it.

SANY stops with a Java exception on a step level above 2147483647. We report an error with its place.

### Limits

`parse` never returns a tree higher than `MAX_HEIGHT`, so code that walks a tree can recurse. At the limits, `parse`, `print` and `==` use up to 3 MiB of stack in a dev build and up to 1 MiB in a release build. The default stack of 8 MiB is enough. Do not give a thread that calls them less than 4 MiB.

| Constant | Limit | What counts |
|---|---|---|
| `MAX_HEIGHT` | 1000 | Nodes from the root to a leaf. A chain such as `a + b + c` adds one for each operator. |
| `MAX_NESTING` | 500 | Unfinished constructs around a token, such as brackets, `IF` and bulleted lists. Parentheses do not count. |
| `MAX_PROOF_DEPTH` | 100 | Proofs inside each other. SANY has the same limit. |

The deepest module in `tlaplus/Examples` has a height of 39.

### The corpus and SANY

[`corpus`](corpus/README.md) holds the 398 cases of SANY's own syntax tests, with SANY's verdict and tree for each one. `blood test` compares both. Eleven cases record a verdict that SANY itself does not give. SANY's behavior is our reference, so we follow SANY in ten of them:

- SANY refuses `Cartesian Product as Parameter`, `Nonfix Minus`, `Nonfix Submodule Excl`, `Nonfix Double Exclamation Operator`, `Negative Prefix Op on RHS of Infix`, `Step Expression Requiring Lookahead` and `String with comment start`.
- SANY accepts `Invalid Use of LOCAL in LET/IN`, `Invalid Use of LOCAL in Proof` and `Empty Tuple Quantification`.
- SANY also accepts `Label with Subexpression Prefix`. We refuse it, as the corpus says, because of the label row in the table above.

## Checks

Run these in `pkg/syntax` with BLOOD v0.0.29. `blood test` does not type-check functions that no test calls, so `blood check` is not optional.

```sh
blood check
blood lint
blood test
```

`oracle/compare.sh` compares the lexer and the parser with SANY's own code. It needs a JDK 21, the `tla2tools.jar` of the revision above and a checkout of `tlaplus/Examples` at the commit that the script names.

```sh
oracle/compare.sh path/to/Examples path/to/tla2tools.jar
```

`BLOOD` and `JAVA` name the two programs when the right ones are not on your `PATH`. The script checks both revisions before it starts, and takes about a minute. A plain `blood test` does not include it. It compares:

- The line, column, kind and text of every token, for the modules of `tlaplus/Examples`, for every spelling in SANY's operator table and for 3000 generated files.
- The verdict and the tree of the parser, for the same modules, for every pair of operators, for the sources in `oracle/quirks.txt` and for 40,000 random edits of real modules. It also prints and reparses every module that we accept.

A source where we differ on purpose is in `DELIBERATE` in `oracle/module_tests.blood`. The comparison fails on any other difference, and also when a source on that list stops being different.

The comparison does not check `ast.locations`. The tests of this package check the places of errors and nodes.

## Compiler version

`package.blood` has no `toolchain` field. BLOOD v0.0.29 accepts that field in a member package only when there is no `workspace.blood` above it, so the pin belongs in the root `workspace.blood`.

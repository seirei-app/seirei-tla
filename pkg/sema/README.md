# sema

The name resolution of `seirei-tla`. It reads a root module and every module that it needs, and returns one tree in which every name is a numeric id and no `INSTANCE` is left to interpret.

```blood
provide { std.sys.Host } {
    let spec = sema.load("specs/Root.tla", ["specs/library"])?
    if spec.find(spec.root, "Next") is .Some(.Definition(id)) { dbg(spec.print(id)) }
}
```

`load` returns a `Spec`. Its lists hold the modules, constants, variables, definitions and expressions, and an id is an index into one of them. Every node is `Copy`. `spec.find` looks up a name that does not come from a module, such as the `INIT` of a configuration file. `spec.print` gives the text of a definition.

A specification that SANY refuses fails with one `sema.Error`. It holds the kind, the file and the place. Print it to get a message such as ``Root.tla:3:6: `F` takes 1 argument, not 2``. `error.kind.sany_code()` gives the code that SANY has for the same mistake. SANY can report several errors. `load` stops at the first one.

`load` does not check levels, and it does not read proofs. `Theorem.has_unchecked_proof` says which theorems have one.

## Where modules come from

`load` looks for a module in this order, which is SANY's:

1. An inner module that is in scope.
2. The folder of the root file.
3. The folders of `library`, in their order.
4. The modules that come with SANY. `modules/` holds exact copies, and `bundled.blood` holds their text, because BLOOD cannot embed a file.
5. The root file itself, which can hold several modules.

`load` reads files through `std.sys.Fs`, so a test can keep its modules in `std.sys.MemFs`. `spec.files` lists the files in the order that SANY reads them. That order is part of the contract, because TLC numbers strings by their first use.

## What a name becomes

| `Symbol` | Stands for |
|---|---|
| `Constant`, `Variable` | A declaration of a module |
| `Definition` | A definition, a named theorem or a named assumption. The operators of `Naturals` and the like are definitions. |
| `Local` | A parameter, a bound variable, a `NEW` symbol, `@`, or `f` in the body of `f[x \in S] == ...` |
| `Builtin` | An operator of the language, such as `\in` or `TRUE` |

Operators have the name that SANY uses for all their spellings. So `<=`, `=<` and `\leq` are all `\leq`.

A path such as `Op(a)!(b)!label` becomes the selected expression. When it gives values to bound variables, it becomes `LET Op(x, y) == ... IN Op(a, b)`.

`spec.references` lists what every name in the sources refers to, with both places.

## INSTANCE

Every definition that an `INSTANCE` makes has a body of its own, in which the substitution is done. `I!Op` has the parameters of `I` first. A definition that does not depend on a replaced constant or variable keeps its body. `Definition.origin` names the instance and the original, and `spec.instances` holds the complete substitution with the implicit entries.

A copied binder gets a new id, so a bound variable cannot capture a substituted value.

`ENABLED A` binds the primed variables of `A`, and `A \cdot B` binds the state between `A` and `B`. A value from the `WITH` clause must not get into such a place. With `u <- x` and `v <- x`, `ENABLED (u' # v')` is true, and `ENABLED (x' # x')` is not. There the copy has a *shadow* instead: a variable of its own, with a name such as `u$0` that no module can contain. A variable has a shadow when its value is not a variable. It also has one when the instantiated module can reach that value in another way:

- Another variable has the same value.
- The module can name the variable itself, because it extends the module that declares it or is an inner module.
- An operator has a parameter under `ENABLED` or next to `\cdot`, so an argument can bring the variable in, as in `I!Op(x' = 2)`.

In the copy:

- Where the current and the next state need different variables, `UNCHANGED v`, `[A]_v` and `<<A>>_v` are written out with `=` and `'`.
- `WF_v(A)` and `SF_v(A)` keep their parts. When a shadow is involved, `Expr.Fairness.enabled` holds the `ENABLED <<A>>_v` of their meaning.
- `P(u)` with `P(p) == p' = 1` is written out under `ENABLED`, because `u'` is bound there and `u` is not.

`spec.print` shows the extra part of a fairness condition in braces, and a recursive function as `[f @ x \in S |-> ...]`. That text is for people and tests, not for a parser.

## Differences from SANY

`load` accepts and refuses what SANY 1.8.0 does at [`tlaplus/tlaplus@7695719`](https://github.com/tlaplus/tlaplus/tree/76957193632dfd942458f266b907ed32d591e4fd), and every name refers to the same declaration. Each of those below that can show in a verdict has a module in `oracle/quirks/differences`, and `blood test` fails when it stops being a difference. The differences are:

| Source | SANY | `sema.load` |
|---|---|---|
| `f!lab(x) :: e`, a label with a path for a name | Accepted | The parser refuses it |
| A mistake in a level, such as a primed action in `[]` | 4205, 4206, 4244 to 4247, 4272, 4273, 4290, 4310 to 4315 or 4356 | Accepted. Level checking is issue #16. |
| A mistake in a proof, a `USE` or a `HIDE` | An error | Accepted, and the theorem says that its proof is unchecked. Proofs are issue #16. |
| Something that SANY only warns about (48xx), such as two declarations of one constant | A warning | Accepted without a message. As in SANY, the first meaning wins. |
| `A(u(_)) == LET I == INSTANCE M IN ...` where `M` declares a variable `u` | Accepted, with `u` left without its argument | `ImplicitOperator` |
| `F!:` inside the definition of a `RECURSIVE` function `F` | A tree that contains itself | `BadSelection` |
| `INSTANCE Outer WITH x <- e`, where `Outer` has an `INSTANCE Inner` of its inner module, and only `Inner` mentions `x` | `x` stays | `x` becomes `e` |
| A recursive operator whose argument `ENABLED` or `\cdot` binds only in its body, in an instance that needs shadows | Accepted | `Unsupported` for the whole specification, also when only another part of it is checked |
| `I!Op(LAMBDA a : a' = 1)`, where `Op(F(_))` uses `F` under `ENABLED` or next to `\cdot` and `I` needs shadows | Accepted | `Unsupported`. An operator that does not prime its parameter is accepted. |
| A path into an operator of an `INSTANCE` in a `LET` that another path selected, when that instance needs shadows | Accepted | `Unsupported` |
| Something above the [limits](#limits) | Accepted up to the memory of the JVM | `TooDeep` or `TooLarge` |

The differences of the [parser](../syntax/README.md) apply too.

TLC 1.8.0 evaluates one kind of expression differently from the semantics of TLA+. With `u <- x` and `v <- x`, it keeps one `x` for both variables between the two actions of `ENABLED (A \cdot B)`, so it can answer `FALSE` where the answer is `TRUE`. We follow the semantics. `oracle/enabled.sh` shows both answers.

### Limits

| Constant | Limit | What counts |
|---|---|---|
| `MAX_HEIGHT` | 1000 | Nodes from the root of an expression to a leaf, also through the definitions of a `LET` |
| `MAX_LET_DEPTH` | 99 | `LET`s inside each other's definitions. SANY has the same limit. |
| `MAX_EXPRS` | 1,000,000 | Expression nodes of the whole `Spec`. An `INSTANCE` copies definitions, so a short text can ask for many. The largest specification in `tlaplus/Examples` has 8224. |
| `MAX_EXPORTS` | 100,000 | Names that an `INSTANCE` brings in, counted again for every `INSTANCE` |

Code that walks an expression can recurse. At the limits, `load` uses up to 5 MiB of stack in a dev build and up to 3 MiB in a release build. The default stack of 8 MiB is enough.

## Checks

Run these in `pkg/sema` with BLOOD v0.0.30:

```sh
blood check
blood lint
blood test
```

`blood test` compares the package with SANY's recorded answers for [SANY's own semantic tests](corpus/README.md) and for the modules in `oracle/quirks`. In each accepted specification it compares every reference, and it checks that the tree is well formed: every local is bound, every call has the right number of arguments, and nothing mentions a symbol that an `INSTANCE` replaces.

A case that SANY refuses only for levels, or only in proofs, must be accepted. The test decides that from the codes and places of SANY's errors, and prints how many there are.

`oracle/compare.sh` asks SANY itself. It needs a JDK 21, the `tla2tools.jar` of the commit above, `tlaplus/Examples`, and the libraries of TLAPS and CommunityModules.

```sh
oracle/compare.sh path/to/Examples path/to/tla2tools.jar path/to/tlapm/library path/to/CommunityModules/modules
```

`BLOOD` and `JAVA` name the two programs when the right ones are not on your `PATH`. The script compares the verdict and every reference for all modules of the Examples and for 20,000 random edits of real modules. It fails when the recorded answers are not what SANY says. It also runs `oracle/enabled.sh`, which checks the values of `ENABLED` in an instance and in a module expanded by hand.

Run `modules/embed.sh` after a change in `modules/`. A test fails when `bundled.blood` differs from the folder.

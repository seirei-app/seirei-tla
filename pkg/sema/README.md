# sema

The name resolution and the level checker of `seirei-tla`. It reads a root module and every module that it needs, and returns one tree in which every name is a numeric id and no `INSTANCE` is left to interpret.

```blood
provide { std.sys.Host } {
    let spec = sema.load("specs/Root.tla", ["specs/library"])?
    if spec.find(spec.root, "Next") is .Some(.Definition(id)) { dbg("${spec.print(id)} ${spec.levels_of(id).level}") }
}
```

`load` returns a `Spec`. Its lists hold the modules, constants, variables, definitions and expressions, and an id is an index into one of them. Every node is `Copy`. `spec.find` looks up a name that does not come from a module, such as the `INIT` of a configuration file. `spec.print` gives the text of a definition.

A specification that SANY refuses fails with one `sema.Error`. It holds the kind, the file and the place. Print it to get a message such as ``Root.tla:3:6: `F` takes 1 argument, not 2``. `error.kind.sany_code()` gives the code that SANY has for the same mistake. `error.exit_status()` is 150, the status of TLC for a specification that it cannot read, parse or resolve. SANY can report several errors. `load` stops at the first one.

## Levels

A level says what a value can depend on.

| `Level` | Depends on | Example |
|---|---|---|
| `Constant` | Nothing | `N + 1` |
| `State` | One state | `x`, `ENABLED A` |
| `Action` | Two states | `x'`, `[A]_v` |
| `Temporal` | A whole behavior | `[]P`, `WF_v(A)` |

`spec.levels[i]` belongs to `spec.definitions[i]`. It holds the level of a use with constant arguments. For each parameter it also holds the highest level that an argument can have, and whether the level of the argument counts in the result. For `F(a) == a'`, the level is `Action`, the limit of `a` is `State`, and `a` does not count.

`load` refuses what SANY refuses: `x''`, `[](x' = 1)`, an `ASSUME` that is not constant, a temporal formula in a set, and a value in a `WITH` clause that is too high for the module. The checker reads the definitions as the text writes them. A definition that an `INSTANCE` makes gets its levels from the original and the `WITH` clause, as in SANY.

## Proofs

`load` resolves every name in a proof and checks the levels of its steps, because SANY refuses a specification with a mistake there. Nothing verifies that a proof proves its theorem. `Theorem.has_unchecked_proof` says which theorems have one.

A proof changes nothing that an evaluator can reach. Its definitions and instances are in no `Module`, and no name in it can be found afterwards. Only `spec.references` and the lists of nodes also hold what it mentions.

## Where modules come from

`load` looks for a module in this order, which is SANY's:

1. An inner module that is in scope.
2. The folder of the root file.
3. The folders of `library`, in their order.
4. The modules that come with SANY. `modules/` holds exact copies, and `bundled.blood` holds their text, because BLOOD cannot embed a file.
5. The root file itself, which can hold several modules.

`load` reads files through `std.sys.Fs`, so a test can keep its modules in `std.sys.MemFs`. `spec.files` lists the files in the order that SANY reads them. That order is part of the contract, because TLC numbers strings by their first use.

## Formulas from outside

`load_with` reads more than the files have:

```blood
let extra = sema.Extra { modules: ["Checks"], formulas: [sema.Extra.Formula { label: "-inv", text: "x < y" }] }
let spec = sema.load_with("specs/Root.tla", [], extra)?
let invariant = spec.extra[0]
```

`spec.extra[i]` is the definition for `formulas[i]`. TLC does the same for its option `-inv`:

- A formula stands in a module of its own that extends the root. So it sees every name of the root that is not `LOCAL`, and the root does not see it. `spec.root` and every place in the files stay as they are.
- A text that is exactly the name of a definition of the root, `LOCAL` or not, is that definition.
- The modules that it instantiates are read. So are those in `modules`, as if the root extended them, but the root does not get their names.
- Every other formula has to be at most an action.

A mistake in a formula has its `label` as the path, and the line and the column in its own text: ``-inv:1:5: `y` is not defined``. `NotOneExpression` refuses a text that ends its definition or its module to add something, such as `TRUE Other == 1`. A mistake in the specification comes first.

## What a name becomes

| `Symbol` | Stands for |
|---|---|
| `Constant`, `Variable` | A declaration of a module |
| `Definition` | A definition, a named theorem or a named assumption. The operators of `Naturals` and the like are definitions. |
| `Local` | A parameter, a bound variable, a `NEW` symbol, `@`, or `f` in the body of `f[x \in S] == ...` |
| `Builtin` | An operator of the language, such as `\in` or `TRUE` |

Operators have the name that SANY uses for all their spellings. So `<=`, `=<` and `\leq` are all `\leq`.

A path such as `Op(a)!(b)!label` becomes the selected expression. When it gives values to bound variables, it becomes `LET Op(x, y) == ... IN Op(a, b)`. SANY puts an operator of its own around the first and calls the second one `LAMBDA`, which shows in the names of actions. `spec.selected_parts` and `spec.selected_operators` say where that is.

`spec.references` lists what every name in the sources refers to, with both places.

## INSTANCE

Every definition that an `INSTANCE` makes has a body of its own, in which the substitution is done. `I!Op` has the parameters of `I` first. A definition that does not depend on a replaced constant or variable keeps its body. `Definition.origin` names the instance and the original, and `spec.instances` holds the complete substitution with the implicit entries.

A copied binder gets a new id, so a bound variable cannot capture a substituted value.

`ENABLED A` binds the primed variables of `A`, and `A \cdot B` binds the state between `A` and `B`. A value from the `WITH` clause must not get into such a state. With `u <- x` and `v <- x`, `ENABLED (u' # v')` is true, and `ENABLED (x' # x')` is not. So the state that they bind also has a *shadow* for `u` and one for `v`: variables of their own, with names such as `u$0` that no module can contain.

A shadow belongs to one *use* of the instance. A use starts where text from outside of the module calls an operator of the instance, each time that it is called. What the text of the module calls or defines in there belongs to the same use. An argument from outside does not, wherever it is evaluated. With `Given(p) == ENABLED (p /\ u' = 1)` and `Can == u' = 2 /\ ENABLED (u' = 3)`, `I!Given(I!Can)` is true: the `u'` of `Can` is `x'` there, and not the `u'` of `Given`. So an evaluator needs three nodes:

| `Expr` | Meaning |
|---|---|
| `Enters { use, body }` | `use` is a name for a new use of an instance in `body`. It differs from every other use, also from the last time that this node was evaluated. |
| `Binds { instance, use, body }` | `body` is an `ENABLED`, a `\cdot` or a fairness condition from the text of the instantiated module. The states that it binds also have the shadows of `instance`, for `use`. For an instance in an instance, `body` is another `Binds`, and the states have the shadows of both. |
| `Replaced { shadow, use, value }` | A variable of that module. It is `shadow` in a state that has the shadow for `use`, and `value` in every other state. |

A definition that outside text calls starts with an `Enters`, and has the parameters that SANY gives it. Text of the module calls another copy, which has the use as a parameter after those of `I(x) == INSTANCE M`. No name leads to that copy. Its parameter has the kind `Local.Kind.Use`. An evaluator passes it on like any value.

An ordinary state has no shadows, and neither has a state that another `ENABLED` binds, such as one in the root module. `'` makes the next state the current one. So in the `ENABLED` of `P(u)` with `P(p) == ENABLED (p' = 1)`, the parameter `p` is the value of `u`, and `p'` is its shadow.

`WF_v(A)` and `SF_v(A)` have an `ENABLED <<A>>_v` in their meaning. Only the states of that `ENABLED` have the shadows.

A variable has a shadow when its value is not a variable. It also has one when the instantiated module can reach that value in another way:

- Another variable has the same value.
- The module can name the variable itself, because it extends the module that declares it or is an inner module.
- An operator that binds a state has a parameter, so an argument can bring the variable in, as in `I!Op(x' = 2)`.
- It binds a state in the scope of a bound variable, a `LAMBDA` or a parameter in a `LET`. Then a path can bring it in, as in `I!Op!(x' = 2)`.

An instance has no shadows when nothing that its module exports can bind a state. A definition that binds no state has no `Replaced` when it is used from outside the module, because its variables are then those of the instantiating module.

`spec.print` shows a use as `$0`, `Enters` as `(enters $0 : ...)`, `Replaced` as `(u$0 | x)`, `Binds` as `(binds $0 : ENABLED ...)`, and a recursive function as `[f @ x \in S |-> ...]`. That text is for people and tests, not for a parser.

## Differences from SANY

`load` accepts and refuses what SANY 1.8.0 does at [`tlaplus/tlaplus@7695719`](https://github.com/tlaplus/tlaplus/tree/76957193632dfd942458f266b907ed32d591e4fd). Every name refers to the same declaration. Every definition has the same level, and every parameter the same limits. Each of those below that can show in a verdict has a module in `oracle/quirks/differences`, and `blood test` fails when it stops being a difference. The differences are:

| Source | SANY | `sema.load` |
|---|---|---|
| `f!lab(x) :: e`, a label with a path for a name | Accepted | The parser refuses it |
| `INSTANCE M WITH v <- C, C <- 1`, where `C` is the same constant in both modules | It replaces one symbol after the other, in the order of a hash table. That decides whether `C` counts as a parameter of `I!Op`. | It replaces all of them at once, so `C` counts |
| `RECURSIVE R`, `R == C(R)`, `P == R!1`, a path into a recursive definition | It keeps what it knew of the part before it finished `R`. So the constants that `P` depends on can have looser limits. | `P` has the final limits of `R` |
| Something that SANY only warns about (48xx), such as two declarations of one constant | A warning | Accepted without a message. As in SANY, the first meaning wins. |
| `A(u(_)) == LET I == INSTANCE M IN ...` where `M` declares a variable `u` | Accepted, with `u` left without its argument | `ImplicitOperator` |
| `F!:` inside the definition of a `RECURSIVE` function `F` | A tree that contains itself | `BadSelection` |
| `INSTANCE Outer WITH x <- e`, where `Outer` has an `INSTANCE Inner` of its inner module, and only `Inner` mentions `x` | `x` stays | `x` becomes `e` |
| A `LAMBDA` that ignores its parameter and comes through two instances to an operator parameter under `ENABLED`, and a path that selects a part with that parameter | The argument of the operator parameter can have any level | It can have any level, and also at most the level of a state. We found no specification that only one of the two refuses because of this. |
| Something above the [limits](#limits) | Accepted up to the memory of the JVM | `TooDeep` or `TooLarge` |

The differences of the [parser](../syntax/README.md) apply too.

Nothing evaluates a proof. So `ImplicitOperator` in the table never refuses something that only a proof, a `USE` or a `HIDE` contains.

TLC 1.8.0 evaluates some expressions differently from the semantics of TLA+. We follow the semantics, and `oracle/enabled.sh` shows both answers:

- With `u <- x` and `v <- x`, it keeps one `x` for both variables between the two actions of `ENABLED (A \cdot B)`, so it can answer `FALSE` where the answer is `TRUE`.
- It does not connect an argument with the variables that the body binds. With `Go(p) == ENABLED (p /\ v' = 2)`, it can answer `TRUE` for `Go(v' = 1)`.
- It can take the variables of two uses of an instance for one, in a `\cdot` or through an operator parameter. In `RootUses`, it answers `FALSE` for `BackYes`, `FirstYes` and `SecondYes`.

### Limits

| Constant | Limit | What counts |
|---|---|---|
| `MAX_HEIGHT` | 1000 | Nodes from the root of an expression to a leaf, also through the definitions of a `LET` |
| `MAX_LET_DEPTH` | 99 | `LET`s inside each other's definitions. SANY has the same limit. |
| `MAX_EXPRS` | 1,000,000 | Expression nodes of the whole `Spec`. An `INSTANCE` copies definitions, so a short text can ask for many. The largest specification in `tlaplus/Examples` has 8224. |
| `MAX_EXPORTS` | 100,000 | Names that an `INSTANCE` brings in, counted again for every `INSTANCE` |

Code that walks an expression can recurse. At the limits, `load` uses up to 6 MiB of stack in a dev build and up to 4 MiB in a release build. The default stack of 8 MiB is enough.

## Checks

Run these in `pkg/sema` with BLOOD v0.0.30:

```sh
blood check
blood lint
blood test
```

`blood test` compares the package with SANY's recorded answers for [SANY's own semantic tests](corpus/README.md) and for the modules in `oracle/quirks`. In each accepted specification it compares every reference and everything that SANY knows of the levels of each definition. It also checks that the tree is well formed: every local is bound, every call has the right number of arguments, a use stands only where one belongs, and nothing mentions a symbol that an `INSTANCE` replaces.

In a refused specification, the error must be one of SANY's. An error of a level, of a proof step or of a name in a proof must also have the exact range that SANY gives. The test prints how many errors do.

`oracle/compare.sh` asks SANY itself. It needs a JDK 21, the `tla2tools.jar` of the commit above, `tlaplus/Examples`, and the libraries of TLAPS and CommunityModules.

```sh
oracle/compare.sh path/to/Examples path/to/tla2tools.jar path/to/tlapm/library path/to/CommunityModules/modules
```

`BLOOD` and `JAVA` name the two programs when the right ones are not on your `PATH`. The script compares the verdict, every reference and every level for all modules of the Examples and for 20,000 random edits of real modules. It fails when the recorded answers are not what SANY says. It also runs `oracle/enabled.sh`, which checks the values of `ENABLED` in an instance and in a module expanded by hand.

Run `modules/embed.sh` after a change in `modules/`. A test fails when `bundled.blood` differs from the folder.

# model

Binds a TLC configuration file to a specification. It takes what `config` parsed and what `sema` resolved, and gives a checked model: constants with values, and every formula that a checker has to evaluate.

```blood
provide { std.sys.Host, eval.World.Live } {
    let spec = sema.load("specs/Root.tla", [])?
    let settings = config.parse(std.sys.Fs.read("specs/Root.cfg")?)?
    let bound = model.bind(move spec, settings)?
    model.check_assumptions(mut bound)?
    for invariant in bound.invariants { dbg(invariant.name) }
}
```

`bind` returns a `Model`, or fails with one `Error` that holds the kind, the place in the configuration and the place in the specification. `error.kind.tlc_code()` gives the code that TLC has for the same mistake, and `error.exit_status()` its exit status: 151 for a mistake in the configuration, and 10 for an assumption that is false or has no value. `check_assumptions` is a step of its own, because TLC evaluates the assumptions only after everything fits.

Both need [`eval.World`](../eval/README.md#the-world), because a definition or an assumption can print something. Nothing here explores a state.

## Parts

A `Part` is the id of a definition without parameters in `model.spec`, so `eval.evaluate(program, arena, .Definition(part.formula), state)` computes it. If the configuration or the text names such a definition, the part is that definition, or the one that replaces it. Otherwise `bind` adds a definition. Its name holds a `$`, which no module can write.

A formula inside of an operator needs the arguments of the call. With `Run(n) == x = n /\ [][Next]_x` and `SPECIFICATION Spec`, where `Spec == Run(2)`, the initial predicate is `LET with$1(n) == x = n IN with$1(2)`. `part.place` is the place of `x = n`.

| Keyword | Becomes |
|---|---|
| `INIT`, `NEXT` | `init` and `next` |
| `SPECIFICATION` | Each conjunct is one part. A predicate on states goes to `init`, `A` of `[][A]_v` to `next`, and a temporal formula to `fairness` or `temporal`. `fairness` has those that are made of `WF_v(A)`, `SF_v(A)`, `/\` and `\A` only. |
| `INVARIANT` | `invariants` |
| `PROPERTY` | Each conjunct is one part. `[]P` with a predicate `P` goes to `invariants`, a predicate alone to `implied_inits`, `[][A]_v` to `implied_actions`, and every other temporal formula to `implied_temporals`. |
| `CONSTRAINT`, `ACTION_CONSTRAINT`, `POSTCONDITION`, `_POSSIBLE` | The lists with these names |
| `VIEW`, `SYMMETRY`, `ALIAS`, `_PERIODIC`, `_RL_REWARD` | The options with these names |
| `CHECK_DEADLOCK` | `check_deadlock`, which is true without the keyword |

`bind` looks into definitions, `LET`, instances, and operators with arguments that are not recursive. In a `PROPERTY`, `\A n \in S : P(n)` with a constant `S` gives one part for each element, and the element becomes a constant that `bind` adds. A theorem can be a `PROPERTY` if it has the form `Spec => P`, where `Spec` is the `SPECIFICATION`.

An invariant or a constraint that is the constant `TRUE` is left out. Every other constant is a mistake there.

Each list keeps the order of the text. `warnings` has what probably is a mistake, such as a value for a name that does not exist.

## What a command line adds

`bind_with` adds invariants and postconditions that no configuration names, for the options `-inv`, `-invlevel` and `-postCondition` of TLC:

```blood
let extra = model.Extra { invariants: [.Formula("x < 3"), .BelowLevel(10)], postconditions: [("Checks", "Done")] }
let spec = sema.load_with("specs/Root.tla", [], extra.sources())?
let bound = model.bind_with(move spec, settings, extra)?
```

- The invariants come after those of the configuration, and the postconditions before. That is TLC's order.
- `.BelowLevel(n)` is `TLCGet("level") < n`.
- A postcondition is a module and an operator in it. The operator can be `LOCAL`. The constants of the module need no value until something reads them.
- An extra invariant can have any level and can be constant. `x'` has no value in a state, so a run fails with 75 when it evaluates that.
- A formula that is the name of a definition has the text of that definition, also if the configuration replaces it. Inside a longer formula the replacement counts.

`Model.model_values` lists the model values in the order in which TLC numbers them. Its binary format has only the numbers.

## Constants and replacements

| Line | Effect |
|---|---|
| `C = 1`, `Op = 1` | The value of a constant or of a definition |
| `F(1, 2) = 3` | The value of an operator for these arguments. Other arguments have none. |
| `C <- D`, `Op <- D` | The definition `D` stands for the name. It is evaluated at every use, so `RandomElement` can give another value each time. |
| `Op = [M] 1`, `Op <- [M] D` | The same for the text of `Op` in the module `M` |

A line without `[M]` is about a name of the root module. All modules that `EXTENDS` connects share a definition, so `Nat <- Few` takes effect in every one of them. An `INSTANCE` makes new definitions, and only `[M]` reaches these. For the text of a copied definition, the names are those of the module that it comes from. With `I == INSTANCE M`, `I!A <- D` therefore changes `I!A` and not the `A` inside of `I!B`.

The right side of `<-` is looked up in one table for all modules. The later entry wins: constants, definitions of the root module, native operators of all modules, `C <- D`, `Op <- D`. So `Len` can mean the operator of `Sequences` even if the root module only instantiates a module that uses it.

## Levels

Two levels decide, as in TLC. SANY's level of a definition, from `spec.levels`, decides whether an `INVARIANT` or another section can use it. What becomes of a conjunct depends on `getLevelBound`, an estimate that follows the replacements.

## Differences from TLC

`bind` accepts and refuses what TLC 1.8.0 does at [`tlaplus/tlaplus@7695719`](https://github.com/tlaplus/tlaplus/tree/76957193632dfd942458f266b907ed32d591e4fd), and gives the same parts in the same order, but for these. `corpus_tests.blood` lists the recorded cases of each.

| Configuration | TLC | `bind` |
|---|---|---|
| `C = 3` for `C(_)`, `C(1) = 3` for another number of arguments, and a replacement of a constant or by a native operator with another number | Accepted. It can fail later. | `WrongArity`, status 151 |
| A formula of a level that is too high: an action for `INIT`, `CONSTRAINT` or `VIEW`, a temporal formula for `NEXT`, `ACTION_CONSTRAINT`, `ALIAS` or `_RL_REWARD`, and anything that is not constant for `POSTCONDITION`, `SYMMETRY` or `_PERIODIC` | It starts, and fails with 75 or another status when it evaluates the formula | `LevelTooHigh`, status 151 |
| `ALIAS` or `POSTCONDITION` with a name that is unknown, needs arguments or is a constant | It fails when it needs the formula, or never | The same mistake, before the model runs |
| `C = {1, "a"}` | It crashes with status 255 | `Incomparable`, status 151 |
| `F = 1` and then `F(1) = 2` | It crashes with status 255 | `InconsistentArity`, status 151 |
| `_PERIODIC` with a value or a native operator | It crashes with status 255 | `IsConstant`, status 151 |
| `Foo = 3`, where nothing is called `Foo` | Accepted | Accepted with a warning |
| `SPECIFICATION Run(Next)` with `Run(A) == Init /\ [][A]_v` | It crashes | Accepted |
| `Op <- [M] D`, where an instance with parameters uses the text of `Op` | It crashes | Accepted |
| A subscript `v` of a specification that is behind two instances with substitutions | It warns that no variable is in `v` | No warning, when they are |
| `C <- D`, where SANY's level of `D` is not constant and `eval` does not have an operator in it yet | It evaluates `D` and refuses it only if that fails | `NotConstant`, status 151 |
| A conjunct of a `PROPERTY` that a path selects, such as `Op!1` | The place of some parts is that of the selected formula | It is that of the path |
| `I == INSTANCE M WITH x <- e`, where `x` is also a variable of the root module and `e` has a `LET` with an action or a temporal formula in it | It takes `e` for a predicate on states, and `[]I!P` for an invariant | `[]I!P` is a temporal property |
| An instance where an operator of the module has the name of a variable of the root module, such as `x == Init /\ [][Next]_v` used as `Op == x` | It takes `x` for a predicate on states, and fails when it evaluates it | `x` is divided like any other formula |
| `D <- E` where the root module both extends and instantiates the module of `D`, and `E` has names of that module | Inside of the instance it gives the names in `E` the meaning that the instance has for them | They keep the meaning of the root module, which is where `E` is written |
| `TLCEval(D)`, where `D <- E` and `E` depends on the state | It fails, or keeps the first value, because it goes by the level of `D` | The value in each state |
| A subscript through instances, operators or definitions that have no end | The warning can be 2139, 2140 or none for the same kind of text | One rule: a warning for each variable that is not in a tuple of the subscript |
| `\A n \in {m \in S : m > 1}`, where `S` holds model values | It crashes with status 255 | The formula stays as it is, and fails when it is evaluated |
| `SYMMETRY S`, where `eval` does not have an operator in `S` yet | It evaluates `S` | Accepted with a warning |
| The name of a formula from `-inv` | `__DebuggerExpr__` and the time of day | Its text. For `-invlevel 3` it is `TLCGet("level") < 3`. |
| `-inv Op` or `-postCondition M!Op`, where `Op` has parameters | It runs, and fails when it evaluates a parameter | An error before the run, with the status that TLC ends with: 75 or 10 |
| `-postCondition M!Op`, where `M` has no `Op` | It explores every state, and then ends with 255 | An error with 255 before the run |
| A mistake in a formula from `-inv` together with one in the configuration | The one in the configuration, with 151 | The one in the formula, with 150 |

The differences of the [parser of configurations](../config/README.md), of [sema](../sema/README.md#differences-from-sany) and of [eval](../eval/README.md#differences-from-tlc) apply too. Where TLC uses an operator that `eval` does not have yet, `bind` leaves the definition as it is, and `check_assumptions` fails with `Unsupported` and status 255.

## Limits

| Constant | Limit | What counts |
|---|---|---|
| `MAX_STEPS` | 10,000 | Definitions, arguments and conjuncts inside each other on the way to one part |
| `MAX_SCOPES` | 100 | Calls with arguments and `LET`s around one part. Each of them becomes a `LET` of its formula. |

Beyond them `bind` fails with `TooDeep` and status 255. A replacement such as `Spec <- Q` with `Q == Spec /\ TRUE` has no end and gets there too. TLC ends with a stack overflow for that, with the same status. It accepts chains of calls that are longer than 100.

## Checks

Run these in `pkg/model` with BLOOD v0.0.30:

```sh
blood check
blood lint
blood test
```

`corpus_tests.blood` compares every part, constant, warning and assumption with what TLC recorded for the configurations in `corpus`. It prints how many agree, how many are one of the differences above, and how many are `unsupported`, because they need an operator that `eval` does not have. A case that is listed as a difference and agrees fails the test. The other tests are written by hand:

| File | What it checks |
|---|---|
| `constants_tests.blood` | Values, replacements, `[M]` and their mistakes |
| `behavior_tests.blood` | The parts of each section, the warnings, and a status for each mistake |
| `assumptions_tests.blood` | `check_assumptions` and axioms |

To compare another folder, such as the one that `oracle/examples.sh` records for `tlaplus/Examples`, or random specifications from `oracle/random.sh`:

```sh
SEIREI_MODEL_CORPUS=path/to/folder SEIREI_MODEL_LIBRARY=path/to/tlapm/library:path/to/CommunityModules \
  blood test corpus_tests.blood --show-output
```

For random specifications the test also compares the value of every part that needs no second state. It counts the cases where TLC crashes on what `bind` accepts apart from the other differences, and only for the two crashes in the table above. See the [README of the corpus](corpus/README.md#beyond-the-corpus).

Parts of this package are ported from [tlaplus](https://github.com/tlaplus/tlaplus) under the MIT license. See [THIRD-PARTY-NOTICES.md](../../THIRD-PARTY-NOTICES.md) and the notice in each file.

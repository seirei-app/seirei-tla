# eval

The evaluator of seirei-tla for constant and state expressions. It takes a specification that `sema` resolved and gives values of `value`. Values, printed text and error messages are those of TLC 1.8.0.

```blood
let spec = sema.load("specs/Root.tla", [])?
let strings = value.Strings.new()
eval.intern_names(spec, [], mut strings)
let arena = value.Arena.new()
let program = eval.compile(spec, [], mut arena, strings)?
eval.prepare(program, mut arena, strings)
if spec.find(spec.root, "Limit") is .Some(.Definition(id)) {
    let result = eval.evaluate(program, mut arena, .Definition(id), .None)?
    dbg(eval.print(program, mut arena, result, strings)?)
}
```

1. `intern_names` numbers the strings in TLC's order, which decides what `CHOOSE` takes from a set of strings. Its second argument holds the model values and strings of the configuration file.
2. `compile` takes the values of the constants and gives a `Program`. It refuses a number above 2147483647 and a decimal number anywhere in the modules outside of the proofs, as TLC does before it starts. Any other mistake shows only when something evaluates it.
3. `prepare` evaluates every constant definition once. It is optional. Without it each arena does so when it first needs one.
4. `evaluate` gives the value of a definition or an assumption. The state is a tuple with a value for every entry of `spec.variables`.

Workers share the `Program`, which never changes. Each worker needs a clone of the arena that `compile` got.

A result can be a filtered set or a function that is not built yet. Use `eval.print`, `eval.normalize` and `eval.equal` for those, because the ones of `value` have no evaluator.

## When something is evaluated

- An argument or a definition of a `LET` gets its value when something needs it, and at most once. An argument that fails is no error if nothing needs it.
- A constant definition is evaluated once in each arena and then sorted, so a record in it prints its fields in order. A failure is not remembered.
- `[x \in S |-> e][a]` evaluates `e` only for `a`. That also holds for a function that comes from a `LET`, a parameter or an `IF`.
- A recursive function, and one whose domain is not an explicit set or an interval, stays without values until something needs all of them.

## Errors

`Error.kind` is typed and holds the values involved. `Error.place` is the expression that the message names. `Error.calls` lists the operators and functions that were being applied, innermost first. It stops at `MAX_CALLS`, and `omitted` counts the rest. `message` gives TLC's text.

`Error.undecided` tells what TLC throws as an `EvalException`, which a membership test in a filtered set reports in its own words.

## What is missing

Nothing is skipped. Each of these fails with `Error.Kind.Unsupported` when something evaluates it, and the error names the construct:

| Construct | Issue |
|---|---|
| `'`, `UNCHANGED`, `ENABLED`, `\cdot`, `[A]_v`, `<<A>>_v` | #18 |
| Operators that TLC runs in Java outside of `Naturals` and `Integers`, such as `Len`, `Cardinality`, `:>` and `TLCGet`. `native.blood` lists them. | #19 |

Three rare calls under `ENABLED` or `\cdot` never get here. `sema.load` refuses the specification with its own `Error.Kind.Unsupported`, see [the differences from SANY](../sema/README.md#differences-from-sany). They belong to #18.

The other operators of those modules are evaluated from their text. Temporal formulas fail with TLC's own message. Configuration files are issue #20, so the caller gives the values of constants. An operator constant has no value yet and is `Undefined`.

## Differences from TLC

| Case | TLC | Here |
|---|---|---|
| `1 + "a"`, and the other operators on integers that do not check their operands | A message about a Java class cast | `NotAnInteger`, with the operator, the operand and the place |
| Recursion without end | A Java stack overflow | `TooDeep` |
| Recursion deeper than about 1,000 to 3,000 levels, depending on the Java stack | A Java stack overflow | An answer, up to the limits below |
| `3 \leq {"a", 1}`, where the operand of a comparison cannot be printed | The message about the operand, inside one about a Java method | The message about the operand. `undecided` is true, and TLC throws no `EvalException`. |
| A definition that reads a variable only inside a `LAMBDA`, such as `Op(LAMBDA a : a + x)` | Takes it for a constant. If its value is a function that reads `x` later, that fails because `x` has no value. | It has its value in each state |
| An operator argument that recursion passes on, as in `R(Op(_), n) == IF n = 0 THEN Op(0) ELSE R(LAMBDA z : z + n, n - 1)` | `n` in the `LAMBDA` is the `n` of the place where `Op` is applied. `R(Id, 3)` is 0. | `n` is the one where the `LAMBDA` is written, as TLA+ defines it. `R(Id, 3)` is 1. |
| A warning, for example for an `EXCEPT` outside the domain | Printed | Nothing |

Without `prepare`, one message can differ. An argument outside of the domain of a constant function reads `In applying the function` while that function is not built, and `Attempted to apply function` once it is. TLC builds such functions before it starts, and here that depends on what the arena evaluated before.

## Limits

| Constant | Limit | What counts |
|---|---|---|
| `MAX_FRAMES` | 400,000 | Expressions, calls and functions inside each other. A recursive operator such as `F(n) == IF n = 0 THEN 0 ELSE 1 + F(n - 1)` can go about 200,000 levels deep. |
| `value.STACK_BUDGET` | 6 MiB | Lazy values whose evaluation leads to each other, and values inside values. A filtered set whose condition asks another one can go about 530 levels deep. |
| `value.MAX_FUNCTION_SIZE` | 16,777,216 | Elements of the domain of a function that gets built |
| `value.DEFAULT_MAX_SET_SIZE` | 1,000,000 | Elements of a set that gets listed, as in TLC |

Beyond the first two an evaluation fails with `TooDeep`, in every build and on every thread. The evaluator keeps its own stack and does not call itself for a part of an expression. Only a lazy value that asks for its elements starts another evaluation inside the first.

## Tests

`blood test` needs nothing but this repository. `corpus_tests.blood` replays what TLC answered for the modules in [`corpus`](corpus/README.md). The other tests are written by hand:

| File | What it checks |
|---|---|
| `constructs_tests.blood` | Every construct that has a value, and `CHOOSE` over every kind of set |
| `errors_tests.blood` | Every kind of error, its place and its calls |
| `delay_tests.blood` | What is evaluated, when, and how often |
| `recursion_tests.blood` | Recursion without end and deep values, on the main thread and on a worker |
| `fuzz_tests.blood` | Random expressions end with a value or a message |

To compare more random expressions with TLC, with a Java 21 JDK and the pinned jar:

```sh
oracle/compare.sh path/to/tla2tools.jar FIRST_SEED [MODULES] [EXPRESSIONS]
blood test fuzz_tests.blood --seeds 1000:500
```

Parts of this package are ported from [tlaplus](https://github.com/tlaplus/tlaplus) under the MIT license. See [THIRD-PARTY-NOTICES.md](../../THIRD-PARTY-NOTICES.md) and the notice in each file.

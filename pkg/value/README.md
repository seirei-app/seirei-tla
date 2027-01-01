# value

The values that seirei-tla computes with: booleans, 32-bit integers, strings, model values, intervals,
sets, tuples, records and functions, and sets that are not built until something needs them, such as
`SUBSET S`, `[S -> T]` and `Nat`. Answers, orders, printed text and error messages match TLC 1.8.0.

- `Strings` interns text. Names order by first use, never alphabetically. All workers share one table, which does
  not change while they run. A string that comes up later goes into the arena with `Arena.late_string`, and
  `Arena.text` gives the text of any name.
- `Arena` holds the values of one worker. A `Value` is a `u32` id into it and stays valid in a clone.
  Booleans and integers of up to 30 bits are in the id itself and take no room.
- `compare` and `equal` answer or fail with an `Error`, for example for `1` and `"a"`.
- `normalize` gives equal values the same id.
- `member`, `size` and `elements` answer questions about sets. `cup`, `cap`, `diff`, `union` and `filter`
  are the set operators.
- `select`, `apply`, `domain` and `except` are the operations on functions, tuples and records.
- `subset_eq` is `\subseteq`, and `is_finite` is `IsFiniteSet`.
- `as_explicit_set`, `sorted_elements` and `function_pairs` give the contents of a set or a function, whichever way
  it is written. `Arena.copy_deeply` makes a value that can be sorted without a trace in the original.
- `built` gives the explicit set or function that a lazy one is, and `Arena.is_in_order` tells whether a value is
  sorted.
- `Arena.set_register` and `Arena.register` keep what `TLCSet` stores. `Arena.seed_random` and `Arena.random_below`
  are the random numbers of `RandomElement`, the same as those of TLC for the same seed. A clone has its own.
- `Permutation.of` makes a permutation of model values from the pairs of a function, `closed_group` the group that some of
  them generate, and `permute` moves the model values in a value.
- `print` gives the text of a value, `wrap` breaks it over lines, and `message` gives the text of an `Error`.
- `add`, `subtract`, `multiply`, `divide`, `modulo`, `power` and `negate` fail with an `ArithmeticError`.

## Raw values and normal forms

A constructor keeps what it is given, so `{2, 1, 1}` and even `{1, "a"}` can be built. Comparing or
printing a set sorts it in place and drops duplicates, and that is where `{1, "a"}` fails. Comparing
sorts records and functions too. This shows: a record prints its fields as written until something
sorts it.

`normalize` sorts everything in a value and returns the id of its normal form. `{1, 2, 3}` and `1..3`
share one, and so do a record and the function on its field names. Use that id to tell values apart,
and print the original.

## Lazy sets

`Arena.subset`, `functions`, `records`, `product`, `naturals` and the like store their parts and nothing
else. The set operators do the same, unless an operand is an explicit set or an interval: then they build
the result at once. `Arena.view` shows the form of a lazy set, and `Arena.item` its parts.

`member` asks the parts and never lists the set, so `{1} \in SUBSET Nat` has an answer. `size`, `compare`,
`equal` and `normalize` list it when they have to, and the set remembers the result. Listing fails beyond
`DEFAULT_MAX_SET_SIZE` elements, or the limit given to `Arena.with_max_set_size`.

`elements` takes an order, because TLC enumerates in three ways that can differ:

| Order | For |
|---|---|
| `Written` | `x \in S` and `x' \in S` where they generate states |
| `Normal` | Quantifiers, `{e : x \in S}` and `[x \in S \|-> e]` |
| `Choice` | `CHOOSE` |

## Functions that are not built yet

`Arena.lambda` makes `[x \in S |-> e]` without any value, as TLC does when the domain is not an explicit set or
an interval, or when the function is recursive. It can be applied, updated and printed. What needs all of it,
such as `compare` or `normalize`, builds it first, and the function remembers that.

An evaluator does not have to nest calls for a recursive function. `application` says what to evaluate for one
argument, and `finish` applies the updates of an `EXCEPT` to the result. `build_function` does the same for all
arguments. `Arena.is_open_function` tells whether a function still has no values. Until then `Arena.view`
shows it as a function without items.

Building stops at `MAX_FUNCTION_SIZE` elements, where TLC has no limit but its memory.

## Bindings and scopes

`Env` is the list of what the names in some place stand for: a value, an expression without a value yet, or an
operator. It lives in the arena, so a lazy value that captured it stays valid in a clone. `Arena.release`
forgets the bindings of an iteration, unless a scope may still need them.

An expression in an action can have another value in each state. `Arena.note` keeps what it was in some states, and
`Arena.recall` gives that back for the evaluator to compare with the states it is in. `Arena.remember` is for a value
that holds in every state. A scope captures the current and the next state with the bindings.

## Giving memory back

An arena only grows, until `Arena.rewind` takes it back to a mark:

```blood
let mark = a.mark()
let left: u64 = 0
while next_state(mut a) is .Some(state) {
    explore(mut a, state)
    if a.growth(mark) > 2 * left + LEAST_GROWTH {
        a.rewind(mark)
        left = a.growth(mark)
    }
}
```

What came before the mark keeps its ids and its content. What came after it goes, except what something older or a
register still reaches: the set that a lazy set remembers, a normal form, the value or the notes of a binding, and
the scopes and late texts that these need. That gets other ids. So nothing outside of the arena may hold a value, an
`Env` or a `Name` from after the mark. Call `rewind` between two evaluations, never inside one.

A rewind takes time for everything after the mark, and a little for each node and binding before it. What it carries
over, the next one carries again, so wait until the arena has grown to a multiple of that. The loop above does.

Bindings that are carried over keep their numbers, because an evaluator tells uses of an instance apart by them. So
the numbers go up for as long as every rewind finds a newer scope in use. They end at 2^31.

## The evaluator

A filtered set `{x \in S : P}` holds a predicate number and a `scope`, a value with everything that `P`
captured. The evaluator supplies the predicates as a layer of the service `Predicates`. `compare`, `equal`,
`normalize`, `print` and `message` work without one, and fail on a filtered set that is not built yet. An
evaluator calls `compare_open`, `equal_open`, `normalize_open`, `print_open` and `message_open` instead. The
bodies of functions work in the same way, with a function number and the operation `apply`.

## Nesting

A set can hold sets, and the predicate of a filtered set can ask for another one. Every function here that can
reach itself counts the stack that it takes, and fails with `TooDeep` beyond `STACK_BUDGET`, which is 6 MiB. The
limit is the same in every build and on every thread. A tuple in a tuple can go 1400 levels deep for `print` and
2500 for `equal`, and a filtered set that asks another one 530.

`nesting.blood` holds what each function costs: the sizes of its stack frame and of those below it, until the
next function that counts. They come from the first instructions of each function in a dev build for arm64. As
a check, a program ran every operation on values of 16 kinds that were nested 20,000 levels deep, with a
smaller and smaller stack. The worst one takes 5.6 MiB in a dev build and 2.0 MiB in a release build.
With the evaluator of `pkg/eval` in between, the worst is 5.6 MiB and 2.8 MiB. A worker
of `std.tasks.PoolTasks` has 8 MiB. Measure again after a change to these functions.

## Tests

`recorded_tests.blood` holds what TLC 1.8.0 answered, and `oracle_tests.blood` replays it.
`recorded_lazy_tests.blood` and `lazy_oracle_tests.blood` do the same for lazy sets. Each line has
tab-separated fields:

| Line | Meaning |
|---|---|
| `names N..` | Start over and intern these names in this order |
| `tlc V TEXT` | `V` as TLC prints it: normalized, printed and wrapped at 80 |
| `raw V TEXT`, `nrm V TEXT` | `V` printed as built, and after `normalize` |
| `fit V TEXT` | `V` printed as built and wrapped at 80 |
| `rel V V ORDER EQUAL` | `compare` as -1, 0 or 1, then `equal` |
| `add X Y RESULT` | Also `sub`, `mul`, `div`, `mod`, `pow` and `neg`, which ignores `Y` |
| `all S TEXT..` | The elements of `S` in `Written` order |
| `aft S TEXT..` | The same, after `size` was asked for `S` |
| `qua S TEXT..`, `cho S TEXT..` | The elements of `S` in `Normal` and in `Choice` order |
| `mem S V ANSWER` | `member` as `true` or `false` |
| `siz S COUNT` | `size` |
| `lim N S COUNT` | How many elements `Choice` order gives when no set may grow beyond `N` |

An answer that starts with `!` is an error message. `%XX` stands for a control character, a `%`, or a
space in a name, and a lone `%` for the empty name. Values are written in prefix notation:

```text
yes  no  int N  str NAME  mod NAME  ivl LOW HIGH
set COUNT V..  tup COUNT V..  rcd COUNT NAME V ..  fcn COUNT KEY V ..  ran LOW COUNT V..

pow S  fns S S  rcs COUNT NAME S ..  prd COUNT S..  uni S  cup S S  cap S S  dif S S
flt PREDICATE S  seq S  nats  ints  strs  bools  any
```

`flt` keeps the elements for which `PREDICATE` holds: `all`, `none`, `two` for sets of two elements, and
`even` for elements whose printed text has an even number of UTF-16 units. An enumeration that fails
ends with its error message.

To record both files again, with a Java 21 JDK and the TLC 1.8.0 jar that the script checks for:

```sh
TLA2TOOLS_JAR=/absolute/path/to/tla2tools.jar oracle/record.sh [SEED] [PAIRS] [SETS] [DIRECTORY]
```

If the number of lines changes, update the count in `oracle_tests.blood` or `lazy_oracle_tests.blood`.

Parts of this package are ported from [tlaplus](https://github.com/tlaplus/tlaplus) under the MIT
license. See [THIRD-PARTY-NOTICES.md](../../THIRD-PARTY-NOTICES.md) and the notice in each file.

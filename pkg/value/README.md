# value

The values that seirei-tla computes with: booleans, 32-bit integers, strings, model values, intervals,
sets, tuples, records and functions, and sets that are not built until something needs them, such as
`SUBSET S`, `[S -> T]` and `Nat`. Answers, orders, printed text and error messages match TLC 1.8.0.

- `Strings` interns text. Names order by first use, never alphabetically. All workers share one table.
- `Arena` holds the values of one worker. A `Value` is a `u32` id into it and stays valid in a clone.
- `compare` and `equal` answer or fail with an `Error`, for example for `1` and `"a"`.
- `normalize` gives equal values the same id.
- `member`, `size` and `elements` answer questions about sets. `cup`, `cap`, `diff`, `union` and `filter`
  are the set operators.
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

A filtered set `{x \in S : P}` holds a predicate number and a `scope`, a value with everything that `P`
captured. The evaluator supplies the predicates as a layer of the service `Predicates`. `compare`, `equal`,
`normalize`, `print` and `message` work without one, and fail on a filtered set that is not built yet. An
evaluator calls `compare_open`, `equal_open`, `normalize_open`, `print_open` and `message_open` instead.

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

# value

The values that seirei-tla computes with: booleans, 32-bit integers, strings, model values, intervals,
sets, tuples, records and functions. Answers, orders, printed text and error messages match TLC 1.8.0.

- `Strings` interns text. Names order by first use, never alphabetically. All workers share one table.
- `Arena` holds the values of one worker. A `Value` is a `u32` id into it and stays valid in a clone.
- `compare` and `equal` answer or fail with an `Error`, for example for `1` and `"a"`.
- `normalize` gives equal values the same id.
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

## Tests

`recorded_tests.blood` holds what TLC 1.8.0 answered, and `oracle_tests.blood` replays it. Each line
has tab-separated fields:

| Line | Meaning |
|---|---|
| `names N..` | Start over and intern these names in this order |
| `tlc V TEXT` | `V` as TLC prints it: normalized, printed and wrapped at 80 |
| `raw V TEXT`, `nrm V TEXT` | `V` printed as built, and after `normalize` |
| `fit V TEXT` | `V` printed as built and wrapped at 80 |
| `rel V V ORDER EQUAL` | `compare` as -1, 0 or 1, then `equal` |
| `add X Y RESULT` | Also `sub`, `mul`, `div`, `mod`, `pow` and `neg`, which ignores `Y` |

An answer that starts with `!` is an error message. `%XX` stands for a control character, a `%`, or a
space in a name, and a lone `%` for the empty name. Values are written in prefix notation:

```text
yes  no  int N  str NAME  mod NAME  ivl LOW HIGH
set COUNT V..  tup COUNT V..  rcd COUNT NAME V ..  fcn COUNT KEY V ..  ran LOW COUNT V..
```

To record again, with Java 21 and the TLC 1.8.0 jar that the script checks for:

```sh
TLA2TOOLS_JAR=/absolute/path/to/tla2tools.jar oracle/record.sh [SEED] [PAIRS] [OUTPUT]
```

If the number of lines changes, update `RECORDED_LINES` in `oracle_tests.blood`.

Parts of this package are ported from [tlaplus](https://github.com/tlaplus/tlaplus) under the MIT
license. See [THIRD-PARTY-NOTICES.md](../../THIRD-PARTY-NOTICES.md) and the notice in each file.

# formats

Values in the two file formats that TLC has for them. `check` uses them for the behavior of a violation. The modules `Json` and `IOUtils` will need them too, so this package depends only on `value`.

```blood
provide { value.Predicates.None } {
    let text = formats.to_json(mut arena, v, strings)?
    let bytes = formats.to_binary(mut arena, v, strings, ["m1", "m2"])?
}
let back = formats.from_binary(mut arena, strings, bytes, ["m1", "m2"]) { text => eval.World.number(text) }?
```

## JSON

| Value | JSON |
|---|---|
| Boolean, integer, string | The same. A string has the escapes of TLC's library. |
| Model value | A string |
| Set | An array in the order of the set |
| Tuple, function on `1..n` | An array |
| Record | An object. The fields keep their order. |
| Any other function | An object. An argument that is no string is written as `ToString` has it. |
| `Nat` and other sets without end | `NotInJson` |

`from_json` makes a tuple of an array and a record of an object. `null` and a number that is no 32-bit integer fail. If a key comes twice, the last value counts.

## The binary format

`to_binary` writes what TLC's `ValueOutputStream` does, compressed with gzip, and `from_binary` reads it.

- A model value has only a number: its place among the model values of the configuration. `model.model_values` gives that list. A file says nothing about it, so a file for another configuration gives other model values.
- The numbers that TLC keeps with each string mean something only in the run that wrote them. We write 0 and -1, and TLC skips them.
- The bytes never say that a set, a record or a function is sorted. Another run can order the strings in another way, and TLC sorts again then.
- A string has one byte for each character. TLC loses the rest of a character outside of ASCII, so `to_binary` fails with `NotAscii` and `from_binary` refuses such a byte.

## Errors

`Unwritable` says why a value has no text or no bytes, and `Unreadable` has the reason and the place: a path such as `$.a[0]` in JSON, or a byte. `from_binary` takes values up to 1000 levels deep (`MAX_DEPTH`). `from_json` takes 128 levels, the limit of `std.json`, and `to_json` can write more. No input makes them trap.

## Tests

`formats_tests.blood` has every kind of value, and damages a file at each byte. [`pkg/check/files`](../check/files/README.md) has files that TLC wrote, and two of ours that TLC read.

Parts of this package are ported from [tlaplus](https://github.com/tlaplus/tlaplus) under the MIT license. See [THIRD-PARTY-NOTICES.md](../../THIRD-PARTY-NOTICES.md) and the notice in each file.

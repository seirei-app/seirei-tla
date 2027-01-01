# config

Parses TLC model configuration files, the `.cfg` files that sit next to a TLA+ specification.

```blood
let model = config.parse(source)?
for invariant in model.invariants {
    dbg(invariant.text)
}
```

`parse` takes the bytes of a file and returns a `config.Config`. A file that it refuses fails with one `config.Error`, which holds the line, the column and the kind of mistake. `"$error"` turns it into a message such as `3:10: expected a value, found the end of the file`.

The package does not look up any name in a specification. It does not read a configuration that is embedded in a `.tla` file.

## What it accepts

The parser follows `ModelConfig.parse` and the SANY token rules of TLC 1.8.0, at [`tlaplus/tlaplus@7695719`](https://github.com/tlaplus/tlaplus/blob/76957193632dfd942458f266b907ed32d591e4fd/tlatools/org.lamport.tlatools/src/tlc2/tool/impl/ModelConfig.java). Three of those rules are easy to miss:

- `INIT INIT` is valid, because a keyword that takes one name takes the next token.
- `x = -1` is refused, because TLC has no negative numbers here. A lone `-` is a model value.
- `[M]_x` is refused, because `]_` is one token.

The parser refuses some files that `ModelConfig.parse` accepts. TLC fails on them later, or reads something that the author did not mean.

| Source | `ModelConfig.parse` | `config.parse` |
|---|---|---|
| `INIT` or `NEXT` together with `SPECIFICATION` | Accepts it, and TLC refuses it later | Refused at the second keyword |
| `INVARIANT 1`, `INIT "a"`, `x <- [+]y` | Any token is a name | A name of a behavior, a list entry or a module must be an identifier |
| `1 = 2`, `x <- {` | Any token is a name | A constant and its replacement must be an identifier or an operator |
| `x = {1,}}` | The set of `1` and a model value named `}` | A model value cannot be `,` `(` `)` `[` `]` `]_` `{` `}` `=` `!` `<-` `<<` or `>>` |
| Malformed UTF-8 outside a comment | Replaced with `U+FFFD` | Refused |
| Sets nested more than 1000 deep | Accepted until the stack overflows | Refused |

## Checks

Run these in `pkg/config` with BLOOD v0.0.30.

```sh
blood check
blood lint
blood test
```

`oracle/compare.sh` runs the real `ModelConfig.parse` and compares its result with ours. It covers every `.cfg` file of a pinned `tlaplus/Examples` commit, every ordered pair of keywords with repeats, every SANY symbol in six places, and 4000 generated files. It also compares the line, column and text of every token. It needs a JDK 21 and the pinned `tla2tools.jar`.

```sh
oracle/compare.sh path/to/Examples path/to/tla2tools.jar
```

`BLOOD` and `JAVA` name the two programs when the right ones are not on your `PATH`. The script checks the commit and the jar before it starts.

TLC refuses 2 of the 242 example files, `APDisruptor_MPMC.cfg` and `APDisruptor_SPMC.cfg`. They contain `NULL = -1` and are written for Apalache, another checker. The comparison requires that both parsers refuse those 2 and accept the other 240.

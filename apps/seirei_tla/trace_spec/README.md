# Trace exploration specifications

Models with a violation, and the specifications for their behaviors. `../exploration.blood` writes such a specification, and `../exploration_tests.blood` compares it with that of TLC 1.8.0.

| File | Content |
|---|---|
| `Turns.tla` and the others, `NAME.cfg` | The models |
| `NAME.theirs` | The specification that TLC writes, without its date |
| `NAME_TTrace.tla` | Ours |
| `NAME.out` | What TLC answers for ours |

The tests check that ours has the text of TLC's, and that TLC and `seirei-tla` find the same behavior in it. TLC has the modules of an `EXTENDS` and the added model values in the order of a Java hash table, so the tests sort those.

To record again after a change, write ours first, and then ask TLC:

```sh
SEIREI_TLA_RECORD=1 blood test -k "our trace exploration specifications have the text"
./record.sh path/to/tla2tools.jar           # records
./record.sh --check path/to/tla2tools.jar   # fails if TLC says something else
```

## Running one

The configuration is in the same file, after the modules. `-config` has to name that file, and `embedded_config` finds the part:

```sh
java -cp tla2tools.jar tlc2.TLC -config Turns_TTrace_1798811880.tla Turns_TTrace_1798811880.tla
```

The specification has a second `TETrace` module as a comment, which reads the `.bin` file with `IOUtils`. TLC 1.8.0 refuses its own specification when that module is used: the file holds a record with the behavior, and the module takes it for a tuple. Ours has the same text, so the same goes for it.

## Differences from TLC

| Case | TLC | Here |
|---|---|---|
| The last state lacks a value for some variable | A module with `x = ()`, which does not parse | `.Incomplete`, and no file |
| A model value with the name of a `LOCAL` definition of the root, as in `WideInvariant` | No declaration for it, so the module does not parse | It is declared |
| `-continue` with several violations | One specification with the states of all behaviors, one after the other | The first behavior |
| A folder for `-teSpecOutDir` that does not exist | It cannot write the binary file, because it makes the folder later, and reports an error | The folder is made when the first file needs it |
| A behavior that ends in a loop | Constants for the loop | None, because temporal properties are not checked yet |

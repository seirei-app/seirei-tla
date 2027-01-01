# Actions corpus

The initial states, actions and next states that TLC 1.8.0 generates, recorded from the jar that [`oracle/tlc.sh`](../oracle/tlc.sh) pins. `oracle/actions.sh` writes every `.states` and `.refused` file here. Edit the modules, never the records.

```sh
oracle/actions.sh path/to/tla2tools.jar           # records again
oracle/actions.sh --check path/to/tla2tools.jar   # fails if TLC generates something else
```

## Modules

A module is part of the corpus when it has a `.cfg`, which has `INIT`, `NEXT` and constants only. The start of each module tells its subject. The others, such as `InstanceTarget`, are only there for an `INSTANCE`.

| Names | Subject |
|---|---|
| `Init*` | Initial states. `InitError*` has one error in each module, because an error ends the whole `Init`. |
| `Next*` | Next states |
| `Split*` | How TLC splits `Next` into actions, and their names, parameters and places |
| `Enabled*` | `ENABLED`. The next state shows its value. |
| `Cdot*` | `\cdot` |
| `Effect*` | How often and in which order TLC evaluates something that prints, stores in a register or fails an assertion |
| `StandardActions` | Operators of the standard modules in actions |
| `Random*` | Written by `oracle/RandomActions.java` |

## Records

Cells are separated by tabs. `%25`, `%09`, `%0A` and `%0D` stand for `%`, a tab, a line feed and a carriage return. The lines are in the order of events.

| Line | Meaning |
|---|---|
| `variables NAME...` | The variables in the order of TLC, which is not the order of the module |
| `action NUMBER NAME PARAMETERS LOCATION` | An action of `Next`. `PARAMETERS` is `(1,a)`, or empty. `LOCATION` is `line 3, col 7 to line 3, col 11 of module M`. |
| `state NUMBER VALUE...` | A new distinct state with a value for each variable, as TLC prints it after it sorts sets and records. The numbers start at 1. |
| `init NUMBER` | `Init` generated this state |
| `next FROM ACTION TO` | The action generated the state `TO` from the state `FROM` |
| `incomplete FROM ACTION MESSAGE` | The action generated a state without a value for some variable. TLC prints this message and stops. |
| `error FROM ACTION CLASS MESSAGE` | TLC failed. Nothing more came from that state and action. |
| `printed FROM ACTION TEXT` | `Print` or `PrintT` wrote this since the last line |
| `status NUMBER` | The exit status of a real run of TLC with `-workers 1 -deadlock` |

`FROM` and `ACTION` are `-` for an initial state, and for what is printed before `Next` is split. `CLASS` is as in the [evaluator corpus](../corpus/README.md): `eval`, `assert`, `cast` or `crash` with the operator as the message, or `overflow` with an empty message. The same state comes as often as TLC generates it.

A file without `action` lines is from a module for which TLC fails before it has split `Next`. It has one `error` line.

The recorder takes every action in every state, breadth first. Unlike TLC it goes on after an error or an incomplete state, so one module can hold many errors. It stops before the state whose number is above the limit, which is 200. `\* LIMIT 5` in the `.cfg` sets another one. Later states have a `state` line but no `next` lines.

For each module that TLC finishes without an error, `oracle/actions.sh` compares the `state` lines with what `-dump` writes.

## Composed actions

The `.states` of a `Cdot*` module are recorded with the Java property `tlc2.tool.impl.Tool.cdot=true`. The `.refused` file has the same format and is recorded without it. There TLC refuses `\cdot`.

TLC does not implement the whole semantics of `\cdot`. In `CdotDiffers*` it generates other states than TLA+ allows, and the module says why. In all other modules both agree. This is checked. Each action `X` in a `Cdot*` module has an action `XMeans`, which says the same without `\cdot`. `oracle/actions.sh` fails when the two have different next states, and in `CdotDiffers*` when they have the same ones. So for `CdotDiffers*`, compare the next states of `X` with those of `XMeans` and not with the recorded ones of `X`.

TLC can also generate a state twice where TLA+ has one reason for it: in `(A \cdot B) /\ C` it takes `C` once before and once after the state between `A` and `B`. No module here depends on that.

## Beyond the corpus

`oracle/compare_actions.sh` checks the evaluator on new random actions. It writes one module for each seed, asks TLC, and runs `actions_tests.blood` on that folder through `SEIREI_EVAL_ACTIONS`. The same seed always gives the same module.

```sh
oracle/compare_actions.sh path/to/tla2tools.jar 1000 40   # seeds 1000 to 1039
```

The scripts need the same programs as those of the [evaluator corpus](../corpus/README.md#beyond-the-corpus).

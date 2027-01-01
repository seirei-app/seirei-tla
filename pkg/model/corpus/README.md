# Binding corpus

What TLC 1.8.0 makes of a module and a configuration, recorded from the jar that [`eval/oracle/tlc.sh`](../../eval/oracle/tlc.sh) pins. `oracle/record.sh` writes every `.bindings` file here. Edit the modules and the configurations, never the bindings.

```sh
oracle/record.sh path/to/tla2tools.jar           # records again
oracle/record.sh --check path/to/tla2tools.jar   # fails if TLC says something else
```

Both also run the command of TLC on every case, and fail if it exits with another status than the one recorded.

## Cases

A case is a `.cfg`. Its first line, `\* MODULE Other`, names its module. Without that line, the module has the name of the configuration. Modules that have no configuration are only there for others.

| Cases | Show |
|---|---|
| `Sections*`, `NoVariables*` | What each section accepts: arity, level, values, unknown names |
| `Constants*` | Values of constants, and tables such as `f(1, 2) = 3` |
| `Replacements*` | `C <- D`, `D <- E` and `D = 1` for constants and definitions of the root |
| `Names*`, `NamesAlone*` | The one table of names, where a Java operator of a module that the root does not see can win |
| `Levels*` | `Nat <- MyNat` and `Nat = {0, 1, 2, 3}`, seen from modules that extend each other |
| `Copies*`, `InnerModules*` | Which copies of a definition see a replacement, with and without `[M]` |
| `Specifications*` | How a SPECIFICATION splits into parts |
| `Properties*`, `Refinement*` | How a PROPERTY splits, also through INSTANCE |
| `InstanceCalls*` | Operators with arguments, and levels, behind an INSTANCE that substitutes |
| `LetInstances*` | An INSTANCE in a LET whose module has a replaced definition |
| `Assumptions*` | ASSUME, ASSUMPTION and AXIOM |
| `Literal*` | Literals in a module that TLC cannot read |

Many modules define `Show == \A shown \in {<<1, C>>, ...} : [](x # shown)`. TLC unrolls the quantifier while it binds, so every element of the set becomes the parameter of an invariant, and the recorded bindings hold its value. When TLC cannot evaluate the set, `Show` stays whole as an `implied-temporal`. The recording ends there, and the command of TLC then refuses the formula with 2213 and status 255.

## Bindings

Fields are separated by tabs. `%25`, `%09`, `%0A` and `%0D` stand for `%`, a tab, a line feed and a carriage return. The lines are in the order of this table.

| Line | Meaning |
|---|---|
| `error CODE STATUS` | TLC stops with this number of `EC.java` and this exit status. Nothing else is in the file. |
| `ok` | TLC binds the configuration |
| `constant NAME value TEXT` | The value that a constant of the root has, as TLC prints it. Constants are sorted by name. |
| `constant NAME definition OTHER` | The definition or the Java operator that replaces the constant |
| `constant NAME table` | The constant has lines such as `f(1, 2) = 3` |
| `init PLACE [PARAMETER]...` | A conjunct of the initial predicate |
| `next PLACE [PARAMETER]...` | The next-state relation |
| `temporal PLACE [PARAMETER]...` | Another conjunct of the SPECIFICATION, fairness included |
| `invariant NAME LISTED PLACE [PARAMETER]...` | NAME is what TLC calls the part. LISTED is the definition of an INVARIANT after replacements, or the name that PROPERTY lists. |
| `implied-init`, `implied-action`, `implied-temporal` | The other parts of a PROPERTY, with the same fields |
| `constraint PLACE`, `action-constraint PLACE` | |
| `periodic PLACE`, `rl-reward PLACE`, `view PLACE`, `symmetry PLACE`, `alias PLACE` | |
| `possible PLACE`, `postcondition PLACE` | |
| `alias error CODE STATUS`, `postcondition error CODE STATUS` | TLC looks these names up when it needs them, so the mistake does not stop it while it binds. One mistake hides the other `possible` and `postcondition` lines. |
| `warning CODE [TEXT]...` | A warning about the configuration. TLC gives each one once. |
| `assume PLACE OUTCOME` | The assumptions in TLC's order, up to the first that does not hold |

An OUTCOME is `true`, `false`, `error` when the evaluation fails, `axiom` for an AXIOM, which TLC does not evaluate, `overflow` when Java runs out of stack, and `timeout` after `CASE_SECONDS`, 120 if not set. TLC exits with 10 for `false` and `error`, and with 255 for `overflow`.

A PLACE is `line 1, col 2 to line 3, col 4 of module M`. It is the place of the expression in the module that wrote it, without the substitutions of an INSTANCE. A label belongs to the expression.

A PARAMETER says what a parameter or a bound variable stands for. It is there if the expression mentions the parameter, also through a LET, through the substitution of an INSTANCE, or through the argument of another parameter that it mentions. Parameters are sorted, and two of them can have the same name.

| Form | Stands for |
|---|---|
| `n:=1` | A value, from a quantifier that TLC unrolled |
| `n=PLACE` | An argument, or the body of a LAMBDA |
| `Op=Name` | An operator |
| `Op=table` | A constant that has lines such as `f(1, 2) = 3` |

## Values

`Bind --values` adds lines after the others. Only `oracle/random.sh` asks for them, so no file here has any.

| Line | Meaning |
|---|---|
| `value LIST NUMBER STATE TEXT` | The value of part NUMBER of a list in a state. The lists are `init`, `invariant`, `implied-init` and `constraint`, and the parts of each count from 1. |
| `crash EXCEPTION METHOD` | After `error 1000 255`: the Java exception, and the method of TLC that threw it |

TEXT is what TLC prints, `error` when the evaluation fails, or `crash`, EXCEPTION and METHOD in three fields when an index in TLC's code is out of bounds. METHOD is `unknown` when this happened inside of an operator that TLC has in Java.

There are four states, 0 to 3. In state N, the variable number K has the value N * K % 4. The variables of the root module count from 1, in the order of their names.

Actions and temporal formulas have no values, because a state is not enough for them.

## Exit statuses of the command

Two things happen after binding that no `.bindings` file says.

TLC turns the temporal properties into tableaus before it evaluates the assumptions. It stops with 255 when it cannot, for example for `<><<A>>_v`. `record.sh` accepts that.

Without `-noGenerateSpecTE`, the command adds the module `_TLCTrace` to the specification, and with it `TLC`, `TLCExt`, `Sequences` and `FiniteSets`. Their Java operators are then in the table of names of every model. That changes `NamesAlone*` and `NamesNativeWithoutModule`, and no other case. The bindings here are without that module.

## Beyond the corpus

`oracle/examples.sh` records the bindings for every configuration of `tlaplus/Examples`.

```sh
oracle/examples.sh path/to/tla2tools.jar path/to/Examples.tar.gz path/to/tlapm/library path/to/CommunityModules OUT_DIR
```

`oracle/mutate.sh` changes configurations of the corpus at random, and records what TLC says. With the `cases.tsv` of `examples.sh`, it also changes those of the smaller examples. The same seed gives the same cases.

```sh
oracle/mutate.sh path/to/tla2tools.jar 7 300 OUT_DIR
oracle/mutate.sh path/to/tla2tools.jar 7 300 OUT_DIR EXAMPLES/cases.tsv path/to/tlapm/library path/to/CommunityModules
```

`oracle/random.sh` writes random specifications with configurations, and records them with the values of their parts. `oracle/mutate.sh` only changes configurations, so the formulas are always the same ones. Here they are new: calls, LETs, instances and replacements inside each other. The same seed gives the same cases.

```sh
oracle/random.sh path/to/tla2tools.jar 7 1000 OUT_DIR
```

TLC refuses about a quarter of them. `oracle/RandomSpecs.java` avoids two things on purpose, because TLC differs there in ways that are known: an INSTANCE in a LET inside a WITH, and `TLCEval` of a number that depends on a state.

All three write `OUT_DIR/cases.tsv`, with the name, the module and the configuration of each case, and `OUT_DIR/bindings/NAME.bindings`. They need a folder that does not exist yet.

The scripts need a JDK 21. `JAVA` names the program when the right one is not on your `PATH`, and `JOBS` is the number of JVMs at a time.

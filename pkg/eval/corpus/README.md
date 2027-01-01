# Evaluator corpus

What TLC 1.8.0 answers for expressions, recorded from the jar that [`oracle/tlc.sh`](../oracle/tlc.sh) pins. `oracle/record.sh` writes every `.answers` and `.names` file here. Edit the modules, never the answers.

```sh
oracle/record.sh path/to/tla2tools.jar           # records again
oracle/record.sh --check path/to/tla2tools.jar   # fails if TLC says something else
```

## Modules

A module is part of the corpus when it has a `.cfg`. Every definition without parameters that the root module itself writes and whose name starts with `E` is a case. TLC evaluates the body of the definition in the only initial state, on a thread with registers for `TLCSet`. Before each case the random numbers start over from the seed 0. Registers keep what TLC stored at startup and in earlier cases, so a case may only read those that a definition sets at startup or that it sets itself.

A module with variables has `Init == /\ x = Value_x /\ y = Value_y`, so a test can build the state from the definitions named `Value_`. TLC normalizes the values of constant definitions, so the test has to normalize them too. A module without a `.cfg`, such as `InstanceTarget`, is only there for another one.

Initial and next states have their own corpus in [`actions`](../actions/README.md).

`Random.tla` and `RandomStandard.tla` come from `oracle/RandomExpressions.java`. The second one also uses the standard modules. The other modules are written by hand.

`coverage_tests.blood` checks that every operator of the standard modules has a case with a value and one with an error. In a case for the error of an operator, that operator is the outermost one. `1 \div 0` stands for an operand that fails, so such a case covers no operator but `\div`.

TLC evaluates and caches every constant definition when it starts, and a cached function remembers that it was built. A later message can show that. No case here depends on which other cases exist. Keep it that way: when a case needs a function that stays unevaluated, do not share it between cases that build it.

## Answers

Each line of `.answers` has the name of a case and its outcome, separated by tabs, in the order of the module. `%25`, `%09`, `%0A` and `%0D` stand for `%`, a tab, a line feed and a carriage return.

| Line | Meaning |
|---|---|
| `value TEXT` | The text that TLC prints for the value, before it breaks long lines |
| `error eval TEXT` | TLC throws an `EvalException` with this message |
| `error assert TEXT` | TLC fails in another way, mostly through `Assert.fail`, with this message |
| `cast OPERATOR` | An operator of `Naturals`, `Integers` or `Bags` got a value that is not an integer, and Java refuses the cast |
| `crash OPERATOR` | An operator met a null pointer, or an index out of bounds |
| `overflow` | The recursion does not end, and Java runs out of stack |

If a case prints something, with `PrintT` for example, `printed TEXT` comes after the outcome on the same line.

TLC puts a message about a Java method around an error that comes up in one of its operators in Java. `record.sh` removes it, and the line says `error assert`, whatever the error inside was.

An error can come from evaluating or from printing. `record.sh` refuses a case when TLC crashes in another way or prints a Java object or method, as it does for `UNION 1`.

## Names

`.names` holds every text of TLC's intern table, one on each line and in the order of its numbers, with the same escapes. Strings order by these numbers. `names_tests.blood` compares them with `intern_names`.

## Beyond the corpus

`oracle/compare.sh` checks the evaluator on new random expressions. It writes one module for each seed, asks TLC, and runs `corpus_tests.blood` on that folder through `SEIREI_EVAL_CORPUS`. The same seed always gives the same module.

```sh
oracle/compare.sh path/to/tla2tools.jar 1000 4 300   # seeds 1000 to 1003, 300 expressions each
```

`oracle/names.sh` compares the order of names for the models of `tlaplus/Examples`. It passes the list that it records to `names_tests.blood` in `SEIREI_EVAL_NAMES`.

```sh
oracle/names.sh path/to/tla2tools.jar path/to/Examples.tar.gz path/to/tlapm/library path/to/CommunityModules
```

The scripts need a JDK 21 and BLOOD v0.0.30. `JAVA` and `BLOOD` name the programs when the right ones are not on your `PATH`, and `JOBS` is the number of JVMs at a time.

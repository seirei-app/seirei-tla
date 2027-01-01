# eval

The evaluator of seirei-tla. It takes a specification that `sema` resolved and gives values of `value`, the initial states, and the next states of each action. Values, printed text, error messages, and the order of states with their duplicates are those of TLC 1.8.0.

```blood
let spec = sema.load("specs/Root.tla", [])?
let strings = value.Strings.new()
eval.intern_names(spec, [], mut strings)
let arena = value.Arena.new()
let program = eval.compile(spec, [], mut arena, strings)?
provide { eval.World.Live } {
    eval.prepare_search(program, mut arena, strings)
    if spec.find(spec.root, "Limit") is .Some(.Definition(id)) {
        let result = eval.evaluate(program, mut arena, .Definition(id), .None)?
        dbg(eval.print(program, mut arena, result, strings)?)
    }
}
```

1. `intern_names` numbers the strings in TLC's order, which decides what `CHOOSE` takes from a set of strings. Its second argument holds the model values and strings of the configuration file.
2. `compile` takes what the configuration gives the constants and the definitions, and gives a `Program`. A `Meaning` is a value, a definition, or a table for lines such as `f(1, 2) = 3`. A constant that a definition replaces is evaluated at every use, as in TLC. `compile` refuses a number above 2147483647 and a decimal number anywhere in the modules outside of the proofs, as TLC does before it starts. Any other mistake shows only when something evaluates it.
3. `prepare_search` evaluates every constant definition once, in TLC's order. Skip it only if TLC's exact answers do not matter: without it each arena evaluates a definition when it first needs one. Then strings that are new order differently, which `CHOOSE` can show, and a `PrintT` in a definition that nothing uses does not run. `prepare` differs in one point, see [States and actions](#states-and-actions).
4. `evaluate` gives the value of a definition or an assumption in a state. `Root.Definition` evaluates the body again, and `Root.Use` takes the value that `prepare_search` found. `evaluate_step` gives the value of an action in a step from one state to another.

A state is a tuple with a value for each variable of the root module, in the order of `spec.modules[spec.root].variables`. That includes the variables of extended modules, and no others. In particular, the shadows that `sema` makes for an `INSTANCE` are never part of it, and neither is the use that they belong to.

`extend` adds definitions to a `Program` that were not there when it was compiled. `model` uses it for the parts of a formula.

Workers share the `Program`, which does not change after that, and the table of strings must not change after `compile` either. Each worker needs a clone of the arena that `compile` got.

A result can be a filtered set or a function that is not built yet. Use `eval.print`, `eval.normalize` and `eval.equal` for those, because the ones of `value` have no evaluator.

## States and actions

```blood
eval.prepare_search(program, mut arena, strings)
let split = eval.actions(program, mut arena, next)?
let search = eval.initial_states(program, mut arena, [init])?
while search.next(program, mut arena)? is .Some(state) {
    for action in split {
        let steps = eval.next_states(program, mut arena, action, state)
        while steps.next(program, mut arena)? is .Some(successor) {
            eval.sort(program, mut arena, successor)?
            dbg(eval.print_state(program, mut arena, successor, strings)?)
        }
    }
}
```

- `actions` splits the next-state relation into actions with the names, parameters and places that TLC shows. The actions refer to the arena, so clone it for the workers after this call and not before.
- `initial_states` and `next_states` give a `Search`. Each call of `Search.next` gives one state, so an error comes after the states that TLC generates before it. After an error there are no more states. Only after `Error.Kind.Incomplete`, a state without a value for some variable, the search can go on. Several searches can take turns on one arena, but then it keeps their bindings until the end.
- The values of a new state are as the formula made them. `sort` puts sets and records in TLC's order, which decides how they are printed. `normalize` gives equal states the same value.
- `allow_composition` lets `A \cdot B` have a value. Without it, evaluating one fails with `NoComposition`. TLC wants a Java property for that.
- `refuse_constant` is for the definitions after `INIT` and `NEXT` in a configuration, which TLC does not take if they are constant.

`prepare_search` differs from `prepare` in one point. The command of TLC has no registers before its workers start, so a `TLCSet` in a constant definition fails there. The definition then runs each time that something uses it. The same goes for the arguments that `actions` evaluates to split a relation. Call `prepare` only to compare with `oracle/Record.java`, which has registers from the start.

`search.blood` explains how a search works. `ENABLED A` is another search inside of an evaluation. It ends with the first state.

## The world

An evaluation reaches outside through the service `World`. All workers share one.

| Operation | For |
|---|---|
| `print` | `Print` and `PrintT`. If it fails, so does the evaluation. |
| `seconds` | `JavaTime` |
| `number` | Strings that no source contains, such as the value of `"a" \o "b"`. Each new text gets a number, the same one for every worker. Strings order by it, after those of the sources. |
| `stop`, `is_stopped` | `TLCSet("exit", TRUE)`. Whoever evaluates has to ask. In `prepare` it stops nothing, as in TLC. |
| `has_registers` | Whether `TLCSet` has registers to store in. Only `prepare_search` and `actions` go without. |
| `fact` | `TLCGet("level")`, `TLCGet("distinct")` and the other names that TLC knows itself. Most are about a search for states, and [`check`](../check/README.md) has a layer that knows them. `World.Live` knows the duration, and the level where there is no state. A state carries what it is for `TLCGet`, a `Viewpoint`, into a `'`, an `ENABLED` and every value that captures it. |
| `read_file`, `has_file`, `write_file` | The operators that use files, such as `JsonDeserialize` and `CSVWrite` |
| `environment` | `IOEnv` |
| `run_program` | `IOExec` and the operators like it |
| `behavior`, `counterexample`, `knows_next_state` | `Trace`, `CounterExample` and `PickSuccessor` of `TLCExt`. Without a search there is no behavior, and a `CounterExample` has no states. |

`World.Live` prints to the standard output and reads the clock. It refuses everything from `read_file` on, and so does every layer that says nothing about them. Two layers on top of it add the rest:

```blood
let variables = std.sys.Env.vars()
provide { eval.World.Live, eval.World.Files(variables.clone()), eval.World.Programs(variables, allowed) } { .. }
```

`World.Files` reads and writes files. `World.Programs` starts programs, but only if `allowed` is true. A specification can come from anybody, so `seirei-tla` sets it only for the option `--allow-programs`. Without it these operators fail with `ProgramNotAllowed`. A layer that wraps another one has to pass all operations on.

`fact` gets a `Viewpoint`: whether the expression looks at no state, at the current one, or at the next one inside of `'`. The state of an initial predicate does not count, because the predicate still makes it. The answer is a `Fact`. `Undefined` fails like a register that nothing was stored in, and `Unsupported` with the error of that name. While `prepare`, `prepare_search` and `actions` run, only `"level"`, `"action"`, `"duration"` and `"revision"` reach the world. The others are undefined, because TLC has no checker yet at that time.

What belongs to one worker is in its arena: the registers of `TLCSet` and the random numbers of `RandomElement`. A clone starts with the same ones. So a `TLCSet` in an initial predicate counts for all workers, as in TLC. `TLCGet("all")` and `TLCGet("all:named")` list the registers of the arena, as TLC does with one worker. `Arena.seed_random` starts the random numbers over.

## Standard modules

`Naturals`, `Integers`, `Sequences`, `FiniteSets`, `Bags` and `TLC` are native where TLC has Java code. `native.blood` lists the operators. TLC goes by the names of the module and the operator, also when the module is a file of the user. `SubBag`, `Reals`, `RealTime` and `Toolbox` are evaluated from their text. So `1 / 2` fails, because `Real` cannot be enumerated.

`TLCEval(e)` keeps its value for good if `e` has the constant level and TLC has no name bound around it. Elsewhere it lists the elements of a set, or the values of a function, each time.

## Library modules

The bundled modules beyond the standard ones, such as `SequencesExt`, `Json` and `TLCExt`, have Java code in TLC for some operators. [The table of the library](../../docs/library.md) lists every operator as native, pure TLA+ or refused. TLC goes by the names of the module and the operator here too.

`native.blood` finds the code for a name. The operators are in groups, and each file has a table with its names:

| File | Operators |
|---|---|
| `collections.blood`, `graphs.blood`, `transfer.blood`, `checking.blood` | They take values. |
| `applying.blood` | They apply the operators that they get, such as a fold. Each is a small state machine, so a fold does not take more of the stack for a longer sequence. |
| `attempt.blood` | Java answers for some operands, and the text of the definition for the others. |
| `special.blood` | They decide which of their operands are evaluated. |

Each entry also has the shape of the parameters, so that an operator of the user with the same name does not get code that does not fit it. See [Modules of the user](library/README.md#modules-of-the-user). An operator that TLC has in Java must be in a table, also if it is refused: without an entry its text counts, and that of `CSVWrite` is only `TRUE`.

## When something is evaluated

- An argument or a definition of a `LET` gets its value when something needs it, and at most once in the same states. What is remembered knows the states that it depends on, so `p` and `p'` can differ. An argument that fails is no error if nothing needs it.
- An argument that is an action is looked into like the action itself, unless its value is known already in the same states. This decides how often a state comes, as in TLC.
- If a module prints, uses a register, picks a random element or asks for the time, it shows how often an expression is evaluated. Then a value is used again only where TLC does so: in states with the same values, and never inside `'`. `Program.has_effects` decides this for all modules together. Without effects, more values are used again, which nobody can tell.
- Once every variable has a value, the rest of a formula is only evaluated. So a disjunction there gives one state and not two.
- A constant definition is evaluated once in each arena and then sorted, so a record in it prints its fields in order. A failure is not remembered.
- `[x \in S |-> e][a]` evaluates `e` only for `a`. That also holds for a function that comes from a `LET`, a parameter or an `IF`.
- A recursive function, and one whose domain is not an explicit set or an interval, stays without values until something needs all of them.

## Errors

`Error.kind` is typed and holds the values involved. `Error.place` is the expression that the message names. `Error.calls` lists the operators and functions that were being applied, innermost first. It stops at `MAX_CALLS`, and `omitted` counts the rest. `message` gives TLC's text.

`Error.phase` tells if the error ended a search for states. `Error.exit_status` is the status with which TLC ends. After an error in a next-state relation that is 14 for `Assert`, 255 for the other errors that `Error.undecided` tells, and 75 for the rest. An incomplete state has 255 if it is an initial one, and 75 if not.

`Error.undecided` tells what TLC throws as an `EvalException`, which a membership test in a filtered set reports in its own words.

## What is missing

Nothing is skipped. Each of these fails with `Error.Kind.Unsupported` when something evaluates it, and the error names the construct:

| Construct | Issue |
|---|---|
| Operators of other modules that TLC runs in Java, such as `NodesOfDirectedMultiGraph` of `SVG`. `listed` in `native.blood` names them. | None yet |
| `TLCGet("revision")`, which describes a build of TLC, and every other name that `World.fact` does not support | None |
| `TLCSet("pause", TRUE)`, and `TLCGet` and `TLCSet` of a Java property, such as `"-Dname"` | None |
| `Tail`, `SubSeq`, `ReplaceAllSubSeqs` or `LongestCommonPrefix` of strings where it cuts a character beyond `U+FFFF` in half | None |

The other operators of those modules are evaluated from their text. Temporal formulas fail with TLC's own message. [`model`](../model/README.md) binds a configuration file. A constant that gets no `Meaning` is `Undefined`.

## Differences from TLC

| Case | TLC | Here |
|---|---|---|
| `1 + "a"`, and the other operators on integers that do not check their operands | A message about a Java class cast | `NotAnInteger`, with the operator, the operand and the place |
| Recursion without end | A Java stack overflow | `TooDeep` |
| Recursion deeper than about 1,000 to 3,000 levels, depending on the Java stack | A Java stack overflow | An answer, up to the limits below |
| An error inside an operator that TLC has in Java | The message, inside one about a Java method | The message alone. `Error.wrapped` tells when this came from `TLCEval` or `TLCGet`. |
| `<<"a">> (-) <<1>>`, `CopiesIn(1, 5)`, and the other operators of `Bags` that do not check their operands | A message about a Java class cast or a null pointer | `NotABag`, with the operator and the operand |
| `RandomElement` of an empty set | An index out of bounds, or a null pointer that fails later | `NothingToPick` |
| `<<1>> (-) <<-2147483647>>`, where the second one is no bag | The difference of the counts wraps around | An overflow error |
| `SelectSeq(s, ~)`, `SortSeq(s, =)`, `SelectSeq(s, TLCEval)`: an operator of the language, `TLCEval` or `TLCGet` as the operator to apply | A null pointer or another crash | An answer |
| `BagOfAll(LAMBDA x : 1, b)`, where the text of the operator is only a number or a string | It says that this is no operator | An answer |
| `SelectSeq(s, Len)`, where the operator gives no boolean and is one that TLC has in Java | The message shows the Java method | The message shows `<Operator Len>` |
| `TLCEval` of a random or a changing value, such as `TLCEval(RandomElement(S))`, with several workers | All workers share the first value | Each arena keeps its own, unless `prepare` evaluated it |
| The order of two strings that no source contains, if TLC uses one of them itself, such as `"ex" \o "it"` | By the first use in TLC | By the first use in the specification |
| A definition that reads a variable only inside a `LAMBDA`, such as `Op(LAMBDA a : a + x)` | Takes it for a constant. If its value is a function that reads `x` later, that fails because `x` has no value. | It has its value in each state |
| An operator argument that recursion passes on, as in `R(Op(_), n) == IF n = 0 THEN Op(0) ELSE R(LAMBDA z : z + n, n - 1)` | `n` in the `LAMBDA` is the `n` of the place where `Op` is applied. `R(Id, 3)` is 0. | `n` is the one where the `LAMBDA` is written, as TLA+ defines it. `R(Id, 3)` is 1. |
| A warning, for example for an `EXCEPT` outside the domain, or for an `UNCHANGED` variable that has changed | Printed | Nothing |
| `ENABLED` and `\cdot` in the text of an instantiated module | They bind the variables that replace those of the module. With `u <- x, v <- x`, `ENABLED (u' = 1 /\ v' = 2)` can be false. | They bind the variables of the module, as TLA+ defines it. Here it is true. |
| `A \cdot B` with conjuncts around it | They also have to hold in the step of `A`, and the state between `A` and `B` starts with the variables that have a value already. `UNCHANGED S /\ ((x' = 1 /\ S' = {}) \cdot x' = 2)` has no next state. | They are about the first and the last state only. That example has a next state, where `x` is 2. |
| A variable that `A` does not assign in `A \cdot B` | It has the value that an earlier conjunct gives it. In `y' = 7 /\ ((x' = 2) \cdot (x' = y))`, `y` is 7 in the state between. | It can have any value, so reading it in `B` is an error |
| `UNCHANGED (label :: <<x, y>>)`, or `UNCHANGED Op!1` where the path selects such a tuple | Fails, because `x` has no value in the next state | Assigns `x` and `y` |
| A variable without a value that is a whole conjunct of `Init`, as `x` in `x /\ y = 1` | `TLC expected a boolean expression`, with the place of its declaration | `Undefined`, with the place of `x` |
| The next-state relation is only a variable, as in `Next == b` | A Java class cast | One action |
| An operator that TLC has in Java as the parameter of an action | `<Java Method: ...>` | `<Operator +>` |
| An expression with an effect that replaces a constant or a variable of an instance, as in `INSTANCE M WITH c <- RandomElement(S)` | A value in `M` that reads `c` twice evaluates it once | It is evaluated at each place that reads `c` |
| A definition with an effect that an operator of the same instance uses, as `P == PrintT(c)` and `Q == P /\ P` with `INSTANCE M WITH c <- 1` | `I!Q` evaluates `P` each time | `I!P` has no variables, so its value is found once and used again. The values are the same. |
| The order of variables in a printed state | That of a Java hash table | That of the root module |

Without `prepare`, a message can differ too. An argument outside of the domain of a constant function reads `In applying the function` while that function is not built, and `Attempted to apply function` once it is. TLC builds such functions before it starts, and here that depends on what the arena evaluated before.

## Limits

| Constant | Limit | What counts |
|---|---|---|
| `MAX_FRAMES` | 400,000 | Expressions, calls and functions inside each other. A recursive operator such as `F(n) == IF n = 0 THEN 0 ELSE 1 + F(n - 1)` can go about 200,000 levels deep. |
| `value.STACK_BUDGET` | 6 MiB | Lazy values whose evaluation leads to each other, values inside values, `ENABLED` and `\cdot` inside each other, and definitions inside each other that `actions` splits. A filtered set whose condition asks another one can go about 530 levels deep, and an `ENABLED` 370. |
| `value.MAX_FUNCTION_SIZE` | 16,777,216 | Elements of the domain of a function that gets built, of an interval that `TLCEval` or `SetToBag` lists, of `Permutations(S)`, and of `SimplePath(G)` |
| `value.DEFAULT_MAX_SET_SIZE` | 1,000,000 | Elements of a set that gets listed, as in TLC |

Beyond the first two an evaluation fails with `TooDeep`, in every build and on every thread. Only `actions` goes on, and takes what is too deep as one action. The evaluator and the search keep their own stacks, and do not call themselves for a part of a formula. Only a lazy value that asks for its elements, an `ENABLED` and a `\cdot` start another evaluation inside the first.

`SEARCH_COST`, `SPLIT_COST` and `STANDARD_COST` are what one level of `ENABLED` or `\cdot`, of `actions`, and of an operator of a standard module takes of the stack. To measure them, dev builds for arm64 and x86-64 ran recursions without end through each way that leads from one of these to the next, with a smaller and smaller stack. The worst took 5.4 MiB and 5.6 MiB until it ended with `TooDeep`. A way through an `INSTANCE` takes as much as the same one without it. Measure again after a change to `nested.blood`, `search.blood`, `goals.blood`, `actions.blood` or a file with standard operators.

## Tests

`blood test` needs nothing but this repository. `corpus_tests.blood` replays what TLC answered for the modules in [`corpus`](corpus/README.md), and `actions_tests.blood` the actions and states that it generated for those in [`actions`](actions/README.md). The other tests are written by hand:

| File | What it checks |
|---|---|
| `constructs_tests.blood` | Every construct that has a value, and `CHOOSE` over every kind of set |
| `errors_tests.blood` | Every kind of error, its place and its calls |
| `delay_tests.blood` | What is evaluated, when, and how often |
| `coverage_tests.blood` | Every operator of the nine standard modules has a value and an error in the corpus, or a reason why TLC has none |
| `agreement_tests.blood` | The native operators against the text of the standard modules, on generated operands |
| `collections_tests.blood` | Recursion without end through the operators on sequences, sets and functions, and answers where TLC has none |
| `transfer_tests.blood` | Values of every kind as JSON, the bytes of `IOSerialize`, broken files, and that no specification starts a program unless it may |
| `world_tests.blood` | Output, strings made by several workers, registers, and operators of the language as arguments |
| `graph_differences_tests.blood` | Where the operators on graphs, numbers and drawings differ from TLC on purpose |
| `shapes_tests.blood` | Operators of the user with the name of one in a table of `native.blood`, but other parameters |
| `given_tests.blood` | What a configuration gives the names, and definitions that are added later |
| `recursion_tests.blood` | Recursion without end and deep values, on the main thread and on a worker |
| `fuzz_tests.blood` | Random expressions end with a value or a message |
| `steps_tests.blood` | Actions in a given step, and what is remembered from one state to the other |
| `search_tests.blood` | What a search takes back, where its errors come, their calls, its depth, and `\cdot` |
| `instances_tests.blood` | `ENABLED` and `\cdot` in the text of an instantiated module |
| `enabled_fuzz_tests.blood` | For random actions, a search finds the states that satisfy the action, and `ENABLED` says whether there is one. The same for `\cdot`. In an instance, both have the value that they have in the module itself. |
| `uses_fuzz_tests.blood` | Random uses of instances inside of each other have the values, the steps and the next states of a module that the test expands, where each use has variables of its own |

To compare more random expressions and actions with TLC, with a Java 21 JDK and the pinned jar:

```sh
oracle/compare.sh path/to/tla2tools.jar FIRST_SEED [MODULES] [EXPRESSIONS]
oracle/compare_actions.sh path/to/tla2tools.jar FIRST_SEED [MODULES]
blood test fuzz_tests.blood enabled_fuzz_tests.blood uses_fuzz_tests.blood agreement_tests.blood --seeds 1000:200
```

Parts of this package are ported from [tlaplus](https://github.com/tlaplus/tlaplus) under the MIT license. See [THIRD-PARTY-NOTICES.md](../../THIRD-PARTY-NOTICES.md) and the notice in each file.

# temporal

Finds a behaviour of a labelled graph that violates a temporal formula. It knows nothing about TLA+ values. The caller numbers its state and action predicates and says where each one is true.

```blood
let done = temporal.StatePredicate { id: 0 }
let ready = temporal.StatePredicate { id: 1 }
let finish = temporal.ActionPredicate { id: 0 }

let graph = temporal.Graph.new(2, 1)
let start = graph.add_state([ready])
let end = graph.add_state([done])
graph.add_initial(start)
graph.add_step(start, end, [finish])

let formulas = temporal.Formulas.new()
let is_done = formulas.state(done)
let finishes = formulas.eventually(is_done)
let fair = formulas.weak_fair(ready, finish)
let property = formulas.implies(fair, finishes)

assert temporal.find_violation(graph, formulas, property) is .None
assert temporal.find_violation(graph, formulas, finishes) is .Some(_)
```

The second search returns a `Lasso`: a `stem` that runs once and a `cycle` that repeats forever. Here the stem is empty and the cycle is one stuttering position in `start`.

## Semantics

- A behaviour is an infinite path from an initial state. Every state has an implicit stuttering step to itself.
- A state predicate looks at the current state. An action predicate looks at the current step and means `<<A>>_v`, so it is false on the stuttering step. Write `[A]_v` as `not(action(b))`, where `b` stands for `<<~A>>_v`.
- `always` and `eventually` include the present. Formulas nest freely.
- `weak_fair(e, a)` is `[]<>(~e \/ a)`, and `strong_fair(e, a)` is `<>[]~e \/ []<>a`. The caller labels the states where `e`, which is `ENABLED <<A>>_v`, is true. The graph does not derive it.
- `all([])` is true and `any([])` is false.
- A predicate that the graph does not declare traps. It never reads as false.

## Cost

The search visits pairs of a state and a node of an automaton for the negated formula. That automaton can grow exponentially with the formula, and nothing limits it. Fairness does not make it grow when it is a premise of the whole formula, as in `implies(all([fair, ...]), property)`.

The lasso is not always the shortest one, but its cycle does not repeat itself and its stem does not end in a part of the cycle.

## Checks

Run these from the repository root with BLOOD v0.0.29.

```sh
blood check
blood lint
blood test pkg/temporal
```

The tests replay every lasso with an evaluator of their own. They also compare 10,000 random problems with a brute force that tries every lasso of up to 6 positions. To try other problems, pass more seeds:

```sh
blood test pkg/temporal/agreement_tests.blood --seeds 100:50 --release
```

No test covers the trap for an undeclared predicate, because `std.test.expect_trap` needs the FFI capability and this package has none.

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
- When no behaviour meets the fairness conditions, every property holds. TLC differs here. It checks `P`, `[]P` and `[][A]_v` without fairness, so it can report a violation that only an unfair behaviour reaches. To match TLC, check those parts on the states and steps instead.
- A predicate that the graph does not declare traps. It never reads as false.

## Cost

The search visits pairs of a state and a node of an automaton for the negated formula. That automaton can grow exponentially with the formula, and nothing limits it. Fairness does not make it grow when it is a premise of the whole formula, as in `implies(all([fair, ...]), property)`.

The lasso is not always the shortest one, but its cycle does not repeat itself and its stem does not end in a part of the cycle.

## How it works

1. **Split.** The search looks for a behaviour that satisfies the negated formula. Fairness conditions that must hold as whole conjuncts leave the formula here. The rest goes to negation normal form.
2. **Tableau.** A node is a sorted set of terms that must all hold from the present on. An edge has a guard for the current state and step, the next node, and the `<>` terms that it postpones. A run is accepted when no `<>` term is postponed forever.
3. **Product.** Breadth-first search pairs graph states with tableau nodes.
4. **Fair cycle.** Tarjan's algorithm splits the product into components. A component is fair when its edges fulfil every postponed `<>` term and every fairness condition.

Two reductions keep the tableau small, and each needs an argument:

- **`f` is dropped from a node that also has `[]f`.** Expanding `[]f` makes `f` true anyway.
- **An edge is dropped when another edge of the node asks for a subset of its guard, next terms, and postponed terms.** At each position, a behaviour can take the edge that postpones only the `<>` terms that are still false there. The smaller edge is satisfied too, postpones no more, and leads to a node that the rest of the behaviour satisfies. So a term that comes true is never postponed forever.

If a component never takes an action that strong fairness needs, a fair cycle in it can only avoid every state where that action is enabled. The search removes those states and splits what is left. If any other goal is unmet, no smaller part can meet it, so the search drops the component.

No pass recurses. A formula always has a larger index than its parts, so the passes over formulas are loops over the indices. New code must keep that order.

## Checks

Run these from the repository root with BLOOD v0.0.30.

```sh
blood check
blood lint
blood test pkg/temporal
```

The tests replay every lasso with an evaluator of their own. They also compare 10,000 random problems with a brute force that tries every lasso of up to 6 positions. To try other problems, pass more seeds:

```sh
blood test pkg/temporal/agreement_tests.blood --seeds 100:50 --release
```

`oracle/compare.sh` writes 1,000 random TLA+ modules with our verdict on each, runs TLC 1.8.0 on them, and fails on any difference. It needs a JDK 21 and the `tla2tools.jar` built from `tlaplus/tlaplus` at `7695719`. `BLOOD` and `JAVA` name the two programs when the right ones are not on your `PATH`. A plain `blood test` does not include this comparison.

```sh
pkg/temporal/oracle/compare.sh path/to/tla2tools.jar
```

No test covers the trap for an undeclared predicate, because `std.test.expect_trap` needs the FFI capability and this package has none.

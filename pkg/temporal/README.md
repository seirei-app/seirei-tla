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

assert temporal.find_violation(graph, formulas, property)? is .None
let found = temporal.find_violation(graph, formulas, finishes)?
assert found is .Some(_)
```

The second search returns a `Lasso`: a `stem` that runs once and a `cycle` that repeats forever. Here the stem is empty and the cycle is one stuttering position in `start`.

`find_violation` is the short way for one search with the default limits. A caller that searches a graph while it grows makes the automaton once:

```blood
let automaton = temporal.Automaton.new(formulas, property, temporal.Limits.DEFAULT)?
let now = automaton.find(graph)?
```

`holds(graph, formulas, formula, lasso)` judges one lasso. It evaluates the formula position by position and shares nothing with the automaton, so a caller can use it to check a lasso before it reports one.

## Finite beginnings

Some violations need no cycle. Once `x` is 2, no continuation satisfies `[](x # 2)`. `automaton.prefixes()` gives a search that finds such a beginning while the graph grows:

```blood
if automaton.prefixes() is .Some(prefixes) {
    prefixes.add_initial(0)
    let first = prefixes.explore(0, [ready], [1])
    let second = prefixes.explore(1, [done], [])
}
```

- Add the initial states first. Then explore each state once, in any order.
- `explore` answers with a shortest beginning among the explored states as soon as there is one.
- It looks only at states. A violation that an action predicate decides is left to `find`, also when another part of the formula needs no step.
- There is no such search when only a whole behaviour or a step can violate the formula, or when it has a premise such as fairness that only a cycle decides. Then `prefixes` is `.None`.
- It finds only a beginning that shows the violation by itself. `<>p /\ []~p` is false in every behaviour, but each half needs the whole behaviour, so `explore` never answers for it. `find` does.
- `.None` from `explore` never means that the formula holds. Only `find` says that.

## Semantics

- A behaviour is an infinite path from an initial state. Every state has an implicit stuttering step to itself.
- A state predicate looks at the current state. An action predicate looks at the current step and means `<<A>>_v`, so it is false on the stuttering step. Write `[A]_v` as `not(action(b))`, where `b` stands for `<<~A>>_v`.
- `always` and `eventually` include the present. Formulas nest freely.
- `weak_fair(e, a)` is `[]<>(~e \/ a)`, and `strong_fair(e, a)` is `<>[]~e \/ []<>a`. The caller labels the states where `e`, which is `ENABLED <<A>>_v`, is true. The graph does not derive it.
- `all([])` is true and `any([])` is false.
- When no behaviour meets the fairness conditions, every property holds. TLC differs here. It checks `P`, `[]P` and `[][A]_v` without fairness, so it can report a violation that only an unfair behaviour reaches. To match TLC, check those parts on the states and steps instead.
- A predicate that the graph does not declare traps. It never reads as false.

## Cost and limits

The search visits pairs of a state and a node of an automaton for the negated formula. That automaton can grow exponentially with the formula. Fairness and `[]<>p` do not make it grow when they are premises of the whole formula, as in `implies(all([fair, ...]), property)`, and neither do `<>[]p` there and a property that is a disjunction of `<>[]p`. That needs a `p` that is a predicate or its negation for `[]<>p`, and any `p` for `<>[]p`.

`Limits` bounds both parts. A search that needs more fails with `TooLarge`, which names the part and the limit. It never answers from an incomplete search. The limits count work and not time, so the same search fails or succeeds on every computer.

| Limit | Counts | Default | What the default allows |
|---|---|---|---|
| `tableau` | Terms expanded, compared and stored for the automaton. A stored term counts 32 times. | 1,000,000,000 | Every formula that we tried failed within 1.6 seconds and 0.8 GB. |
| `product` | Edges that one `find` tries | 100,000,000 | A graph of 5 million states and 50 million steps failed after 10 seconds and 2.3 GB, with the graph. |

A conjunction of eight `<>p` or of six `p ~> q` on the left of `=>` fits. Seven `p ~> q` do not. On the right of `=>` the same conjunctions stay small, because their negation is a disjunction.

The search for finite beginnings has no failure to report. After `product` edges it gives up and answers `.None` from then on. `find` still decides.

With a million states, 5 million steps, weak fairness and `[]<>p`, the product has 2 million nodes and 18 million edges. `find` takes 2.7 seconds (median of 5 runs, 2.6 to 3.5) and the process peaks at 455 MB, which includes the graph. All of these are release builds on a shared 10-core Linux computer.

A graph has fewer than 2^32 states and 2^32 steps.

The lasso is not always the shortest one, but its cycle does not repeat itself and its stem does not end in a part of the cycle.

## How it works

1. **Split.** The search looks for a behaviour that satisfies the negated formula. Fairness conditions and `[]<>p` with a literal `p` leave the formula here if they must hold as whole conjuncts, and all conjuncts `<>[]p`, `<>[]q` become one `<>[](p /\ q)`. The rest goes to negation normal form, where `[][]f` is `[]f`, `<><>f` is `<>f`, `<>[]<>f` is `[]<>f` and `[]<>[]f` is `<>[]f`. So nested signs cost nothing.
2. **Tableau.** A node is a sorted set of terms that must all hold from the present on. An edge has a guard for the current state and step, the next node, and the `<>` terms that it postpones. A run is accepted when no `<>` term is postponed forever.
3. **Product.** Breadth-first search pairs graph states with tableau nodes. An edge takes 12 bytes, because it stores no source: the edges of a node lie together, so a binary search finds it.
4. **Fair cycle.** Tarjan's algorithm splits the product into components. A component is fair when its edges fulfil every postponed `<>` term and every condition that left the formula in the first step.

Two reductions keep the tableau small, and each needs an argument:

- **`f` is dropped from a node that also has `[]f`.** Expanding `[]f` makes `f` true anyway.
- **An edge is dropped when another edge of the node asks for a subset of its guard, next terms, and postponed terms.** At each position, a behaviour can take the edge that postpones only the `<>` terms that are still false there. The smaller edge is satisfied too, postpones no more, and leads to a node that the rest of the behaviour satisfies. So a term that comes true is never postponed forever.

If a component never takes an action that strong fairness needs, a fair cycle in it can only avoid every state where that action is enabled. The search removes those states and splits what is left. If any other goal is unmet, no smaller part can meet it, so the search drops the component.

A finite beginning decides the violation when it leads to the empty node, where nothing is left to satisfy. `Prefixes` follows only the guards on states. When a state is explored, it continues from every node that already waits there, so the order does not matter. It can leave out the stuttering steps: an edge of the tableau takes everything that one state can satisfy, so a repeated state never helps.

No pass recurses. A formula always has a larger index than its parts, so the passes over formulas are loops over the indices. New code must keep that order.

## Checks

Run these from the repository root with BLOOD v0.0.30.

```sh
blood check
blood lint
blood test pkg/temporal
```

The tests replay every lasso with an evaluator of their own, and compare `holds` with it on 16,000 random lassos. They compare 10,000 random problems with a brute force that tries every lasso of up to 6 positions, and search 2,000 more with one automaton while the graph grows. They explore 20,000 random graphs in random order and compare every answer of `Prefixes` with a brute force over beginnings of up to 6 states. To try other problems, pass more seeds:

```sh
blood test pkg/temporal/agreement_tests.blood --seeds 100:50 --release
```

`oracle/compare.sh` writes 1,000 random TLA+ modules with our verdict on each, runs TLC 1.8.0 on them, and fails on any difference. It needs a JDK 21 and the `tla2tools.jar` built from `tlaplus/tlaplus` at `7695719`. `BLOOD` and `JAVA` name the two programs when the right ones are not on your `PATH`. A plain `blood test` does not include this comparison.

```sh
pkg/temporal/oracle/compare.sh path/to/tla2tools.jar
```

No test covers the trap for an undeclared predicate, because `std.test.expect_trap` needs the FFI capability and this package has none.

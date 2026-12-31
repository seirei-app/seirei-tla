# Empirical research

This page is the log of experiments and benchmarks for `seirei-tla`. It defines the entry format, sets out the baseline plan, and holds the entries. An entry must let another person repeat the experiment and get the same answer.

## Entry format

Add new entries at the top of [the log](#log). Every entry has a dated heading that states the finding, followed by these four parts:

| Part | Contents |
|---|---|
| **Method** | The question, the exact commands, the model and its commit, the number of runs, and what the timer includes |
| **Environment** | CPU, core count, memory, operating system, and the versions of BLOOD, Java, TLC, and `seirei-tla` that took part |
| **Numbers** | Each result with its unit, run count, median, and range, plus the number of failed runs |
| **Explanation** | What limits the result, what else the number could be measuring, and what we decided |

Copy this template:

```markdown
### YYYY-MM-DD: The finding in one sentence

**Method.** Question, commands, model and commit, run count, timer boundaries.

**Environment.** CPU, cores, memory, OS, tool versions, JVM flags.

**Numbers.** Table of results: median, range, runs, failures.

**Explanation.** Limiting factor, alternatives ruled out, decision.
```

### Rules for performance entries

- Run each side at least five times and alternate the sides.
- Report the median and the range. If the gap is smaller than the spread between runs, report "no measurable difference".
- Compare speed only when both tools return the same state count and the same violation. A fast wrong answer is a bug.
- Use a release build of `seirei-tla`. Record the heap size, the garbage collector, and the worker count for TLC.
- Support the explanation with a profile or a counter. If you do not know the cause, write "unexplained".
- Keep entries that show no improvement. They stop someone from repeating the work.

## Baseline plan

The baseline describes TLC alone, before `seirei-tla` has an engine to compare. It answers one question: where does the time go when a person runs TLC?

### What to measure

Split the wall-clock time of each run into these phases:

| Phase | How to measure it |
|---|---|
| JVM startup | The `Create VM` line from `java -Xlog:startuptime` |
| TLC startup | From the end of JVM startup to the first `Parsing file` line |
| Parsing and semantic analysis | From the first `Parsing file` line to the `Starting...` line |
| State exploration | From the `Starting...` line to the `Model checking completed` line, or to the first `Error:` line |
| Shutdown | From the end of state exploration to process exit |

TLC prints its own times in whole seconds. That is too coarse for small models, so timestamp each output line as it arrives. Time the whole process separately, without logging, to confirm that the phases add up to what a user waits for.

The JVM also compiles code while TLC runs, so state exploration on a short run includes warmup. Measure models of different sizes to separate that fixed cost from the cost per state.

### Which models

Choose public models from `tlaplus/Examples` at one pinned commit:

- A model that finishes in about a second, where startup should dominate.
- A model that runs for about a minute.
- A model that runs for several minutes, where state exploration should dominate.
- At least one model with a violation.

### Steps

1. Pin the TLC release, the Java 21 build, and the `tlaplus/Examples` commit.
2. Record the verdict and the distinct-state count for each model.
3. Run each model at least five times with one worker, and record every phase.
4. Repeat with one worker per core for the models that have no violation.
5. Profile the longest model to find what limits state exploration.
6. Add one log entry per model.

## Log

### 2026-12-31: TLC worker count changes the state count on a violation

**Method.** Does TLC's distinct-state count depend on the number of workers? We ran `specifications/DieHard/DieHard.tla` from `tlaplus/Examples` at commit `edebd2a` with 1, 4, and 8 workers, five times each. The published `DieHard.cfg` checks `NotSolved`, which the model violates. `Ok.cfg` is our copy without `NotSolved`, so TLC explores every state. We compared counts and did not measure time.

```sh
java -XX:+UseParallelGC -cp tla2tools.jar tlc2.TLC -workers N -noGenerateSpecTE -config DieHard.cfg DieHard.tla
```

`Ok.cfg` contains:

```text
SPECIFICATION Spec
INVARIANT TypeOK
```

**Environment.** AMD EPYC 9354P with 8 cores available, 31 GiB of memory, Linux 7.3.11, Temurin 21.0.13.1, TLC `v1.8.0`.

**Numbers.** Every run in a row gave the same result. No run failed to complete.

| Config | Workers | Runs | Verdict | Distinct states |
|---|---|---|---|---|
| `DieHard.cfg` | 1 | 5 | `NotSolved` violated | 14 |
| `DieHard.cfg` | 4 | 5 | `NotSolved` violated | 16 |
| `DieHard.cfg` | 8 | 5 | `NotSolved` violated | 16 |
| `Ok.cfg` | 1, 4, 8 | 5 each | No error | 16 |

**Explanation.** The model has 16 reachable states. TLC stops when it finds a violation. With one worker it stopped after 14 states. With more workers, the other workers probably reached the last two states before the run ended. We inferred that from the counts and did not trace it. The count for a complete exploration did not change. We therefore compare violating models with `-workers 1`.

# Project goals

`seirei-tla` is a TLA+ model checker written in [BLOOD](https://github.com/anomalyco/blood). It is meant to replace TLC, the Java model checker in [`tlaplus/tlaplus`](https://github.com/tlaplus/tlaplus).

This page lists the scope and the constraints. [Design principles](design-principles.md) explains the reasoning behind them.

## Scope

- **Coverage.** The target is 100% of TLA+. A subset is a milestone, not the goal.
- **Independence.** `seirei-tla` is completely independent of Seirei Pass. Neither project depends on the other, and no feature here exists to serve Seirei Pass.
- **Engines.** There is one engine, written in BLOOD. Lean 4 may become a second engine later, not now. Do not add abstractions to prepare for it.

## TLC is the correctness oracle

Differential testing runs `seirei-tla` and TLC on the same model and compares the results. TLC runs on Java 21. The models are public, for example those in [`tlaplus/Examples`](https://github.com/tlaplus/Examples).

A model passes when both of these are identical:

- The number of distinct states.
- The violation: its kind, and the name of the violated property when TLC reports one. A model with no violation must have none in either tool.

Any difference is a failure.

### Conditions for a valid comparison

- Run TLC with `-workers 1` when the model has a violation. TLC stops at the first violation, and the number of states it has found by then depends on the worker count. [The first research entry](empirical-research.md#2026-12-31-tlc-worker-count-changes-the-state-count-on-a-violation) shows this on `DieHard`.
- Pin the TLC release and the `tlaplus/Examples` commit, and record both.
- Get the expected values by running TLC. In `tlaplus/Examples`, `manifest.json` lists the expected result of each model, but `distinctStates` is optional.

### Where the oracle stops

TLC does not check every TLA+ formula. For example, it rejects the temporal quantifier `\EE`. TLC cannot confirm our answer for those constructs, so each one needs its own evidence before we claim to support it.

## Performance

Measure where the time goes before you try to reduce it. JVM startup is part of the time a TLC user waits, so report it as its own number. Do not hide it inside a total, and do not present it as slow model checking.

[Empirical research](empirical-research.md) defines the log format and the baseline plan.

## BLOOD

- Always target the latest BLOOD release. It is currently [`v0.0.29`](https://github.com/anomalyco/blood/releases/tag/v0.0.29).
- When a new release comes out, move to it. Do not support older releases.
- Never open a pull request or an issue on the BLOOD repository.

## License and naming

`seirei-tla` is [MIT-licensed](../LICENSE). TLC is also MIT-licensed, so you may port its algorithms and ideas. When you port code from TLC, keep its copyright and license notices.

Never name this tool "TLC" or "official TLA+". You may say that it aims to replace TLC, or that it is compared with TLC.

## How changes land

- The repository has no GitHub Actions. Checks run locally.
- Every code PR shows the behavior running on `main` and on the branch. [Design principles](design-principles.md#checks-run-locally-and-every-code-pr-shows-its-behavior) lists what to include.

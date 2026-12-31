# seirei-tla

A TLA+ model checker written in [BLOOD](https://github.com/anomalyco/blood). It aims to cover 100% of TLA+ and to replace [TLC](https://github.com/tlaplus/tlaplus), the Java model checker.

There is no engine yet. This repository holds the principles, goals, and measurement plan that the code will follow.

## Requirements

`seirei-tla` targets the latest BLOOD release, currently [`v0.0.29`](https://github.com/anomalyco/blood/releases/tag/v0.0.29).

## Documentation

- [Design principles](docs/design-principles.md) explains how we work: checks over prose, correctness before speed, and evidence in every code PR.
- [Project goals](docs/project-goals.md) lists the scope, the constraints, and how we test against TLC.
- [Empirical research](docs/empirical-research.md) defines the benchmark log format and the baseline plan, and holds the log.

## License

[MIT](LICENSE). `seirei-tla` is an independent project. It is not TLC and is not an official TLA+ tool.

# seirei-tla

A TLA+ model checker written in [BLOOD](https://github.com/anomalyco/blood). It aims to cover 100% of TLA+ and to replace [TLC](https://github.com/tlaplus/tlaplus), the Java model checker.

It checks the safety of a model. It explores the states breadth-first with one worker, and checks the assumptions, the invariants, the action properties `[][A]_v` and the postconditions, and that there is no deadlock:

```sh
blood run --release seirei_tla.main -- check -I path/to/library --config path/to/Model.cfg path/to/Spec.tla
```

It gives the counts, the behavior and the exit status of TLC: 0 if nothing is wrong, 10 for an assumption or a postcondition, 11 for a deadlock, 12 for an invariant, 13 for an action property, and 14 for an `Assert` in the next-state relation. [`pkg/check`](pkg/check/README.md) has the other statuses and every difference. A model with a temporal property, `SYMMETRY`, `VIEW`, `_PERIODIC` or `_POSSIBLE` is refused with 255 and a message that names the construct.

| Option | Effect |
|---|---|
| `--config FILE` | The configuration. Without it, the `.cfg` file next to the module. |
| `-I FOLDER` | Another folder with modules. The variable `TLA_LIBRARY` can hold more, separated by colons. |
| `--deadlock` | Turns the check for deadlocks off |
| `--continue` | Goes on after a violation. The status still tells of the first one. |
| `--difftrace` | Shows only what changed in each state of a behavior |
| `--verify-trace` | Evaluates the specification on each behavior that was found, and fails with 255 if it does not allow one |
| `--seed N`, `--fp N` | Where `RandomElement` starts, and the polynomial for the fingerprints. Both are 0 if you do not give them. |
| `--allow-programs` | Lets the specification start programs, with `IOExec` and the operators like it. Without it they fail. Only use it for a specification that you trust. |
| `--metadir FOLDER` | Where states go that do not fit in memory |
| `--tool` | Writes the messages of TLC's `-tool` mode, for programs that read those |

`check` also takes the spelling of TLC with one dash, such as `-deadlock`, so [`oracle`](apps/oracle/README.md) can compare it:

```sh
blood build seirei_tla.main -o seirei-tla
blood run oracle.main -- compare -- ./seirei-tla check
```

The community modules, the library of TLAPS and `Apalache` come with the program, so a specification that extends `SequencesExt` or `TLAPS` needs no other file. [The library](docs/library.md) lists every operator. A specification can read and write files with `Json`, `CSV`, `CBOR` and `IOUtils`.

Four other commands work on a specification. The first one only reads it:

```sh
blood run seirei_tla.main -- parse -I path/to/library path/to/Spec.tla
```

It resolves every name and checks the levels, also in proofs. It does not verify a proof, and it says how many it left unverified. It exits with 0 for a correct specification, with 150 for one that it refuses, and with 1 for wrong usage.

The second one prints the value of definitions that depend on no variable and no constant:

```sh
blood run seirei_tla.main -- evaluate path/to/Spec.tla Limit Squares
```

As TLC does, it first evaluates every constant definition of the specification once, so what those print comes first. A `TLCSet` in such a definition has no effect then. The definition runs again at each use, and only that counts for a later `TLCGet`. It has the standard modules that come with TLC, such as `Sequences`, `FiniteSets`, `Bags` and `TLC`. It exits with 75 if an evaluation fails, with 151 for a specification with a decimal number, and with 255 for one with a number above 2147483647. Those are the statuses of TLC. [`pkg/eval`](pkg/eval/README.md) lists the differences from it.

The third one prints the actions of a specification, its initial states, and the states one step after each of them:

```sh
blood run seirei_tla.main -- states [-I FOLDER] [--init Init] [--next Next] [--allow-composition] path/to/Spec.tla
```

It takes the definitions `Init` and `Next` unless you name others. It reads no configuration, so a constant has no value. When a state lacks the value of a variable it exits with 255 for an initial state and with 75 for a next one. After another error it has the status of TLC too: 14 for an `Assert` in the next-state relation, 255 for an error of a standard module there, and 75 for the rest. `--allow-composition` evaluates `A \cdot B`.

The fourth one fits a TLC configuration file to a specification:

```sh
blood run seirei_tla.main -- bind -I path/to/library --config path/to/Model.cfg path/to/Spec.tla
```

Without `--config` it takes the `.cfg` file next to the module. It gives the constants their values, checks every name in the configuration, evaluates the assumptions and lists what a checker would check. It explores no states. It exits with 0 when everything fits, with 150 for a specification that it refuses, with 151 for a mistake in the configuration, and with 10 for an assumption that does not hold. [The README of `model`](pkg/model/README.md) has the other statuses.

## Requirements

`seirei-tla` targets the latest BLOOD release, currently [`v0.0.30`](https://github.com/anomalyco/blood/releases/tag/v0.0.30).

## Documentation

- [Design principles](docs/design-principles.md) explains how we work: checks over prose, correctness before speed, and evidence in every code PR.
- [Project goals](docs/project-goals.md) lists the scope, the constraints, and how we test against TLC.
- [Library modules](docs/library.md) lists the operators of every module that comes with the program.
- [Empirical research](docs/empirical-research.md) defines the benchmark log format and the baseline plan, and holds the log.

## Local gate

One command runs every check. Run it from the repository before you push:

```sh
blood run gate.main
```

It runs `blood check`, `blood lint`, the repository rules, `blood test`, `blood test` again from other folders, and a release build of every program, in that order. It stops at the first step that fails and exits with status 1. The gate checks your working tree, not the commits that you push.

The suite must pass from any folder of the repository. The gate runs it from the root, from every package folder, and from one folder outside all packages. A test or a program that reads a file of the repository finds it with `checkout.file`, which takes the path below the root:

```blood
let corpus = checkout.file("pkg/syntax/corpus")?
```

To refuse a push that fails the gate, turn on the pre-push hook once per clone:

```sh
git config core.hooksPath .githooks
```

`workspace.blood` pins BLOOD 0.0.30 for every package. If you do not have that version, run `blood toolchain install 0.0.30`.

The gate also enforces these repository rules:

- The repository has no CI configuration.
- No text names this tool "TLC" or "official TLA+".
- A ported file starts with a notice, and [THIRD-PARTY-NOTICES.md](THIRD-PARTY-NOTICES.md) lists its source:

  ```text
  // Ported from tlaplus/tlaplus: <path of the original file>
  // MIT license, see THIRD-PARTY-NOTICES.md
  ```

The gate finds a port by its wording or its copyright line, so it cannot detect a port that says nothing about its origin.

## License

[MIT](LICENSE). `seirei-tla` is an independent project. It is not TLC and is not an official TLA+ tool.

# oracle

`oracle` runs a pinned TLC on the [TLA+ Examples](https://github.com/tlaplus/Examples) and compares
other checkers with it, model by model.

## Prerequisites

- Java 21, as `java` on `PATH` or through `--java PATH`
- `curl`, `tar` and `unzip`

## Commands

Run these from any folder of the repository.

```sh
blood run oracle.main -- fetch
blood run oracle.main -- startup
blood run oracle.main -- manifest
blood run oracle.main -- compare --self
blood run oracle.main -- compare -- CMD ARG...
```

| Command | What it does |
| --- | --- |
| `fetch` | Downloads the pinned inputs into `$XDG_CACHE_HOME/seirei-tla/oracle` (`~/.cache` by default). |
| `startup` | Times sequential runs on a one-state spec. `--runs N` sets how many (10). |
| `manifest` | Checks that the pinned TLC reproduces the Examples manifests. |
| `compare` | Does the same, and compares TLC with a second command, or with itself for `--self`. |

| Option | Meaning | Default |
| --- | --- | --- |
| `--only TEXT` | Only the models whose configuration path contains `TEXT` | all |
| `--jobs N` | Checks that run at once | 4 |
| `--timeout SECONDS` | Time limit of each check | 60 |
| `--java PATH` | The Java launcher | `java` |
| `--jar PATH` | Another path for the pinned jar. Its checksum must still match. | the cache |

Results go to standard output and progress to standard error.

| Exit status | Meaning |
| --- | --- |
| 0 | Everything agrees. |
| 1 | A model differs from the manifest or between the two sides, or the startup spec failed. |
| 2 | The run was refused: a wrong checksum, a missing input, another Java, or bad usage. |

Every command except `fetch` verifies all checksums before it starts any process. It then unpacks the inputs into a
new temporary directory, with one copy of the Examples for each side, and removes it at the end.

## Models

The fast set is every model whose manifest entry has the mode `exhaustive search` and a runtime of
at most five seconds. Each model gets one of these results against its manifest:

- **Reproduced:** the result and the recorded state counts are equal.
- **`listed`:** the manifest has no `distinctStates`. The line gives the expected result and what
  was found.
- **`MISMATCH`:** the result or a count differs, or there was no answer. This fails the run.

A `note` line reports another state depth. It does not fail the run, because upstream recorded
depths with several workers, where they depend on timing
([tlaplus issue 883](https://github.com/tlaplus/tlaplus/issues/883)).

## Second command

`oracle` appends the arguments that TLC gets to the words of the command:

```text
CMD ARG... -tool -workers 1 -noGenerateSpecTE -seed 1 -fp 0 -metadir DIR -config MODEL.cfg MODULE.tla
```

- The configuration and module paths are absolute. `DIR` is absolute, private to the check, and may
  not exist yet.
- The working directory is the root of the command's own copy of the Examples.
- `TLA_LIBRARY` holds two directories, separated by a colon: the TLAPS library and the
  CommunityModules.
- The command must print TLC's `-tool` messages to standard output and exit with TLC's status.
- A word of `CMD ARG...` that contains `/` and names an existing file is made absolute first.

`fake/checker.sh` is a small second command for `DieHard.cfg`. It replays a recorded TLC run as it
was (`same`) or with a wrong count (`count`). It can also report success (`verdict`), refuse the model
(`unsupported`), crash (`crash`) or hang (`hang`). From the repository root:

```sh
blood run oracle.main -- compare --only DieHard/DieHard.cfg -- sh apps/oracle/fake/checker.sh count
```

## Differences

| Kind | Reported when |
| --- | --- |
| `verdict` | The result or the violated properties differ. Counts and traces are then not compared. |
| `count` | The generated states, distinct states or depth differ. |
| `trace` | The counterexample has another length, or another ending: finite, stuttering, or back to a state. |
| `another counterexample` | Both violate the same temporal properties with another behavior, and both behaviors have a right form. This does not fail the run. |
| `timeout` | A side ran past the time limit. |
| `crash` | A side was killed, did not start, exited with a status that states no verdict, or exited 0 without state counts or with an error message. |

A temporal property has many counterexamples, and which one TLC reports depends on its hash tables. So another one is
reported and counted apart. The states of both have to be numbered from 1 on, both have to be finite or both have to go
on forever, and a step back has to lead to a state that is there. This does not tell whether the behavior is right.
[`lassos.sh`](../../pkg/check/corpus/README.md#judging-counterexamples) lets TLC judge that.

A second command refuses a model with a construct that it does not have by an error message (class 1) of code 2156,
whose text names the construct, and a status other than 0:

```text
@!@!@STARTMSG 2156:1 @!@!@
SYMMETRY is not supported.
@!@!@ENDMSG 2156 @!@!@
```

The report then has a line `unsupported CONFIG: REASON`, and the summary counts these models apart from those that agree
and from the differences. They do not fail the run, so look at the count. With status 0 the same message is a
`crash`. If TLC itself refuses a model, that is a mismatch and a `crash`.

A crash or a timeout is reported for either side, also when both sides fail. `KNOWN_DIVERGENCES` in
`classify.blood` lists the differences that are expected of any other checker. They are printed as
`known divergence` with their reason and do not fail the run.

## Pins

`pins.blood` holds the name, checksum and source of each input.

| Input | Version |
| --- | --- |
| TLA+ Tools | v1.8.0, revision `7695719` |
| CommunityModules | `202612160103` |
| TLA+ Examples | `edebd2a47f09eb49e8c5a2fe6ea02259bed252f2` |
| tlapm, for its library | `7f1d135690205487eeeead1c26f71be25bc72eaa` |

To update one:

1. Change its name, URL and SHA-256 in `pins.blood`, and `EXAMPLES_ROOT` or `TLAPM_ROOT` for an
   archive.
2. Run `fetch`, then `compare --self`.
3. If TLC's output changed, record the files in `fixtures/` again.

### When the TLA+ Tools download stops matching

Upstream rebuilds the v1.8.0 asset in place. After a rebuild, `fetch` still gets the other inputs and
then refuses the new jar. Do one of these:

- Copy `tla2tools-1.8.0-7695719.jar` from the cache of another computer, or pass it with `--jar`.
- Move the pin to the new build, as described above.

Keep a copy of the jar outside the cache.

### Why the jar is not in this repository

The jar holds one file whose terms are unclear: `tla2tex/words.all`, a list of 38,639 English words
with no stated origin or license. The terms of the other contents are known. This table is for
revision `7695719`:

| Contents | License | Notice in the jar |
| --- | --- | --- |
| TLA+ Tools, including the two `org/eclipse/xtext` stand-ins | MIT | `License.txt` |
| `javax/activation`: Apache Geronimo Activation 1.1, from the Eclipse Orbit bundle `javax.activation_1.1.0.v201211130549` | Apache-2.0 | none; the bundle's `NOTICE.txt` was left out |
| `javax/mail`, `com/sun/mail`: Jakarta Mail 1.6.8 | EPL-2.0, or GPL-2.0 with the Classpath Exception | `META-INF/LICENSE.md`; its `NOTICE.md` was left out |
| `org/eclipse/lsp4j`: LSP4J 0.21.1 | EPL-2.0 or EDL-1.0 | none of its own |
| `org/apache/commons/math3`: Commons Math, partly modified | Apache-2.0 | `CommonsMath-LICENSE.txt`, `CommonsMath-NOTICE.txt` |
| `com/google/gson`: Gson 2.14.0 | Apache-2.0 | none of its own |
| `com/opencastsoftware/prettier4j`: prettier4j 0.3.2 | Apache-2.0 | none of its own |
| `org/jline`: JLine 3.25.0 | BSD-3-Clause | `jline-LICENSE.txt` |

Anyone who redistributes the jar must at least add the two missing notices.

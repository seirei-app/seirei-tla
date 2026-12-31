# Design principles

`seirei-tla` tells people whether their design is correct, so its own mistakes are expensive. These principles explain how we keep them out. They follow the engineering philosophy that Lauren Tan ([@poteto](https://x.com/poteto)) publishes in [pstack](https://github.com/cursor/plugins/tree/main/pstack), applied to a model checker.

For scope and hard constraints, read [Project goals](project-goals.md). For measurements, read [Empirical research](empirical-research.md).

## Shift left: a rule becomes a check, not prose

A written rule works only when somebody remembers it. A check works every time. When you write the same review comment twice, replace it with the earliest check that can catch the mistake:

1. A type that makes the wrong state impossible to write.
2. A compiler error or a lint.
3. A test or a script that runs locally.
4. Prose, only when the rule needs human judgment.

Once a check enforces a rule, delete the prose version. These rules are still prose because the repository has no code yet. Each one names the check that should replace it:

| Rule | Check to build |
|---|---|
| Results match TLC | A differential test that fails on any difference in state count or violation |
| The project targets the latest BLOOD release | A script that compares the pinned compiler version with the latest release tag |
| Ported code keeps its MIT notices | A script that fails when a file marked as ported has no notice |
| The repository has no GitHub Actions | A script that fails when `.github/workflows` exists |

## Correctness beats speed

A slow verifier costs time. A buggy verifier says "no error found" about a broken design, and the reader ships it. False confidence is worse than no answer.

- Do not merge an optimization that changes a state count or a violation. Find the cause first, even when the new answer looks right.
- When `seirei-tla` meets a construct it does not support, it must stop with an error that names the construct. It must never skip the construct and report success.
- Test what a user can observe: the verdict, the distinct-state count, and the violation. Such a test survives a rewrite of the internals.
- Take the expected value from outside the code under test. TLC is that outside source, as [the oracle section](project-goals.md#tlc-is-the-correctness-oracle) describes.
- Include models that must fail. A checker that always reports success passes every test built from correct models.

Speed is still a goal. We measure it after the answers match.

## Checks run locally, and every code PR shows its behavior

This repository does not use GitHub Actions. The author runs the checks on their own computer before asking for a merge.

A green check says that the tests passed. It does not show what changed. Every PR that changes code must therefore include:

1. The command that you ran.
2. Its output on `main`.
3. Its output on the branch.
4. The local checks that passed, and the machine that ran them.

Run the real program on a real model. "It compiles" is not evidence. If `main` cannot run the command because the feature is new, show that failure as the `main` output.

## Never assume BLOOD syntax

BLOOD is pre-1.0 and its releases can break code. Syntax remembered from an older release, from another language, or from a language model may be wrong.

Before you write or document a BLOOD construct, confirm it in one of these places:

- The compiler for the targeted release. Compile the smallest example that uses the construct.
- The [`anomalyco/blood`](https://github.com/anomalyco/blood) repository, read at the tag of the targeted release.

Run `blood --version` first. An answer from an older compiler does not count. When the compiler and the documentation disagree, follow the compiler.

# Third-party notices

This file lists the projects whose code may be ported into this repository, with their licenses. A ported file names its source at the top and points here.

## tlaplus/tlaplus

- Source: <https://github.com/tlaplus/tlaplus>
- Use: the reference for algorithms and behavior. Code ported from it into this repository keeps the notice below. `pkg/syntax/corpus` holds exact copies of its syntax test corpus, `pkg/sema/corpus` of its semantic test corpus, and `pkg/sema/modules` of its standard modules.
- PlusCal translation: the generator in `pkg/pcal` is ported from `AST.java`, `Changed.java`, `ParseAlgorithm.java`, `PCalTLAGenerator.java`, `PcalCharReader.java`, `PcalFixIDs.java`, `PcalParams.java`, `PcalSymTab.java`, `PcalTLAGen.java`, `PcalTranslate.java`, `TLAExpr.java` and `Validator.java` in `tlatools/org.lamport.tlatools/src/pcal`. The expected translations in `pkg/pcal/generate_tests.blood` are output of that translator.
- PlusCal files: the code in `pkg/pcal` that puts a translation into its module, writes the files and compares the checksums is ported from `trans.java` and `Validator.java` in the same folder. The expected modules and configurations in `pkg/pcal/translate_tests.blood` and `pkg/pcal/config_tests.blood` are output of that translator.
- Values and evaluation: `pkg/value` and `pkg/eval` port its values, its evaluator, its Java versions of the standard modules and their messages. `pkg/eval/corpus` holds what it answers for modules of this repository. `pkg/eval/actions` holds the states that it generates for others, some of them changed from its models in `test-model/cdot`.
- Search: `pkg/check` ports how `ModelChecker.java`, `Worker.java`, `AbstractChecker.java`, `TLCTrace.java`, `ConcurrentTLCTrace.java`, `impl/Tool.java`, `module/TLCGetSet.java`, `output/EC.java`, `util/statistics/AbstractBucketStatistics.java` and others in `tlatools/org.lamport.tlatools/src/tlc2` explore states, end a run and build a behavior. `apps/seirei_tla` has the message texts and the control of messages of `output/MP.java`, the argument parser of `TLC.java`, and the codes of `output/EC.java` and of `tla2sany/semantic/ErrorCode.java`. Its `corpus` and `recorded` hold what that program answers for command lines, its flags and its codes. `pkg/check/corpus` holds what it answers for models of this repository.
- Files: `pkg/formats` ports how `module/Json.java`, `value/ValueOutputStream.java`, `value/ValueInputStream.java` and the values write and read a value. `pkg/check` ports the files of states of `util/StateWriter.java` and `util/DotStateWriter.java`, the record of `value/impl/CounterExample.java`, and the modules `_TLCTrace.tla` and `_JsonTrace.tla`. `pkg/check/files` holds what it answers and writes for models of this repository.
- Trace exploration: `apps/seirei_tla/exploration.blood` is ported from `TraceExplorationSpec.java`, `output/SpecTraceExpressionWriter.java` and `output/AbstractSpecWriter.java`, and writes their text. `apps/seirei_tla/trace_spec` holds specifications that it writes for models of this repository.
- Configurations: `pkg/model` ports how `SpecProcessor.java`, `Spec.java` and `SymbolNodeValueLookupProvider.java` in `tlatools/org.lamport.tlatools/src/tlc2/tool/impl` bind a configuration to a specification. `pkg/model/corpus` holds what they bind for modules of this repository.

```text
MIT License

Copyright (c) 199? HP Corporation
Copyright (c) 2003 Microsoft Corporation
Copyright (c) 2023 Linux Foundation

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
```

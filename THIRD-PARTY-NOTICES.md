# Third-party notices

This file lists the projects whose code is ported or copied into this repository, with their licenses. A ported file names its source at the top and points here.

## tlaplus/tlaplus

- Source: <https://github.com/tlaplus/tlaplus>
- Use: the reference for algorithms and behavior. Code ported from it into this repository keeps the notice below. `pkg/syntax/corpus` holds exact copies of its syntax test corpus, `pkg/sema/corpus` of its semantic test corpus, and `pkg/sema/modules` of its standard modules.
- PlusCal translation: the generator in `pkg/pcal` is ported from `AST.java`, `Changed.java`, `ParseAlgorithm.java`, `PCalTLAGenerator.java`, `PcalCharReader.java`, `PcalFixIDs.java`, `PcalParams.java`, `PcalSymTab.java`, `PcalTLAGen.java`, `PcalTranslate.java`, `TLAExpr.java` and `Validator.java` in `tlatools/org.lamport.tlatools/src/pcal`. The expected translations in `pkg/pcal/generate_tests.blood` are output of that translator.
- PlusCal files: the code in `pkg/pcal` that puts a translation into its module, writes the files and compares the checksums is ported from `trans.java` and `Validator.java` in the same folder. The expected modules and configurations in `pkg/pcal/translate_tests.blood` and `pkg/pcal/config_tests.blood` are output of that translator.
- Values and evaluation: `pkg/value` and `pkg/eval` port its values, its evaluator, its Java versions of the standard modules and their messages. `pkg/eval/corpus` holds what it answers for modules of this repository. `pkg/eval/actions` holds the states that it generates for others, some of them changed from its models in `test-model/cdot`.
- Search: `pkg/check` ports how `ModelChecker.java`, `Worker.java`, `AbstractChecker.java`, `TLCTrace.java`, `ConcurrentTLCTrace.java`, `impl/Tool.java`, `module/TLCGetSet.java`, `output/EC.java`, `value/impl/CounterExample.java`, `util/statistics/AbstractBucketStatistics.java` and others in `tlatools/org.lamport.tlatools/src/tlc2` explore states, end a run and build a behavior. `apps/seirei_tla/report.blood` has the message texts of `output/MP.java`. `pkg/check/corpus` holds what it answers for models of this repository.
- Configurations: `pkg/model` ports how `SpecProcessor.java`, `Spec.java` and `SymbolNodeValueLookupProvider.java` in `tlatools/org.lamport.tlatools/src/tlc2/tool/impl` bind a configuration to a specification. `pkg/model/corpus` holds what they bind for modules of this repository.

```text
MIT License

Copyright (c) 199? HP Corporation
Copyright (c) 2003 Microsoft Corporation
Copyright (c) 2023 Linux Foundation
Copyright (c) 2026 NVIDIA Corp. (`_Possible` and `_JsonTrace`)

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

## tlaplus/CommunityModules

- Source: <https://github.com/tlaplus/CommunityModules> at release `202612160103`, commit `1208ecff78e617762ca5d85d2bcdd75a06cc7a13`
- Use: `pkg/sema/modules/community` holds exact copies of its modules, without `Json.tla`, which comes with TLC too. `pkg/eval` ports its Java versions of operators and their messages.

```text
MIT License

Copyright (c) 2019 TLA+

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

## tlaplus/tlapm

- Source: <https://github.com/tlaplus/tlapm> at commit `7f1d135690205487eeeead1c26f71be25bc72eaa`
- Use: `pkg/sema/modules/tlaps` holds exact copies of the modules in its `library` folder, without `Bags.tla`, `FiniteSets.tla` and `RealTime.tla`, which come with TLC too.

```text
Copyright (c) 2008 INRIA and Microsoft Corporation
Copyright (c) 2023 Linux Foundation

Redistribution and use in source and binary forms, with or without
modification, are permitted provided that the following conditions are
met:

  * Redistributions of source code must retain the above copyright
    notice, this list of conditions and the following disclaimer.

  * Redistributions in binary form must reproduce the above copyright
    notice, this list of conditions and the following disclaimer in
    the documentation and/or other materials provided with the
    distribution.

THIS SOFTWARE IS PROVIDED BY THE COPYRIGHT HOLDERS AND CONTRIBUTORS
"AS IS" AND ANY EXPRESS OR IMPLIED WARRANTIES, INCLUDING, BUT NOT
LIMITED TO, THE IMPLIED WARRANTIES OF MERCHANTABILITY AND FITNESS FOR
A PARTICULAR PURPOSE ARE DISCLAIMED. IN NO EVENT SHALL THE COPYRIGHT
OWNER OR CONTRIBUTORS BE LIABLE FOR ANY DIRECT, INDIRECT, INCIDENTAL,
SPECIAL, EXEMPLARY, OR CONSEQUENTIAL DAMAGES (INCLUDING, BUT NOT
LIMITED TO, PROCUREMENT OF SUBSTITUTE GOODS OR SERVICES; LOSS OF USE,
DATA, OR PROFITS; OR BUSINESS INTERRUPTION) HOWEVER CAUSED AND ON ANY
THEORY OF LIABILITY, WHETHER IN CONTRACT, STRICT LIABILITY, OR TORT
(INCLUDING NEGLIGENCE OR OTHERWISE) ARISING IN ANY WAY OUT OF THE USE
OF THIS SOFTWARE, EVEN IF ADVISED OF THE POSSIBILITY OF SUCH DAMAGE.
```

## apalache-mc/apalache

- Source: <https://github.com/apalache-mc/apalache> at release `v0.63.0`
- Use: `pkg/sema/modules/apalache/Apalache.tla` is an exact copy of `src/tla/Apalache.tla`, because two specifications of `tlaplus/Examples` extend it. No code of Apalache is ported.
- License: Apache-2.0. The texts are in [LICENSE](pkg/sema/modules/apalache/LICENSE) and [NOTICE](pkg/sema/modules/apalache/NOTICE) next to the module.

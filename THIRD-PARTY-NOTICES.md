# Third-party notices

This file lists the projects whose code may be ported into this repository, with their licenses. A ported file names its source at the top and points here.

## tlaplus/tlaplus

- Source: <https://github.com/tlaplus/tlaplus>
- Use: the reference for algorithms and behavior. Code ported from it into this repository keeps the notice below. `pkg/syntax/corpus` holds exact copies of its syntax test corpus, `pkg/sema/corpus` of its semantic test corpus, and `pkg/sema/modules` of its standard modules.
- PlusCal translation: the generator in `pkg/pcal` is ported from `AST.java`, `Changed.java`, `ParseAlgorithm.java`, `PCalTLAGenerator.java`, `PcalFixIDs.java`, `PcalSymTab.java`, `PcalTLAGen.java`, `PcalTranslate.java`, `TLAExpr.java` and `Validator.java` in `tlatools/org.lamport.tlatools/src/pcal`. The expected translations in `pkg/pcal/generate_tests.blood` are output of that translator.
- PlusCal translation: the generator in `pkg/pcal` is ported from `AST.java`, `Changed.java`, `ParseAlgorithm.java`, `PCalTLAGenerator.java`, `PcalCharReader.java`, `PcalFixIDs.java`, `PcalParams.java`, `PcalSymTab.java`, `PcalTLAGen.java`, `PcalTranslate.java`, `TLAExpr.java` and `Validator.java` in `tlatools/org.lamport.tlatools/src/pcal`. The expected translations in `pkg/pcal/generate_tests.blood` are output of that translator.
- PlusCal files: the code in `pkg/pcal` that puts a translation into its module, writes the files and compares the checksums is ported from `trans.java` and `Validator.java` in the same folder. The expected modules and configurations in `pkg/pcal/translate_tests.blood` and `pkg/pcal/config_tests.blood` are output of that translator.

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

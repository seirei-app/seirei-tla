----------------------------- MODULE ProofPragmas -----------------------------
\* Each operator of TLAPS tells its proof manager which prover to use. To anybody else it is a constant.
EXTENDS Integers, TLAPS

E1 == SimpleArithmetic
E2 == SMT
E3 == CVC3
E4 == CVC4
E5 == CVC5
E6 == Yices
E7 == veriT
E8 == Zipper
E9 == Z3
E10 == Spass
E11 == LS4
E12 == PTL
E13 == Zenon
E14 == Isa
E15 == IsaWithSetExtensionality
E16 == SlowZenon
E17 == SlowerZenon
E18 == VerySlowZenon
E19 == SlowestZenon
E20 == Auto
E21 == SlowAuto
E22 == SlowerAuto
E23 == SlowestAuto
E24 == Force
E25 == SlowForce
E26 == SlowerForce
E27 == SlowestForce
E28 == SimplifyAndSolve
E29 == SlowSimplifyAndSolve
E30 == SlowerSimplifyAndSolve
E31 == SlowestSimplifyAndSolve
E32 == Simplification
E33 == SlowSimplification
E34 == SlowerSimplification
E35 == SlowestSimplification
E36 == Blast
E37 == SlowBlast
E38 == SlowerBlast
E39 == SlowestBlast
E40 == AutoBlast
E41 == AllProvers
E42 == AllSMT
E43 == AllIsa
E44 == ExpandENABLED
E45 == ExpandCdot
E46 == AutoUSE
E47 == Lambdify
E48 == ENABLEDaxioms
E49 == ENABLEDrewrites
E50 == ENABLEDrules
E51 == LevelComparison
E52 == Trivial

E53 == SMTT(30)
E54 == CVC3T(10)
E55 == CVC4T(20)
E56 == CVC5T(30)
E57 == YicesT(10)
E58 == veriTT(20)
E59 == ZipperT(30)
E60 == Z3T(10)
E61 == SpassT(20)
E62 == LS4T(30)
E63 == ZenonT(10)
E64 == IsaT(20)
E65 == IsaM(30)
E66 == AllProversT(10)
E67 == AllSMTT(20)
E68 == AllIsaT(30)

E69 == IsaMT("auto", 20)
E70 == EnabledWrapper(LAMBDA x : x = 1)
E71 == CdotWrapper(LAMBDA x : x = 1)
\* No argument is evaluated.
E72 == SMTT(1 \div 0)
===============================================================================

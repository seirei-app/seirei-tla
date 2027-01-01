"""The cases of this folder: a name, the module, the configuration, and the arguments for the command.

`../oracle/files.py` writes them as files. A file that an argument names is in the folder of the run. `@NAME` is a file that
another case recorded.
"""

STEPS = "INIT Init\nNEXT Next\nCONSTANTS P = {p1, p2} none = none\n"
ONE = "INIT Init\nNEXT Next\n"
KINDS = "INIT InitBoth\nNEXT NextBoth\nCONSTANTS Models = {m1, m2} t_1 = t_1\nINVARIANT Unfinished\n"


def steps(more="", init="Init", next="Next"):
    return "Steps", STEPS.replace("INIT Init", "INIT " + init).replace("NEXT Next", "NEXT " + next) + more


def one(more=""):
    return "One", ONE + more


NO_DEADLOCK = "CHECK_DEADLOCK FALSE\n"
BOTH = ["-dumpTrace", "json", "trace.json", "-dumpTrace", "tlc", "trace.bin"]
JSON = ["-dumpTrace", "json", "trace.json"]
ALL = "dot,colorize,actionlabels,constrained,stuttering"

CASES = {
    # The files of -dump.
    "DumpPlain": (steps(NO_DEADLOCK), ["-dump", "states"]),
    "DumpPlainOneVariable": (one(), ["-dump", "states.dump"]),
    "DumpPlainViolation": (steps("INVARIANT Below3\n"), ["-dump", "states"]),
    "DumpPlainContinue": (steps("INVARIANT Below3\n" + NO_DEADLOCK), ["-continue", "-dump", "states"]),
    "DumpPlainConstraint": (steps("CONSTRAINT Few\nACTION_CONSTRAINT FewActions\nALIAS Shown\n"), ["-dump", "states"]),
    "DumpPlainError": (steps(next="NextBroken"), ["-dump", "states"]),
    "DumpPlainDiff": (steps("INVARIANT Below3\n"), ["-difftrace", "-dump", "states"]),
    "DumpDot": (steps(NO_DEADLOCK), ["-dump", "dot", "states"]),
    "DumpDotOneVariable": (one(), ["-dump", "dot,actionlabels", "states.dot"]),
    "DumpDotAll": (steps(NO_DEADLOCK), ["-dump", ALL, "states"]),
    "DumpDotColors": (one(), ["-dump", "dot,colorize", "states"]),
    "DumpDotStrict": (steps(NO_DEADLOCK), ["-dump", "dot,strict,actionlabels", "states"]),
    "DumpDotCut": (steps("CONSTRAINT Few\nACTION_CONSTRAINT FewActions\n"), ["-dump", "dot,constrained,actionlabels", "states"]),
    "DumpDotCutHidden": (steps("CONSTRAINT Few\nACTION_CONSTRAINT FewActions\n"), ["-dump", "dot,actionlabels", "states"]),
    "DumpDotCutStrict": (steps("CONSTRAINT Few\nACTION_CONSTRAINT FewActions\n"), ["-dump", "dot,constrained,strict", "states"]),
    "DumpDotAlias": (steps("ALIAS Shown\nCONSTRAINT Few\n"), ["-dump", "dot,constrained", "states"]),
    "DumpDotAliasDiff": (steps("ALIAS Shown\n" + NO_DEADLOCK), ["-difftrace", "-dump", "dot", "states"]),
    "DumpDotAliasNumber": (steps("ALIAS ShownNumber\n" + NO_DEADLOCK), ["-difftrace", "-dump", "dot", "states"]),
    "DumpDotAliasPrimed": (steps("ALIAS ShownNext\n" + NO_DEADLOCK), ["-dump", "dot", "states"]),
    "DumpDotDiff": (steps(NO_DEADLOCK), ["-difftrace", "-dump", "dot", "states"]),
    "DumpDotSnapshot": (steps("INVARIANT Below3\n"), ["-dump", "dot,snapshot,colorize", "states"]),
    "DumpDotViolation": (steps("INVARIANT Below3\n"), ["-dump", ALL, "states"]),
    "DumpDotError": (steps(next="NextBroken"), ["-dump", ALL, "states"]),
    "DumpDotUnnamed": (steps(next="NextUnnamed"), ["-dump", ALL, "states"]),
    "DumpDotOperator": (steps(next="NextOperator"), ["-dump", ALL, "states"]),
    # The files of -dumpTrace.
    "TraceInvariant": (steps("INVARIANT Below3\n"), BOTH),
    "TraceLonger": (steps("INVARIANT Few\n"), BOTH),
    "TraceInitial": (steps("INVARIANT Negative\n"), BOTH),
    "TraceInitialAlias": (steps("INVARIANT Negative\nALIAS Shown\n"), BOTH),
    "TraceInitialProperty": (steps("PROPERTY Starts0\n"), BOTH),
    "TraceInitialPartial": (steps(init="InitPartial"), BOTH),
    "TraceNone": (steps(NO_DEADLOCK), BOTH),
    "TraceDeadlock": (steps(), BOTH),
    "TraceActionProperty": (steps("PROPERTY Never3\n"), BOTH),
    "TraceCut": (steps("INVARIANT Few\nCONSTRAINT Below2\n"), BOTH),
    "TraceCutFirst": (steps("INVARIANT Below3\nCONSTRAINT Below3\n"), BOTH),
    "TraceContinue": (steps("INVARIANT Below3\n"), ["-continue"] + BOTH),
    "TraceContinueNone": (steps("INVARIANT Below3\n" + NO_DEADLOCK), ["-continue"] + BOTH),
    "TraceAlias": (steps("INVARIANT Below3\nALIAS Shown\n"), BOTH),
    "TraceAliasNext": (steps("INVARIANT Below3\nALIAS ShownNext\n"), BOTH),
    "TraceAliasNumber": (steps("INVARIANT Below3\nALIAS ShownNumber\n"), BOTH),
    "TraceAliasBroken": (steps("INVARIANT Below3\nALIAS ShownBroken\n"), JSON),
    "TraceAliasNested": (steps("INVARIANT Below3\nALIAS ShownNested\n"), BOTH),
    "TraceError": (steps(next="NextBroken"), BOTH),
    "TracePartial": (steps(next="NextPartial"), BOTH),
    "TraceUnnamed": (steps("INVARIANT Below2\n", next="NextUnnamed"), BOTH),
    "TraceOperator": (steps("INVARIANT Below3\n", next="NextOperator"), BOTH),
    "TracePostcondition": (steps("INVARIANT Below3\nPOSTCONDITION Told\n"), BOTH),
    "TraceAfterWrong": (steps("INVARIANT Below3\n"), ["-postCondition", "Posts!Bad"] + BOTH),
    "TraceBetween": (steps("INVARIANT Below3\n"), JSON + ["-postCondition", "Posts!Bad", "-dumpTrace", "tlc", "trace.bin"]),
    "TraceFolder": (steps("INVARIANT Below3\n"), ["-dumpTrace", "json", "new/trace.json", "-dumpTrace", "tlc", "other/trace.bin"]),
    "TraceDiff": (steps("INVARIANT Few\n"), ["-difftrace"] + BOTH),
    "TraceKinds": (("Kinds", KINDS), BOTH),
    # The behaviors of -loadTrace.
    "LoadBinary": (steps("INVARIANT Few\n" + NO_DEADLOCK), ["-loadTrace", "tlc", "@TraceLonger.bin"]),
    "LoadBinaryAgain": (steps("INVARIANT Few\n" + NO_DEADLOCK), ["-loadTrace", "tlc", "@TraceLonger.bin"] + BOTH),
    "LoadBinaryBeyond": (steps(NO_DEADLOCK), ["-loadTrace", "tlc", "@TraceInvariant.bin"]),
    "LoadBinaryKinds": (("Kinds", KINDS), ["-loadTrace", "tlc", "@TraceKinds.bin"]),
    # What `blood test` writes for the cases TraceLonger and TraceKinds. TLC has to read it.
    "LoadOurs": (steps("INVARIANT Few\n" + NO_DEADLOCK), ["-loadTrace", "tlc", "OursLonger.bin"]),
    "LoadOursKinds": (("Kinds", KINDS), ["-loadTrace", "tlc", "OursKinds.bin"]),
    "LoadJsonSets": (steps("INVARIANT Few\n" + NO_DEADLOCK), ["-loadTrace", "json", "@TraceLonger.json"]),
    "LoadJson": (steps("INVARIANT Few\n" + NO_DEADLOCK), ["-loadTrace", "json", "X.json"]),
    "LoadJsonAgain": (steps("INVARIANT Few\n" + NO_DEADLOCK), ["-loadTrace", "json", "X.json"] + BOTH),
    "LoadJsonBeyond": (steps(NO_DEADLOCK), ["-loadTrace", "json", "X.json"]),
    "LoadJsonOtherNames": (steps("INVARIANT Few\n" + NO_DEADLOCK), ["-loadTrace", "json", "@TraceAlias.json"]),
    "LoadJsonLasso": (steps(NO_DEADLOCK), ["-loadTrace", "json", "Lasso.json"]),
    "LoadJsonEmpty": (steps(NO_DEADLOCK), ["-loadTrace", "json", "Empty.json"]),
    "LoadJsonNothing": (steps(NO_DEADLOCK), ["-loadTrace", "json", "Nothing.json"]),
    "LoadJsonModelValue": (steps(NO_DEADLOCK), ["-loadTrace", "json", "ModelValue.json"]),
    "LoadJsonOtherKind": (steps(NO_DEADLOCK), ["-loadTrace", "json", "OtherKind.json"]),
    "LoadJsonMissing": (steps(NO_DEADLOCK), ["-loadTrace", "json", "Missing.json"]),
    "LoadBinaryMissing": (steps(NO_DEADLOCK), ["-loadTrace", "tlc", "Missing.bin"]),
    "LoadJsonCut": (steps(NO_DEADLOCK), ["-loadTrace", "json", "Cut.json"]),
    "LoadBinaryJunk": (steps(NO_DEADLOCK), ["-loadTrace", "tlc", "Cut.json"]),
    "LoadJsonNoField": (steps(NO_DEADLOCK), ["-loadTrace", "json", "NoField.json"]),
    "LoadJsonNoVariable": (steps(NO_DEADLOCK), ["-loadTrace", "json", "NoVariable.json"]),
    "LoadJsonNoAction": (steps("INVARIANT Few\n" + NO_DEADLOCK), ["-loadTrace", "json", "NoAction.json"]),
    "LoadJsonFraction": (steps(NO_DEADLOCK), ["-loadTrace", "json", "Fraction.json"]),
    "LoadTwo": (steps("INVARIANT Few\n" + NO_DEADLOCK), ["-loadTrace", "tlc", "@TraceLonger.bin", "-loadTrace", "json", "X.json"]),
    "LoadDump": (steps(NO_DEADLOCK), ["-loadTrace", "json", "X.json", "-dump", "dot,constrained", "states"]),
    "LoadConstraint": (steps("CONSTRAINT Below2\n" + NO_DEADLOCK), ["-loadTrace", "json", "X.json"]),
    # Formulas of the command line.
    "ExtraFormula": (one(), ["-inv", "x < 2"]),
    "ExtraName": (one(), ["-inv", "Below3"]),
    "ExtraReplacedName": (one("CONSTANT Small <- Big\n"), ["-inv", "Small"]),
    "ExtraReplacedUse": (one("CONSTANT Small <- Big\n"), ["-inv", "Small /\\ TRUE"]),
    "ExtraOrder": (one("INVARIANT Below3\n"), ["-inv", "x < 3", "-inv", "x < 2"]),
    "ExtraHolds": (one("INVARIANT Small\n"), ["-inv", "x \\in 0..3", "-inv", "Said"]),
    "ExtraPrints": (one(), ["-inv", "PrintT(x)", "-inv", "PrintT(\"constant\")"]),
    "ExtraInitially": (one(), ["-inv", "FALSE"]),
    "ExtraModule": (one(), ["-inv", "LET F == INSTANCE FiniteSets IN F!Cardinality({x, 1}) < 2 \\/ x < 2"]),
    "ExtraUnknownName": (one(), ["-inv", "y < 2"]),
    "ExtraSyntax": (one(), ["-inv", "x <"]),
    "ExtraTemporal": (one(), ["-inv", "[]<>(x = 1)"]),
    "ExtraTemporalName": (one(), ["-inv", "Steps"]),
    "ExtraPrimed": (one(), ["-inv", "x' = x"]),
    "ExtraPrimedName": (one(), ["-inv", "Primed"]),
    "ExtraPrimedUnused": (one(), ["-inv", "x < 9 \\/ x' = 1"]),
    "ExtraNumber": (one(), ["-inv", "x + 1"]),
    "ExtraArguments": (one(), ["-inv", "Takes"]),
    "ExtraUnknownModule": (one(), ["-inv", "LET F == INSTANCE Nowhere IN TRUE"]),
    "ExtraLevel": (one(), ["-invlevel", "3"]),
    "ExtraLevelNone": (one(), ["-invlevel", "99"]),
    "ExtraLevelFirst": (one(), ["-invlevel", "1"]),
    "ExtraPostGood": (one(), ["-postCondition", "Posts!Good"]),
    "ExtraPostHidden": (one(), ["-postCondition", "Posts!Hidden"]),
    "ExtraPostBad": (one(), ["-postCondition", "Posts!Level", "-postCondition", "Posts!Bad", "-postCondition", "Posts!Level"]),
    "ExtraPostBeforeOther": (one("POSTCONDITION Also\n"), ["-postCondition", "Posts!Level"]),
    "ExtraPostBadBeforeOther": (one("POSTCONDITION Also\n"), ["-postCondition", "Posts!Bad"]),
    "ExtraPostViolation": (one("INVARIANT Below3\n"), ["-postCondition", "Posts!Level"]),
    "ExtraPostError": (one(), ["-postCondition", "Posts!Error"]),
    "ExtraPostNumber": (one(), ["-postCondition", "Posts!Number"]),
    "ExtraPostUnassigned": (one(), ["-postCondition", "Posts!Unassigned"]),
    "ExtraPostArguments": (one(), ["-postCondition", "Posts!Takes"]),
    "ExtraPostUnknown": (one(), ["-postCondition", "Posts!Nothing"]),
    "ExtraPostUnknownModule": (one(), ["-postCondition", "Nowhere!Good"]),
    "ExtraPostRoot": (one(), ["-postCondition", "One!Small"]),
}

-------------------------- MODULE NameOrder --------------------------
(* TLC orders strings by where it first meets them. Every construct has *)
(* strings of its own here, and the cases at the end show which one TLC *)
(* met first. A case names them in an order that is not TLC's.          *)
EXTENDS Integers

CONSTANTS configured, Strings

ASSUME Fact == "assume 1" # "assume 2"
Call(F(_), y) == F(y)
SetMap == {<<x, "map body">> : x \in {"map bound"}}
SetMapNested == {{<<x, y, "nested body">> : y \in {"nested inner bound"}} : x \in {"nested outer bound"}}
Filter == {x \in {"filter bound"} : x # "filter body"}
Function == [x \in {"function bound"} |-> "function body"]
Definition[x \in {"definition bound"}] == "definition body"
Quantifier == \A x \in {"quantifier bound"} : x # "quantifier body"
Choice == CHOOSE x \in {"choose bound"} : x # "choose body"
Let == LET first == "let first" second(r) == "let second" IN <<"let body", first>>
Updated == [[a |-> "except function"] EXCEPT !["a"] = "except value"]
Records == <<[fieldname |-> "record value"], [other : {"record set"}]>>
Cases == CASE "case 1" = "case 2" -> "case 3" [] OTHER -> "case 4"
If == IF "if 1" = "if 2" THEN "if 3" ELSE "if 4"
Apply == [x \in {"apply 1"} |-> x]["apply 1"]
Sets == [{"from 1"} -> {"from 2"}]
Product == {"product 1"} \X {"product 2"} \X {"product 3"}
Lambda == Call(LAMBDA u : <<u, "lambda body">>, "lambda argument")
a ++ b == <<a, b, "infix body">>
Infix == "infix left" ++ "infix right"
Label == name :: "label body"
Target == INSTANCE NameOrderTarget WITH right <- "with right", left <- "with left"
Instance == Target!Chosen("instance argument")
Quoted == "tab\tand \"quote\""
THEOREM Named == "theorem 1" # "theorem 2"
<1>1. "step 1" # "step 2"
  BY "by 1" # "by 2" DEF Call
<1>2. ASSUME NEW w \in {"new bound"} PROVE w # "prove"
  <2>1. PICK m \in {"pick bound"} : m # "pick body"
  <2>2. QED BY <2>1
<1>3. QED
------------------------------- MODULE Inner -------------------------------
InnerString == "inner module"
============================================================================
AfterInner == "after inner"
I == INSTANCE Inner

First(S) == CHOOSE s \in S : TRUE
Mentioned == 1

EFirstMap == First({"map body", "map bound"})
EFirstMapNested == First({"nested body", "nested inner bound", "nested outer bound"})
EFirstMapInner == First({"nested body", "nested inner bound"})
EFirstFilter == First({"filter body", "filter bound"})
EFirstFunction == First({"function body", "function bound"})
EFirstDefinition == First({"definition body", "definition bound"})
EFirstQuantifier == First({"quantifier body", "quantifier bound"})
EFirstChoose == First({"choose body", "choose bound"})
EFirstLet == First({"let body", "let second", "let first"})
EFirstExcept == First({"except value", "except function"})
EFirstRecord == First({"record set", "record value", "fieldname"})
EFirstCase == First({"case 4", "case 3", "case 2", "case 1"})
EFirstIf == First({"if 4", "if 3", "if 2", "if 1"})
EFirstProduct == First({"product 3", "product 2", "product 1"})
EFirstLambda == First({"lambda argument", "lambda body"})
EFirstInfix == First({"infix right", "infix left", "infix body"})
EFirstWith == First({"with left", "with right"})
EFirstTheorem == First({"theorem 2", "theorem 1"})
EFirstProof == First({"after inner", "inner module", "pick body", "pick bound", "prove", "new bound", "by 1", "step 1"})
EFirstInner == First({"after inner", "inner module"})
EFirstModule == First({"assume 1", "target text"})
EFirstOfModule == First({"target text", "shared text"})
EFirstNameBeforeLiteral == First({"assume 1", "Mentioned"})
EFirstName == First({"Mentioned", "AfterInner", "Call"})
EFirstNameOfTarget == First({"Chosen", "Mentioned"})
EFirstKeyword == First({"Call", "LAMBDA", "CHOOSE", "TRUE"})
EFirstOperator == First({"Call", "\\cup", "+", "\\in"})
EFirstNodeKind == First({"Call", "N_Case", "EXTENDS"})
EFirstBuiltin == First({"Call", "$FcnApply", "SUBSET"})
EFirstConfigured == First({"TRUE", "configured", "from the configuration"})
EFirstConfiguredString == First({"TRUE", "second string", "from the configuration"})
EFirstConstantName == First({"Call", "Strings"})
EFirstInstanceName == First({"instance argument", "Target!Chosen", "with left"})
EFirstNumber == First({"Call", "1"})
EFirstModuleName == First({"Call", "NameOrderTarget", "Integers", "NameOrder"})
EFirstStep == First({"new bound", "<1>2", "by 2"})
EFirstNew == First({"only here", "nor here"})
EFirstNewReversed == First({"never there", "never here"})
EFirstNewInMap == <<{<<"new body", x>> : x \in {"new bound 2"}}, First({"new body", "new bound 2"})>>
EFirstEscaped == First({"after inner", "tab\tand \"quote\""})
EStrings == First(Strings)
EAllStrings == Strings
EPowerOfStrings == SUBSET {"let body", "let first"}
EFields == [zfield : {1}, afield : {2}]
EUnicodeFree == First({"_", "a", "x"})
=======================================================================

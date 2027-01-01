---------------------------- MODULE States ----------------------------
(* State variables, read from one given state. Its values come from     *)
(* constant definitions, so TLC has normalized them: `record` prints    *)
(* `zeta` first, because the module mentions it first.                  *)
EXTENDS Integers

VARIABLES x, y, pc, lazy, record

Value_x == 3
Value_y == [i \in 1..2 |-> i * 10]
Value_pc == "start"
Value_lazy == SUBSET {1, 2}
Mention == [zeta |-> 0]
Value_record == [alpha |-> {2, 1}, zeta |-> 1]
Init == /\ x = Value_x
        /\ y = Value_y
        /\ pc = Value_pc
        /\ lazy = Value_lazy
        /\ record = Value_record
Next == UNCHANGED <<x, y, pc, lazy, record>>

Boom == 1 \div 0
Vars == <<x, y, pc>>
Above(n) == x > n
IsAt(where) == pc = where

EVariable == x
EVariables == Vars
EFunction == y[2]
EFunctionWhole == y
EString == pc
ELazy == lazy
ELazyMember == {1} \in lazy
ERecord == record
ERecordField == record.alpha
ERecordFields == DOMAIN record
EExpression == x + y[1]
EPredicate == /\ x = 3
              /\ pc = "start"
EOperator == Above(2)
EOperatorString == IsAt("end")
EQuantifier == \E i \in DOMAIN y : y[i] = x * 10 - 10
EFilter == {i \in 1..5 : i < x}
EFilterLazy == {i \in Nat : i < x}
EFilterLazyMember == 2 \in {i \in Nat : i < x}
EMap == {i + x : i \in 1..2}
EFunctionOfState == [i \in 1..2 |-> x + i]
EFunctionLazy == [i \in Nat |-> x + i][4]
EExcept == [y EXCEPT ![1] = @ + x]
ELet == LET z == x + 1 IN z * z
ELambda == LET Twice(F(_), a) == F(F(a)) IN Twice(LAMBDA a : a + x, 0)
EChoose == CHOOSE i \in 1..5 : i > x
ECase == CASE pc = "end" -> 1 [] pc = "start" -> x
EWrongKind == x /\ TRUE
EWrongOutside == y[3]
EWrongCompare == pc = x
EWrongFails == x = Boom
EEqual == y = <<10, 20>>
EIf == IF pc = "start" THEN record.zeta ELSE Boom
=======================================================================

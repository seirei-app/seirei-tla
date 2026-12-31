------------------------------- MODULE Kinds -------------------------------
(* One value of every kind, printed by TLC itself. The string before each    *)
(* value is the same value in the notation of README.md. The string that     *)
(* starts with "@@" lists the names in the order this module mentions them.  *)
EXTENDS Integers, Sequences, TLC

CONSTANTS m1, x_1

Show(notation, v) == PrintT(notation) /\ PrintT(v)

ASSUME PrintT("@@m1 x_1 zq1 say%20\"hi\"%5C%09 ab7 x%20y")

ASSUME Show("@yes", TRUE)
ASSUME Show("@no", FALSE)
ASSUME Show("@int 0", 0)
ASSUME Show("@int -2147483648", -2147483647 - 1)
ASSUME Show("@int 2147483647", 2147483647)
ASSUME Show("@int -4", (-7) \div 2)
ASSUME Show("@int 1", (-7) % 2)
ASSUME Show("@str zq1", "zq1")
ASSUME Show("@str say%20\"hi\"%5C%09", "say \"hi\"\\\t")
ASSUME Show("@mod m1", m1)
ASSUME Show("@mod x_1", x_1)
ASSUME Show("@set 0", {})
ASSUME Show("@set 3 int 3 int 1 int 2", {3, 1, 2})
ASSUME Show("@set 3 int 1 mod m1 int 1", {1, m1, 1})
ASSUME Show("@ivl 1 3", 1..3)
ASSUME Show("@ivl -2 2", -2..2)
ASSUME Show("@ivl 3 1", 3..1)
ASSUME Show("@tup 0", <<>>)
ASSUME Show("@tup 3 int 1 str zq1 tup 1 yes", <<1, "zq1", <<TRUE>>>>)
ASSUME Show("@rcd 2 zq1 int 1 ab7 set 1 int 2", [zq1 |-> 1, ab7 |-> {2}])
ASSUME Show("@rcd 2 ab7 int 1 zq1 int 2", [ab7 |-> 1, zq1 |-> 2])
ASSUME Show("@ran 0 3 int 0 int 1 int 4", [i \in 0..2 |-> i * i])
ASSUME Show("@ran 1 3 int 1 int 4 int 9", [i \in 1..3 |-> i * i])
ASSUME Show("@ran 5 0", [i \in 5..4 |-> i])
ASSUME Show("@fcn 2 str zq1 int 1 str ab7 int 1", [s \in {"zq1", "ab7"} |-> 1])
ASSUME Show("@fcn 2 str zq1 int 1 str x%20y int 1", [s \in {"zq1", "x y"} |-> 1])
ASSUME Show("@fcn 2 mod m1 int 1 mod x_1 int 1", [s \in {m1, x_1} |-> 1])
ASSUME Show("@fcn 2 int 7 yes int 5 no", 7 :> TRUE @@ 5 :> FALSE)
ASSUME Show("@fcn 2 int 2 yes int 1 no", 2 :> TRUE @@ 1 :> FALSE)
ASSUME Show("@ran 0 3 rcd 2 zq1 ivl 10 20 ab7 str x%20y rcd 2 zq1 ivl 11 21 ab7 str x%20y rcd 2 zq1 ivl 12 22 ab7 str x%20y",
            [i \in 0..2 |-> [zq1 |-> (10 + i)..(20 + i), ab7 |-> "x y"]])
=============================================================================

-------------------------------- MODULE Lazy --------------------------------
(* Every kind of lazy set, enumerated by TLC itself. A string that starts    *)
(* with "@" says what is asked, and names the set in the notation of         *)
(* README.md. The values that TLC prints after it are the answer:            *)
(*   qua  the elements as a quantifier reaches them                          *)
(*   cho  the elements as CHOOSE reaches them, up to the one it picks        *)
(*   all  the elements as Init generates states from them                    *)
(*   mem  whether the value after the tab is an element of the set           *)
(*   siz  the number of elements                                             *)
EXTENDS Integers, Sequences, FiniteSets, TLC

CONSTANTS m1, x_1

VARIABLE x

Quantify(notation, S) == PrintT(notation) /\ \A e \in S : PrintT(e)
Choose(notation, S, last) == PrintT(notation) /\ (CHOOSE e \in S : PrintT(e) /\ e = last) = last
Is(notation, answer) == PrintT(notation) /\ PrintT(answer)

ASSUME PrintT("@@m1 x_1 ab7 zq1 mm3")

ASSUME Quantify("@qua: pow ivl 1 3", SUBSET (1..3))
ASSUME Quantify("@qua: pow set 3 str mm3 str ab7 str zq1", SUBSET {"mm3", "ab7", "zq1"})
ASSUME Quantify("@qua: pow pow set 1 mod m1", SUBSET SUBSET {m1})
ASSUME Quantify("@qua: fns ivl 1 2 set 2 int 7 int 5", [1..2 -> {7, 5}])
ASSUME Quantify("@qua: fns set 2 str ab7 str zq1 bools", [{"ab7", "zq1"} -> BOOLEAN])
ASSUME Quantify("@qua: fns set 0 nats", [{} -> Nat])
ASSUME Quantify("@qua: fns nats set 0", [Nat -> {}])
ASSUME Quantify("@qua: rcs 2 ab7 ivl 1 2 zq1 bools", [ab7 : 1..2, zq1 : BOOLEAN])
ASSUME Quantify("@qua: prd 3 ivl 1 2 set 1 mod m1 bools", (1..2) \X {m1} \X BOOLEAN)
ASSUME Quantify("@qua: prd 2 cup pow set 1 int 2 pow set 1 int 1 set 1 int 0", ((SUBSET {2}) \cup (SUBSET {1})) \X {0})
ASSUME Quantify("@qua: uni pow ivl 1 3", UNION SUBSET (1..3))
ASSUME Quantify("@qua: uni set 2 set 2 int 9 int 8 set 2 int 8 int 1", UNION {{9, 8}, {8, 1}})
ASSUME Quantify("@qua: uni set 2 ivl 5 6 ivl 1 5", UNION {5..6, 1..5})
ASSUME Quantify("@qua: cup set 2 int 9 int 8 set 2 int 8 int 1", {9, 8} \cup {8, 1})
ASSUME Quantify("@qua: cup pow set 1 int 2 pow set 1 int 1", (SUBSET {2}) \cup (SUBSET {1}))
ASSUME Quantify("@qua: cup fns ivl 1 1 set 1 int 3 set 1 tup 1 int 2", [1..1 -> {3}] \cup {<<2>>})
ASSUME Quantify("@qua: cup set 1 tup 1 int 4 prd 2 ivl 1 2 ivl 1 1", {<<4>>} \cup ((1..2) \X (1..1)))
ASSUME Quantify("@qua: cap pow ivl 1 3 pow ivl 2 4", (SUBSET (1..3)) \cap (SUBSET (2..4)))
ASSUME Quantify("@qua: cap nats set 3 int 3 int -1 int 2", Nat \cap {3, -1, 2})
ASSUME Quantify("@qua: cap seq nats prd 2 ivl 1 2 ivl 1 1", Seq(Nat) \cap ((1..2) \X (1..1)))
ASSUME Quantify("@qua: dif pow ivl 1 3 pow ivl 2 4", (SUBSET (1..3)) \ (SUBSET (2..4)))
ASSUME Quantify("@qua: dif set 3 int 5 int 4 int 3 ivl 4 4", {5, 4, 3} \ (4..4))
ASSUME Quantify("@qua: flt two pow ivl 1 4", {e \in SUBSET (1..4) : Cardinality(e) = 2})
ASSUME Quantify("@qua: flt all set 2 int 2 int 1", {e \in {2, 1} : TRUE})
ASSUME Quantify("@qua: bools", BOOLEAN)

ASSUME Choose("@cho: pow ivl 1 3", SUBSET (1..3), 1..3)
ASSUME Choose("@cho: fns set 2 str ab7 str zq1 bools", [{"ab7", "zq1"} -> BOOLEAN], [ab7 |-> TRUE, zq1 |-> TRUE])
ASSUME Choose("@cho: rcs 2 ab7 ivl 1 2 zq1 bools", [ab7 : 1..2, zq1 : BOOLEAN], [ab7 |-> 2, zq1 |-> TRUE])
ASSUME Choose("@cho: prd 2 cup pow set 1 int 2 pow set 1 int 1 set 1 int 0",
              ((SUBSET {2}) \cup (SUBSET {1})) \X {0}, <<{2}, 0>>)
ASSUME Choose("@cho: uni set 2 ivl 5 6 ivl 1 5", UNION {5..6, 1..5}, 6)
ASSUME Choose("@cho: cup pow set 1 int 2 pow set 1 int 1", (SUBSET {2}) \cup (SUBSET {1}), {2})
ASSUME Choose("@cho: cap pow ivl 1 3 pow ivl 2 4", (SUBSET (1..3)) \cap (SUBSET (2..4)), {2, 3})
ASSUME Choose("@cho: dif pow ivl 1 3 pow ivl 2 4", (SUBSET (1..3)) \ (SUBSET (2..4)), 1..3)
ASSUME Choose("@cho: flt two pow ivl 1 4", {e \in SUBSET (1..4) : Cardinality(e) = 2}, {3, 4})
ASSUME Choose("@cho: bools", BOOLEAN, TRUE)

ASSUME Is("@mem: pow nats\tset 1 int 1", {1} \in SUBSET Nat)
ASSUME Is("@mem: seq nats\ttup 2 int 1 int 2", <<1, 2>> \in Seq(Nat))
ASSUME Is("@mem: pow ivl 1 50\tivl 1 40", (1..40) \in SUBSET (1..50))
ASSUME Is("@mem: ints\tint -1", -1 \in Int)
ASSUME Is("@mem: nats\tint -1", -1 \in Nat)
ASSUME Is("@mem: strs\tstr zq1", "zq1" \in STRING)
ASSUME Is("@mem: any\tstr zq1", "zq1" \in Any)
ASSUME Is("@mem: fns ivl 1 2 nats\ttup 2 int 3 int 4", <<3, 4>> \in [1..2 -> Nat])
ASSUME Is("@mem: rcs 2 ab7 nats zq1 strs\trcd 2 zq1 str ab7 ab7 int 4", [zq1 |-> "ab7", ab7 |-> 4] \in [ab7 : Nat, zq1 : STRING])
ASSUME Is("@siz: pow ivl 1 10", Cardinality(SUBSET (1..10)))
ASSUME Is("@siz: fns ivl 1 4 ivl 1 5", Cardinality([1..4 -> 1..5]))

Init ==
  \/ PrintT("@all: pow ivl 1 3") /\ x \in (SUBSET (1..3)) /\ PrintT(x) /\ FALSE
  \/ PrintT("@all: pow set 3 str mm3 str ab7 str zq1") /\ x \in (SUBSET {"mm3", "ab7", "zq1"}) /\ PrintT(x) /\ FALSE
  \/ PrintT("@all: pow pow set 1 mod m1") /\ x \in (SUBSET SUBSET {m1}) /\ PrintT(x) /\ FALSE
  \/ PrintT("@all: fns ivl 1 2 set 2 int 7 int 5") /\ x \in [1..2 -> {7, 5}] /\ PrintT(x) /\ FALSE
  \/ PrintT("@all: fns set 2 str ab7 str zq1 bools") /\ x \in [{"ab7", "zq1"} -> BOOLEAN] /\ PrintT(x) /\ FALSE
  \/ PrintT("@all: fns set 0 nats") /\ x \in [{} -> Nat] /\ PrintT(x) /\ FALSE
  \/ PrintT("@all: fns nats set 0") /\ x \in [Nat -> {}] /\ PrintT(x) /\ FALSE
  \/ PrintT("@all: rcs 2 ab7 ivl 1 2 zq1 bools") /\ x \in [ab7 : 1..2, zq1 : BOOLEAN] /\ PrintT(x) /\ FALSE
  \/ PrintT("@all: prd 3 ivl 1 2 set 1 mod m1 bools") /\ x \in ((1..2) \X {m1} \X BOOLEAN) /\ PrintT(x) /\ FALSE
  \/ PrintT("@all: prd 2 cup pow set 1 int 2 pow set 1 int 1 set 1 int 0") /\ x \in (((SUBSET {2}) \cup (SUBSET {1})) \X {0}) /\ PrintT(x) /\ FALSE
  \/ PrintT("@all: uni pow ivl 1 3") /\ x \in (UNION SUBSET (1..3)) /\ PrintT(x) /\ FALSE
  \/ PrintT("@all: uni set 2 set 2 int 9 int 8 set 2 int 8 int 1") /\ x \in (UNION {{9, 8}, {8, 1}}) /\ PrintT(x) /\ FALSE
  \/ PrintT("@all: uni set 2 ivl 5 6 ivl 1 5") /\ x \in (UNION {5..6, 1..5}) /\ PrintT(x) /\ FALSE
  \/ PrintT("@all: cup set 2 int 9 int 8 set 2 int 8 int 1") /\ x \in ({9, 8} \cup {8, 1}) /\ PrintT(x) /\ FALSE
  \/ PrintT("@all: cup pow set 1 int 2 pow set 1 int 1") /\ x \in ((SUBSET {2}) \cup (SUBSET {1})) /\ PrintT(x) /\ FALSE
  \/ PrintT("@all: cup fns ivl 1 1 set 1 int 3 set 1 tup 1 int 2") /\ x \in ([1..1 -> {3}] \cup {<<2>>}) /\ PrintT(x) /\ FALSE
  \/ PrintT("@all: cup set 1 tup 1 int 4 prd 2 ivl 1 2 ivl 1 1") /\ x \in ({<<4>>} \cup ((1..2) \X (1..1))) /\ PrintT(x) /\ FALSE
  \/ PrintT("@all: cap pow ivl 1 3 pow ivl 2 4") /\ x \in ((SUBSET (1..3)) \cap (SUBSET (2..4))) /\ PrintT(x) /\ FALSE
  \/ PrintT("@all: cap nats set 3 int 3 int -1 int 2") /\ x \in (Nat \cap {3, -1, 2}) /\ PrintT(x) /\ FALSE
  \/ PrintT("@all: cap seq nats prd 2 ivl 1 2 ivl 1 1") /\ x \in (Seq(Nat) \cap ((1..2) \X (1..1))) /\ PrintT(x) /\ FALSE
  \/ PrintT("@all: dif pow ivl 1 3 pow ivl 2 4") /\ x \in ((SUBSET (1..3)) \ (SUBSET (2..4))) /\ PrintT(x) /\ FALSE
  \/ PrintT("@all: dif set 3 int 5 int 4 int 3 ivl 4 4") /\ x \in ({5, 4, 3} \ (4..4)) /\ PrintT(x) /\ FALSE
  \/ PrintT("@all: flt two pow ivl 1 4") /\ x \in {e \in SUBSET (1..4) : Cardinality(e) = 2} /\ PrintT(x) /\ FALSE
  \/ PrintT("@all: flt all set 2 int 2 int 1") /\ x \in {e \in {2, 1} : TRUE} /\ PrintT(x) /\ FALSE
  \/ PrintT("@all: bools") /\ x \in (BOOLEAN) /\ PrintT(x) /\ FALSE
  \/ x = 0

Next == UNCHANGED x
=============================================================================

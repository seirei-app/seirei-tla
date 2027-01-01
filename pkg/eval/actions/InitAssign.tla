------------------------------ MODULE InitAssign ------------------------------
(* How `=`, `\in` and `\subseteq` give a variable its value in Init. Only the  *)
(* left side can be that variable, and only while it has no value yet.        *)
EXTENDS Integers

CONSTANT N
VARIABLES x, s

Is(v, e) == v = e
Among(v, S) == v \in S
Within(v, S) == v \subseteq S
Both(v, w) == Is(v, 20) /\ Within(w, {1})
AliasOfX == x
DeepAlias == AliasOfX
Value == N + 1
Even(v) == v \in 30..33 /\ v % 2 = 0

Init ==
  \/ x = 1 /\ s = {}
  \/ s = {2} /\ x = CHOOSE e \in s : TRUE
  \/ x = 3 /\ x = 3 /\ s = {}
  \/ x = 3 /\ x = 4 /\ s = {}
  \/ x = 5 /\ 5 = x /\ s = {}
  \/ x = 5 /\ x + 1 = 7 /\ s = {}
  \/ x \in {8, 6, 7, 6} /\ s = {x}
  \/ x \in 6..9 /\ x \in {7, 9, 11} /\ s = {}
  \/ x \in {} /\ s = {}
  \/ x = 10 /\ s \subseteq {1, 2, 3}
  \/ x = 11 /\ s \subseteq {1, 2} /\ s \subseteq {2, 3}
  \/ x = 11 /\ s = {1, 4} /\ s \subseteq {1, 2}
  \/ x = 12 /\ s \in SUBSET {1, 2}
  \/ x = 13 /\ s \in {{1}, {}} /\ s \in {{}, {2}}
  \/ x = 13 /\ {1} \subseteq {1, 2} /\ s = {13}
  \/ x = 13 /\ 2 \in {1} /\ s = {14}
  \/ Is(x, 14) /\ Among(s, {{1}, {2}})
  \/ Both(x, s)
  \/ DeepAlias = 21 /\ s = {AliasOfX}
  \/ DeepAlias \in {22, 23} /\ s = {DeepAlias}
  \/ LET v == x IN v = 24 /\ s = {v}
  \/ LET v == x
         w == v IN w \in {25, 26} /\ s = {w}
  \/ LET Set(e) == x = e IN Set(27) /\ s \subseteq {x}
  \/ x = Value /\ s = {N}
  \/ Even(x) /\ s = {}
  \/ x \in {i \in 40..45 : i > 43} /\ s = {}
  \/ x \in {i * i : i \in {-7, 7, 8}} /\ s = {}

Next == UNCHANGED <<x, s>>
===============================================================================

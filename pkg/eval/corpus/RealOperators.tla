---- MODULE RealOperators ----
(* Reals and RealTime. TLC evaluates both from their text, as far as it can. *)
EXTENDS RealTime
Value_now == 1
Init == now = Value_now
Next == UNCHANGED now

EReal1 == Real
EReal2 == Real = "Reals"
EReal3 == 1 \in Real
EReal4 == Real \cup {1}
EDivision1 == 1 / 2
EDivision2 == 4 / 2
EDivision3 == (1 / 2) = (1 / 2)
EDivision4 == "a" / 2
EInfinity1 == Infinity
EInfinity2 == Infinity > 1
ERTBound1 == RTBound(now' = now, now, 1, 2)
ERTnow1 == RTnow(now)
====

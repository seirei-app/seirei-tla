---------------------------- MODULE InternLater ----------------------------
(* The same set as InternFirst, but this module mentions "ab7" earlier.      *)
EXTENDS TLC

Earlier == "ab7"

ASSUME PrintT("@@ab7 zq1 mm3")
ASSUME PrintT("@set 3 str zq1 str ab7 str mm3") /\ PrintT({"zq1", "ab7", "mm3"})
ASSUME PrintT("@str ab7") /\ PrintT(CHOOSE s \in {"zq1", "ab7", "mm3"} : TRUE)
=============================================================================

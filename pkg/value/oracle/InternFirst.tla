---------------------------- MODULE InternFirst ----------------------------
(* TLC orders strings by when it first read them, so "zq1" comes first here. *)
EXTENDS TLC

ASSUME PrintT("@@zq1 ab7 mm3")
ASSUME PrintT("@set 3 str zq1 str ab7 str mm3") /\ PrintT({"zq1", "ab7", "mm3"})
ASSUME PrintT("@str zq1") /\ PrintT(CHOOSE s \in {"zq1", "ab7", "mm3"} : TRUE)
=============================================================================

----------------------- MODULE NameOrderTarget -----------------------
(* What module NameOrder instantiates. Its strings come before those of *)
(* NameOrder, which SANY analyzes later.                                *)
CONSTANTS left, right
Chosen(a) == a
Target == "target text"
Shared == "shared text"
=======================================================================

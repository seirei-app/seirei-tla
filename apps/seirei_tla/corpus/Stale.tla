---- MODULE Stale ----
VARIABLE x
Init == x = 0
Next == x' = x
(* --algorithm Stale
variables y = 0;
begin
  a: y := 1;
end algorithm *)
\* BEGIN TRANSLATION (chksum(pcal) = "aaaaaaaa" /\ chksum(tla) = "bbbbbbbb")
\* END TRANSLATION
====

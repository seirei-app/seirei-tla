---- MODULE ErrorsNextCbor ----
(* A file that is not there. TLC has no code of its own for this error. *)
EXTENDS CBOR
VARIABLE x
Init == x = 0
Next == x' = CBORDeserialize("missing.cbor")
====

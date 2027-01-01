------------------------ MODULE SplitImplicitInstance ------------------------
(* Init and Next come from an INSTANCE without a WITH. TLC substitutes each *)
(* name with itself.                                                        *)
CONSTANT K
VARIABLES u, v
INSTANCE InstanceTarget
==============================================================================

------------------------ MODULE SplitUnnamedInstance -------------------------
(* Init and Next come from an INSTANCE without a name.                      *)
VARIABLES x, y
INSTANCE InstanceTarget WITH u <- x, v <- y, K <- 1
==============================================================================

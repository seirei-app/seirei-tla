---------------------------- MODULE SequenceTarget ----------------------------
(* SequenceInstance makes an instance of this one. *)
EXTENDS Integers, SequencesExt, FiniteSetsExt
CONSTANT base

Folded(s) == FoldLeft(LAMBDA x, y : <<x, y, base>>, base, s)
Prefixed(s) == IsPrefix(<<base>>, <<base>> \o s)
Replaced(s) == ReplaceAllSubSeqs("x", "a", s)
Subsets(k) == kSubset(k, {base, 1, 2})
=============================================================================

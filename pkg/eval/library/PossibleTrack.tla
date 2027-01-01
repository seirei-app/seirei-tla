---------------------------- MODULE PossibleTrack ----------------------------
EXTENDS Integers, Sequences, TLC, TLCExt, _Possible

Now == ToString(TLCGet("s:_possible"))
Clear == TLCSet("s:_possible", <<>>)

E1 == <<Clear, _Track(TRUE, "b"), Now, _Track(FALSE, "a"), Now, _Track(TRUE, "a"), Now, _Track(FALSE, "a"), Now, _Track(TRUE, "b"), Now>>
E2 == <<Clear, _Track(FALSE, "z"), _Track(TRUE, "y"), _Track(TRUE, "z"), _Track(FALSE, "x"), Now>>
E3 == _Track(1, "b")
E4 == _Track(1 \div 0, "b")
E5 == <<Clear, _Track(TRUE, "z"), _Track(TRUE, "y"), _Track(FALSE, "z"), Now>>
=============================================================================

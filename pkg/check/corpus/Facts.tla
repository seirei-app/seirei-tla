---- MODULE Facts ----
\* What `TLCGet` answers for each name in each place. The values for the time and the folder of the tools are left out.
EXTENDS Integers, Sequences, TLC
CONSTANT Get(_)
VARIABLE x

Level(t) == PrintT(<<t, "level", TLCGet("level")>>)
Distinct(t) == PrintT(<<t, "distinct", TLCGet("distinct")>>)
Generated(t) == PrintT(<<t, "generated", TLCGet("generated")>>)
Queue(t) == PrintT(<<t, "queue", TLCGet("queue")>>)
Diameter(t) == PrintT(<<t, "diameter", TLCGet("diameter")>>)
Duration(t) == PrintT(<<t, "duration", TLCGet("duration") \in 0..60>>)
Stats(t) == PrintT(<<t, [TLCGet("stats") EXCEPT !.duration = 0]>>)
Config(t) == PrintT(<<t, [TLCGet("config") EXCEPT !.install = ""]>>)
Spec(t) == PrintT(<<t, TLCGet("spec")>>)
Action(t) == PrintT(<<t, TLCGet("action")>>)
Registers(t) == TLCSet(3, t) /\ PrintT(<<t, TLCGet("all")>>)
Named(t) == TLCSet("s:name", t) /\ PrintT(<<t, TLCGet("all:named"), TLCGet("s:name")>>)
NoRegisters(t) == PrintT(<<t, TLCGet("all"), TLCGet("all:named")>>)
Revision(t) == PrintT(<<t, DOMAIN TLCGet("revision")>>)
Initial(t) == PrintT(<<t, TLCGet("initial")>>)
Mode(t) == PrintT(<<t, TLCGet("mode")>>)
Unknown(t) == PrintT(<<t, TLCGet("nonsense")>>)
UnknownNamed(t) == PrintT(<<t, TLCGet("s:nonsense")>>)
Negative(t) == PrintT(<<t, TLCGet(-1)>>)
NoName(t) == PrintT(<<t, TLCGet(TRUE)>>)
EvalLevel(t) == PrintT(<<t, TLCEval(TLCGet("level")), TLCEval(TLCGet("distinct"))>>)
Nothing(t) == TRUE

Init == x \in {0, 1} /\ Get("init")
Up == x < 3 /\ x' = x + 1 /\ Get("next")
Back == x = 2 /\ x' \in {0, 1} /\ Get("back")
Next == Up \/ Back
Constraint == Get("constraint")
ActionConstraint == Get("action constraint")
Invariant == Get("invariant")
Property == [][Get("property")]_x
Implied == x >= 0 /\ Get("implied init")
Wrong == x # 2
Alias == [x |-> x, get |-> Get("alias")]
Post == TLCGet("distinct") >= 0 /\ Get("postcondition")
ASSUME Get("assume")
====

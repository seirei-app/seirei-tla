---- MODULE ValuesInvariant_TTrace ----
EXTENDS Values, Sequences, TLCExt, Toolbox, Naturals, TLC, Values_TEConstants

_expression ==
    LET Values_TEExpression == INSTANCE Values_TEExpression
    IN Values_TEExpression!expression
----

_trace ==
    LET Values_TETrace == INSTANCE Values_TETrace
    IN Values_TETrace!trace
----

_inv ==
    ~(
        TLCGet("level") = Len(_TETrace)
        /\
        v = (25)
        /\
        w = (-2..-1)
    )
----

_init ==
    /\ v = _TETrace[1].v
    /\ w = _TETrace[1].w
----

_next ==
    /\ \E i,j \in DOMAIN _TETrace:
        /\ \/ /\ j = i + 1
              /\ i = TLCGet("level")
        /\ v  = _TETrace[i].v
        /\ v' = _TETrace[j].v
        /\ w  = _TETrace[i].w
        /\ w' = _TETrace[j].w

\* Uncomment the ASSUME below to write the states of the error trace
\* to the given file in Json format. Note that you can pass any tuple
\* to `JsonSerialize`. For example, a sub-sequence of _TETrace.
    \* ASSUME
    \*     LET J == INSTANCE Json
    \*         IN J!JsonSerialize("ValuesInvariant_TTrace.json", _TETrace)

=============================================================================

 Note that you can extract this module `Values_TEExpression`
  to a dedicated file to reuse `expression` (the module in the 
  dedicated `Values_TEExpression.tla` file takes precedence 
  over the module `Values_TEExpression` below).

---- MODULE Values_TEExpression ----
EXTENDS Values, Sequences, TLCExt, Toolbox, Naturals, TLC, Values_TEConstants

expression == 
    [
        \* To hide variables of the `Values` spec from the error trace,
        \* remove the variables below.  The trace will be written in the order
        \* of the fields of this record.
        v |-> v
        ,w |-> w
        
        \* Put additional constant-, state-, and action-level expressions here:
        \* ,_stateNumber |-> _TEPosition
        \* ,_vUnchanged |-> v = v'
        
        \* Format the `v` variable as Json value.
        \* ,_vJson |->
        \*     LET J == INSTANCE Json
        \*     IN J!ToJson(v)
        
        \* Lastly, you may build expressions over arbitrary sets of states by
        \* leveraging the _TETrace operator.  For example, this is how to
        \* count the number of times a spec variable changed up to the current
        \* state in the trace.
        \* ,_vModCount |->
        \*     LET F[s \in DOMAIN _TETrace] ==
        \*         IF s = 1 THEN 0
        \*         ELSE IF _TETrace[s].v # _TETrace[s-1].v
        \*             THEN 1 + F[s-1] ELSE F[s-1]
        \*     IN F[_TEPosition - 1]
    ]

=============================================================================



Parsing and semantic processing can take forever if the trace below is long.
 In this case, it is advised to uncomment the module below to deserialize the
 trace from a generated binary file.

\*
\*---- MODULE Values_TETrace ----
\*EXTENDS Values, IOUtils, TLC, Values_TEConstants
\*
\*trace == IODeserialize("ValuesInvariant_TTrace.bin", TRUE)
\*
\*=============================================================================
\*

---- MODULE Values_TETrace ----
EXTENDS Values, TLC, Values_TEConstants

trace == 
    <<
    ([v |-> 0,w |-> 0]),
    ([v |-> 1,w |-> -3]),
    ([v |-> 2,w |-> 2147483647]),
    ([v |-> 3,w |-> TRUE]),
    ([v |-> 4,w |-> "text"]),
    ([v |-> 5,w |-> "q\"b\\n"]),
    ([v |-> 6,w |-> {}]),
    ([v |-> 7,w |-> <<>>]),
    ([v |-> 8,w |-> {1, 2}]),
    ([v |-> 9,w |-> 3..5]),
    ([v |-> 10,w |-> {"b", "a"}]),
    ([v |-> 11,w |-> <<1, <<"x">>>>]),
    ([v |-> 12,w |-> {m1, m2}]),
    ([v |-> 13,w |-> t_1]),
    ([v |-> 14,w |-> [b |-> 1, a |-> {TRUE}]]),
    ([v |-> 15,w |-> <<1, 2>>]),
    ([v |-> 16,w |-> (0 :> 0 @@ 1 :> 1)]),
    ([v |-> 17,w |-> (m1 :> "m" @@ m2 :> "m")]),
    ([v |-> 18,w |-> [j |-> 2, k |-> 1]]),
    ([v |-> 19,w |-> (<<1, 2>> :> "pair")]),
    ([v |-> 20,w |-> <<>>]),
    ([v |-> 21,w |-> {{}, {1}, {2}, {1, 2}}]),
    ([v |-> 22,w |-> {4, 5}]),
    ([v |-> 23,w |-> {[f |-> 1], [f |-> 2]}]),
    ([v |-> 24,w |-> {<<1, 2>>, <<1, 3>>}]),
    ([v |-> 25,w |-> -2..-1])
    >>
----


=============================================================================

---- MODULE Values_TEConstants ----
EXTENDS Values

CONSTANTS m1, m2

=============================================================================

---- CONFIG ValuesInvariant_TTrace ----
CONSTANTS
    Models = { m1 , m2 }
    t_1 = t_1
    m1 = m1
    m2 = m2
    t_1 = t_1

INVARIANT
    _inv

CHECK_DEADLOCK
    \* CHECK_DEADLOCK off because of PROPERTY or INVARIANT above.
    FALSE

INIT
    _init

NEXT
    _next

CONSTANT
    _TETrace <- _trace

ALIAS
    _expression
=============================================================================
\* Generated on a day
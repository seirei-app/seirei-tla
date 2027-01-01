---- MODULE WideInvariant_TTrace ----
EXTENDS Wide, Sequences, TLCExt, Toolbox, Naturals, TLC, Wide_TEConstants

_expression ==
    LET Wide_TEExpression == INSTANCE Wide_TEExpression
    IN Wide_TEExpression!expression
----

_trace ==
    LET Wide_TETrace == INSTANCE Wide_TETrace
    IN Wide_TETrace!trace
----

_inv ==
    ~(
        TLCGet("level") = Len(_TETrace)
        /\
        g = ({a, {b, c}})
        /\
        h = (3)
    )
----

_init ==
    /\ g = _TETrace[1].g
    /\ h = _TETrace[1].h
----

_next ==
    /\ \E i,j \in DOMAIN _TETrace:
        /\ \/ /\ j = i + 1
              /\ i = TLCGet("level")
        /\ g  = _TETrace[i].g
        /\ g' = _TETrace[j].g
        /\ h  = _TETrace[i].h
        /\ h' = _TETrace[j].h

\* Uncomment the ASSUME below to write the states of the error trace
\* to the given file in Json format. Note that you can pass any tuple
\* to `JsonSerialize`. For example, a sub-sequence of _TETrace.
    \* ASSUME
    \*     LET J == INSTANCE Json
    \*         IN J!JsonSerialize("WideInvariant_TTrace.json", _TETrace)

=============================================================================

 Note that you can extract this module `Wide_TEExpression`
  to a dedicated file to reuse `expression` (the module in the 
  dedicated `Wide_TEExpression.tla` file takes precedence 
  over the module `Wide_TEExpression` below).

---- MODULE Wide_TEExpression ----
EXTENDS Wide, Sequences, TLCExt, Toolbox, Naturals, TLC, Wide_TEConstants

expression == 
    [
        \* To hide variables of the `Wide` spec from the error trace,
        \* remove the variables below.  The trace will be written in the order
        \* of the fields of this record.
        g |-> g
        ,h |-> h
        
        \* Put additional constant-, state-, and action-level expressions here:
        \* ,_stateNumber |-> _TEPosition
        \* ,_gUnchanged |-> g = g'
        
        \* Format the `g` variable as Json value.
        \* ,_gJson |->
        \*     LET J == INSTANCE Json
        \*     IN J!ToJson(g)
        
        \* Lastly, you may build expressions over arbitrary sets of states by
        \* leveraging the _TETrace operator.  For example, this is how to
        \* count the number of times a spec variable changed up to the current
        \* state in the trace.
        \* ,_gModCount |->
        \*     LET F[s \in DOMAIN _TETrace] ==
        \*         IF s = 1 THEN 0
        \*         ELSE IF _TETrace[s].g # _TETrace[s-1].g
        \*             THEN 1 + F[s-1] ELSE F[s-1]
        \*     IN F[_TEPosition - 1]
    ]

=============================================================================



Parsing and semantic processing can take forever if the trace below is long.
 In this case, it is advised to uncomment the module below to deserialize the
 trace from a generated binary file.

\*
\*---- MODULE Wide_TETrace ----
\*EXTENDS Wide, IOUtils, TLC, Wide_TEConstants
\*
\*trace == IODeserialize("WideInvariant_TTrace.bin", TRUE)
\*
\*=============================================================================
\*

---- MODULE Wide_TETrace ----
EXTENDS Wide, TLC, Wide_TEConstants

trace == 
    <<
    ([g |-> a,h |-> 1]),
    ([g |-> {a, {b, c}},h |-> 2]),
    ([g |-> {a, {b, c}},h |-> 3])
    >>
----


=============================================================================

---- MODULE Wide_TEConstants ----
EXTENDS Wide

CONSTANTS b, c

=============================================================================

---- CONFIG WideInvariant_TTrace ----
CONSTANTS
    a = a
    N = { b , c }
    a = a
    b = b
    c = c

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
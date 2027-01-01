---- MODULE TurnsDeadlock_TTrace ----
EXTENDS Turns, Sequences, TLCExt, Toolbox, Naturals, TLC, Turns_TEConstants

_expression ==
    LET Turns_TEExpression == INSTANCE Turns_TEExpression
    IN Turns_TEExpression!expression
----

_trace ==
    LET Turns_TETrace == INSTANCE Turns_TETrace
    IN Turns_TETrace!trace
----

_inv ==
    ~(
        TLCGet("level") = Len(_TETrace)
        /\
        last = (p2)
        /\
        step = (4)
        /\
        turn = (p1)
    )
----

_init ==
    /\ last = _TETrace[1].last
    /\ step = _TETrace[1].step
    /\ turn = _TETrace[1].turn
----

_next ==
    /\ \E i,j \in DOMAIN _TETrace:
        /\ \/ /\ j = i + 1
              /\ i = TLCGet("level")
        /\ last  = _TETrace[i].last
        /\ last' = _TETrace[j].last
        /\ step  = _TETrace[i].step
        /\ step' = _TETrace[j].step
        /\ turn  = _TETrace[i].turn
        /\ turn' = _TETrace[j].turn

\* Uncomment the ASSUME below to write the states of the error trace
\* to the given file in Json format. Note that you can pass any tuple
\* to `JsonSerialize`. For example, a sub-sequence of _TETrace.
    \* ASSUME
    \*     LET J == INSTANCE Json
    \*         IN J!JsonSerialize("TurnsDeadlock_TTrace.json", _TETrace)

=============================================================================

 Note that you can extract this module `Turns_TEExpression`
  to a dedicated file to reuse `expression` (the module in the 
  dedicated `Turns_TEExpression.tla` file takes precedence 
  over the module `Turns_TEExpression` below).

---- MODULE Turns_TEExpression ----
EXTENDS Turns, Sequences, TLCExt, Toolbox, Naturals, TLC, Turns_TEConstants

expression == 
    [
        \* To hide variables of the `Turns` spec from the error trace,
        \* remove the variables below.  The trace will be written in the order
        \* of the fields of this record.
        last |-> last
        ,step |-> step
        ,turn |-> turn
        
        \* Put additional constant-, state-, and action-level expressions here:
        \* ,_stateNumber |-> _TEPosition
        \* ,_lastUnchanged |-> last = last'
        
        \* Format the `last` variable as Json value.
        \* ,_lastJson |->
        \*     LET J == INSTANCE Json
        \*     IN J!ToJson(last)
        
        \* Lastly, you may build expressions over arbitrary sets of states by
        \* leveraging the _TETrace operator.  For example, this is how to
        \* count the number of times a spec variable changed up to the current
        \* state in the trace.
        \* ,_lastModCount |->
        \*     LET F[s \in DOMAIN _TETrace] ==
        \*         IF s = 1 THEN 0
        \*         ELSE IF _TETrace[s].last # _TETrace[s-1].last
        \*             THEN 1 + F[s-1] ELSE F[s-1]
        \*     IN F[_TEPosition - 1]
    ]

=============================================================================



Parsing and semantic processing can take forever if the trace below is long.
 In this case, it is advised to uncomment the module below to deserialize the
 trace from a generated binary file.

\*
\*---- MODULE Turns_TETrace ----
\*EXTENDS Turns, IOUtils, TLC, Turns_TEConstants
\*
\*trace == IODeserialize("TurnsDeadlock_TTrace.bin", TRUE)
\*
\*=============================================================================
\*

---- MODULE Turns_TETrace ----
EXTENDS Turns, TLC, Turns_TEConstants

trace == 
    <<
    ([last |-> none,step |-> 0,turn |-> p1]),
    ([last |-> p1,step |-> 1,turn |-> p2]),
    ([last |-> p2,step |-> 2,turn |-> p1]),
    ([last |-> p1,step |-> 3,turn |-> p2]),
    ([last |-> p2,step |-> 4,turn |-> p1])
    >>
----


=============================================================================

---- MODULE Turns_TEConstants ----
EXTENDS Turns

CONSTANTS p1, p2, p3, a, free

=============================================================================

---- CONFIG TurnsDeadlock_TTrace ----
CONSTANTS
    Procs = { p1 , p2 , p3 }
    none = none
    Limit = 4
    Weight ( 1 , 2 ) = 3
    Weight ( a , "b" ) = { none }
    Unused = free
    Replaced <- Small
    p1 = p1
    p2 = p2
    p3 = p3
    none = none
    a = a
    free = free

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
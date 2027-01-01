----------------------------- MODULE FilesNumbers -----------------------------
EXTENDS Integers, Sequences, TLC, IOUtils
CONSTANT m
\* Java has the variables in the order of a hash table. These names come first, so that they have their own.
Known == [EMPTY |-> 1, SEIREI_TEST |-> 2]
EI1 == IOEnv
EI2 == IOEnv.EMPTY
EI3 == IOEnv.NOPE
EI4 == atoi("+5")
EI5 == atoi("2147483648")
EI6 == atoi("-2147483648")
EI7 == atoi(" 5")
EI8 == atoi("")
EI10 == atoi("-")
EI11 == atoi("0012")
EI12 == atoi(m)
EI13 == zeroPadN(42, 5)
EI14 == zeroPadN(-4, 5)
EI15 == zeroPadN(123, 2)
=============================================================================

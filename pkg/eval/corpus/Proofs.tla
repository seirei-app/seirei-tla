---------------------------- MODULE Proofs ----------------------------
(* Nothing in a proof can be evaluated, and nothing in it changes what  *)
(* the definitions around it mean.                                     *)
EXTENDS ProofsTarget
VARIABLE x

Value_x == 4
Init == x = Value_x

Double(n) == n + n
FieldsHere(f, g) == TRUE
Plain == [g |-> 1, f |-> 2]

LEMMA Basic == ASSUME NEW c \in Nat PROVE c + 1 > c
<1> DEFINE Shift(y) == y + c
           Huge == c * 3000000000
           Real == 1.5
           Word == "proof word two"
<1>1. TAKE q \in Nat
<1>2. PICK z \in Nat : z = Shift(Huge)
  BY DEF Shift, Huge
<1>3. \A w \in {"proof word one", "proof word two"} : w = Word
  OBVIOUS
<1>4. QED

THEOREM Fact == Double(2) = 4
<1> I == INSTANCE ProofsTarget WITH Width <- 7
<1> INSTANCE ProofsTarget WITH Width <- 8
<1>1. I!Wide(1) = 8
  <2>1. CASE 2 > 1
    BY Fact
  <2>2. QED
<1>2. HAVE TRUE
<1>. QED

THEOREM Moving == x = 4 => Double(x) = 8
PROOF BY DEF Double

USE DEF Double

EDouble == Double(x)
EFact == Fact
EFactPart == Fact!1
EMoving == Moving
EWritten == Written
EPlain == Plain
EWide == Wide(x)
EWordOrder == CHOOSE w \in {"proof word one", "proof word two"} : TRUE
EWords == {"never in a proof", "proof word one", "proof word two"}
EStep == {n \in 1..3 : Double(n) > 3}
ELambda == LET Ap(Op(_), n) == Op(n) IN Ap(LAMBDA a : a + x, 1)
ETuple == CHOOSE t \in {<<"proof word one", 1>>, <<"proof word two", 1>>} : TRUE
EFails == 1 \div (x - 4)
=======================================================================

------------------------------ MODULE JsonFiles ------------------------------
EXTENDS Integers, Sequences, TLC, Json, IOUtils
\* TLC shares the names of this record between all of its results and sorts them in place. These come first, so that
\* the names have their order already. See the README.
Outcome == [exitValue |-> 0, stdout |-> "", stderr |-> ""]
Text == [format |-> "TXT", charset |-> "UTF-8"]
Replace == [format |-> "TXT", charset |-> "UTF-8", openOptions |-> <<"CREATE", "WRITE", "TRUNCATE_EXISTING">>]
ReadText(file) == Deserialize(file, Text).stdout
EA1 == JsonDeserialize("files/bad.json")
EA2 == ndJsonDeserialize("files/nd.json")
EA3 == JsonDeserialize("files/none.json")
EA4 == JsonDeserialize("files")
EA5 == JsonDeserialize(1)
EA6 == JsonDeserialize("")
EA7 == ndJsonDeserialize("files/none")
EA8 == ndJsonDeserialize(1)
EB1 == JsonSerialize("files/new/a/x.json", <<1, "a">>) /\ ReadText("files/new/a/x.json").stdout = "[1,\"a\"]"
EB2 == JsonSerialize("files/x.json", {1})
EB3 == JsonSerialize("files/x.json", 1)
EB4 == <<JsonSerialize("files/x.json", [a |-> 1]), ReadText("files/x.json")>>
EB5 == <<JsonSerialize("files/x.json", [i \in 1..2 |-> i]), ReadText("files/x.json")>>
EB6 == <<JsonSerialize("files/x.json", [i \in {"p", "q"} |-> i]), ReadText("files/x.json")>>
EB7 == JsonSerialize("files/x.json", [i \in 0..2 |-> i])
EB8 == <<JsonSerialize("files/x.json", [i \in {} |-> i]), ReadText("files/x.json")>>
EB9 == JsonSerialize("files/x.json", "a")
EB10 == JsonSerialize("files", <<1>>)
EB11 == JsonSerialize(1, <<1>>)
EB12 == <<JsonSerialize("files/x.json", <<Nat>>), ReadText("files/x.json")>>
EC1 == <<ndJsonSerialize("files/y.json", <<1, <<2>>, "a\nb">>), ReadText("files/y.json")>>
EC2 == <<ndJsonSerialize("files/y.json", <<>>), ReadText("files/y.json")>>
EC3 == ndJsonSerialize("files/y.json", [a |-> 1])
EC4 == ndJsonSerialize("files/y.json", {1})
EC5 == <<ndJsonSerialize("files/y.json", [i \in 1..2 |-> i]), ReadText("files/y.json")>>
EC6 == <<ndJsonSerialize("files/y.json", <<1, Nat>>), ReadText("files/y.json")>>
EC7 == ndJsonSerialize("files/x.json/y", <<1>>)
EC8 == JsonSerialize("files/x.json/y", <<1>>)
EC9 == JsonSerialize("files/x.json/y/z", <<1>>)
EJ1 == JsonDeserialize("files/n255.json") = <<>>
EJ2 == JsonDeserialize("files/n256.json") = <<>>
EJ3 == JsonDeserialize("files/o255.json") = <<>>
EJ4 == JsonDeserialize("files/o256.json") = <<>>
EK1 == LET r == JsonDeserialize("files/d1000.json") IN IF Len(ToString(r)) > 40 THEN Len(r[1]) ELSE r
EK2 == LET r == JsonDeserialize("files/d1023.json") IN IF Len(ToString(r)) > 40 THEN Len(r[1]) ELSE r
EK3 == LET r == JsonDeserialize("files/d1024.json") IN IF Len(ToString(r)) > 40 THEN Len(r[1]) ELSE r
EK4 == LET r == JsonDeserialize("files/d1025.json") IN IF Len(ToString(r)) > 40 THEN Len(r[1]) ELSE r
EK5 == LET r == JsonDeserialize("files/x1e9999.json") IN IF Len(ToString(r)) > 40 THEN Len(r[1]) ELSE r
EK6 == LET r == JsonDeserialize("files/x1e10000.json") IN IF Len(ToString(r)) > 40 THEN Len(r[1]) ELSE r
EK7 == LET r == JsonDeserialize("files/x1e10001.json") IN IF Len(ToString(r)) > 40 THEN Len(r[1]) ELSE r
EK8 == LET r == JsonDeserialize("files/x1e99999999999.json") IN IF Len(ToString(r)) > 40 THEN Len(r[1]) ELSE r
EK9 == LET r == JsonDeserialize("files/x1e-10000.json") IN IF Len(ToString(r)) > 40 THEN Len(r[1]) ELSE r
EK10 == LET r == JsonDeserialize("files/x1e-9999.json") IN IF Len(ToString(r)) > 40 THEN Len(r[1]) ELSE r
EK11 == LET r == JsonDeserialize("files/x1.5e10000.json") IN IF Len(ToString(r)) > 40 THEN Len(r[1]) ELSE r
EK12 == LET r == JsonDeserialize("files/x1e-99999999999.json") IN IF Len(ToString(r)) > 40 THEN Len(r[1]) ELSE r
EK13 == LET r == JsonDeserialize("files/x1e2147483648.json") IN IF Len(ToString(r)) > 40 THEN Len(r[1]) ELSE r
EM1 == JsonDeserialize("files/given.json")
EM2 == ndJsonDeserialize("files/nd.json")
EM3 == JsonSerialize("files/r.json", <<1, "a", [b |-> TRUE]>>) /\ JsonDeserialize("files/r.json") = <<1, "a", [b |-> TRUE]>>
EM4 == ndJsonSerialize("files/r.json", <<1, "a">>) /\ ndJsonDeserialize("files/r.json") = <<1, "a">>
EM5 == JsonSerialize("files/q.json", <<1, Nat>>)
EM6 == ReadText("files/q.json")
EM7 == ndJsonSerialize("files/q.json", <<1, Nat, 2>>)
EM8 == ReadText("files/q.json")
EM9 == ndJsonSerialize("files/new/b/y.json", <<{2, 1}>>)
EM10 == JsonSerialize("files/x.json", 3 :> 1 @@ 2 :> 5 @@ 1 :> 7)
EM11 == ndJsonSerialize("files/x.json", 3)
EM12 == ndJsonSerialize(3, <<1>>)
=============================================================================

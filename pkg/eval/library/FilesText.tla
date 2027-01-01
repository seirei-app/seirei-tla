------------------------------ MODULE FilesText ------------------------------
EXTENDS Integers, Sequences, TLC, IOUtils, Json
\* TLC shares the names of this record between all of its results and sorts them in place. These come first, so that
\* the names have their order already. See the README.
Outcome == [exitValue |-> 0, stdout |-> "", stderr |-> ""]
Text == [format |-> "TXT", charset |-> "UTF-8"]
Replace == [format |-> "TXT", charset |-> "UTF-8", openOptions |-> <<"CREATE", "WRITE", "TRUNCATE_EXISTING">>]
Lines == [format |-> "NDJSON", charset |-> "UTF-8", openOptions |-> <<"CREATE", "WRITE", "TRUNCATE_EXISTING">>]
ReadText(file) == Deserialize(file, Text).stdout
EF1 == ReadText("files/none.txt")
EF2 == ReadText("files/bad.txt")
EF3 == ReadText("files")
EF5 == Deserialize("files/t.csv", [format |-> "TXT"])
EF6 == Deserialize("files/t.csv", [charset |-> "UTF-8"])
EF7 == Deserialize("files/t.csv", [format |-> "XML"])
EF8 == Deserialize("files/t.csv", 1)
EF9 == Deserialize(1, Text)
EF10 == Deserialize("files/t.csv", [format |-> 1])
EF11 == Deserialize("files/t.csv", [format |-> "TXT", charset |-> 1])
EF12 == Deserialize("files/t.csv", [format |-> "TXT", charset |-> "US-ASCII"])
EF13 == Deserialize("files/bad.txt", [format |-> "TXT", charset |-> "ISO-8859-1"])
EF14 == Deserialize("files/t.csv", <<1>>)
EF16 == Deserialize("files/t.csv", [format |-> "NDJSON", charset |-> "UTF-8"])
EF17 == Deserialize("files/t.csv", [i \in {"format"} |-> "TXT"])
EF18 == Deserialize("files/t.csv", "format" :> "TXT" @@ "charset" :> "UTF-8")
EF19 == Deserialize("files/t.csv", [format |-> "TXT", charset |-> "no pe"])
EF20 == Deserialize("", Text)
EF21 == Deserialize("files/t.csv", [format |-> "TXT", charset |-> ""])
EG1 == Serialize("héé", "files/z.txt", Replace)
EG2 == ReadText("files/z.txt")
EG3 == Serialize("x", "files/z.txt", [Replace EXCEPT !.openOptions = <<"CREATE_NEW">>])
EG4 == Serialize("x", "files/z.txt", [Replace EXCEPT !.openOptions = <<"CREATE_NEW", "WRITE">>])
EG5 == Serialize("x", "files/z1.txt", [Replace EXCEPT !.openOptions = <<"WRITE">>])
EG6 == <<Serialize("x", "files/z.txt", [Replace EXCEPT !.openOptions = <<"WRITE">>]), ReadText("files/z.txt")>>
EG7 == <<Serialize("x", "files/z.txt", [Replace EXCEPT !.openOptions = <<"APPEND">>]), ReadText("files/z.txt")>>
EG8 == <<Serialize("x", "files/z.txt", [Replace EXCEPT !.openOptions = <<>>]), ReadText("files/z.txt")>>
EG9 == Serialize("x", "files/z.txt", [Replace EXCEPT !.openOptions = <<"NOPE">>])
EG10 == Serialize("x", "files/z.txt", [Replace EXCEPT !.openOptions = <<"READ">>])
EG11 == Serialize("x", "files/z.txt", [Replace EXCEPT !.openOptions = <<"APPEND", "TRUNCATE_EXISTING">>])
EG12 == <<Serialize("x", "files/z.txt", [Replace EXCEPT !.openOptions = <<"TRUNCATE_EXISTING">>]), ReadText("files/z.txt")>>
EG13 == <<Serialize("x", "files/z2.txt", [Replace EXCEPT !.openOptions = <<"CREATE">>]), ReadText("files/z2.txt")>>
EG14 == <<Serialize("x", "files/z3.txt", [Replace EXCEPT !.openOptions = <<>>]), ReadText("files/z3.txt")>>
EG15 == <<Serialize("xy", "files/z3.txt", [Replace EXCEPT !.openOptions = <<"CREATE">>]), ReadText("files/z3.txt")>>
EG16 == Serialize("x", "files/no/z.txt", Replace)
EG17 == Serialize("x", "files", Replace)
EG18 == Serialize("x", "files/z.txt", [Replace EXCEPT !.openOptions = {"CREATE"}])
EG19 == Serialize("x", "files/z.txt", [Replace EXCEPT !.openOptions = <<1>>])
EG20 == Serialize(1, "files/z.txt", Replace)
EG21 == Serialize("x", 1, Replace)
EG22 == Serialize("x", "files/z.txt", 1)
EG23 == Serialize("x", "files/z.txt", [format |-> "TXT"])
EG24 == Serialize("x", "files/z.txt", [a |-> "TXT"])
EG25 == Serialize("x", "files/z.txt", [format |-> "XML"])
EG26 == Serialize("é", "files/z.txt", [Replace EXCEPT !.charset = "US-ASCII"])
EG27 == <<Serialize("é", "files/z.txt", [Replace EXCEPT !.charset = "ISO-8859-1"]), Deserialize("files/z.txt", [Text EXCEPT !.charset = "ISO-8859-1"])>>
EG29 == Serialize("x", "files/z.txt", 1 \div 0)
EG30 == Serialize("x", "files/z.txt", [Replace EXCEPT !.openOptions = <<"CREATE", "SYNC", "DSYNC", "SPARSE">>])
EG33 == Serialize("x", "files/z.txt", [Replace EXCEPT !.openOptions = <<"CREATE", "CREATE">>])
EG34 == Serialize("x", "files/z9.txt", [Replace EXCEPT !.openOptions = <<"APPEND">>])
EG35 == <<Serialize("x", "files/z9.txt", [Replace EXCEPT !.openOptions = <<"CREATE", "APPEND">>]), ReadText("files/z9.txt")>>
EH1 == <<Serialize(<<1, [a |-> 2]>>, "files/n.txt", Lines), ReadText("files/n.txt")>>
EH2 == Serialize(1, "files/n.txt", Lines)
EH3 == Serialize(<<1>>, 1, Lines)
EH4 == Serialize(<<1>>, "files/n.txt", [Lines EXCEPT !.openOptions = <<"CREATE_NEW">>])
EH5 == Serialize(<<1>>, "files/n.txt", [Lines EXCEPT !.openOptions = <<"CREATE_NEW", "WRITE">>])
EH7 == Serialize(<<1>>, "files/n.txt", [format |-> "NDJSON"])
EH8 == Serialize(<<Nat>>, "files/n.txt", Lines)
EH9 == Serialize(<<1>>, "files/no/n.txt", Lines)
EH10 == <<Serialize([i \in 1..2 |-> i], "files/n.txt", [Lines EXCEPT !.openOptions = <<"CREATE", "APPEND">>]), ReadText("files/n.txt")>>
EH11 == <<Serialize(<<"é">>, "files/n.txt", [Lines EXCEPT !.charset = "US-ASCII"]), ReadText("files/n.txt")>>
EH12 == Serialize(<<1>>, "files/n.txt", [Lines EXCEPT !.openOptions = {1}])
EH13 == Serialize(<<1>>, "files/n.txt", "format" :> "NDJSON" @@ "charset" :> "UTF-8" @@ "openOptions" :> <<>>)
EH14 == Serialize("x", "files/z.txt", "format" :> "TXT" @@ "charset" :> "UTF-8" @@ "openOptions" :> <<>>)
EH15 == Serialize(<<1>>, "files/n.txt", [Lines EXCEPT !.openOptions = <<"NOPE">>])
EH16 == Serialize(<<1>>, "files/n.txt", [Lines EXCEPT !.openOptions = <<"READ">>])
EH17 == Serialize("x", "files/z.txt", [format |-> 1])
EN1 == Serialize(<<"ab", "é", "c">>, "files/asc", [Lines EXCEPT !.charset = "US-ASCII"])
EN2 == Serialize(<<"12345678">>, "files/o", Lines)
EN3 == Serialize(<<"a">>, "files/o", [Lines EXCEPT !.openOptions = <<"CREATE">>])
EN4 == ReadText("files/o")
EN5 == Serialize("\n\t", "files/o", [Replace EXCEPT !.charset = "utf-8"])
EN6 == Deserialize("files/o", [Text EXCEPT !.charset = "latin1"])
EN7 == Serialize("x", "files/o", [Replace EXCEPT !.charset = "a b"])
EN8 == Serialize("x", "files/o", [Replace EXCEPT !.charset = {1}])
EN9 == Serialize("x", "files/given.json/z", Replace)
EN10 == Deserialize("files/given.json/z", Text)
EN11 == Deserialize("files/given.json", Text)
EN12 == Serialize("", "files/o", Replace)
EN13 == ReadText("files/o")
EN14 == Serialize([a |-> 1], "files/o", Lines)
EN15 == Serialize(<<>>, "files/o", Lines)
EN16 == Deserialize({1}, Text)
EN17 == Deserialize(SUBSET {1}, Text)
EN18 == Deserialize([i \in {"a"} |-> i], Text)
EN19 == Deserialize(1..2, Text)
EN20 == Deserialize(Nat, Text)
EN21 == Deserialize(TRUE, Text)
EN22 == Deserialize({1} \X {2}, Text)
EN23 == Deserialize([{1} -> {2}], Text)
EN24 == Deserialize([a : {2}], Text)
EN25 == Deserialize("files/asc2", [Text EXCEPT !.charset = 5])
EN26 == Serialize("x", "files/o", <<1>>)
EN27 == Serialize("x", "files/o", <<>>)
EN28 == Deserialize("files/o", [i \in {} |-> i])
EN29 == Deserialize("files/cut.txt", Text)
EN30 == Deserialize("files/cut2.txt", Text)
=============================================================================

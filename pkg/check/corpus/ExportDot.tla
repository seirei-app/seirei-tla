---- MODULE ExportDot ----
EXTENDS Export, _DotTrace, IOUtils
Post == _DotTrace
Read == Exported => LET t == Deserialize("trace.dot", [format |-> "TXT", charset |-> "UTF-8"]) IN PrintT(t.stdout)
====

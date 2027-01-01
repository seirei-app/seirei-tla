---- MODULE ExportTla ----
EXTENDS Export, _TLAPlusCounterExample, IOUtils
Post == _TLAPlusCounterExample
Read == Exported => LET t == Deserialize("trace.tla", [format |-> "TXT", charset |-> "UTF-8"]) IN PrintT(t.stdout)
====

---- MODULE ExportActions ----
EXTENDS Export, _TLCActionTrace, IOUtils
Post == _TLCTrace
Read == Exported => LET t == Deserialize("trace.tla", [format |-> "TXT", charset |-> "UTF-8"]) IN PrintT(t.stdout)
====

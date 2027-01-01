---- MODULE ExportJson ----
EXTENDS Export, _JsonTrace, Json
Post == _JsonTrace
Read == Exported => PrintT(JsonDeserialize("trace.json"))
====

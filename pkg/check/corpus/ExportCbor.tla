---- MODULE ExportCbor ----
EXTENDS Export, _CBORTrace, CBOR
Post == _CBORTrace
Read == Exported => PrintT(CBORDeserialize("trace.cbor"))
====

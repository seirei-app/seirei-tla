---- MODULE ExportTlc ----
EXTENDS Export, _TLCTrace, IOUtils
Post == _TLCTrace
Read == Exported => PrintT(IODeserialize("trace.tlc", TRUE))
====

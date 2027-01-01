----------------------------- MODULE DrawingFiles -----------------------------
EXTENDS Integers, Sequences, TLC, IOUtils, SVG

Picture == SVGDoc(<<Circle(1, 2, 3, <<>>)>>[1], 0, 0, 10, 20, <<>>)
Options == [format |-> "TXT", charset |-> "UTF-8"]

E1 == SVGSerialize(Picture, "frame_", 7)
E2 == <<SVGSerialize(Picture, "picture_", 12).exitValue, Deserialize("picture_012.svg", Options)>>
E3 == <<SVGSerialize(Picture, "p", 1234).exitValue, Deserialize("p1234.svg", Options).stdout>>
===============================================================================

---- MODULE RootPartWithArguments ----
\* A path that ends at a part which another path selected with arguments or bound values. It refers to that path, and
\* not to the text behind it.
EXTENDS PartsGivenOuter
VARIABLE a
N == INSTANCE PartsGivenOuter WITH y <- a
E1 == N!Ob!2
E2 == N!Bound!1
E3 == Ob!2
E4 == Bound!1
E5 == Whole!2
E6 == N!Whole!2
====

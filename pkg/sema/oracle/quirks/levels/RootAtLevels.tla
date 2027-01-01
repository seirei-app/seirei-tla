---- MODULE RootAtLevels ----
VARIABLES x, y
Op == [x EXCEPT ![1] = @, ![2] = [@ EXCEPT !.a = @, ![y'] = @ ], ![3] = y', ![4] = {@}]
Par(a, b) == [a EXCEPT ![b'] = @, ![1] = <<@, b>>]
Fun(F(_), a) == [a EXCEPT ![1] = F(@), ![2] = @']
====

---- MODULE RootPrimeInExcept ----
VARIABLE f
Good == [f EXCEPT ![f'] = @']
Op == [f EXCEPT ![1] = f',
  ![2] = (@
  )'
  ]
====

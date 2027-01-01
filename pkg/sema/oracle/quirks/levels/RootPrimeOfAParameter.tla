---- MODULE RootPrimeOfAParameter ----
VARIABLE x
Later(a, b) == a = b'
Op == <<1, (Later(x',
  (x)))>>
Bad == <<1, (Later(x,
  (x')))>>
====

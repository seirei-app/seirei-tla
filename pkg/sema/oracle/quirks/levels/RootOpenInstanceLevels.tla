---- MODULE RootOpenInstanceLevels ----
VARIABLES x, y
INSTANCE Shifts WITH v <- <<x, y>>
LOCAL INSTANCE Both WITH C <- 2, v <- y
Use == Next /\ Later(x) /\ Op
====

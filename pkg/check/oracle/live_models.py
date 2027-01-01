"""Writes random models with fairness and temporal properties for `random.sh --live`. The same seed gives the same model.

Usage: live_models.py FIRST_SEED COUNT FOLDER

Every formula is one that TLC takes: an action is only below `[]<>`, `<>[]` or the fairness operators, and no other
temporal operator is around these. `Unfair` is the specification without its temporal conjuncts.
"""
import pathlib
import random
import sys

# The last value of each variable.
LAST = {"x": 2, "y": 1}
JUNCTIONS = ["/\\", "\\/"]
QUANTIFIERS = ["\\A", "\\E"]


class LiveModel:
    def __init__(self, seed):
        self.random = random.Random(seed)
        self.variables = ["x"] if self.chance(4) else ["x", "y"]
        self.all = "<<" + ", ".join(self.variables) + ">>"
        # For each action that sets a variable to a value, a state predicate before and one after it. Properties about
        # them often depend on fairness, mostly for the actions that are fair.
        self.goals = {}
        self.fair = set()

    def chance(self, of):
        return self.random.randrange(of) == 0

    def pick(self, *options):
        return self.random.choice(options)

    def value(self, variable):
        return self.random.randrange(LAST[variable] + 1)

    def compared(self):
        """A state predicate about one variable, which is seldom the same everywhere."""
        variable = self.pick(*self.variables, "x")
        value = self.value(variable)
        return self.pick(f"{variable} = {value}", f"{variable} = {value}", f"{variable} # {value}")

    def predicate(self):
        if self.chance(40):
            return self.pick("TRUE", "FALSE", "x < 3")
        if self.chance(8):
            return f"ENABLED A{self.action_number()}"
        if self.goals and self.chance(2):
            return self.pick(*self.goal())
        if self.chance(3):
            return f"({self.compared()} {self.pick(*JUNCTIONS)} {self.compared()})"
        return self.compared()

    def goal(self):
        fair = [goal for number, goal in self.goals.items() if number in self.fair]
        return self.pick(*(fair or self.goals.values()))

    def action_number(self):
        return self.random.randrange(1, self.actions + 1)

    def update(self, variable):
        last = LAST[variable]
        value = self.value(variable)
        return self.pick((f"{variable}' = {value}", f"{variable} = {value}"),
                         (f"{variable}' = {value}", f"{variable} = {value}"),
                         (f"{variable}' = ({variable} + 1) % {last + 1}", None),
                         (f"{variable}' = {last} - {variable}", None),
                         (f"{variable}' \\in {{{value}, {self.value(variable)}}}", None))

    def action(self, number):
        """The body of an action. It changes one variable most of the time, in some states."""
        changed = self.pick(*self.variables, "x")
        guard = self.pick(f"{changed} = {self.value(changed)}", f"{changed} # {self.value(changed)}", self.compared())
        parts = [guard]
        for variable in self.variables:
            if variable == changed or self.chance(5):
                update, goal = self.update(variable)
                parts.append(update)
                if goal and variable == changed:
                    self.goals[number] = guard, goal
            else:
                parts.append(self.pick(f"{variable}' = {variable}", f"UNCHANGED {variable}"))
        return " /\\ ".join(parts)

    def subscript(self):
        return self.pick(self.all, self.all, self.all, *self.variables)

    def some_action(self):
        number = self.action_number()
        others = " /\\ y' = y" if "y" in self.variables else ""
        return self.pick(f"A{number}", f"A{number}", f"A{number}", f"(A{number} \\/ A{self.action_number()})", "Next",
                         f"(A{number} /\\ {self.compared()})", f"(x' = {self.value('x')}{others})")

    def fairness(self):
        action = self.some_action()
        self.fair |= {number for number in range(1, self.actions + 1) if f"A{number}" in action or action == "Next"}
        return f"{self.pick('WF', 'WF', 'SF')}_{self.subscript()}({action})"

    def with_action(self):
        """A formula about steps."""
        kind = self.random.randrange(4)
        if kind == 0:
            return self.fairness()
        if kind == 1:
            return f"<>[][{self.some_action()}]_{self.subscript()}"
        return f"[]<><<{self.some_action()}>>_{self.subscript()}"

    def formula(self, depth, steps=True):
        """A temporal formula. `steps` says whether an action may be in it."""
        if depth == 0:
            return f"({self.predicate()})"
        if steps and self.chance(4):
            return f"({self.with_action()})"
        if self.goals and self.chance(2):
            before, after = self.goal()
            return self.pick(f"(({before}) ~> ({after}))", f"(({before}) ~> ({after}))", f"([]<>({after}))", f"(<>({after}))",
                             f"([]<>({before}) => []<>({after}))")
        if depth == 1 or self.chance(3):
            p, q = self.predicate(), self.predicate()
            return self.pick(f"(<>({p}))", f"([]<>({p}))", f"([]<>({p}))", f"(<>[]({p}))",
                             f"(({p}) ~> ({q}))", f"(({p}) => []({q}))", f"([](({p}) => []({q})))")
        below = lambda inside: self.formula(depth - 1, inside)
        # Below `[]`, `<>` and `~>` a state predicate does not become a property of the initial states.
        part = lambda: self.formula(self.random.randrange(depth), False)
        kind = self.random.randrange(10)
        if kind == 0:
            return f"(~{below(steps)})"
        if kind in (1, 2):
            return f"({below(steps)} {self.pick(*JUNCTIONS)} {below(steps)})"
        if kind in (3, 4):
            return f"({below(steps)} => {below(steps)})"
        if kind == 5:
            return f"([]{self.formula(self.random.randrange(1, depth), False)})"
        if kind == 6:
            return f"(<>{part()})"
        if kind == 7:
            return f"({part()} ~> {part()})"
        if kind == 8:
            quantifier, bound = self.pick(*QUANTIFIERS), self.pick("0..1", "{0, 2}", "0..2")
            # A quantifier inside of this one has another depth, and TLA+ forbids to declare a name twice.
            n = f"n{depth}"
            return f"({quantifier} {n} \\in {bound} : {self.pick(f'[]<>(x = {n})', f'<>[](x # {n})', f'x = {n} ~> ' + part())})"
        return f"(IF {self.predicate()} THEN {below(steps)} ELSE {below(steps)})"

    def safety(self):
        """What TLC checks on each state and each step, whatever the fairness is."""
        return self.pick(self.predicate(), f"[]({self.compared()} \\/ {self.compared()})", f"[]({self.predicate()})",
                         f"[][{self.some_action()}]_{self.subscript()}", f"[][{self.some_action()} \\/ {self.compared()}]_{self.subscript()}")

    def text(self, name):
        self.actions = self.random.randrange(2, 5)
        lines = [f"---- MODULE {name} ----", "EXTENDS Integers", f"VARIABLES {', '.join(self.variables)}", ""]
        starts = []
        for variable in self.variables:
            value = self.value(variable)
            starts.append(f"{variable} \\in {{{value}, {self.value(variable)}}}" if self.chance(3) else f"{variable} = {value}")
        lines.append("Init == " + " /\\ ".join(starts))
        names = [f"A{i}" for i in range(1, self.actions + 1)]
        lines += [f"A{i} == {self.action(i)}" for i in range(1, self.actions + 1)]
        lines.append("Next == " + " \\/ ".join(names))
        lines.append(f"Unfair == Init /\\ [][Next]_{self.all}")
        # Without fairness most properties are violated by stuttering.
        conjuncts = [self.fairness() for _ in range(self.pick(0, 1, 2, 2, 3, 3, 3))]
        if self.chance(12):
            conjuncts.append(self.formula(1))
        lines.append("Spec == " + " /\\ ".join(["Unfair", *conjuncts]))
        config = ["INIT Init", "NEXT Next"] if not conjuncts and self.chance(2) else ["SPECIFICATION Spec"]
        safety = self.chance(14)
        for index in range(1, 3 if self.chance(5) else 2):
            body = self.safety() if safety else self.formula(self.pick(1, 2, 2, 3))
            # A part that is checked without the fairness, next to one that is not.
            if not safety and self.chance(20):
                body = f"{self.safety()} /\\ {body}"
            safety = False
            lines.append(f"P{index} == {body}")
            config.append(f"PROPERTY P{index}")
        if self.chance(6):
            lines.append(f"Cut == {self.compared()} \\/ {self.compared()}")
            config.append("CONSTRAINT Cut")
        if self.chance(8):
            lines.append(f"CutStep == {self.compared()} \\/ x' # {self.value('x')}")
            config.append("ACTION_CONSTRAINT CutStep")
        if self.chance(16):
            lines.append(f"Invariant == {self.compared()} \\/ {self.compared()}")
            config.append("INVARIANT Invariant")
        if not self.chance(12):
            config.append("CHECK_DEADLOCK FALSE")
        return "\n".join([*lines, "====", ""]), "\n".join([*config, ""])


def main():
    first, count, folder = int(sys.argv[1]), int(sys.argv[2]), pathlib.Path(sys.argv[3])
    for seed in range(first, first + count):
        name = f"Live{seed}"
        module, config = LiveModel(seed).text(name)
        (folder / f"{name}.tla").write_text(module)
        (folder / f"{name}.cfg").write_text(config)


if __name__ == "__main__":
    main()

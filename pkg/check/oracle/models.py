"""Writes random models for `random.sh`. The same seed gives the same model.

Usage: models.py FIRST_SEED COUNT FOLDER

Every value stays in a small domain, so a model has few states. Most parts of a model hold or fail only in some
states, and some of them print or fail to evaluate there.
"""
import pathlib
import random
import sys

NUMBERS = ["x", "y"]
ERRORS = ['Assert(FALSE, "planted")', "Head(<<>>) = 1", '(x = "a")', "(CASE x > 9 -> TRUE)", "([i \\in 5..6 |-> i][x] = 1)",
          "TLCGet(77) = 1", "(CHOOSE i \\in {7} : i = x) = 1"]


class Model:
    def __init__(self, seed):
        self.random = random.Random(seed)
        self.names = 0
        # Most models have no error, because an error ends the run early.
        self.errors = self.chance(3)
        self.prints = self.chance(3)

    def chance(self, of):
        return self.random.randrange(of) == 0

    def pick(self, *options):
        return self.random.choice(options)

    def fresh(self):
        self.names += 1
        return f"v{self.names}"

    def number(self, names, depth=1):
        """A number from 0 to 3."""
        leaf = self.pick(*names, *names, "0", "1", "2", "3")
        if depth == 0 or self.chance(2):
            return leaf
        a, b = self.number(names, depth - 1), self.number(names, depth - 1)
        return self.pick(f"(({a} + {b}) % 4)", f"(({a} * {b}) % 4)", f"(3 - {a})",
                         f"(IF {self.predicate(names, 0)} THEN {a} ELSE {b})", f"(Cardinality(s) + {a}) % 4")

    def predicate(self, names, depth=1):
        a, b = self.number(names, 0), self.number(names, 0)
        simple = self.pick(f"{a} = {b}", f"{a} # {b}", f"{a} < {b}", f"{a} >= {b}", f"{a} \\in s", f"{a} \\notin s", "s # {}")
        if depth == 0 or self.chance(3):
            return f"({simple})"
        p, q = self.predicate(names, depth - 1), self.predicate(names, depth - 1)
        name = self.fresh()
        return self.pick(f"({p} /\\ {q})", f"({p} \\/ {q})", f"({p} => {q})", f"(~{p})",
                         f"(\\E {name} \\in 0..2 : {self.predicate([*names, name], 0)})",
                         f"(\\A {name} \\in s : {self.predicate([*names, name], 0)})")

    def effect(self, label, names):
        """Something to add to a formula that prints or fails in some states."""
        if self.prints and self.chance(3):
            shown = self.pick(*names, "s", 'TLCGet("level")', 'TLCGet("distinct")', 'TLCGet("generated")', "ToString(s)")
            return f' /\\ PrintT(<<"{label}", {", ".join(names)}, {shown}>>)'
        if self.errors and self.chance(4):
            # One pair of values, so that the search gets somewhere first.
            return f" /\\ (x = {self.number([], 0)} /\\ y = {self.number([], 0)} => {self.pick(*ERRORS)})"
        return ""

    def assignments(self, names):
        """An update of each variable, in a random order."""
        updates = []
        for variable in ("x", "y", "s"):
            if self.errors and self.chance(40):
                continue
            if self.chance(3):
                updates.append(self.pick(f"{variable}' = {variable}", f"UNCHANGED {variable}"))
            elif variable == "s":
                n = self.pick(*names, "0", "1")
                updates.append(self.pick(f"s' = s \\cup {{{n}}}", f"s' = s \\ {{{n}}}", f"s' = {{{n}, {self.number(names, 0)}}}",
                                         f"s' \\in {{{{}}, {{{n}}}}}", "s' = {i \\in 0..3 : i < x}", "s' = 0..y"))
            else:
                updates.append(self.pick(f"{variable}' = {self.number(names)}", f"{variable}' = {self.number(names)}",
                                         f"{variable}' \\in {{{self.number(names, 0)}, {self.number(names, 0)}}}"))
        self.random.shuffle(updates)
        return " /\\ ".join(updates) or "TRUE"

    def action(self, index):
        parameters, names = "", NUMBERS
        if self.chance(3):
            name = self.fresh()
            parameters, names = f"({name})", [*NUMBERS, name]
        guard = self.predicate(names)
        body = f"{guard} /\\ {self.assignments(names)}{self.effect(f'action {index}', names)}"
        if self.chance(4):
            body = f"({body}) \\/ ({self.predicate(names)} /\\ {self.assignments(names)})"
        use = f"\\E i \\in {self.pick('0..1', '{2, 1}', 's')} : A{index}(i)" if parameters else f"A{index}"
        return f"A{index}{parameters} == {body}", use

    def text(self, name):
        lines = [f"---- MODULE {name} ----", "EXTENDS Integers, Sequences, FiniteSets, TLC", "VARIABLES x, y, s", ""]
        config = ["INIT Init", "NEXT Next"]
        init = self.pick("x = 0 /\\ y = 0 /\\ s = {}", "x \\in 0..1 /\\ y = 0 /\\ s \\in {{}, {1}}",
                         "x \\in {2, 0} /\\ y \\in 0..1 /\\ s = {1}", "(x = 0 \\/ x = 1 \\/ x = 0) /\\ y = x /\\ s = {x}")
        lines.append(f"Init == {init}{self.effect('init', ['x', 'y'])}")
        uses = []
        for index in range(1, self.random.randrange(1, 5) + 1):
            definition, use = self.action(index)
            lines.append(definition)
            uses.append(f"({use})")
        lines.append("Next == " + " \\/ ".join(uses))
        step = ["x", "y", "x'", "y'"]
        # A disjunction with one pair of values fails late or never.
        rare = lambda names: (f"(x # {self.number([], 0)} \\/ y # {self.number([], 0)} \\/ {self.predicate(names)})"
                              if not self.chance(6) else self.predicate(names))
        for keyword, prefix, chance, count in (("CONSTRAINT", "C", 2, 2), ("ACTION_CONSTRAINT", "D", 3, 1),
                                               ("INVARIANT", "I", 1, 2), ("PROPERTY", "P", 2, 2)):
            if not self.chance(chance):
                continue
            for index in range(1, self.random.randrange(1, count + 1) + 1):
                part = f"{prefix}{index}"
                names = step if prefix in "DP" else NUMBERS
                body = f"{rare(names)}{self.effect({'C': 'constraint', 'D': 'action constraint', 'I': 'invariant', 'P': 'property'}[prefix], names)}"
                if prefix == "P":
                    body = rare(NUMBERS) if self.chance(5) else f"[][{body}]_<<x, y, s>>"
                lines.append(f"{part} == {body}")
                config.append(f"{keyword} {part}")
        if self.chance(4):
            lines.append("Alias == [x |-> x, next |-> y', level |-> TLCGet(\"level\"), s |-> s]")
            config.append("ALIAS Alias")
        if self.chance(4):
            lines.append("Post == TLCGet(\"distinct\") > " + self.pick("0", "0", "3") + ' /\\ PrintT(<<"post", TLCGet("generated")>>)')
            config.append("POSTCONDITION Post")
        if not self.chance(3):
            config.append("CHECK_DEADLOCK FALSE")
        return "\n".join([*lines, "====", ""]), "\n".join([*config, ""])


def main():
    first, count, folder = int(sys.argv[1]), int(sys.argv[2]), pathlib.Path(sys.argv[3])
    for seed in range(first, first + count):
        name = f"Random{seed}"
        module, config = Model(seed).text(name)
        (folder / f"{name}.tla").write_text(module)
        (folder / f"{name}.cfg").write_text(config)


if __name__ == "__main__":
    main()

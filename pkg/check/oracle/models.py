"""Writes random models for `random.sh`. The same seed gives the same model.

Usage: models.py [--symmetry] FIRST_SEED COUNT FOLDER

Every value stays in a small domain, so a model has few states. Most parts of a model hold or fail only in some
states, and some of them print or fail to evaluate there. With --symmetry they are about model values, and have a
SYMMETRY, a VIEW or both.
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


class SymmetricModel:
    """A model about the values of P, with a SYMMETRY, a VIEW or both. Most are symmetric. The others name one value."""

    def __init__(self, seed):
        self.random = random.Random(f"symmetry {seed}")
        self.names = 0
        self.names_one = self.chance(4)
        self.errors = self.chance(4)
        self.prints = self.chance(3)

    chance, pick, fresh = Model.chance, Model.pick, Model.fresh

    def member(self, names):
        """One of the values of P."""
        if self.names_one and self.chance(3):
            return self.pick("a", "b")
        name = self.pick(*names)
        return self.pick(name, name, f"g[{name}]")

    def number(self, names):
        return self.pick("y", "y", "Cardinality(x)", "Len(q)", "0", "1", "2", f"f[{self.member(names)}]")

    def predicate(self, names, depth=1):
        """A formula. `names` are the values of P that it can use, and with none it makes some."""
        name = self.fresh()
        inner = [*names, name]
        if not names or (depth and self.chance(3)):
            domain = self.pick("P", "P", "x")
            return f"({self.pick('\\E', '\\A')} {name} \\in {domain} : {self.predicate(inner, depth - 1 if depth else 0)})"
        p, r = self.member(names), self.member(names)
        simple = self.pick(f"{p} \\in x", f"{p} \\notin x", f"{p} = {r}", f"{p} # {r}", f"{self.number(names)} < {self.number(names)}",
                           f"{self.number(names)} = {self.number(names)}", f"<<{p}, 1>> \\in Range(q)", f"x \\subseteq {{{p}, {r}}}")
        if depth == 0 or self.chance(2):
            return f"({simple})"
        return f"({simple} {self.pick('/\\', '\\/', '=>')} {self.predicate(names, depth - 1)})"

    def assignments(self, names):
        p, r = self.member(names), self.member(names)
        changes = {
            "x": [f"x \\cup {{{p}}}", f"x \\ {{{p}}}", f"{{{p}, {r}}}", "P \\ x"],
            "y": [f"({self.number(names)} + 1) % 3", f"{self.number(names)} % 3"],
            "f": [f"[f EXCEPT ![{p}] = 1 - @]", f"[f EXCEPT ![{p}] = {self.pick('0', '1')}]"],
            "g": [f"[g EXCEPT ![{p}] = {r}]"],
            "q": [f"IF Len(q) < 2 THEN Append(q, <<{p}, {self.pick('1', 'y')}>>) ELSE <<>>", "IF q = <<>> THEN q ELSE Tail(q)"],
        }
        changed = self.random.sample(sorted(changes), self.random.randrange(1, 3))
        return " /\\ ".join(f"{name}' = {self.pick(*changes[name]) if name in changed else name}" for name in changes)

    def symmetry(self):
        if self.chance(6):
            return self.pick("{f1 \\in Permutations(P) : f1[a] = b}", "Permutations({a})", "Permutations({a}) \\cup Permutations({b, c})",
                             "IF a # b THEN Permutations({a, b}) ELSE {}")
        return self.pick("Permutations(P)", "Permutations(P)", "Permutations({a, b}) \\cup Permutations({b, c})")

    def view(self):
        shown = self.pick("<<x, y, f, g>>", "<<x, y, q>>", "<<Cardinality(x), y, f>>", "[y |-> y, x |-> x, q |-> q]",
                          "<<y, {p \\in P : f[p] = 1}, q>>", "<<x, f, IF x = {} THEN a ELSE CHOOSE p \\in x : TRUE>>",
                          "<<x, y, f, g, q, TLCGet(\"level\") % 2>>")
        if self.errors and self.chance(2):
            failure = self.pick("Head(<<>>)", '{1, "a"}', "Nat", 'Assert(FALSE, "view")', "1 + {}", "y = {}")
            return f"IF {self.predicate([])} /\\ y = 2 THEN {failure} ELSE {shown}"
        if self.prints:
            return f'IF PrintT(<<"view", x, y, TLCGet("level"), TLCGet("distinct")>>) THEN {shown} ELSE 0'
        return shown

    def text(self, name):
        values = ["a", "b", "c"] + (["d"] if self.chance(5) else [])
        lines = [f"---- MODULE {name} ----", "EXTENDS Integers, Sequences, FiniteSets, TLC", f"CONSTANTS {', '.join(values)}",
                 "VARIABLES x, y, f, g, q", f"P == {{{', '.join(values)}}}", "Range(s) == {s[i] : i \\in DOMAIN s}"]
        typed = self.chance(4)
        config = ["CONSTANTS " + " ".join(f"{one} = {'k_' if typed else ''}{one}" for one in values), "INIT Init", "NEXT Next"]
        start = self.pick("x = {}", "x = P", "x \\in {{p} : p \\in P}", "x \\in SUBSET P")
        lines.append(f"Init == {start} /\\ y = 0 /\\ f = [p \\in P |-> 0] /\\ g = [p \\in P |-> p] /\\ q = <<>>")
        uses = []
        for index in range(1, self.random.randrange(2, 4) + 1):
            names = ["p", "r"][:self.random.randrange(1, 3)]
            effect = f' /\\ PrintT(<<"step", {", ".join(names)}, y>>)' if self.prints and self.chance(4) else ""
            lines.append(f"A{index}({', '.join(names)}) == {self.predicate(names)} /\\ {self.assignments(names)}{effect}")
            uses.append(f"(\\E {', '.join(names)} \\in P : A{index}({', '.join(names)}))")
        lines.append("Next == " + " \\/ ".join(uses))
        # Keeps the number of states small.
        lines.append(f'Bound == TLCGet("level") < {self.pick(4, 5, 6)}')
        config.append("CONSTRAINT Bound")
        if self.chance(4):
            lines.append(f"Cut == {self.predicate([])}")
            config.append("CONSTRAINT Cut")
        for index in range(self.random.randrange(3)):
            lines.append(f"I{index} == {self.predicate([])} \\/ y # 2")
            config.append(f"INVARIANT I{index}")
        if self.chance(4):
            lines.append("Step == [][Cardinality(x') < 3 \\/ y' = y]_<<x, y, f, g, q>>")
            config.append("PROPERTY Step")
        if self.chance(4):
            lines.append("Alias == " + self.pick('[x |-> x, level |-> TLCGet("level"), y |-> y\']', "[q |-> q, g |-> g, f |-> f, y |-> y, x |-> x']",
                                                 "[x |-> x, y |-> y, bad |-> Head(q)]"))
            config.append("ALIAS Alias")
        has_symmetry = not self.chance(4)
        if has_symmetry:
            lines.append(f"Symmetry == {self.symmetry()}")
            config.append("SYMMETRY Symmetry")
        if not has_symmetry or self.chance(2):
            lines.append(f"View == {self.view()}")
            config.append("VIEW View")
        if not self.chance(3):
            config.append("CHECK_DEADLOCK FALSE")
        return "\n".join([*lines, "====", ""]), "\n".join([*config, ""])


def main():
    arguments = sys.argv[1:]
    kind = Model
    if arguments[0] == "--symmetry":
        kind = SymmetricModel
        arguments = arguments[1:]
    first, count, folder = int(arguments[0]), int(arguments[1]), pathlib.Path(arguments[2])
    for seed in range(first, first + count):
        name = f"Random{seed}"
        module, config = kind(seed).text(name)
        (folder / f"{name}.tla").write_text(module)
        (folder / f"{name}.cfg").write_text(config)


if __name__ == "__main__":
    main()

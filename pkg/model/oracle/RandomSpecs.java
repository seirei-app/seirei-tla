import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.Collections;
import java.util.HashSet;
import java.util.List;
import java.util.Random;
import java.util.Set;
import java.util.function.BiFunction;
import java.util.function.Function;
import java.util.function.Supplier;
import java.util.regex.Pattern;
import java.util.stream.Collectors;
import java.util.stream.IntStream;
import java.util.stream.Stream;

/**
 * Writes small random specifications, each with a configuration.
 *
 * Usage: java RandomSpecs SEED COUNT OUT_DIR
 *
 * Every case has a folder with a module Root, up to three others that it extends or instantiates, and Root.cfg.
 * OUT_DIR/cases.tsv has the name, the module and the configuration of each. The same seed gives the same files.
 *
 * Everything is well typed and has a level that SANY accepts, so TLC binds most cases. What matters is how the
 * formulas are put together: calls, LETs, instances and replacements inside each other.
 */
public final class RandomSpecs {
  private static final int DEPTH = 3;
  private static final int LONGEST = 260;
  /** The modules draw from one short list, so they often have the same names. */
  private static final List<String> DEFINITIONS =
      List.of("A", "B", "C", "D", "E", "F", "G", "H", "Init", "Next", "Spec", "Inv", "Live", "Op", "x", "n");
  private static final List<String> INSTANCES = List.of("I", "J", "K", "L", "A", "B");
  private static final List<String> CONSTANTS = List.of("N", "M", "S", "P", "A", "Op", "n");
  private static final List<String> VARIABLES = List.of("x", "y", "z", "v");
  private static final List<String> LOCALS = List.of("a", "b", "c", "n", "m", "p", "x", "y", "v", "A", "N");

  private static final Name CARDINALITY = new Name("Cardinality", new Type(Kind.NUMBER, 1, List.of(new Type(Kind.SET, 1))));

  /** BEHAVIOR is a formula with one `[][A]_v`, for a SPECIFICATION. TUPLE is for the `v`. */
  enum Kind {
    NUMBER, SET, TUPLE, TRUTH, FAIRNESS, BEHAVIOR
  }

  /** The level is that of TLA+: 0 for constants, 1 for states, 2 for actions and 3 for temporal formulas. */
  record Type(Kind kind, int level, List<Type> parameters) {
    Type(Kind kind, int level) {
      this(kind, level, List.of());
    }
  }

  /** `I(1)` or `Op(2)` in `I(1)!Op(2)`. */
  record Step(String name, List<Type> parameters) {
  }

  /** Something that an expression can use. */
  record Name(List<Step> path, Type type, boolean isVariable) {
    Name(String name, Type type) {
      this(List.of(new Step(name, type.parameters)), type, false);
    }

    String first() {
      return path.get(0).name;
    }

    Name behind(Step instance, int level) {
      List<Step> longer = new ArrayList<>(List.of(instance));
      longer.addAll(path);
      return new Name(longer, new Type(type.kind, Math.max(type.level, level), type.parameters), false);
    }

    boolean isAlone() {
      return path.size() == 1;
    }

    boolean needsArguments() {
      return path.stream().anyMatch(step -> !step.parameters.isEmpty());
    }

    /** An operator of a standard module has a level above 0 only because it accepts arguments of one. */
    boolean isConstant() {
      return type.level == 0 || this == CARDINALITY;
    }

    boolean fits(Kind kind, int level) {
      if (kind == Kind.TRUTH && level == 3) {
        return type.kind == Kind.FAIRNESS || type.kind == Kind.BEHAVIOR || type.kind == Kind.TRUTH && type.level != 2;
      }
      return type.kind == kind && type.level <= level;
    }

    /** Whether it can be the argument for a parameter that is an operator. */
    boolean isOperator(Type wanted) {
      if (type.kind != wanted.kind || type.level > wanted.level || type.parameters.size() != wanted.parameters.size()) return false;
      if (path.stream().limit(path.size() - 1).anyMatch(step -> !step.parameters.isEmpty())) return false;
      return IntStream.range(0, wanted.parameters.size()).allMatch(i -> {
        Type have = type.parameters.get(i);
        Type want = wanted.parameters.get(i);
        return have.kind == want.kind && have.level >= want.level && have.parameters.equals(want.parameters);
      });
    }
  }

  /** What is visible at one place of a module. A label would need the names of the quantifiers around it. */
  record Scope(List<Name> names, Set<String> taken, boolean canLabel) {
    Scope with(List<Name> more, boolean keepsLabels) {
      List<Name> all = new ArrayList<>(names);
      all.addAll(more);
      Set<String> allTaken = new HashSet<>(taken);
      more.forEach(name -> allTaken.add(name.first()));
      return new Scope(all, allTaken, canLabel && keepsLabels);
    }

    /** The same place with only some names to use. */
    Scope only(List<Name> some) {
      return new Scope(some, taken, canLabel);
    }
  }

  /**
   * `exported` has what the module defines and extends. Who extends it also sees what it declares. `isConstant` is
   * SANY's word for a module that has no variables and no formula about steps.
   */
  record Module(String name, List<Name> constants, List<Name> variables, List<Name> exported, boolean isConstant,
      String text) {
  }

  private final Random random;
  private List<Module> modules;
  private int labels;
  private boolean isSubstituting;
  private int indent;

  private RandomSpecs(long seed) {
    random = new Random(seed);
  }

  public static void main(String[] arguments) throws IOException {
    Path target = Path.of(arguments[2]);
    StringBuilder index = new StringBuilder();
    for (int i = 0; i < Integer.parseInt(arguments[1]); i++) {
      String name = "Random" + arguments[0] + "_" + i;
      Path folder = Files.createDirectories(target.resolve("specs").resolve(name));
      new RandomSpecs(Long.parseLong(arguments[0]) * 1_000_003 + i).write(folder);
      index.append(name + "\t" + folder.resolve("Root.tla") + "\t" + folder.resolve("Root.cfg") + "\n");
    }
    Files.writeString(target.resolve("cases.tsv"), index.toString());
  }

  private boolean chance(int of) {
    return random.nextInt(of) == 0;
  }

  private <T> T pick(List<T> options) {
    return options.get(random.nextInt(options.size()));
  }

  @SafeVarargs
  private String choose(Supplier<String>... options) {
    return options[random.nextInt(options.length)].get();
  }

  // Modules

  private void write(Path folder) throws IOException {
    modules = new ArrayList<>();
    int others = chance(6) ? 0 : 1 + random.nextInt(3);
    for (int i = 1; i <= others; i++) writeModule(folder, "M" + i);
    writeRoot(folder);
  }

  private void writeModule(Path folder, String name) throws IOException {
    StringBuilder text = new StringBuilder("---- MODULE " + name + " ----\n");
    List<Name> exported = new ArrayList<>();
    List<Name> constants = new ArrayList<>();
    List<Name> variables = new ArrayList<>();
    Scope scope = begin(text, constants, variables, exported, 2);
    scope = body(text, scope, exported, 2 + random.nextInt(4));
    Files.writeString(folder.resolve(name + ".tla"), text + "====\n");
    boolean isConstant = variables.isEmpty() && !Pattern.compile("'|\\[]|<>|~>|[WS]F_|UNCHANGED").matcher(text).find();
    modules.add(new Module(name, constants, variables, exported, isConstant, text.toString()));
  }

  /** EXTENDS and the declarations. */
  private Scope begin(StringBuilder text, List<Name> constants, List<Name> variables, List<Name> exported, int mostVariables) {
    Scope scope = new Scope(List.of(), Set.of(), true);
    text.append("EXTENDS Integers, Sequences, FiniteSets, Bags, TLC");
    scope = scope.with(List.of(CARDINALITY), true);
    if (!modules.isEmpty() && chance(3)) {
      Module extended = pick(modules);
      text.append(", ").append(extended.name);
      constants.addAll(extended.constants);
      variables.addAll(extended.variables);
      exported.addAll(extended.exported);
      scope = scope.with(constants, true).with(variables, true).with(exported, true);
    }
    text.append("\n");
    for (int i = random.nextInt(3); i > 0; i--) {
      Name constant = new Name(fresh(scope, CONSTANTS), chance(3) ? operator(chance(2) ? 1 : 0) : chance(8) ? CARDINALITY.type : constantType());
      constants.add(constant);
      scope = scope.with(List.of(constant), true);
      String places = constant.needsArguments() ? "(" + "_, ".repeat(constant.type.parameters.size() - 1) + "_)" : "";
      text.append("CONSTANT " + constant.first() + places + "\n");
    }
    int count = mostVariables == 2 ? random.nextInt(3) : Math.max(1, 3 - random.nextInt(2) - variables.size());
    for (int i = 0; i < count; i++) {
      Name variable = new Name(List.of(new Step(fresh(scope, VARIABLES), List.of())), new Type(Kind.NUMBER, 1), true);
      variables.add(variable);
      scope = scope.with(List.of(variable), true);
      text.append("VARIABLE " + variable.first() + "\n");
    }
    return scope;
  }

  private Type constantType() {
    return new Type(pick(List.of(Kind.NUMBER, Kind.NUMBER, Kind.SET, Kind.TRUTH)), 0);
  }

  /** Definitions, instances and assumptions. */
  private Scope body(StringBuilder text, Scope start, List<Name> exported, int count) {
    Scope scope = start;
    for (int i = 0; i < count; i++) {
      // A module without a definition would leave no trace of the name of its instance.
      String local = i > 0 && chance(8) ? "LOCAL " : "";
      List<Name> made = new ArrayList<>();
      if (i > 0 && !modules.isEmpty() && chance(3)) {
        text.append(local).append(instance(scope, made, chance(4))).append("\n");
      } else if (i > 0 && chance(8)) {
        text.append("ASSUME " + make(Kind.TRUTH, 0, 2, scope.with(List.of(), false)) + "\n");
      } else {
        text.append(local).append(definition(fresh(scope, DEFINITIONS), result(), scope, made)).append("\n");
      }
      scope = scope.with(made, true);
      if (local.isEmpty()) exported.addAll(made);
    }
    return scope;
  }

  private Type result() {
    return switch (random.nextInt(12)) {
      case 0, 1 -> new Type(Kind.NUMBER, random.nextInt(2));
      case 2 -> new Type(Kind.SET, random.nextInt(2));
      case 3 -> new Type(Kind.TUPLE, 1);
      case 4, 5 -> new Type(Kind.TRUTH, random.nextInt(4) == 0 ? 0 : 1);
      case 6 -> new Type(Kind.TRUTH, 2);
      case 7, 8 -> new Type(Kind.TRUTH, 3);
      case 9 -> new Type(Kind.FAIRNESS, 3);
      default -> new Type(Kind.BEHAVIOR, 3);
    };
  }

  /** `name(parameters) == body`. It adds the name to `made`. */
  private String definition(String name, Type result, Scope scope, List<Name> made) {
    List<Name> parameters = new ArrayList<>();
    for (int i = chance(2) ? 0 : 1 + random.nextInt(2); i > 0; i--) {
      parameters.add(new Name(fresh(scope.with(parameters, true).with(List.of(new Name(name, result)), true), LOCALS), parameter(result)));
    }
    String text = body(result, scope.with(parameters, true).with(List.of(), true), name);
    made.add(new Name(name, new Type(result.kind, result.level, parameters.stream().map(Name::type).toList())));
    return name + list(parameters.stream().map(RandomSpecs::declared).toList()) + " == " + text;
  }

  private String body(Type result, Scope scope, String name) {
    Set<String> taken = new HashSet<>(scope.taken);
    taken.add(name);
    Scope inside = new Scope(scope.names, taken, scope.canLabel);
    while (true) {
      String text = make(result.kind, result.level, DEPTH, inside);
      if (text.length() <= LONGEST) return text;
    }
  }

  private static String declared(Name parameter) {
    int count = parameter.type.parameters.size();
    return parameter.first() + (count == 0 ? "" : "(" + "_, ".repeat(count - 1) + "_)");
  }

  private static String list(List<String> items) {
    return items.isEmpty() ? "" : "(" + String.join(", ", items) + ")";
  }

  /** A type for a parameter of something with the type `result`. */
  private Type parameter(Type result) {
    int state = Math.min(result.level, 1);
    if (chance(5)) return operator(Math.min(result.level, 2));
    if (result.level < 2 || chance(3)) {
      return new Type(pick(List.of(Kind.NUMBER, Kind.NUMBER, Kind.SET, Kind.TRUTH)), random.nextInt(state + 1));
    }
    if (result.level == 2) return new Type(Kind.TRUTH, 2);
    return switch (random.nextInt(4)) {
      case 0 -> new Type(Kind.TRUTH, 2);
      case 1 -> new Type(Kind.TUPLE, 1);
      case 2 -> new Type(Kind.TRUTH, 1);
      default -> result;
    };
  }

  private Type operator(int level) {
    Type item = new Type(Kind.NUMBER, Math.min(level, random.nextInt(2)));
    List<Type> parameters = chance(4) ? List.of(item, item) : List.of(item);
    return new Type(level == 2 || chance(2) ? Kind.TRUTH : Kind.NUMBER, level, parameters);
  }

  /** `I(parameters) == INSTANCE M WITH ...`, or only the INSTANCE. It adds what this defines to `made`. */
  private String instance(Scope scope, List<Name> made, boolean isUnnamed) {
    // SANY looks at a name that is the same outside before it looks at WITH, and refuses one of another kind.
    List<Module> possible = modules.stream().filter(one -> Stream.concat(one.constants.stream(), one.variables.stream())
        .allMatch(name -> !scope.taken.contains(name.first()) || scope.names.stream().anyMatch(other -> other.isAlone()
            && other.first().equals(name.first()) && other.type.parameters.size() == name.type.parameters.size()))).toList();
    // In an instance of a module that is also extended, TLC takes one meaning of a constant for the other. Few cases
    // are enough for that.
    if (!chance(6)) {
      possible = possible.stream().filter(one -> Stream.concat(one.constants.stream(), one.variables.stream())
          .noneMatch(name -> scope.names.stream().anyMatch(other -> other == name))).toList();
    }
    if (possible.isEmpty()) return definition(fresh(scope, DEFINITIONS), constantType(), scope, made);
    Module module = pick(possible);
    isUnnamed = isUnnamed && Collections.disjoint(scope.taken, module.exported.stream().map(Name::first).toList());
    String name = isUnnamed ? "" : fresh(scope, INSTANCES);
    List<Name> parameters = new ArrayList<>();
    if (!isUnnamed && chance(3)) {
      for (int i = 1 + random.nextInt(2); i > 0; i--) {
        Scope inside = scope.with(parameters, true).with(List.of(new Name(name, constantType())), true);
        Type type = new Type(pick(List.of(Kind.NUMBER, Kind.NUMBER, Kind.SET, Kind.TRUTH)), random.nextInt(2));
        parameters.add(new Name(fresh(inside, LOCALS), type));
      }
    }
    Scope inside = scope.with(parameters, false);
    int level = module.isConstant ? random.nextInt(2) : 0;
    List<String> substitutions = new ArrayList<>();
    // TLC takes `I!F` for a predicate when a LET in a substitution has a temporal formula. See ../README.md.
    isSubstituting = true;
    for (Name declared : Stream.concat(module.constants.stream(), module.variables.stream()).toList()) {
      Type type = declared.type;
      boolean isConstant = !declared.isVariable && level == 0;
      Scope visible = isConstant ? inside.only(inside.names.stream().filter(Name::isConstant).toList()) : inside;
      Type wanted = new Type(type.kind, declared.isVariable ? 1 : Math.max(level, type.level), type.parameters);
      boolean isThere = visible.names.stream().anyMatch(other -> other.isAlone() && other.first().equals(declared.first())
          && (type.parameters.isEmpty() ? other.fits(wanted.kind, wanted.level) : other.isOperator(wanted)));
      if (isThere && !chance(4)) continue;
      substitutions.add(declared.first() + " <- " + argument(wanted, 1, visible));
    }
    isSubstituting = false;
    Step step = new Step(name, parameters.stream().map(Name::type).toList());
    for (Name exported : module.exported) made.add(isUnnamed ? exported : exported.behind(step, level));
    return (isUnnamed ? "" : name + list(parameters.stream().map(Name::first).toList()) + " == ") + "INSTANCE " + module.name
        + (substitutions.isEmpty() ? "" : " WITH " + String.join(", ", substitutions));
  }

  private String fresh(Scope scope, List<String> names) {
    List<String> free = names.stream().filter(name -> !scope.taken.contains(name)).toList();
    if (!free.isEmpty()) return pick(free);
    return Stream.iterate(1, i -> i + 1).map(i -> names.get(0) + i).filter(name -> !scope.taken.contains(name)).findFirst().get();
  }

  // Expressions

  private String make(Kind kind, int level, int depth, Scope scope) {
    List<Name> usable = scope.names.stream()
        .filter(name -> name.fits(kind, level) && (depth > 0 || !name.needsArguments()))
        // TLC refuses many formulas that turn out to be constant.
        .filter(name -> kind != Kind.TRUTH || level == 0 || name.type.level > 0 || chance(3)).toList();
    if (!usable.isEmpty() && !chance(3)) {
      // The inner names come last, and an expression that uses them says more.
      Name name = usable.get(Math.max(random.nextInt(usable.size()), random.nextInt(usable.size())));
      return name.path.stream()
          .map(step -> step.name + list(step.parameters.stream().map(type -> argument(type, depth - 1, scope)).toList()))
          .collect(Collectors.joining("!"));
    }
    if (depth <= 0) return leaf(kind, level, scope);
    int d = depth - 1;
    if (chance(4)) return common(kind, level, d, scope);
    return switch (kind) {
      case NUMBER -> number(level, d, scope);
      case SET -> set(level, d, scope);
      case TUPLE -> "<<" + make(chance(3) ? Kind.TUPLE : Kind.NUMBER, 1, d, scope) + ", " + make(Kind.TUPLE, 1, d, scope) + ">>";
      case TRUTH -> level < 2 ? predicate(level, d, scope) : level == 2 ? action(d, scope) : property(d, scope);
      case FAIRNESS -> fairness(d, scope);
      case BEHAVIOR -> behavior(d, scope);
    };
  }

  private String argument(Type type, int depth, Scope scope) {
    if (type.parameters.isEmpty()) return make(type.kind, type.level, depth, scope);
    List<Name> operators = scope.names.stream().filter(name -> name.isOperator(type)).toList();
    if (!operators.isEmpty() && !chance(3)) {
      return pick(operators).path.stream().map(Step::name).collect(Collectors.joining("!"));
    }
    List<Name> parameters = new ArrayList<>();
    for (Type parameter : type.parameters) parameters.add(new Name(fresh(scope.with(parameters, true), LOCALS), parameter));
    String body = make(type.kind, type.level, Math.max(0, depth), scope.with(parameters, false));
    // TLC takes an operator whose body is a number for that number. See ../../eval/README.md.
    return "LAMBDA " + parameters.stream().map(Name::first).collect(Collectors.joining(", ")) + " : "
        + (body.matches("\\d+") ? "(0 + " + body + ")" : body);
  }

  private String leaf(Kind kind, int level, Scope scope) {
    List<String> variables = scope.names.stream().filter(Name::isVariable).map(Name::first).toList();
    return switch (kind) {
      case NUMBER -> String.valueOf(random.nextInt(4));
      case SET -> pick(List.of("{0, 1}", "{1, 2}", "(0..2)", "{2}"));
      case TUPLE -> "<<" + String.join(", ", variables) + ">>";
      case TRUTH -> switch (level) {
        case 2 -> variables.isEmpty() ? leaf(kind, 1, scope) : "(" + pick(variables) + "' = " + leaf(Kind.NUMBER, 0, scope) + ")";
        case 3 -> "[]" + leaf(kind, 1, scope);
        default -> "(" + make(Kind.NUMBER, level, 0, scope) + pick(List.of(" = ", " < ", " # ")) + leaf(Kind.NUMBER, 0, scope) + ")";
      };
      case FAIRNESS -> pick(List.of("WF_", "SF_")) + leaf(Kind.TUPLE, 1, scope) + "(" + leaf(Kind.TRUTH, 2, scope) + ")";
      case BEHAVIOR -> "[][" + make(Kind.TRUTH, 2, 0, scope) + "]_" + leaf(Kind.TUPLE, 1, scope);
    };
  }

  /** What can be around an expression of any kind. */
  private String common(Kind kind, int level, int d, Scope scope) {
    // SANY takes `a * b` for a constant, and TLC evaluates the TLCEval of a constant without a state.
    boolean isValue = kind != Kind.TUPLE && (level == 0 || level == 1 && kind != Kind.NUMBER);
    return switch (random.nextInt(8)) {
      // TLC does not look for the next-state relation behind a label.
      case 0 -> scope.canLabel && (kind != Kind.BEHAVIOR || chance(6)) ? "(lab" + ++labels + ":: " + make(kind, level, d, scope) + ")" : make(kind, level, d, scope);
      case 1 -> kind == Kind.BEHAVIOR ? make(kind, level, d, scope)
          : "(IF " + make(Kind.TRUTH, Math.min(level, 1), d, scope) + " THEN " + make(kind, level, d, scope) + " ELSE " + make(kind, level, d, scope) + ")";
      case 2 -> isValue ? "TLCEval(" + make(kind, level, d, scope) + ")" : make(kind, level, d, scope);
      case 3 -> modules.isEmpty() || isSubstituting ? make(kind, level, d, scope) : let(kind, level, d, scope, made -> instance(scope, made, false));
      default -> let(kind, level, d, scope, made -> {
        Type type = chance(2) ? new Type(kind, level) : new Type(pick(List.of(Kind.NUMBER, Kind.SET, Kind.TRUTH)), Math.min(level, random.nextInt(2)));
        return definition(fresh(scope, chance(2) ? DEFINITIONS : LOCALS), type, scope.with(List.of(), false), made);
      });
    };
  }

  private String let(Kind kind, int level, int d, Scope scope, Function<List<Name>, String> define) {
    List<Name> made = new ArrayList<>();
    String definition = define.apply(made);
    return "(LET " + definition + " IN " + make(kind, level, d, scope.with(made, true)) + ")";
  }

  /** `a /\ b`, or the same as a list with bullets, which is another operator for SANY. */
  private String all(List<Supplier<String>> conjuncts, String operator) {
    if (!chance(3)) return "(" + conjuncts.stream().map(Supplier::get).collect(Collectors.joining(" " + operator + " ")) + ")";
    indent += 2;
    String line = "\n" + " ".repeat(indent) + operator + " ";
    String text = "(" + conjuncts.stream().map(one -> line + one.get()).collect(Collectors.joining()) + ")";
    indent -= 2;
    return text;
  }

  /** `a \in S : body`, in one of the forms that bind names. */
  private String bound(Kind kind, int level, int setLevel, int d, Scope scope) {
    Type type = new Type(Kind.NUMBER, setLevel);
    Name first = new Name(fresh(scope, LOCALS), type);
    Name second = new Name(fresh(scope.with(List.of(first), true), LOCALS), type);
    Supplier<String> set = () -> make(Kind.SET, setLevel, d, scope);
    List<Name> names = chance(2) ? List.of(first) : List.of(first, second);
    String bounds = names.size() == 1 ? first.first() + " \\in " + set.get()
        : choose(
            () -> first.first() + ", " + second.first() + " \\in " + set.get(),
            () -> first.first() + " \\in " + set.get() + ", " + second.first() + " \\in " + set.get(),
            () -> "<<" + first.first() + ", " + second.first() + ">> \\in {<<1, 2>>, <<" + make(Kind.NUMBER, setLevel, 0, scope) + ", 0>>}");
    return bounds + " : " + make(kind, level, d, scope.with(names, false));
  }

  private String number(int level, int d, Scope scope) {
    Supplier<String> number = () -> make(Kind.NUMBER, level, d, scope);
    return choose(
        () -> "(" + number.get() + pick(List.of(" + ", " - ", " * ")) + number.get() + ")",
        () -> "(" + number.get() + " + " + number.get() + ")",
        () -> "Cardinality(" + make(Kind.SET, level, d, scope) + ")",
        () -> "Len(SelectSeq(<<" + number.get() + ", 1, 2>>, " + argument(filter(level), d, scope) + "))",
        () -> "BagCardinality(BagOfAll(" + argument(new Type(Kind.NUMBER, level, List.of(new Type(Kind.NUMBER, level))), d, scope)
            + ", SetToBag(" + make(Kind.SET, level, d, scope) + ")))");
  }

  private static Type filter(int level) {
    return new Type(Kind.TRUTH, level, List.of(new Type(Kind.NUMBER, level)));
  }

  private String set(int level, int d, Scope scope) {
    Supplier<String> number = () -> make(Kind.NUMBER, level, d, scope);
    Name element = new Name(fresh(scope, LOCALS), new Type(Kind.NUMBER, level));
    Scope inside = scope.with(List.of(element), false);
    return choose(
        () -> "{" + number.get() + ", " + number.get() + "}",
        () -> "(0.." + number.get() + ")",
        () -> "(" + make(Kind.SET, level, d, scope) + " \\cup " + make(Kind.SET, level, d, scope) + ")",
        () -> "{" + element.first() + " \\in " + make(Kind.SET, level, d, scope) + " : " + make(Kind.TRUTH, level, d, inside) + "}",
        () -> "{" + make(Kind.NUMBER, level, d, inside) + " : " + element.first() + " \\in " + make(Kind.SET, level, d, scope) + "}");
  }

  private String predicate(int level, int d, Scope scope) {
    Supplier<String> number = () -> make(Kind.NUMBER, level, d, scope);
    Supplier<String> truth = () -> make(Kind.TRUTH, level, d, scope);
    Supplier<String> comparison = () -> "(" + number.get() + pick(List.of(" = ", " < ", " # ", " >= ")) + number.get() + ")";
    return choose(comparison, comparison,
        () -> "(" + number.get() + " \\in " + (chance(3) ? "Nat" : make(Kind.SET, level, d, scope)) + ")",
        () -> all(List.of(truth, truth), "/\\"),
        () -> all(List.of(truth, truth), "\\/"),
        () -> "(" + truth.get() + " => " + truth.get() + ")",
        () -> "(~" + truth.get() + ")",
        () -> "(" + pick(List.of("\\A ", "\\E ")) + bound(Kind.TRUTH, level, level, d, scope) + ")");
  }

  private String action(int d, Scope scope) {
    Supplier<String> action = () -> make(Kind.TRUTH, 2, d, scope);
    return choose(
        () -> "(" + make(Kind.NUMBER, 1, 0, scope) + "' = " + make(Kind.NUMBER, 1, d, scope) + ")",
        () -> "((" + make(Kind.NUMBER, 1, d, scope) + ")' = " + make(Kind.NUMBER, 1, d, scope) + ")",
        () -> "UNCHANGED " + make(Kind.TUPLE, 1, d, scope),
        () -> all(List.of(action, action), "/\\"),
        () -> all(List.of(action, action), "\\/"),
        () -> "(\\E " + bound(Kind.TRUTH, 2, 1, d, scope) + ")");
  }

  private String subscript(int d, Scope scope) {
    String text = make(Kind.TUPLE, 1, d, scope);
    return text.matches("<<[^()]*>>|\\w+") ? text : "(" + text + ")";
  }

  private String fairness(int d, Scope scope) {
    Supplier<String> fairness = () -> make(Kind.FAIRNESS, 3, d, scope);
    Supplier<String> plain = () -> pick(List.of("WF_", "SF_")) + subscript(d, scope) + "(" + make(Kind.TRUTH, 2, d, scope) + ")";
    return choose(plain, plain, () -> all(List.of(fairness, fairness), "/\\"),
        () -> "(\\A " + bound(Kind.FAIRNESS, 3, 0, d, scope) + ")",
        () -> "<>" + make(Kind.TRUTH, 1, d, scope));
  }

  private String behavior(int d, Scope scope) {
    List<Supplier<String>> conjuncts = new ArrayList<>(List.of(() -> make(Kind.BEHAVIOR, 3, d, scope)));
    if (chance(3)) {
      String action = make(Kind.TRUTH, 2, d, scope);
      // TLC crashes when this is a parameter.
      if (action.matches("\\w+") && !chance(4)) action = "(" + action + " \\/ " + leaf(Kind.TRUTH, 2, scope) + ")";
      return "[][" + action + "]_" + subscript(d, scope);
    }
    if (!chance(3)) conjuncts.add(random.nextInt(conjuncts.size() + 1), () -> make(Kind.TRUTH, 1, d, scope));
    if (conjuncts.size() == 1 || chance(3)) {
      conjuncts.add(random.nextInt(conjuncts.size() + 1), () -> make(Kind.FAIRNESS, 3, d, scope));
    }
    return all(conjuncts, "/\\");
  }

  private String property(int d, Scope scope) {
    Supplier<String> property = () -> make(Kind.TRUTH, 3, d, scope);
    Supplier<String> state = () -> make(Kind.TRUTH, 1, d, scope);
    Supplier<String> always = () -> "[]" + state.get();
    Supplier<String> each = () -> "(\\A " + bound(Kind.TRUTH, 3, 0, d, scope) + ")";
    List<Name> behaviors = scope.names.stream().filter(name -> name.fits(Kind.BEHAVIOR, 3) && !name.needsArguments()).toList();
    return choose(always, always, each, each,
        () -> "[][" + make(Kind.TRUTH, 2, d, scope) + "]_" + subscript(d, scope),
        () -> all(List.of(property, property), "/\\"),
        () -> all(List.of(state, property), "/\\"),
        () -> "(" + state.get() + " ~> " + state.get() + ")",
        () -> "[](" + state.get() + " => <>" + state.get() + ")",
        () -> make(Kind.FAIRNESS, 3, d, scope),
        () -> behaviors.isEmpty() ? always.get()
            : "(" + make(Kind.BEHAVIOR, 3, 0, scope.only(behaviors)) + " => " + property.get() + ")");
  }

  // The root module and its configuration

  private void writeRoot(Path folder) throws IOException {
    StringBuilder text = new StringBuilder("---- MODULE Root ----\n");
    List<Name> constants = new ArrayList<>();
    List<Name> variables = new ArrayList<>();
    List<Name> exported = new ArrayList<>();
    Scope declared = begin(text, constants, variables, exported, 3);
    Scope[] scope = { body(text, declared, exported, 2 + random.nextInt(4)) };
    List<String> lines = new ArrayList<>(List.of("\\* Made from RandomSpecs"));
    List<Name> atStart = declared.names;
    // What replaces a constant must not depend on it.
    List<Name> constant = List.of(CARDINALITY);
    // Adds a definition for the configuration, which sees only some of the names.
    BiFunction<Type, List<Name>, String> define = (type, visible) -> {
      String name = fresh(scope[0], DEFINITIONS);
      List<Name> parameters = new ArrayList<>();
      Scope inside = scope[0].with(List.of(new Name(name, type)), true).only(visible);
      for (Type parameter : type.parameters) parameters.add(new Name(fresh(inside.with(parameters, true), LOCALS), parameter));
      // TLC refuses most sections that are constant.
      Pattern variable = Pattern.compile("!|\\b(" + variables.stream().map(Name::first).collect(Collectors.joining("|")) + ")\\b");
      Scope place = inside.with(parameters, true);
      String body = body(type, place, name);
      for (int i = 0; i < 20 && !visible.equals(constant) && !variable.matcher(body).find(); i++) body = body(type, place, name);
      if (type.kind == Kind.BEHAVIOR && !chance(8)) {
        List<String> conjuncts = new ArrayList<>(List.of(body, make(Kind.TRUTH, 1, 1, place)));
        Collections.shuffle(conjuncts, random);
        body = String.join(" /\\ ", conjuncts);
      }
      text.append(name + list(parameters.stream().map(RandomSpecs::declared).toList()) + " == " + body + "\n");
      scope[0] = scope[0].with(List.of(new Name(name, type)), true);
      return name;
    };
    List<Name> all = scope[0].names;

    for (Name one : constants) {
      if (one.needsArguments() && one.type.parameters.get(0).kind == Kind.NUMBER && chance(3)) {
        for (String arguments : one.type.parameters.size() == 1 ? List.of("0", "1", "2", "3") : List.of("0, 0", "0, 1", "1, 1", "1, 2", "2, 2")) {
          lines.add("CONSTANT " + one.first() + "(" + arguments + ") = " + value(one.type.kind));
        }
      } else if (one.type.parameters.equals(CARDINALITY.type.parameters) && one.type.kind == Kind.NUMBER && chance(2)) {
        lines.add("CONSTANT " + one.first() + " <- Cardinality");
      } else if (one.needsArguments() || chance(3)) {
        // Another constant could be replaced by something that uses this one.
        lines.add("CONSTANT " + one.first() + " <- " + define.apply(one.type, constant));
      } else {
        lines.add("CONSTANT " + one.first() + " = " + value(one.type.kind));
      }
    }
    if (chance(3)) replace(lines, all.stream().filter(name -> !constants.contains(name) && !name.isVariable && name.isAlone() && name != CARDINALITY).toList(), all, define);
    // TLC only loads the modules that Root needs. A module only needs those before it.
    List<Module> used = new ArrayList<>();
    String loaded = text.toString();
    for (Module module : modules.reversed()) {
      if (!Pattern.compile("\\b" + module.name + "\\b").matcher(loaded).find()) continue;
      used.add(module);
      loaded += module.text;
    }
    if (!used.isEmpty() && chance(5)) {
      replaceInModule(lines, pick(used), atStart.stream().filter(name -> !exported.contains(name)).toList(), define);
    }
    if (chance(12)) {
      lines.add(chance(2) ? "CONSTANT Nat = {0, 1, 2}" : "CONSTANT Nat <- " + define.apply(new Type(Kind.SET, 0), List.of()));
    } else if (chance(20)) {
      text.append("Size(set) == IF set = {} THEN 0 ELSE 2\n");
      lines.add("CONSTANT Cardinality <- Size");
    }

    if (chance(4)) {
      lines.add("INIT " + define.apply(new Type(Kind.TRUTH, 1), all));
      lines.add("NEXT " + define.apply(new Type(Kind.TRUTH, 2), all));
    } else {
      String specification = define.apply(new Type(Kind.BEHAVIOR, 3), all);
      lines.add("SPECIFICATION " + specification);
      if (chance(6)) {
        text.append("THEOREM Correct == " + specification + " => " + define.apply(new Type(Kind.TRUTH, 3), all) + "\n");
        lines.add("PROPERTY Correct");
      }
    }
    for (int i = random.nextInt(3); i > 0; i--) lines.add("INVARIANT " + define.apply(new Type(Kind.TRUTH, 1), scope[0].names));
    for (int i = random.nextInt(3); i > 0; i--) lines.add("PROPERTY " + define.apply(new Type(Kind.TRUTH, 3), scope[0].names));
    if (chance(6)) lines.add("CONSTRAINT " + define.apply(new Type(Kind.TRUTH, 1), all));
    if (chance(8)) lines.add("ACTION_CONSTRAINT " + define.apply(new Type(Kind.TRUTH, 2), all));
    if (chance(10)) lines.add("VIEW " + define.apply(new Type(Kind.TUPLE, 1), all));
    if (chance(12)) {
      text.append("Symmetry == Permutations({m1, m2})\n".replace("{m1, m2}", "Values"));
      text.insert(text.indexOf("\n", text.indexOf("EXTENDS")) + 1, "CONSTANT Values\n");
      lines.add("CONSTANT Values = {m1, m2}");
      lines.add("SYMMETRY Symmetry");
    }
    Files.writeString(folder.resolve("Root.tla"), text + "====\n");
    Files.writeString(folder.resolve("Root.cfg"), String.join("\n", lines) + "\n");
  }

  /** `D <- E` or `D = 1`. `E` only uses what comes before `D`, so there is no recursion. */
  private void replace(List<String> lines, List<Name> candidates, List<Name> all, BiFunction<Type, List<Name>, String> define) {
    if (candidates.isEmpty()) return;
    Name replaced = pick(candidates);
    boolean hasValue = replaced.type.kind != Kind.TUPLE && replaced.type.level < 2;
    if (hasValue && !replaced.needsArguments() && chance(2)) {
      lines.add("CONSTANT " + replaced.first() + " = " + value(replaced.type.kind));
    } else {
      lines.add("CONSTANT " + replaced.first() + " <- " + define.apply(replaced.type, all.subList(0, all.indexOf(replaced))));
    }
  }

  private void replaceInModule(List<String> lines, Module module, List<Name> visible, BiFunction<Type, List<Name>, String> define) {
    List<Name> candidates = module.exported.stream().filter(Name::isAlone).toList();
    if (candidates.isEmpty()) return;
    Name replaced = pick(candidates);
    boolean hasValue = replaced.type.kind != Kind.TUPLE && replaced.type.level < 2 && !replaced.needsArguments();
    lines.add("CONSTANT " + replaced.first() + (hasValue && chance(2) ? " = [" + module.name + "] " + value(replaced.type.kind)
        : " <- [" + module.name + "] " + define.apply(replaced.type, visible)));
  }

  private String value(Kind kind) {
    return switch (kind) {
      case SET -> pick(List.of("{0, 1}", "{1, 2, 3}", "{2}", "{m1, m2}"));
      case TRUTH -> pick(List.of("TRUE", "FALSE"));
      default -> String.valueOf(random.nextInt(4));
    };
  }
}

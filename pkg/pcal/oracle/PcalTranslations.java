import java.io.ByteArrayOutputStream;
import java.io.IOException;
import java.io.InputStream;
import java.io.PrintStream;
import java.lang.reflect.InvocationTargetException;
import java.lang.reflect.Method;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.ArrayList;
import java.util.Collections;
import java.util.HashSet;
import java.util.List;
import java.util.Map;
import java.util.Random;
import java.util.Set;
import java.util.concurrent.ConcurrentHashMap;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;
import java.util.concurrent.Future;
import java.util.stream.Stream;
import pcal.ParseAlgorithm;
import pcal.PcalParams;
import util.ToolIO;

/** Writes the translation that the PlusCal translator makes of each file, for translation_tests.blood to compare. */
public class PcalTranslations {
  static final long SEED = 23;
  static final long TIMEOUT_MS = 60_000;

  /** The flags that every file of the two checkouts gets, one line at a time. */
  static final String[] FLAGS = {"", "-label", "-label -wf", "-label -sf", "-label -wfNext", "-label -nof", "-label -termination",
      "-label -noDoneDisjunct", "-label -lineWidth 60", "-label -lineWidth 120", "-label -version 1.4", "-label -version 1.5 -sf -lineWidth 60"};

  record Input(String set, Path path, String arguments) {}

  /** `PcalTranslations OUT TLAPLUS_CHECKOUT EXAMPLES FIRST ALGORITHMS` writes one result for each file and its flags. */
  public static void main(String[] args) throws Exception {
    Path out = Path.of(args[0]);
    Path results = Files.createDirectories(out.resolve("translations"));
    Path sources = Files.createDirectories(out.resolve("sources"));
    List<Input> inputs = new ArrayList<>();
    if (!args[1].equals("-")) {
      collect(inputs, "translator", Path.of(args[1], "tlatools/org.lamport.tlatools/test-model/pcal"));
      collect(inputs, "examples", Path.of(args[2]));
    }
    int first = Integer.parseInt(args[3]);
    int algorithms = Integer.parseInt(args[4]);
    for (int i = first; i < first + algorithms; i++) {
      Generator generator = new Generator(new Random(SEED * 1_000_003 + i));
      String arguments = generator.arguments();
      String[] texts = generator.pair();
      for (int syntax = 0; syntax < 2; syntax++) {
        Path path = sources.resolve("generated-%05d-%s.tla".formatted(i, syntax == 0 ? "p" : "c"));
        Files.writeString(path, texts[syntax]);
        inputs.add(new Input("generated", path, arguments));
      }
    }
    // At most half of the processors, because the computer is shared.
    ExecutorService workers = Executors.newFixedThreadPool(Math.max(1, Math.min(8, Runtime.getRuntime().availableProcessors() / 2)));
    List<Future<?>> running = new ArrayList<>();
    for (int i = 0; i < inputs.size(); i++) {
      Input input = inputs.get(i);
      Path result = results.resolve("%06d".formatted(i));
      running.add(workers.submit(() -> Files.writeString(result, input.set + "\n" + input.path.toAbsolutePath() + "\n" + input.arguments + "\n" + translate(input))));
    }
    for (Future<?> each : running) each.get();
    workers.shutdown();
    System.err.println("wrote " + inputs.size() + " translations");
  }

  static void collect(List<Input> inputs, String set, Path root) throws IOException {
    try (Stream<Path> walk = Files.walk(root)) {
      for (Path path : walk.filter(p -> p.toString().endsWith(".tla")).sorted().toList()) {
        String text = Files.readString(path);
        if (text.contains("--algorithm") || text.contains("--fair")) {
          for (String flags : FLAGS) inputs.add(new Input(set, path, flags));
        }
      }
    }
  }

  static String translate(Input input) throws Exception {
    List<String> lines = new ArrayList<>(Files.readAllLines(input.path));
    // These options start TLC, which writes files into the current directory.
    if (String.join("\n", lines).matches("(?s).*PlusCal\\s+options\\s*\\([^)]*spec.*")) return "not run\n";
    // The translator writes checksums only into a line that has some.
    for (int i = 0; i < lines.size(); i++) {
      if (lines.get(i).matches(".*BEGIN *TRANSLATION.*")) {
        lines.set(i, "\\* BEGIN TRANSLATION (chksum(pcal) = \"ffffffff\" /\\ chksum(tla) = \"ffffffff\")");
        break;
      }
    }
    return isolated(lines, input.arguments.isEmpty() ? List.of() : List.of(input.arguments.split(" ")));
  }

  static final Map<String, byte[]> CLASSES = new ConcurrentHashMap<>();

  /** Loads the translator again, because it keeps its state in static fields. */
  static class Isolation extends ClassLoader {
    Isolation() { super(PcalTranslations.class.getClassLoader()); }

    @Override protected Class<?> loadClass(String name, boolean resolve) throws ClassNotFoundException {
      synchronized (getClassLoadingLock(name)) {
        Class<?> loaded = findLoadedClass(name);
        if (loaded != null) return loaded;
        if (!name.matches("(pcal|util|tla2tex)\\..*|PcalTranslations\\$Worker")) return super.loadClass(name, resolve);
        byte[] code = CLASSES.computeIfAbsent(name, n -> {
          try (InputStream in = getParent().getResourceAsStream(n.replace('.', '/') + ".class")) {
            return in.readAllBytes();
          } catch (IOException e) {
            throw new IllegalStateException(e);
          }
        });
        return defineClass(name, code, 0, code.length);
      }
    }
  }

  static String isolated(List<String> lines, List<String> arguments) throws Exception {
    Method run = new Isolation().loadClass("PcalTranslations$Worker").getMethod("translate", List.class, List.class);
    String[] result = {"crashed: no result within " + TIMEOUT_MS + " ms\n"};
    Throwable[] broken = {null};
    Thread thread = new Thread(null, () -> {
      try {
        result[0] = (String) run.invoke(null, lines, arguments);
      } catch (InvocationTargetException e) {
        broken[0] = e.getCause();
      } catch (IllegalAccessException e) {
        broken[0] = e;
      }
    }, "translator", 64L << 20);
    thread.setDaemon(true);
    thread.start();
    thread.join(TIMEOUT_MS);
    if (broken[0] != null) throw new IllegalStateException("the oracle itself failed on " + arguments, broken[0]);
    return result[0];
  }

  /** Runs inside an `Isolation`, so every static field of the translator is new. */
  public static class Worker {
    /** `trans.STATUS_OK`, which is not public. */
    static final int OK = 1;
    static final ByteArrayOutputStream log = new ByteArrayOutputStream();

    /** The whole of `pcal.trans`, without the files. Gives a verdict, the marker line and the lines up to the other marker. */
    public static String translate(List<String> source, List<String> arguments) throws Exception {
      ToolIO.out = new PrintStream(log, true, StandardCharsets.UTF_8);
      PcalParams.resetParams();
      String[] all = Stream.concat(arguments.stream(), Stream.of("Input.tla")).toArray(String[]::new);
      if (!hidden("parseAndProcessArguments", String[].class).invoke(null, (Object) all).equals(OK)) {
        throw new IllegalStateException("the translator refused the arguments " + arguments);
      }
      try {
        List<?> output = (List<?>) hidden("performTranslation", List.class).invoke(null, source);
        String messages = log.toString(StandardCharsets.UTF_8);
        if (output == null) return "refused: " + oneLine(messages) + "\n";
        int begin = 0;
        while (!output.get(begin).toString().matches(".*BEGIN *TRANSLATION.*")) begin++;
        int end = begin + 1;
        while (!output.get(end).toString().matches(".*END *TRANSLATION.*")) end++;
        StringBuilder result = new StringBuilder("succeeded\n");
        result.append(ParseAlgorithm.hasDefaultInitialization ? "default" : "no default");
        result.append(messages.contains("symbols were renamed") ? ", renamed\n" : ", not renamed\n");
        for (int i = begin; i < end; i++) result.append(output.get(i)).append('\n');
        return result.toString();
      } catch (InvocationTargetException e) {
        return "crashed: " + oneLine(e.getCause() + " " + log.toString(StandardCharsets.UTF_8)) + "\n";
      }
    }

    static String oneLine(String text) { return text.strip().replaceAll("\\s*\\R\\s*", " / "); }

    static Method hidden(String name, Class<?>... parameters) throws Exception {
      // The class is not public.
      Method method = Worker.class.getClassLoader().loadClass("pcal.trans").getDeclaredMethod(name, parameters);
      method.setAccessible(true);
      return method;
    }
  }

  /** An expression as lines of text. The spaces in front of a line are its place in the layout. */
  record Box(List<String> lines) {
    Box(String text) { this(List.of(text)); }

    int width() { return lines.get(lines.size() - 1).length(); }

    /** Puts `next` behind the last line, and keeps its lines aligned with each other. */
    Box then(String gap, Box next) {
      List<String> result = new ArrayList<>(lines);
      int last = result.size() - 1;
      String pad = " ".repeat(width() + gap.length());
      result.set(last, result.get(last) + gap + next.lines.get(0));
      for (String line : next.lines.subList(1, next.lines.size())) result.add(pad + line);
      return new Box(result);
    }

    Box below(int indent, Box next) {
      List<String> result = new ArrayList<>(lines);
      for (String line : next.lines) result.add(" ".repeat(indent) + line);
      return new Box(result);
    }
  }

  enum Kind { SKIP, ASSIGN, IF, EITHER, WHILE, WITH, AWAIT, ASSERT, PRINT, CALL, RETURN, GOTO, MACRO }

  static class Statement {
    final Kind kind;
    String label;
    String sign = "";
    /** The target of an assignment, a call, a goto or a macro call. */
    final List<String> names = new ArrayList<>();
    final List<Box> subscripts = new ArrayList<>();
    final List<Box> expressions = new ArrayList<>();
    final List<Boolean> equal = new ArrayList<>();
    final List<List<Statement>> bodies = new ArrayList<>();
    String after;
    boolean elsif;
    /** An `if` without statements before its `else`, in the p-syntax only. */
    boolean hollow;
    Statement(Kind kind) { this.kind = kind; }

    boolean compound() { return kind == Kind.IF || kind == Kind.EITHER || kind == Kind.WHILE || kind == Kind.WITH; }
  }

  record Declaration(String name, boolean equal, Box value) {}

  static class Unit {
    final String name;
    final List<Declaration> parameters = new ArrayList<>();
    final List<Boolean> targets = new ArrayList<>();
    final List<Declaration> variables = new ArrayList<>();
    Declaration identifier;
    String fairness = "";
    List<Statement> body = new ArrayList<>();
    Set<String> assigned = new HashSet<>();
    boolean jumps;
    /** Has no statements in the p-syntax. The c-syntax does not allow that. */
    boolean hollow;

    Unit(String name) { this.name = name; }
  }

  /** What a statement can use at its place. */
  static class Scope {
    final List<String> assignable = new ArrayList<>();
    List<String> readable = new ArrayList<>();
    final List<String> labels = new ArrayList<>();
    final List<Statement> jumps = new ArrayList<>();
    Unit macro;
    boolean procedure;
    /** Without labels and jumps. */
    boolean plain;
    boolean with;
    /** Nothing can follow a jump inside a `with`. */
    boolean tail;
    Set<String> assigned = new HashSet<>();
  }

  record Piece(Box box, boolean startsLine, int depth) {}

  /**
   * Builds one random algorithm and prints it in both syntaxes. Most algorithms follow the grammar,
   * and some then get one fault.
   */
  static class Generator {
    static final String[] FAULTS = {"unknown label", "unknown procedure", "wrong call arguments", "repeated variable", "repeated label",
        "repeated unit", "reserved variable", "default value taken", "undeclared variable", "return in the main body", "call and return in macro"};

    final Random random;
    final String fault;
    /** Takes some local names from a short list, so that they clash. */
    final boolean clashes;
    final boolean longNames;
    /** Gives every process one endless step, which needs no `pc`. */
    final boolean endless;
    /** What stands before the body of an algorithm without processes. */
    String fairBody = "";
    final double labelRate;
    final boolean tabs;
    final boolean wild;
    final List<String> globals = new ArrayList<>();
    final List<Unit> macros = new ArrayList<>();
    final List<Unit> procedures = new ArrayList<>();
    final List<Unit> processes = new ArrayList<>();
    final List<Declaration> variables = new ArrayList<>();
    final List<String> every = new ArrayList<>();
    Box definitions;
    List<Statement> main = new ArrayList<>();
    boolean fairAlgorithm;
    String fileOptions = "";
    int names;

    Generator(Random random) {
      this.random = random;
      fault = chance(15) ? pick(FAULTS) : "-";
      clashes = chance(40);
      longNames = chance(20);
      endless = chance(15);
      labelRate = pick(new Double[] {0.0, 0.0, 0.4, 0.8, 1.0, 1.0, 1.0});
      tabs = chance(20);
      wild = chance(30);
      algorithm();
      damage();
    }

    <T> T pick(T[] from) { return from[random.nextInt(from.length)]; }

    <T> T pick(List<T> from) { return from.get(random.nextInt(from.size())); }

    boolean chance(int percent) { return random.nextInt(100) < percent; }

    String arguments() {
      List<String> result = new ArrayList<>();
      if (chance(92)) result.add("-label");
      if (chance(50)) result.add(pick(new String[] {"-wf", "-sf", "-wfNext", "-nof"}));
      if (chance(15)) result.add("-termination");
      if (chance(10)) result.add("-noDoneDisjunct");
      if (chance(40)) result.add("-lineWidth " + pick(new String[] {"60", "66", "78", "100", "120"}));
      if (chance(25)) {
        String version = pick(new String[] {"1.0", "1.4", "1.499", "1.5", "1.5", "1.12", "1.7"});
        result.add("-version " + version);
        // Only this version allows the word here.
        if (version.equals("1.5") && chance(60)) fairBody = pick(new String[] {"fair", "fair +"});
      }
      if (chance(5)) result.add("-labelRoot " + pick(new String[] {"step", "L", "a_"}));
      return String.join(" ", result);
    }

    // Algorithms

    void algorithm() {
      fairAlgorithm = chance(20);
      if (chance(12)) {
        List<String> options = new ArrayList<>(List.of("label", "labelRoot at", "termination", "noDoneDisjunct", "-nocfg", "-noold", "-lineWidth 70",
            "version 1.6", "version 1.8", "-label", "-termination"));
        options.add(pick(new String[] {"wf", "-sf", "wfNext", "-nof", "sf"}));
        Collections.shuffle(options, random);
        fileOptions = String.join(chance(50) ? ", " : " ", options.subList(0, 1 + random.nextInt(3)));
      }
      for (String name : List.of("x", "y", "count", "flag_1")) {
        globals.add(name);
        variables.add(declaration(name, List.of(), true));
      }
      if (chance(35)) {
        definitions = new Box("Limit == 3");
        if (chance(60)) definitions = definitions.below(0, new Box("Sum(a, b) ==").then(" ", expression(List.of("a", "b", "x"), 2)));
        if (chance(30)) definitions = definitions.below(random.nextInt(3), new Box("Ok ==").then(" ", expression(globals, 2)));
      }
      for (int left = chance(60) ? 1 + random.nextInt(3) : 0; left > 0; left--) macros.add(macro());
      int count = !endless && chance(55) ? 1 + random.nextInt(3) : 0;
      for (int i = 0; i < count; i++) {
        used.clear();
        Unit procedure = new Unit(longNames ? "ProcedureWithALongName" + i : clashes && chance(4) ? pick(new String[] {"x", "y"}) : "Proc" + i);
        if (procedures.stream().anyMatch(each -> each.name.equals(procedure.name))) continue;
        for (int left = random.nextInt(3); left > 0; left--) procedure.parameters.add(declaration(fresh("arg"), globals, false));
        for (int left = random.nextInt(3); left > 0; left--) procedure.variables.add(declaration(fresh("local"), globals, false));
        procedures.add(procedure);
      }
      for (Unit procedure : procedures) {
        Scope scope = scope(procedure);
        scope.procedure = true;
        used.clear();
        procedure.body = body(scope, 1 + random.nextInt(4));
        if (chance(85)) procedure.body.add(labelled(scope, new Statement(Kind.RETURN)));
        finish(scope);
        procedure.hollow = chance(3);
      }
      used.clear();
      if (chance(45)) {
        Scope scope = scope(new Unit(""));
        main = endless ? endlessBody(scope) : body(scope, 1 + random.nextInt(6));
        finish(scope);
        return;
      }
      for (int left = 1 + random.nextInt(longNames ? 5 : 3); left > 0; left--) {
        used.clear();
        Unit process = new Unit(clashes && chance(30) ? pick(new String[] {"Proc0", "u", "x", "a", "Q"}) : fresh("Proc_"));
        if (processes.stream().anyMatch(each -> each.name.equals(process.name))) continue;
        if (procedures.stream().anyMatch(each -> each.name.equals(process.name)) && chance(80)) continue;
        boolean equal = chance(45);
        process.identifier = new Declaration("", equal, chance(25) ? expression(globals, 2)
            : equal ? new Box(pick(new String[] {"\"id\"", "7", "x", "<<1, \"a\">>"})) : new Box(pick(new String[] {"1..3", "S", "Nat \\ {0}", "{\"a\", \"b\"}"})));
        process.fairness = pick(new String[] {"", "", "fair", "fair+", "fair +"});
        List<String> readable = new ArrayList<>(globals);
        for (Unit procedure : procedures) for (Declaration each : procedure.parameters) readable.add(each.name);
        for (int n = random.nextInt(3); n > 0; n--) {
          Declaration mine = declaration(fresh("mine"), readable, true);
          if (!mine.equal && chance(50)) mine = new Declaration(mine.name, false, new Box("{").then("", expression(readable, 2)).then("", new Box("}")));
          process.variables.add(mine);
          readable.add(mine.name);
        }
        Scope scope = scope(process);
        scope.readable.add("self");
        process.body = endless && chance(95) ? endlessBody(scope) : body(scope, 1 + random.nextInt(5));
        finish(scope);
        process.hollow = chance(4);
        processes.add(process);
      }
    }

    /** One `while TRUE` without a label or a jump inside. */
    List<Statement> endlessBody(Scope scope) {
      Statement loop = new Statement(Kind.WHILE);
      loop.label = fresh("a");
      scope.labels.add(loop.label);
      loop.expressions.add(new Box(chance(95) ? "TRUE" : "(TRUE)"));
      scope.plain = true;
      loop.bodies.add(body(scope, 1 + random.nextInt(3)));
      if (chance(10)) {
        List<Statement> result = new ArrayList<>(List.of(loop));
        result.add(assignment(scope));
        return result;
      }
      return new ArrayList<>(List.of(loop));
    }

    Scope scope(Unit unit) {
      Scope scope = new Scope();
      scope.assignable.addAll(globals);
      for (Declaration each : unit.parameters) scope.assignable.add(each.name);
      for (Declaration each : unit.variables) scope.assignable.add(each.name);
      // A `call` or `return` changes these, so an assignment from elsewhere can need a label.
      if (!procedures.isEmpty() && chance(25)) {
        Unit procedure = pick(procedures);
        for (int i = 0; i < 2; i++) {
          for (Declaration each : procedure.parameters) scope.assignable.add(each.name);
          for (Declaration each : procedure.variables) scope.assignable.add(each.name);
        }
      }
      scope.readable.addAll(scope.assignable);
      return scope;
    }

    void finish(Scope scope) {
      every.addAll(scope.labels);
      for (Statement jump : scope.jumps) {
        String target = scope.labels.isEmpty() || chance(10) ? "Done" : pick(scope.labels);
        if (jump.kind == Kind.GOTO) jump.names.set(0, target); else jump.after = target;
      }
    }

    /** The names of the process or procedure that is being built. */
    final Set<String> used = new HashSet<>();

    String fresh(String root) {
      if (clashes && chance(45)) {
        String name = pick(new String[] {"a", "b", "u", "a_", "Proc0", "Q", "v"});
        if (used.add(name)) return name;
      }
      return root + (longNames && chance(60) ? "_with_a_rather_long_name_" : "") + ++names;
    }

    Declaration declaration(String name, List<String> readable, boolean sets) {
      if (chance(20)) return new Declaration(name, true, null);
      boolean equal = !sets || chance(65);
      return new Declaration(name, equal, equal ? expression(readable, chance(30) ? 2 : 0) : set(readable, 0));
    }

    Unit macro() {
      Unit macro = new Unit(fresh("Mac"));
      List<String> names = new ArrayList<>(List.of("p", "aLongParameter", "f", "i", "q", "end_"));
      Collections.shuffle(names, random);
      Scope scope = scope(new Unit(""));
      for (String name : names.subList(0, random.nextInt(4))) {
        boolean target = chance(50);
        macro.parameters.add(new Declaration(name, true, null));
        macro.targets.add(target);
        if (target) for (int i = 0; i < 4; i++) scope.assignable.add(name);
        for (int i = 0; i < 3; i++) scope.readable.add(name);
      }
      scope.macro = macro;
      macro.body = body(scope, 1 + random.nextInt(3));
      macro.assigned.addAll(scope.assigned);
      macro.hollow = chance(6);
      return macro;
    }

    // Statements

    List<Statement> body(Scope scope, int size) {
      List<Statement> result = new ArrayList<>();
      for (int i = 0; i < size; i++) result.add(statement(scope, 0));
      return result;
    }

    Statement labelled(Scope scope, Statement statement) {
      if (scope.with || scope.plain || scope.macro != null || random.nextDouble() >= labelRate) return statement;
      // The names that the translator would give, so that it has to skip some numbers.
      String name = chance(6) ? pick(new String[] {"Lbl_", "step", "L", "at"}) + (1 + random.nextInt(5)) : fresh("a");
      if (scope.labels.contains(name) || !clashes && every.contains(name)) return statement;
      statement.label = name;
      scope.labels.add(name);
      if (chance(12)) statement.sign = chance(50) ? "+" : "-";
      return statement;
    }

    List<Statement> block(Scope scope, int depth) {
      List<Statement> result = new ArrayList<>();
      int size = chance(60) ? 1 : 2 + random.nextInt(2);
      boolean tail = scope.tail;
      for (int i = 0; i < size; i++) {
        scope.tail = tail && i == size - 1;
        result.add(statement(scope, depth + 1));
      }
      scope.tail = tail;
      return result;
    }

    Statement statement(Scope scope, int depth) {
      boolean jump = !scope.plain && (!scope.with || scope.tail || chance(1));
      int roll = random.nextInt(100);
      if (depth >= 4) roll = 30 + roll * 7 / 10;
      if (roll < 10) return labelled(scope, test(scope, depth));
      if (roll < 17) {
        Statement either = labelled(scope, new Statement(Kind.EITHER));
        for (int left = 2 + random.nextInt(2); left > 0; left--) either.bodies.add(branch(scope, depth));
        return either;
      }
      if (roll < 22 && !scope.plain && !scope.with && (scope.macro == null || chance(20))) {
        Statement loop = labelled(scope, new Statement(Kind.WHILE));
        loop.expressions.add(chance(30) ? new Box("TRUE") : expression(scope.readable, 1));
        loop.bodies.add(block(scope, depth));
        return loop;
      }
      if (roll < 30) return labelled(scope, with(scope, depth));
      if (roll < 34) return labelled(scope, new Statement(Kind.SKIP));
      if (roll < 44) return labelled(scope, one(chance(60) ? Kind.AWAIT : chance(50) ? Kind.ASSERT : Kind.PRINT, expression(scope.readable, 3)));
      if (roll < 52 && !macros.isEmpty()) {
        Unit macro = pick(macros);
        Statement call = macroCall(scope, macro);
        Set<String> assigned = new HashSet<>(macro.assigned);
        for (int i = 0; i < macro.targets.size(); i++) {
          if (macro.targets.get(i)) assigned.add(call.expressions.get(i).lines.get(0).split("\\W")[0]);
        }
        boolean fits = Collections.disjoint(assigned, scope.assigned) && (!macro.jumps || jump);
        if (scope.plain && (macro.jumps || !fits)) return new Statement(Kind.SKIP);
        if (!careful(scope) || fits || chance(2)) {
          scope.assigned.addAll(assigned);
          if (scope.macro != null) scope.macro.jumps |= macro.jumps;
          return labelled(scope, call);
        }
      }
      if (roll < 58 && !procedures.isEmpty() && jump && (scope.macro == null || chance(20))) {
        Unit procedure = pick(procedures);
        Statement call = labelled(scope, new Statement(Kind.CALL));
        call.names.add(procedure.name);
        if (scope.macro != null) scope.macro.jumps = true;
        for (Declaration ignored : procedure.parameters) call.expressions.add(expression(scope.readable, 2));
        if (chance(20) && scope.procedure) {
          call.after = "return";
        } else if (chance(20) && scope.macro == null) {
          call.after = "?";
          scope.jumps.add(call);
        }
        return call;
      }
      if (roll < 63 && jump && (scope.macro == null || chance(15))) {
        Statement result = labelled(scope, new Statement(Kind.GOTO));
        result.names.add("Done");
        if (scope.macro == null) scope.jumps.add(result); else scope.macro.jumps = true;
        return result;
      }
      if (roll < 65 && scope.procedure && jump) return labelled(scope, new Statement(Kind.RETURN));
      return labelled(scope, assignment(scope));
    }

    Statement one(Kind kind, Box expression) {
      Statement result = new Statement(kind);
      result.expressions.add(expression);
      return result;
    }

    Statement test(Scope scope, int depth) {
      Statement test = one(Kind.IF, expression(scope.readable, 2));
      test.bodies.add(branch(scope, depth));
      if (chance(55)) {
        if (chance(35) && depth < 4) {
          Statement inner = test(scope, depth + 1);
          test.elsif = true;
          test.bodies.add(new ArrayList<>(List.of(inner)));
        } else {
          test.bodies.add(branch(scope, depth));
        }
      }
      test.hollow = test.bodies.size() > 1 && chance(8);
      return test;
    }

    /** Each branch of a step can assign to the same variables. */
    List<Statement> branch(Scope scope, int depth) {
      Set<String> before = scope.assigned;
      scope.assigned = new HashSet<>(before);
      List<Statement> result = block(scope, depth);
      scope.assigned.addAll(before);
      return result;
    }

    Statement with(Scope scope, int depth) {
      Statement with = new Statement(Kind.WITH);
      List<String> readable = scope.readable;
      boolean outer = !scope.with;
      Set<String> before = scope.assigned;
      scope.readable = new ArrayList<>(readable);
      if (outer) {
        scope.assigned = new HashSet<>();
        scope.tail = true;
      }
      scope.with = true;
      for (int left = chance(70) ? 1 : 2 + random.nextInt(2); left > 0; left--) {
        String name = fresh("w");
        boolean equal = chance(40);
        with.names.add(name);
        with.equal.add(equal);
        with.expressions.add(equal ? expression(scope.readable, 2) : set(scope.readable, 1));
        scope.readable.add(name);
      }
      with.bodies.add(block(scope, depth));
      scope.readable = readable;
      if (outer) {
        scope.with = false;
        scope.assigned.addAll(before);
      }
      return with;
    }

    /** Inside a `with`, a second assignment is an error, and few algorithms should have one. */
    boolean careful(Scope scope) { return scope.with || scope.plain || scope.macro != null; }

    Statement assignment(Scope scope) {
      Statement assign = new Statement(Kind.ASSIGN);
      Set<String> whole = new HashSet<>();
      for (int left = chance(75) ? 1 : 2 + random.nextInt(2); left > 0; left--) {
        String name = pick(scope.assignable);
        for (int tries = 0; tries < 6 && careful(scope) && scope.assigned.contains(name) || whole.contains(name); tries++) {
          name = pick(scope.assignable);
        }
        if (careful(scope) && scope.assigned.contains(name) && !chance(3)) {
          if (assign.names.isEmpty()) return new Statement(Kind.SKIP);
          break;
        }
        boolean again = assign.names.contains(name);
        Box subscript = again || chance(35) ? subscript(scope.readable) : null;
        if (subscript == null) whole.add(name);
        assign.names.add(name);
        assign.subscripts.add(subscript);
        assign.expressions.add(expression(scope.readable, 3));
      }
      scope.assigned.addAll(assign.names);
      return assign;
    }

    Box subscript(List<String> readable) {
      if (chance(20)) return new Box(chance(80) ? ".f" : ". end");
      Box index = new Box("[").then("", expression(readable, 1));
      if (chance(15)) index = index.then(", ", expression(readable, 0));
      index = index.then("", new Box("]"));
      return chance(75) ? index : index.then("", subscript(readable));
    }

    Statement macroCall(Scope scope, Unit macro) {
      Statement call = new Statement(Kind.MACRO);
      call.names.add(macro.name);
      for (int i = 0; i < macro.parameters.size(); i++) {
        if (!macro.targets.get(i)) {
          call.expressions.add(expression(scope.readable, 3));
          continue;
        }
        String target = pick(scope.assignable);
        if (scope.macro != null) {
          for (int k = 0; k < scope.macro.parameters.size(); k++) {
            if (scope.macro.parameters.get(k).name.equals(target)) scope.macro.targets.set(k, true);
          }
        }
        Box argument = new Box(target);
        call.expressions.add(chance(60) ? argument : argument.then(chance(80) ? "" : " ", subscript(scope.readable)));
      }
      return call;
    }

    // Expressions

    Box expression(List<String> readable, int size) {
      Box result = value(readable, random.nextInt(size + 1));
      if (result.lines.size() == 1) return result;
      List<String> lines = new ArrayList<>(result.lines);
      for (int i = 0; i < lines.size() - 1; i++) {
        if (chance(6)) lines.set(i, lines.get(i) + " \\* " + pick(new String[] {"note", "x := \"1", "it's; (* no *)"}));
      }
      return new Box(lines);
    }

    Box join(Box left, String operator, Box right) {
      if (chance(wild ? 25 : 5)) {
        Box operation = new Box(operator).then(" ", right);
        return left.below(random.nextInt(left.width() + 6), operation);
      }
      if (chance(5)) operator += pick(new String[] {" (* c *)", " (* a (* b *) ; *)", "(**)", "  "});
      return left.then(chance(8) ? "   " : " ", new Box(operator).then(" ", right));
    }

    Box value(List<String> readable, int size) {
      if (size == 0) return atom(readable);
      int next = size - 1;
      switch (random.nextInt(20)) {
        case 0: case 1: case 2: case 3:
          return join(value(readable, next), pick(new String[] {"+", "-", "*", "=", "#", "<", "=<", ">=", "/=", "\\o", "\\cup", "%", "..", "\\leq", "=>", "<=>",
              "\u2264", "\u2227", "\\equiv", "@@", ":>", "\\in", "|"}), value(readable, next));
        case 4: case 5: case 6: {
          String bullet = chance(50) ? "/\\" : "\\/";
          Box list = null;
          for (int left = 2 + random.nextInt(2); left > 0; left--) {
            Box item = new Box(bullet).then(" ", value(readable, next));
            list = list == null ? item : list.below(chance(95) ? 0 : 1, item);
          }
          return list;
        }
        case 7:
          return new Box("(").then("", value(readable, next)).then("", new Box(")"));
        case 8:
          return list("<<", ">>", readable, next, random.nextInt(4));
        case 9:
          return list("{", "}", readable, next, random.nextInt(3));
        case 10:
          return new Box("IF").then(" ", value(readable, next)).then(" ", branches(readable, next));
        case 11: case 12: {
          String bound = pick(new String[] {"i", "j", "k"});
          Box quantifier = new Box(pick(new String[] {"\\A", "\\E", "\\A", "\\E", "\u2200", "\u2203", "\\exists"}) + " " + bound + " \\in").then(" ", set(readable, 0));
          boolean word = quantifier.lines.get(0).startsWith("\\exists");
          if (!word && chance(30)) quantifier = quantifier.then(", ", new Box("n \\in").then(" ", set(readable, 0)));
          List<String> inner = new ArrayList<>(readable);
          inner.add(bound);
          return quantifier.then(" ", new Box(":")).then(" ", value(inner, next));
        }
        case 13:
          return new Box("[f |->").then(" ", value(readable, next)).then(", ", new Box(pick(new String[] {"g", "p", "end", "do", "i"}) + " |->"))
              .then(" ", value(readable, next)).then("", new Box("]"));
        case 14:
          return new Box("[i \\in").then(" ", set(readable, 0)).then(" ", new Box("|->")).then(" ", value(readable, next)).then("", new Box("]"));
        case 15:
          return new Box("[" + pick(readable, "x") + " EXCEPT !" + (chance(50) ? ".f" : "[1]") + " =").then(" ", value(readable, next)).then("", new Box("]"));
        case 16:
          return new Box("CHOOSE k \\in").then(" ", set(readable, 0)).then(" ", new Box(":")).then(" ", value(readable, next));
        case 17: {
          Box let = new Box("LET t ==").then(" ", value(readable, next));
          Box in = new Box("IN").then(" ", value(readable, next));
          return chance(50) ? let.below(chance(50) ? 0 : 1, in) : let.then(" ", in);
        }
        case 18:
          return new Box("CASE").then(" ", value(readable, next)).then(" -> ", value(readable, next)).then(" [] OTHER -> ", value(readable, next));
        default:
          return new Box(pick(new String[] {"Len", "Op", "Sum"}) + "(").then("", value(readable, next)).then(", ", value(readable, next)).then("", new Box(")"));
      }
    }

    String pick(List<String> from, String otherwise) { return from.isEmpty() ? otherwise : pick(from); }

    Box branches(List<String> readable, int size) {
      Box then = new Box("THEN").then(" ", value(readable, size));
      Box otherwise = new Box("ELSE").then(" ", value(readable, size));
      return chance(50) ? then.below(0, otherwise) : then.then(" ", otherwise);
    }

    Box list(String open, String close, List<String> readable, int size, int count) {
      Box result = new Box(open);
      for (int i = 0; i < count; i++) {
        Box item = value(readable, size);
        if (i == 0) {
          result = result.then("", item);
        } else if (chance(15)) {
          result = result.then("", new Box(",")).below(open.length(), item);
        } else {
          result = result.then(chance(80) ? ", " : ",", item);
        }
      }
      return result.then("", new Box(close));
    }

    Box set(List<String> readable, int size) {
      if (size > 0 && chance(30)) {
        return new Box("{k \\in").then(" ", set(readable, 0)).then(" ", new Box(":")).then(" ", value(readable, size)).then("", new Box("}"));
      }
      return new Box(pick(new String[] {"1..3", "{1, 2}", "S", "Nat", "{}", "{\"a\", \"b\"}", "BOOLEAN"}));
    }

    Box atom(List<String> readable) {
      int roll = random.nextInt(100);
      if (roll < 46 && !readable.isEmpty()) return new Box(pick(readable));
      if (roll < 50) return new Box(pick(new String[] {"self", "pc[self]", "pc", "stack", "Head(stack)", "ids!Op(1)"}));
      String name = pick(readable, "x");
      if (roll < 64) return new Box(pick(new String[] {"0", "1", "42", "1.5", "\\b101", "007"}));
      if (roll < 72) return new Box(pick(new String[] {"\"a\"", "\"\"", "\"end; x\"", "\"(* s *)\"", "\"\\\"q\\\"\"", "\"p\"", "\"a \\\\* b\""}));
      if (roll < 78) return new Box(pick(new String[] {"TRUE", "FALSE", "Limit", "{}", "<<>>"}));
      if (roll < 86) return new Box(name + "[" + (chance(50) ? "1" : pick(readable, "y")) + "]");
      if (roll < 93) return new Box(name + "." + pick(new String[] {"f", "p", "end", "i", "aLongParameter"}));
      if (roll < 95) return new Box("-" + name);
      if (roll < 97) return new Box("~ " + name);
      return new Box(name + "'");
    }

    // Faults

    void damage() {
      List<Unit> units = new ArrayList<>(processes);
      units.addAll(procedures);
      switch (fault) {
        case "unknown label" -> {
          Statement jump = jump();
          jump.names.set(0, "Nowhere");
          anywhere().add(jump);
        }
        case "unknown procedure", "wrong call arguments" -> {
          Statement call = new Statement(Kind.CALL);
          boolean known = fault.startsWith("wrong") && !procedures.isEmpty();
          Unit procedure = known ? pick(procedures) : new Unit("Missing");
          call.names.add(procedure.name);
          for (int i = 0; i <= procedure.parameters.size(); i++) call.expressions.add(new Box("1"));
          anywhere().add(call);
        }
        case "repeated variable" -> {
          if (units.isEmpty() || chance(30)) variables.add(variables.get(0)); else pick(units).variables.add(new Declaration("x", true, null));
        }
        case "repeated label" -> {
          Statement first = jump();
          first.label = "twice";
          Statement second = jump();
          second.label = "twice";
          anywhere().add(first);
          anywhere().add(second);
        }
        case "repeated unit" -> {
          if (!processes.isEmpty() && chance(50)) processes.add(processes.get(0));
          else if (!procedures.isEmpty()) procedures.add(procedures.get(0));
        }
        case "reserved variable" -> {
          Declaration reserved = new Declaration(chance(50) ? "pc" : "stack", true, new Box("1"));
          if (units.isEmpty() || chance(50)) variables.add(reserved); else pick(units).variables.add(reserved);
        }
        case "default value taken" -> {
          if (chance(50)) {
            variables.add(new Declaration("defaultInitValue", true, new Box("1")));
          } else {
            Statement jump = jump();
            jump.label = "defaultInitValue";
            anywhere().add(jump);
          }
        }
        case "undeclared variable" -> insert(anywhere(), assign(chance(70) ? "missing" : "pc"));
        case "return in the main body" -> insert(processes.isEmpty() ? main : processes.get(0).body, new Statement(Kind.RETURN));
        case "call and return in macro" -> {
          if (procedures.isEmpty()) return;
          Unit macro = new Unit("MacR");
          Unit procedure = pick(procedures);
          Statement call = new Statement(Kind.CALL);
          call.names.add(procedure.name);
          call.after = "return";
          for (int i = 0; i < procedure.parameters.size(); i++) call.expressions.add(new Box("1"));
          macro.body.add(call);
          macros.add(macro);
          Statement use = new Statement(Kind.MACRO);
          use.names.add("MacR");
          procedure.body.add(use);
        }
        default -> {}
      }
    }

    List<List<Statement>> lists() {
      List<List<Statement>> result = new ArrayList<>();
      if (processes.isEmpty()) lists(main, result);
      for (Unit each : processes) lists(each.body, result);
      for (Unit each : procedures) lists(each.body, result);
      return result;
    }

    void lists(List<Statement> list, List<List<Statement>> result) {
      result.add(list);
      for (Statement each : list) {
        for (List<Statement> body : each.bodies) {
          if (each.kind != Kind.WITH && (!each.elsif || body != each.bodies.get(1))) lists(body, result);
        }
      }
    }

    List<Statement> anywhere() { return pick(lists()); }

    Statement assign(String name) {
      Statement result = one(Kind.ASSIGN, new Box("2"));
      result.names.add(name);
      result.subscripts.add(null);
      return result;
    }

    Statement jump() {
      Statement result = new Statement(Kind.GOTO);
      result.names.add("Done");
      return result;
    }

    void insert(List<Statement> list, Statement statement) { list.add(random.nextInt(list.size() + 1), statement); }

    // Printing

    boolean braces;
    List<Piece> pieces;

    String[] pair() { return new String[] {print(false), print(true)}; }

    String print(boolean inBraces) {
      braces = inBraces;
      pieces = new ArrayList<>();
      algorithmText();
      return file();
    }

    void text(int depth, String... words) {
      for (int i = 0; i < words.length; i++) pieces.add(new Piece(new Box(words[i]), i == 0, depth));
    }

    void more(String... words) { for (String word : words) pieces.add(new Piece(new Box(word), false, 0)); }

    void more(Box box) { pieces.add(new Piece(box, false, 0)); }

    /** `optional` says that the next token lets the author leave the semicolon out. */
    void semicolon(boolean optional) { if (!optional || chance(65)) more(";"); }

    void algorithmText() {
      text(0, fairAlgorithm ? "--fair" : "--algorithm");
      if (fairAlgorithm) more("algorithm");
      more("Gen");
      if (braces) more("{");
      declarations(0, variables, definitions != null || macros.isEmpty() && (!braces || !procedures.isEmpty() || !processes.isEmpty()));
      if (definitions != null) {
        text(0, "define");
        if (braces) more("{");
        pieces.add(new Piece(definitions, true, 1));
        if (braces) text(0, "}"); else text(0, "end", "define");
        semicolon(true);
      }
      for (Unit each : macros) {
        text(0, "macro", each.name, "(");
        parameters(each);
        unit(each, "macro");
      }
      for (Unit each : procedures) {
        text(0, "procedure", each.name, "(");
        parameters(each);
        declarations(1, each.variables, !braces);
        unit(each, "procedure");
      }
      for (Unit each : processes) {
        text(0, each.fairness.isEmpty() ? new String[] {"process"} : new String[] {each.fairness, "process"});
        if (braces) more("(");
        more(each.name, each.identifier.equal ? "=" : "\\in");
        more(each.identifier.value);
        if (braces) more(")");
        declarations(1, each.variables, !braces);
        unit(each, "process");
      }
      if (processes.isEmpty()) {
        if (!fairBody.isEmpty()) text(0, fairBody.split(" "));
        text(0, braces ? "{" : "begin");
        statements(main, 1);
        if (braces) text(0, "}");
      }
      if (braces) text(0, "}"); else text(0, "end", "algorithm");
      if (chance(50)) more(";");
    }

    void parameters(Unit unit) {
      for (int i = 0; i < unit.parameters.size(); i++) {
        if (i > 0) more(",");
        more(unit.parameters.get(i).name);
        if (unit.parameters.get(i).value != null) {
          more("=");
          more(unit.parameters.get(i).value);
        }
      }
      more(")");
    }

    void unit(Unit unit, String keyword) {
      text(0, braces ? "{" : "begin");
      if (braces || !unit.hollow) statements(unit.body, 1);
      if (braces) text(0, "}"); else text(0, "end", keyword);
      if (chance(40)) more(";");
    }

    /** `closed` says that the next token ends an expression, which `macro` and `{` do not. */
    void declarations(int depth, List<Declaration> variables, boolean closed) {
      if (variables.isEmpty()) return;
      text(depth, chance(50) ? "variables" : "variable");
      for (int i = 0; i < variables.size(); i++) {
        Declaration each = variables.get(i);
        if (i > 0 && chance(70)) text(depth + 1, each.name); else more(each.name);
        if (each.value != null) {
          more(each.equal ? "=" : pick(new String[] {"\\in", "\\in", "\u2208"}));
          more(each.value);
        }
        if (i < variables.size() - 1 && chance(50)) more(","); else semicolon(i == variables.size() - 1 && (closed || each.value == null || chance(2)));
      }
    }

    void statements(List<Statement> list, int depth) {
      for (int i = 0; i < list.size(); i++) {
        // A brace between a `call` and a jump would keep the two from becoming one statement.
        if (braces && list.size() > 1 && (i == 0 || list.get(i - 1).kind != Kind.CALL) && chance(8)) {
          int end = i + 1 + random.nextInt(list.size() - i);
          if (list.get(end - 1).kind == Kind.CALL) end = list.size();
          Statement first = list.get(i);
          boolean outside = first.label != null && chance(50);
          if (outside) label(first, depth);
          text(depth, "{");
          for (int k = i; k < end; k++) statement(list.get(k), depth + 1, k == end - 1, k == i && outside);
          text(depth, "}");
          semicolon(end == list.size());
          i = end - 1;
          continue;
        }
        statement(list.get(i), depth, i == list.size() - 1, false);
      }
    }

    void label(Statement statement, int depth) {
      text(depth, statement.label, ":");
      if (!statement.sign.isEmpty()) more(statement.sign);
    }

    void statement(Statement statement, int depth, boolean last, boolean noLabel) {
      if (statement.label != null && !noLabel) label(statement, depth);
      plain(statement, depth, last);
    }

    void plain(Statement statement, int depth, boolean last) {
      boolean alone = statement.label == null || chance(20);
      String open = switch (statement.kind) {
        case SKIP -> "skip";
        case IF -> "if";
        case EITHER -> "either";
        case WHILE -> "while";
        case WITH -> "with";
        case AWAIT -> chance(50) ? "await" : "when";
        case ASSERT -> "assert";
        case PRINT -> "print";
        case CALL -> "call";
        case RETURN -> "return";
        case GOTO -> "goto";
        case ASSIGN, MACRO -> statement.names.get(0);
      };
      if (alone) text(depth, open); else more(open);
      switch (statement.kind) {
        case AWAIT, ASSERT, PRINT -> more(statement.expressions.get(0));
        case GOTO -> more(statement.names.get(0));
        case ASSIGN -> {
          for (int i = 0; i < statement.names.size(); i++) {
            if (i > 0) more("||", statement.names.get(i));
            if (statement.subscripts.get(i) != null) more(statement.subscripts.get(i));
            more(chance(95) ? ":=" : "\u2254");
            more(statement.expressions.get(i));
          }
        }
        case MACRO -> arguments(statement);
        case CALL -> {
          more(statement.names.get(0));
          arguments(statement);
          if (statement.after != null) {
            more(";");
            if (statement.after.equals("return")) more("return"); else more("goto", statement.after);
          }
        }
        default -> {}
      }
      if (!statement.compound()) {
        semicolon(last);
      } else if (braces) {
        compoundInBraces(statement, depth, last);
      } else {
        compoundWithEnds(statement, depth, last);
      }
    }

    void arguments(Statement statement) {
      more("(");
      for (int i = 0; i < statement.expressions.size(); i++) {
        if (i > 0) more(",");
        more(statement.expressions.get(i));
      }
      more(")");
    }

    void bindings(Statement with) {
      for (int i = 0; i < with.names.size(); i++) {
        if (i > 0) more(chance(60) ? "," : ";");
        more(with.names.get(i), with.equal.get(i) ? "=" : "\\in");
        more(with.expressions.get(i));
      }
    }

    void compoundWithEnds(Statement statement, int depth, boolean last) {
      List<List<Statement>> bodies = statement.bodies;
      switch (statement.kind) {
        case IF -> {
          more(statement.expressions.get(0));
          more("then");
          if (!statement.hollow) statements(bodies.get(0), depth + 1);
          Statement at = statement;
          while (at.elsif && at.bodies.size() > 1 && at.bodies.get(1).get(0).label == null) {
            at = at.bodies.get(1).get(0);
            text(depth, "elsif");
            more(at.expressions.get(0));
            more("then");
            statements(at.bodies.get(0), depth + 1);
          }
          if (at.bodies.size() > 1) {
            text(depth, "else");
            statements(at.bodies.get(1), depth + 1);
          }
          text(depth, "end", "if");
        }
        case EITHER -> {
          for (int i = 0; i < bodies.size(); i++) {
            if (i > 0) text(depth, "or");
            statements(bodies.get(i), depth + 1);
          }
          text(depth, "end", "either");
        }
        case WHILE -> {
          more(statement.expressions.get(0));
          more("do");
          statements(bodies.get(0), depth + 1);
          text(depth, "end", "while");
        }
        default -> {
          bindings(statement);
          if (chance(15)) more(chance(50) ? ";" : ",");
          more("do");
          statements(bodies.get(0), depth + 1);
          text(depth, "end", "with");
        }
      }
      semicolon(last);
    }

    void compoundInBraces(Statement statement, int depth, boolean last) {
      List<List<Statement>> bodies = statement.bodies;
      if (statement.kind != Kind.EITHER) more("(");
      if (statement.kind == Kind.WITH) bindings(statement); else if (statement.kind != Kind.EITHER) more(statement.expressions.get(0));
      if (statement.kind != Kind.EITHER) more(")");
      for (int i = 0; i < bodies.size(); i++) {
        if (i > 0) text(depth, statement.kind == Kind.IF ? "else" : "or");
        boolean closed = i == bodies.size() - 1;
        List<Statement> body = bodies.get(i);
        // Without braces, a nested `if` or `either` would take the `else` or `or` that follows.
        boolean bare = body.size() == 1 && (closed || !body.get(0).compound()) && chance(50);
        // Without them, a `call` would also take a jump that comes after the whole statement.
        if (bare && closed && !last && body.get(0).kind == Kind.CALL) bare = false;
        if (bare) {
          statement(body.get(0), depth + 1, closed ? last : true, false);
        } else {
          more("{");
          statements(body, depth + 1);
          text(depth, "}");
          semicolon(closed ? last : true);
        }
      }
    }

    // Layout

    StringBuilder out;
    int column;

    String file() {
      out = new StringBuilder();
      column = 0;
      String module = chance(90) ? "---- MODULE Gen ----\nEXTENDS Naturals, Sequences, TLC\n" : "Some text.\n-------- MODULE Gen --------\n";
      if (!fileOptions.isEmpty()) module += (chance(50) ? "(* PlusCal options (" + fileOptions + ") *)" : "\\* PlusCal options (" + fileOptions + ")") + "\n";
      write(module);
      boolean translated = chance(12);
      if (translated) write("\\* BEGIN TRANSLATION - the hash\nVARIABLES x, y\n\nInit == x = 1\n\\* END TRANSLATION\n");
      write(pick(new String[] {"(*\n", "(***\n", "(* ", "(*\n  Text \"with it's own; words.\n\n", "(**)\n(*\n(* first *)\n"}));
      if (chance(30)) pad(random.nextInt(20));
      int style = random.nextInt(4);
      int old = !translated && chance(8) ? 1 + random.nextInt(pieces.size() - 1) : 0;
      translated |= old > 0;
      for (int i = 0; i < pieces.size(); i++) {
        if (old > 0 && i == old) write("\n\\* BEGIN TRANSLATION\nVARIABLES x, y\n\n\\* END TRANSLATION\n");
        place(pieces.get(i), i == 0 ? null : pieces.get(i - 1), style);
      }
      write(chance(50) ? "\n*)\n" : " *)\n");
      if (!translated && chance(10)) write("\\* BEGIN TRANSLATION\nVARIABLES x, y\nInit == x = 1\n\\* END TRANSLATION\n");
      write("====\n");
      String result = out.toString();
      return chance(5) ? result.replace("\n", "\r\n") : result;
    }

    void write(String text) {
      out.append(text);
      int start = text.lastIndexOf('\n') + 1;
      if (start > 0) column = 0;
      for (int i = start; i < text.length(); i++) column = text.charAt(i) == '\t' ? column / 8 * 8 + 8 : column + 1;
    }

    void pad(int to) {
      while (column < to) write(tabs && column / 8 * 8 + 8 <= to && chance(70) ? "\t" : " ");
    }

    void place(Piece piece, Piece before, int style) {
      String first = piece.box.lines.get(0).strip();
      boolean newLine = piece.startsLine && (style < 2 || chance(style == 2 ? 50 : 10)) || chance(style == 3 ? 6 : 2);
      if (before != null) {
        String last = before.box.lines.get(before.box.lines.size() - 1);
        boolean tight = "();,{}".indexOf(last.charAt(last.length() - 1)) >= 0 || "();,{}".indexOf(first.charAt(0)) >= 0;
        if (chance(3)) write(pick(new String[] {" \\* a comment; \"x\n", " (* one (* two *) *) ", "\n(* a\n   \"b ; *)\n", " \\* end if (* x *)\n"}));
        if (newLine) {
          write(chance(6) ? "\n\n" : "\n");
          pad(style == 0 ? 2 * piece.depth : style == 1 ? 4 * piece.depth + 1 : random.nextInt(14));
        } else if (!tight || chance(first.equals(";") || first.equals(",") ? 10 : 60)) {
          write(tabs && chance(15) ? "\t" : chance(6) ? "   " : " ");
        }
      }
      int least = piece.box.lines.stream().mapToInt(line -> line.length() - line.stripLeading().length()).min().getAsInt();
      int own = piece.box.lines.get(0).length() - piece.box.lines.get(0).stripLeading().length();
      if (column < own - least) {
        write("\n");
        pad(own - least + random.nextInt(6));
      }
      int base = column - own;
      write(first);
      for (String line : piece.box.lines.subList(1, piece.box.lines.size())) {
        write("\n");
        pad(base + line.length() - line.stripLeading().length());
        write(line.stripLeading());
      }
    }
  }
}

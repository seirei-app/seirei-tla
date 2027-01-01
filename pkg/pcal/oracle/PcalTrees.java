import java.io.ByteArrayInputStream;
import java.io.ByteArrayOutputStream;
import java.io.IOException;
import java.io.InputStream;
import java.io.PrintStream;
import java.lang.reflect.InvocationTargetException;
import java.lang.reflect.Method;
import java.nio.charset.MalformedInputException;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.Collections;
import java.util.HashMap;
import java.util.HashSet;
import java.util.LinkedHashSet;
import java.util.List;
import java.util.Map;
import java.util.Random;
import java.util.Set;
import java.util.TreeMap;
import java.util.Vector;
import java.util.concurrent.ConcurrentHashMap;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;
import java.util.concurrent.Future;
import java.util.regex.Matcher;
import java.util.regex.Pattern;
import java.util.stream.Stream;
import pcal.AST;
import pcal.PCalLocation;
import pcal.ParseAlgorithm;
import pcal.PcalCharReader;
import pcal.PcalParams;
import pcal.PcalTLAGen;
import pcal.TLAExpr;
import pcal.TLAToken;
import pcal.TLAtoPCalMapping;
import pcal.exception.ParseAlgorithmException;
import tla2sany.parser.TLAplusParser;
import util.ToolIO;

/** Writes what the PlusCal translator makes of each file, for corpus_tests.blood to compare. */
public class PcalTrees {
  static final long SEED = 11;
  static final long TIMEOUT_MS = 60_000;

  static Path sources;
  static Path dumps;

  record Input(String set, Path path, List<String> arguments, String pair, String fault) {
    Input(String set, Path path) { this(set, path, List.of(), "-", "-"); }
  }

  /**
   * `dump OUT TLAPLUS_CHECKOUT EXAMPLES ALGORITHMS FIRST...` writes one dump for each file of every set.
   * It generates `ALGORITHMS` algorithms from each `FIRST` on. `files OUT FILE...` writes one dump for
   * each file.
   */
  public static void main(String[] args) throws Exception {
    Path out = Path.of(args[1]);
    sources = Files.createDirectories(out.resolve("sources"));
    dumps = Files.createDirectories(out.resolve("dumps"));
    List<Input> inputs = new ArrayList<>();
    if (args[0].equals("files")) {
      for (String file : Arrays.asList(args).subList(2, args.length)) {
        inputs.add(new Input("files", Path.of(file)));
      }
    } else {
      Path translator = Path.of(args[2]).resolve("tlatools/org.lamport.tlatools");
      collect(inputs, "examples", Path.of(args[3]));
      collect(inputs, "translator", translator.resolve("test-model/pcal"));
      structure(inputs, translator.resolve("test/pcal/parser/corpus/structure.txt"));
      cases(inputs);
      for (int i = 5; i < args.length; i++) generate(inputs, Integer.parseInt(args[i]), Integer.parseInt(args[4]));
    }

    ExecutorService pool = workers();
    List<Future<?>> running = new ArrayList<>();
    for (int i = 0; i < inputs.size(); i++) {
      Input input = inputs.get(i);
      Path dump = dumps.resolve("%05d.dump".formatted(i));
      running.add(pool.submit(() -> {
        Files.writeString(dump, dump(input));
        return null;
      }));
    }
    for (Future<?> each : running) each.get();
    System.err.println("wrote " + inputs.size() + " dumps");
  }

  /** At most half of the processors, because the computer is shared. */
  static ExecutorService workers() {
    int count = Math.max(1, Math.min(8, Runtime.getRuntime().availableProcessors() / 2));
    return Executors.newFixedThreadPool(count, task -> {
      Thread worker = new Thread(task);
      worker.setDaemon(true);
      return worker;
    });
  }

  static void collect(List<Input> inputs, String set, Path root) throws IOException {
    try (Stream<Path> walk = Files.walk(root)) {
      for (Path path : walk.filter(p -> p.toString().endsWith(".tla")).sorted().toList()) {
        String text = Files.readString(path);
        if (text.contains("--algorithm") || text.contains("--fair")) {
          inputs.add(new Input(set, path));
        }
      }
    }
  }

  /** The cases of a tree-sitter corpus file, which are separated by lines of `=` and `-` that end in `|||`. */
  static void structure(List<Input> inputs, Path corpus) throws IOException {
    String[] parts = Files.readString(corpus).split("(?m)^=+\\|\\|\\|$");
    for (int i = 2; i < parts.length; i += 2) {
      String source = parts[i].split("(?m)^-+\\|\\|\\|$")[0];
      Path path = Files.writeString(sources.resolve("structure-" + i / 2 + ".tla"), source);
      inputs.add(new Input("structure", path));
    }
  }

  /** Files that the generator does not make, each with its arguments. */
  static final String[][] CASES = {
      {"", ""},
      {"", "\n\n"},
      {"", "---- MODULE M ----\n\\* -algorithm A\n===="},
      {"", "---- MODULE M ----\n\\* --algorithm A\n(* { variable x = 1; { skip } } *)\n===="},
      {"", "\\* --algorithm A { variable x = 1;\n  { x := 2 } } *) rest"},
      {"", "x == \"--algorithm A { { skip } }\""},
      {"", "--fair process p"},
      {"", "--fair\n\n  algorithm A { { skip } }"},
      {"", "--fair is prose, --algorithm A { { skip } }"},
      {"", "--algorithm A { { skip } } \"open"},
      {"", "--algorithm A { { skip } } *) \"open"},
      {"", "--algorithm A { { skip } } \\* \"open"},
      {"", "--algorithm A { { skip } }\n \"a\\\" open"},
      {"", "--algorithm A { { skip } }\n \"a\\\\\" closed"},
      {"", "--algorithm A { { skip (* } }"},
      {"", "--algorithm A { { skip (* \" *) } }"},
      {"", "--algorithm A { { print \"(*\"; print \"\\\\* x\"; print \"*)\" } }"},
      {"", "--algorithm A { { print \"a\tb\"; print\t\"\t\" } }"},
      {"", "\t\t--algorithm\tA\t{\t{ await /\\ x\n\t\t\t\t/\\ y } }"},
      {"", "--algorithm A { { print 1; skip \f} }"},
      {"", "\ud835\udc99 --algorithm A { { skip } }"},
      {"", "\ud835\udc99\ud835\udc99\ud835\udc99 --algorithm Foo { { await /\\ x\n /\\ y } }"},
      {"", "\ud835\udc99\ud835\udc99\ud835\udc99 --algorithm\n A { { skip } }"},
      {"", "(* BEGIN TRANSLATION *)\n(* END TRANSLATION *)\n--algorithm A { { skip } }"},
      {"", "--algorithm A { { print 1 +\n\\* BEGIN TRANSLATION\njunk ( \" \n\n\\* END TRANSLATION\n  2; skip } }"},
      {"", "\\* BEGIN TRANSLATION\n--algorithm A { { skip } }\n\\* END TRANSLATION"},
      {"", "\\* BEGIN TRANSLATION\n--algorithm A { { skip } }"},
      {"", "\\* BEGIN TRANSLATION\n\\* BEGIN TRANSLATION\n\\* END TRANSLATION\n--algorithm A { { b: skip } }\n\\* END TRANSLATION"},
      {"", "\\* END TRANSLATION\n--algorithm A { { b: skip } }"},
      {"", "the TRANSLATION, BEGIN TRANSLATION\n--algorithm A { { b: skip } }"},
      {"", "\\* BEGIN\tTRANSLATION\nPlusCal options (sf)\n\\* ENDTRANSLATION\n--algorithm A { { b: skip } }"},
      {"", "PlusCal options (version 1.5) --algorithm A { fair { b: skip } }"},
      {"", "PlusCal options (version 1.5) --algorithm A { fair + { b: skip } }"},
      {"", "PlusCal options (version 1.5, sf) --fair algorithm A fair begin b: skip; end algorithm"},
      {"-version 1.5", "--algorithm A { variable x = 1; fair+ { b: skip } }"},
      {"-version 1.5", "--algorithm A { fair+ process (p = 1) { b: skip } }"},
      {"-version 1.5", "--algorithm A { fair fair { b: skip } }"},
      {"-version 1.499", "--algorithm A { fair { b: skip } }"},
      {"", "--algorithm A { fair { b: skip } }"},
      {"-version 1.12", "--algorithm A { { b: skip } }"},
      {"-version 1.904", "--algorithm A { { b: skip } }"},
      {"-version .", "--algorithm A { { b: skip } }"},
      {"-version 1.5.0", "--algorithm A { fair { b: skip } }"},
      {"-version 1.55555", "--algorithm A { { b: skip } }"},
      {"-sf", "--fair algorithm A { { b: skip } }"},
      {"-nof", "--fair algorithm A { { b: skip } }"},
      {"-wfNext", "--fair algorithm A { { b: skip } }"},
      {"-sf", "--fair algorithm A { process (p = 1) { b: skip } }"},
      {"-termination", "--algorithm A { { b: skip } }"},
      {"-termination", "PlusCal options (nof) --algorithm A { { b: skip } }"},
      {"", "PlusCal options (termination, wrong) --algorithm A { { b: skip } }"},
      {"-termination", "PlusCal options (wrong) --algorithm A { { b: skip } }"},
      {"-sf", "PlusCal options (wf) --algorithm A { { b: skip } }"},
      {"-sf", "PlusCal options (label wf -sf termination) --algorithm A { { b: skip } }"},
      {"-wf -sf", "--algorithm A { { b: skip } }"},
      {"-nof -termination", "--algorithm A { { b: skip } }"},
      {"wf", "--algorithm A { { b: skip } }"},
      {"-wrong", "--algorithm A { { b: skip } }"},
      {"-labelRoot", "--algorithm A { { b: skip } }"},
      {"-labelRoot 1a", "--algorithm A { { b: skip } }"},
      {"-lineWidth 59", "--algorithm A { { b: skip } }"},
      {"-lineWidth +99", "--algorithm A { { b: skip } }"},
      {"-lineWidth 2147483648", "--algorithm A { { b: skip } }"},
      {"-nocfg -noold -reportLabels -unixEOL -noDoneDisjunct -lineWidth 100 -labelRoot z_9 -version 1.8", "--algorithm A { { skip } }"},
      {"", "--algorithm A { procedure p() { a: call p(); b: call q(1); return } procedure q(x) { c: return } { d: call q(2); e: call p(); goto Done } }"},
      {"", "--algorithm A { macro m() { goto Done; } procedure p() { a: return } { d: skip } }"},
      {"", "--algorithm A { macro m() { goto x; } procedure Done() { a: return } { d: call Done(); goto d } }"},
      {"", "--algorithm A { procedure p() { a: return } { d: call p(); goto Done } }"},
      {"-label", "--algorithm A { macro m() { call q(1) } procedure p() { a: m(); return } procedure q(x) { c: return } process (r = 1) { d: m(); call p(); call p() } process (s = 2) { e: skip } }"},
      {"", "--algorithm A { procedure p() { a: return } { d: while (TRUE) skip; return } }"},
      {"", "--algorithm A { variable x; { d: x := 1 || x := 2 } }"},
      {"", "--algorithm A { { print f(\")\"); call p(\")\") } }"},
      {"", "--algorithm A { macro m(a) { a := a } { m(\")\") } }"},
      {"", "--algorithm A { { \"skip\" \";\" \"print\" 1 \"}\" }"},
  };

  static void cases(List<Input> inputs) throws IOException {
    for (int i = 0; i < CASES.length; i++) {
      Path path = Files.writeString(sources.resolve("case-%03d.tla".formatted(i)), CASES[i][1]);
      inputs.add(new Input("cases", path, CASES[i][0].isEmpty() ? List.of() : List.of(CASES[i][0].split(" ")), "-", "-"));
    }
    List<String> texts = new ArrayList<>();
    for (String token : Generator.ODD) {
      texts.add("{ variable x = 1; { a: print %s; await x } }".formatted(token));
      texts.add("{ variable x = 1; { a: x := f(%s, 1) } }".formatted(token));
    }
    for (String name : Generator.ODD_NAMES) {
      for (String form : new String[] {"{ variables %1$s = 1, x = 2; { a: x := 3 } }", "{ variable x = 1; macro %1$s(p) { x := p } { a: %1$s(2) } }",
          "{ variable x = 1; macro m(%1$s) { x := %1$s + 1 } { a: m(2) } }", "{ variable x = 1; macro m(%1$s) { %1$s := 1 } { a: m(x) } }",
          "{ variable x = 1; macro m(%1$s) { await x } { a: m(x) } }", "{ variable x = 1; { a: %1$s := 2 } }", "{ variable x = 1; { a: goto %1$s } }",
          "{ variable x = 1; { %1$s: x := 2 } }", "{ variable x = 1; procedure %1$s() { a: return } { b: call %1$s() } }",
          "{ variable x = 1; procedure p(%1$s) { a: return } { b: call p(1) } }", "{ variable x = 1; process (%1$s = 1) { a: x := 2 } }",
          "{ variable x = 1; { a: with (%1$s = 1) x := 2 } }"}) {
        texts.add(form.formatted(name));
      }
      texts.add("begin".equals(name) ? "begin skip; end algorithm" : "{ variable x = 1; { a: x := 2 } }");
    }
    for (int i = 0; i < texts.size(); i++) {
      boolean isName = i >= 2 * Generator.ODD.length && (i - 2 * Generator.ODD.length) % 13 == 12;
      String name = isName ? Generator.ODD_NAMES[(i - 2 * Generator.ODD.length) / 13] : "A";
      Path path = Files.writeString(sources.resolve("odd-%03d.tla".formatted(i)), "(* --algorithm " + name + " " + texts.get(i) + " *)\n");
      inputs.add(new Input("odd", path));
    }
    byte[][] malformed = {{(byte) 0xff}, {'-', '-', 'a', '\n', (byte) 0xc3}, {(byte) 0xed, (byte) 0xa0, (byte) 0x80}, {(byte) 0xef, (byte) 0xbb, (byte) 0xbf}};
    for (int i = 0; i < malformed.length; i++) {
      inputs.add(new Input("cases", Files.write(sources.resolve("bytes-" + i + ".tla"), malformed[i])));
    }
  }

  static void generate(List<Input> inputs, int first, int algorithms) throws IOException {
    for (int i = first; i < first + algorithms; i++) {
      Generator generator = new Generator(new Random(SEED * 1_000_003 + i));
      String[] texts = generator.pair();
      List<String> arguments = generator.arguments();
      for (int syntax = 0; syntax < 2; syntax++) {
        Path path = sources.resolve("generated-%05d-%s.tla".formatted(i, syntax == 0 ? "p" : "c"));
        Files.writeString(path, texts[syntax]);
        inputs.add(new Input("generated", path, arguments, generator.comparable ? String.valueOf(i) : "-", generator.fault));
      }
    }
  }

  static String dump(Input input) throws Exception {
    List<String> lines = null;
    try {
      lines = Files.readAllLines(input.path);
    } catch (MalformedInputException e) {
      // `trans.runMe` reports this before it starts.
    }
    String parsed = lines == null ? "refused: Error reading file\n\nplaces\n" : run("parse", lines, input.arguments);
    boolean judges = parsed.startsWith("accepted\n") && !parsed.split("\n", 3)[1].contains(Worker.BY_SPECIFICATION);
    return input.set + "\n" + input.path.toAbsolutePath() + "\n"
        + String.join(" ", input.arguments) + "\n" + input.pair + "\n" + input.fault + "\n"
        + (judges ? run("judge", lines, input.arguments) : "not run") + "\n" + parsed;
  }

  static String run(String method, List<String> lines, List<String> arguments) throws Exception {
    return isolated(method, new Class<?>[] {List.class, List.class}, lines, arguments);
  }

  static final Map<String, byte[]> CLASSES = new ConcurrentHashMap<>();

  /** Loads the translator and SANY again, because they keep their state in static fields. */
  static class Isolation extends ClassLoader {
    Isolation() { super(PcalTrees.class.getClassLoader()); }

    @Override protected Class<?> loadClass(String name, boolean resolve) throws ClassNotFoundException {
      synchronized (getClassLoadingLock(name)) {
        Class<?> loaded = findLoadedClass(name);
        if (loaded != null) return loaded;
        if (!name.matches("(pcal|util|tla2tex|tla2sany)\\..*|PcalTrees\\$Worker")) return super.loadClass(name, resolve);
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

  static String isolated(String method, Class<?>[] types, Object... arguments) throws Exception {
    Method run = new Isolation().loadClass("PcalTrees$Worker").getMethod(method, types);
    String[] result = {"crashed: no result within " + TIMEOUT_MS + " ms"};
    Throwable[] broken = {null};
    Thread thread = new Thread(null, () -> {
      try {
        result[0] = (String) run.invoke(null, arguments);
      } catch (InvocationTargetException e) {
        broken[0] = e.getCause();
      } catch (IllegalAccessException e) {
        broken[0] = e;
      }
    }, "translator", 64L << 20);
    thread.setDaemon(true);
    thread.start();
    thread.join(TIMEOUT_MS);
    if (broken[0] != null) throw new IllegalStateException("the oracle itself failed on " + arguments[0], broken[0]);
    return result[0];
  }

  /** Runs inside an `Isolation`, so every static field of the translator is new. */
  @SuppressWarnings("unchecked")
  public static class Worker {
    /** `trans.STATUS_OK`, which is not public. */
    static final int OK = 1;
    static final String BY_SPECIFICATION = "translation by a specification";

    static ByteArrayOutputStream log = new ByteArrayOutputStream();
    static Vector<String> lines;
    static StringBuilder out = new StringBuilder();
    static StringBuilder places = new StringBuilder();
    /** What the comparison has to know about an accepted file to allow that we refuse it. */
    static Set<String> rules = new LinkedHashSet<>();
    /** The lines of the old translation that are left out after the line `begin`. */
    static int begin = -1;
    static int removed;

    static boolean configure(List<String> arguments) throws Exception {
      ToolIO.out = new PrintStream(log, true, StandardCharsets.UTF_8);
      PcalParams.resetParams();
      String[] all = Stream.concat(arguments.stream(), Stream.of("Input.tla")).toArray(String[]::new);
      return hidden("parseAndProcessArguments", String[].class).invoke(null, (Object) all).equals(OK);
    }

    /** Whether the whole of `pcal.trans` accepts the file, and SANY then accepts the syntax of the result. */
    public static String judge(List<String> source, List<String> arguments) throws Exception {
      configure(arguments);
      Object result;
      try {
        result = hidden("performTranslation", List.class).invoke(null, source);
      } catch (InvocationTargetException e) {
        return crash(e.getCause());
      }
      if (result == null) return "refused: " + errors().get(errors().size() - 1);
      // The markers can be inside a comment, so this takes only what is between them.
      Method pair = hidden("findTokenPair", Vector.class, int.class, String.class, String.class);
      Vector<String> written = new Vector<>((List<String>) result);
      int from = (int) pair.invoke(null, written, 0, PcalParams.BeginXlation1, PcalParams.BeginXlation2);
      int to = (int) pair.invoke(null, written, from + 1, PcalParams.EndXlation1, PcalParams.EndXlation2);
      String translation = String.join("\n", written.subList(from + 1, to));
      byte[] module = ("---- MODULE Input ----\n" + translation + "\n====").getBytes(StandardCharsets.UTF_8);
      try {
        return new TLAplusParser(new ByteArrayInputStream(module), "UTF-8").parse() ? "valid" : "not TLA+";
      } catch (Error e) {
        return "not TLA+";
      }
    }

    static List<String> errors() {
      List<String> result = new ArrayList<>();
      for (String part : log.toString(StandardCharsets.UTF_8).split("Unrecoverable error:\\s*-- ")) {
        result.add(oneLine(part.split("\\.\\R\\R")[0]));
      }
      if (result.size() < 2) throw new IllegalStateException("a refusal without a message: " + log);
      return result.subList(1, result.size());
    }

    static String crash(Throwable cause) {
      String message = cause.getMessage() == null ? log.toString(StandardCharsets.UTF_8) : cause.getMessage();
      return "crashed: " + cause.getClass().getSimpleName() + ": " + oneLine(message);
    }

    static String oneLine(String text) { return text.strip().replaceAll("\\s*\\R\\s*", " / "); }

    /** The steps of `trans.performTranslation` up to its call of `getAlgorithm`. */
    public static String parse(List<String> source, List<String> arguments) throws Exception {
      if (!configure(arguments)) return result("refused arguments: " + errors().get(0), null);
      lines = untabbed(source);
      hidden("processInFileOptions", Vector.class).invoke(null, lines);
      boolean wrongOption = log.size() > 0;
      if (PcalParams.tlcTranslation()) rules.add(BY_SPECIFICATION);

      Method pair = hidden("findTokenPair", Vector.class, int.class, String.class, String.class);
      begin = (int) pair.invoke(null, lines, 0, PcalParams.BeginXlation1, PcalParams.BeginXlation2);
      int end = -1;
      if (begin >= 0) {
        end = (int) pair.invoke(null, lines, begin + 1, PcalParams.EndXlation1, PcalParams.EndXlation2);
        if (end < 0) return result("refused: No line containing END TRANSLATION / line " + (begin + 1), null);
        removed = end - begin - 1;
        lines.subList(begin + 1, end).clear();
      }

      Object start = hidden("findAlgorithmStart", List.class).invoke(null, lines);
      if (start == null) return result("no algorithm", null);
      int line = (int) field(start, "line");
      int column = (int) field(start, "columnAfterMarker");
      boolean fair = (boolean) field(start, "fair");
      TLAtoPCalMapping mapping = new TLAtoPCalMapping();
      mapping.algLine = line;
      mapping.algColumn = column;
      PcalParams.tlaPcalMapping = mapping;
      AST ast;
      try {
        ParseAlgorithm.uncomment(lines, line, column);
        ast = ParseAlgorithm.getAlgorithm(new PcalCharReader(lines, line, column, lines.size(), 0), fair);
      } catch (ParseAlgorithmException e) {
        String message = oneLine(e.getMessage());
        boolean labels = message.startsWith("Missing label");
        // The translator adds this place when it prints the message.
        if (e.getPosition() instanceof AST at) {
          String[] place = (at instanceof AST.With ? keyword(at.line, at.col) : at.line + ":" + at.col).split(":");
          message += " / at line " + place[0] + ", column " + place[1];
        }
        message = Pattern.compile("line (\\d+)").matcher(message)
            .replaceAll(found -> "line " + inFile(Integer.parseInt(found.group(1))));
        return result("refused: " + message, labels ? added() : null);
      } catch (Exception | Error e) {
        return result(crash(e), null);
      }
      algorithm(ast, fair);
      if (begin >= 0) line(0, "translation " + (begin + 1) + ":" + (end + 1));
      line(0, "gotos " + (ParseAlgorithm.gotoDoneUsed ? "done" : ParseAlgorithm.gotoUsed ? "labels" : "unused"));
      if (wrongOption) line(0, "warning options");
      if (log.toString(StandardCharsets.UTF_8).contains("specified for --fair algorithm")) line(0, "warning fairness");
      return result("accepted", out.toString());
    }

    /** The line in the file of a line that the translator counts. Both start at 1. */
    static int inFile(int line) { return begin >= 0 && line > begin + 1 ? line + removed : line; }

    static String result(String verdict, String tree) {
      return verdict + "\n" + String.join("; ", rules) + "\n" + (tree == null ? "" : tree) + "places\n" + places;
    }

    static final Set<String> labels = new HashSet<>();

    static void algorithm(AST ast, boolean fair) throws Exception {
      boolean many = ast instanceof AST.Multiprocess;
      AST.Uniprocess one = many ? null : (AST.Uniprocess) ast;
      AST.Multiprocess multi = many ? (AST.Multiprocess) ast : null;
      TLAExpr definitions = many ? multi.defs : one.defs;
      line(0, "algorithm " + (many ? multi.name : one.name));
      if (fair) line(0, "fair");
      line(0, "fairness " + (PcalParams.FairnessOption.isEmpty() ? "unset" : PcalParams.FairnessOption));
      line(0, "options" + (PcalParams.LabelFlag ? " label" : "") + (PcalParams.CheckTermination ? " termination" : "")
          + (PcalParams.NoDoneDisjunct ? " noDoneDisjunct" : "") + (PcalParams.ReportLabelsFlag ? " reportLabels" : "")
          + (PcalParams.Nocfg ? " nocfg" : "") + (PcalParams.NoOld ? " noold" : "") + " " + PcalParams.LabelRoot
          + " width " + PcalTLAGen.wrapColumn + " version " + PcalParams.inputVersionNumber);
      variables(0, "variable", many ? multi.decls : one.decls);
      if (definitions.tokens != null && !definitions.tokens.isEmpty()) line(0, "define " + expression(definitions));
      for (Object each : many ? multi.macros : one.macros) {
        AST.Macro macro = (AST.Macro) each;
        if (new HashSet<>(macro.params).size() < macro.params.size()) rules.add("repeated parameter");
      }
      // A macro can only call earlier ones, so this starts at the last one. It looks for a call behind the macro.
      List<String> rest = new ArrayList<>(lines);
      for (int i = (many ? multi.macros : one.macros).size() - 1; i >= 0; i--) {
        AST.Macro macro = (AST.Macro) (many ? multi.macros : one.macros).get(i);
        int first = macro.getOrigin().getBegin().getLine();
        int last = macro.getOrigin().getEnd().getLine();
        Pattern call = Pattern.compile("(?<!\\w)" + Pattern.quote(macro.name) + "\"?\\s*\\(");
        if (call.matcher(String.join("\n", rest.subList(last, rest.size()))).find()) continue;
        rules.add("uncalled macro " + inFile(first + 1) + " " + inFile(last + 1));
        for (int line = first; line < last; line++) rest.set(line, "");
      }
      Set<String> typed = new HashSet<>(ParseAlgorithm.allLabels.keySet());
      Set<Object> signed = new HashSet<>();
      Vector<?> procedures = many ? multi.prcds : one.prcds;
      for (Object each : procedures) {
        AST.Procedure procedure = (AST.Procedure) each;
        line(0, "procedure " + place(procedure) + " " + procedure.name);
        line(1, "calls " + String.join(" ", procedure.proceduresCalled));
        variables(1, "parameter", procedure.params);
        variables(1, "variable", procedure.decls);
        signed.clear();
        statements(1, procedure.body, signed);
        if (many || each != procedures.lastElement()) expectSigns(signed, procedure.plusLabels, procedure.minusLabels);
      }
      if (many) {
        for (Object each : multi.procs) {
          AST.Process process = (AST.Process) each;
          line(0, "process " + place(process) + " " + process.name + " " + AST.FairnessString[process.fairness]);
          line(1, "calls " + String.join(" ", process.proceduresCalled));
          line(1, binding(process.isEq, process.id));
          variables(1, "variable", process.decls);
          signed.clear();
          statements(1, process.body, signed);
          expectSigns(signed, process.plusLabels, process.minusLabels);
        }
      } else {
        line(0, "body");
        // The translator adds the labels of the main body to those of the last procedure.
        statements(1, one.body, signed);
        expectSigns(signed, ParseAlgorithm.plusLabels, ParseAlgorithm.minusLabels);
      }
      out.append(added());
      typed.removeAll(labels);
      if (!typed.isEmpty()) rules.add("lost label");
    }

    static String added() {
      StringBuilder result = new StringBuilder();
      for (int i = 0; i < ParseAlgorithm.addedLabels.size(); i++) {
        Matcher where = Pattern.compile("line (\\d+), column (\\d+)(?: of macro called at line (\\d+), column (\\d+))?")
            .matcher((String) ParseAlgorithm.addedLabelsLocs.get(i));
        if (!where.matches()) throw new IllegalStateException("an unknown location: " + ParseAlgorithm.addedLabelsLocs.get(i));
        result.append("added ").append(ParseAlgorithm.addedLabels.get(i)).append(" at ")
            .append(keywordInFile(Integer.parseInt(where.group(1)), Integer.parseInt(where.group(2))));
        if (where.group(3) != null) result.append(" in macro called at ").append(inFile(Integer.parseInt(where.group(3)))).append(':').append(where.group(4));
        result.append('\n');
      }
      return result.toString();
    }

    static String keywordInFile(int line, int column) {
      String[] place = keyword(line, column).split(":");
      return inFile(Integer.parseInt(place[0])) + ":" + place[1];
    }

    /** In the c-syntax, the translator puts a `with` at its parenthesis. */
    static String keyword(int line, int column) {
      String before = lines.get(line - 1);
      int at = before.offsetByCodePoints(0, column - 1);
      if (before.charAt(at) != '(') return line + ":" + column;
      before = before.substring(0, at).stripTrailing();
      while (before.isEmpty()) before = lines.get(--line - 1).stripTrailing();
      if (!before.endsWith("with")) throw new IllegalStateException("no `with` before " + line + ":" + column);
      return line + ":" + (before.codePointCount(0, before.length()) - 3);
    }

    static void variables(int depth, String kind, Vector<?> variables) {
      for (Object each : variables) {
        AST.VarDecl variable = each instanceof AST.PVarDecl ? null : (AST.VarDecl) each;
        AST.PVarDecl parameter = variable == null ? (AST.PVarDecl) each : null;
        TLAExpr value = variable == null ? parameter.val : variable.val;
        line(depth, kind + " " + place((AST) each) + " " + (variable == null ? parameter.var : variable.var));
        // Only an expression from the file has an origin. The default value has none.
        if (value.getOrigin() != null) line(depth + 1, binding(variable == null || variable.isEq, value));
      }
    }

    static String binding(boolean equal, TLAExpr value) { return (equal ? "= " : "in ") + expression(value); }

    /** Checks the signs that were read from the source with the names that the translator keeps. */
    static void expectSigns(Set<Object> signed, Vector<?> plus, Vector<?> minus) {
      Set<Object> expected = new HashSet<>();
      for (Object label : plus) expected.add(label + "+");
      for (Object label : minus) expected.add(label + "-");
      if (!signed.equals(expected)) throw new IllegalStateException("label signs " + signed + " but the translator has " + expected);
    }

    static void statements(int depth, Vector<?> statements, Set<Object> signed) {
      if (statements == null) return;
      for (Object each : statements) {
        if (each instanceof AST.LabeledStmt step) {
          String sign = ParseAlgorithm.addedLabels.contains(step.label) ? "" : sign(step);
          if (!sign.isEmpty()) signed.add(step.label + sign);
          labels.add(step.label);
          line(depth, "label " + step.label + sign);
          statements(depth, step.stmts, signed);
        } else {
          statement(depth, (AST) each, signed);
        }
      }
    }

    /** The translator keeps only the names of the labels that have a sign, so this reads the source. */
    static String sign(AST.LabeledStmt step) {
      PCalLocation begin = step.getOrigin().getBegin();
      int line = begin.getLine();
      String rest = codePoints(lines.get(line), begin.getColumn());
      // The label can be a string, and then the translator drops its quotes.
      String label = rest.startsWith("\"") ? "\"" + step.label + "\"" : step.label;
      if (!rest.startsWith(label)) throw new IllegalStateException("no label " + step.label + " at " + begin);
      rest = rest.substring(label.length()).strip();
      while (rest.isEmpty()) rest = lines.get(++line).strip();
      if (!rest.startsWith(":")) throw new IllegalStateException("no colon after label " + step.label);
      rest = rest.substring(1).strip();
      while (rest.isEmpty()) rest = lines.get(++line).strip();
      return rest.startsWith("+") ? "+" : rest.startsWith("-") ? "-" : "";
    }

    static String codePoints(String text, int from) { return text.substring(text.offsetByCodePoints(0, from)); }

    static void statement(int depth, AST node, Set<Object> signed) {
      if (node instanceof AST.Skip) {
        line(depth, "skip " + place(node));
      } else if (node instanceof AST.Return) {
        line(depth, "return " + place(node));
      } else if (node instanceof AST.Goto jump) {
        line(depth, "goto " + place(node) + " " + jump.to);
      } else if (node instanceof AST.When when) {
        line(depth, "await " + place(node) + " " + expression(when.exp));
      } else if (node instanceof AST.Assert check) {
        line(depth, "assert " + place(node) + " " + expression(check.exp));
      } else if (node instanceof AST.PrintS print) {
        line(depth, "print " + place(node) + " " + expression(print.exp));
      } else if (node instanceof AST.Assign assign) {
        line(depth, "assign " + place(node));
        for (Object each : assign.ass) {
          AST.SingleAssign single = (AST.SingleAssign) each;
          line(depth + 1, single.lhs.var);
          if (single.lhs.sub.tokens != null && !single.lhs.sub.tokens.isEmpty()) line(depth + 2, "sub " + expression(single.lhs.sub));
          line(depth + 2, "value " + expression(single.rhs));
        }
      } else if (node instanceof AST.If test) {
        line(depth, "if " + origin(node));
        line(depth + 1, "test " + expression(test.test));
        branch(depth, "then", signed, test.Then);
        branch(depth, "else", signed, test.Else);
      } else if (node instanceof AST.LabelIf test) {
        line(depth, "if " + origin(node));
        line(depth + 1, "test " + expression(test.test));
        branch(depth, "then", signed, test.unlabThen, test.labThen);
        branch(depth, "else", signed, test.unlabElse, test.labElse);
      } else if (node instanceof AST.Either either) {
        line(depth, "either " + origin(node));
        for (Object clause : either.ors) branch(depth, "or", signed, (Vector<?>) clause);
      } else if (node instanceof AST.LabelEither either) {
        line(depth, "either " + origin(node));
        for (Object clause : either.clauses) branch(depth, "or", signed, ((AST.Clause) clause).unlabOr, ((AST.Clause) clause).labOr);
      } else if (node instanceof AST.While loop) {
        line(depth, "while " + place(node));
        line(depth + 1, "test " + expression(loop.test));
        branch(depth, "do", signed, loop.unlabDo, loop.labDo);
      } else if (node instanceof AST.With with) {
        line(depth, "with " + origin(node) + " " + with.var);
        line(depth + 1, binding(with.isEq, with.exp));
        branch(depth, "do", signed, with.Do);
      } else if (node instanceof AST.Call call) {
        call(depth, node, call.to, call.args);
      } else if (node instanceof AST.CallReturn call) {
        call(depth, node, call.to, call.args);
        line(depth + 1, "then return");
      } else if (node instanceof AST.CallGoto call) {
        call(depth, node, call.to, call.args);
        line(depth + 1, "then goto " + call.after);
      } else {
        throw new IllegalStateException("an unknown statement: " + node.getClass());
      }
    }

    static void branch(int depth, String title, Set<Object> signed, Vector<?>... parts) {
      line(depth + 1, title);
      for (Vector<?> part : parts) statements(depth + 2, part, signed);
    }

    static void call(int depth, AST node, String procedure, Vector<?> arguments) {
      line(depth, "call " + place(node) + " " + procedure);
      for (Object argument : arguments) line(depth + 1, "argument " + expression((TLAExpr) argument));
    }

    static void line(int depth, String text) { out.append("  ".repeat(depth)).append(text).append('\n'); }

    static String place(AST node) {
      if (node.line <= 0) throw new IllegalStateException("no position in " + node.getClass());
      return inFile(node.line) + ":" + node.col;
    }

    /** `If` and `Either` lose their line and column, and each binding of a `with` has its own. */
    static String origin(AST node) {
      PCalLocation begin = node.getOrigin().getBegin();
      return inFile(begin.getLine() + 1) + ":" + (begin.getColumn() + 1);
    }

    static String expression(TLAExpr expression) {
      StringBuilder text = new StringBuilder();
      StringBuilder where = new StringBuilder();
      Vector<?> printed = expression.toStringVector();
      for (int row = 0; row < expression.tokens.size(); row++) {
        List<TLAToken> tokens = new ArrayList<>();
        for (Object token : (Vector<?>) expression.tokens.get(row)) tokens.add((TLAToken) token);
        int shift = expression.anchorTokens[row] == null ? 0 : expression.anchorTokens[row].column - expression.anchorTokCol[row];
        for (int i = 0; i < tokens.size(); i++) {
          TLAToken token = tokens.get(i);
          int column = token.column + shift;
          String image = token.type == TLAToken.STRING ? "\"" + token.string + "\"" : token.string;
          if (!codePoints((String) printed.get(row), column).startsWith(image)) {
            throw new IllegalStateException("row " + row + " prints as " + printed.get(row) + " without " + image + " at " + column);
          }
          text.append(' ').append(row).append(':').append(column).append(':').append(image);
          PCalLocation begin = token.source == null ? null : token.source.getBegin();
          where.append(' ').append(begin == null ? "-" : inFile(begin.getLine() + 1) + ":" + (begin.getColumn() + 1));
        }
      }
      places.append(where.substring(1)).append('\n');
      return text.substring(1);
    }

    static Vector<String> untabbed(List<String> source) throws Exception {
      return (Vector<String>) hidden("removeTabs", List.class).invoke(null, source);
    }

    static Method hidden(String name, Class<?>... parameters) throws Exception {
      // The class is not public.
      Method method = Worker.class.getClassLoader().loadClass("pcal.trans").getDeclaredMethod(name, parameters);
      method.setAccessible(true);
      return method;
    }

    static Object field(Object owner, String name) throws Exception {
      var field = owner.getClass().getDeclaredField(name);
      field.setAccessible(true);
      return field.get(owner);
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
    /** Prints a second label, which only the c-syntax has room for. */
    boolean twice;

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
    static final String[] FAULTS = {"label in with", "while in with", "statement after jump in with", "second assignment in with",
        "label in macro", "undefined macro", "wrong argument count", "return in the main body", "reserved label", "either without or",
        "repeated macro", "repeated parameter", "assignment to an expression", "unclosed bracket", "extra bracket", "unfinished quantifier",
        "empty then", "empty body", "empty macro", "two labels", "bad option", "drop semicolon", "drop token", "repeat token",
        "insert token", "swap tokens", "cut", "text after the algorithm", "text after the algorithm", "odd token", "odd token", "odd token",
        "odd name", "odd name", "fair in a uniprocess algorithm", "no end of the translation"};
    static final Set<String> ONE_SYNTAX = Set.of("empty then", "empty body", "empty macro", "two labels", "drop semicolon", "drop token",
        "repeat token", "insert token", "swap tokens", "cut");
    /** Tokens that TLA+ or the translator does not have, or that the two split in different ways. */
    static final String[] ODD = {"\\hFF", "\\h12", "\\bFF", "S \\T", "S \\1", "\\inx", "x \\in_y", "\\b12", "\\oFF", "\\o17", "\\o9", "s \\o9", "\\h1F", "\\B101", "1_", "_1", "__", "x---y", "x -- -y", "x === y",
        "lab:: x = 1", "a \u2237 b", "a \\cong b", "a \u2245 b", "a \\mod b", "x ? y", "x ?? y", "\u00e9", "\"\u00e9\"", "\"a\tb\"", "\u2115", "x\f+\f1", "\"a\fb\"",
        "x<1>y", "1.5.2", "1.5a", "1.5_", "[]ASSUME", "[x]_y", "\"a\\qb\"", "x $$ y", "x & y", "f(\")\")", "\"end\"", "x<-y", "x-->y", "\ud835\udc99", "a \\/b", "1a", "_a", "x'",
        "WF_x(y)", "x (+) y", "x (\\X) y", "x ::= y", "x.end", "\\A i \\in S: l:: i", "x := 1", "]_", "`x`", "x\u00a0+ 1", "-.x", "x^#", "\u2194"};
    static final String[] ODD_NAMES = {"end", "skip", "if", "fair", "algorithm", "1", "007", "LAMBDA", "SUBSET", "TRUE", "\"x\"", "\"a b\"", "\"1\"", "\"\"", "_", "1a", "_a", "\u2115", "+", "pc",
        "WF_a", "\\b1", "begin", "macro"};
    static final String[] WORDS = {";", ",", "end", "begin", "do", "then", "else", "or", "with", "if", "process", "variable", ":=", "||", "(", ")",
        "{", "}", "[", "]", "<<", ">>", ":", "+", "\\in", "=", "x", "call", "return", "goto", "macro", "define", "\"s\"", "1", "\\A", "skip", "while",
        "fair", "either", "when", "elsif", "algorithm", "procedure", "."};

    static final String[] VERSIONS = {"1.0", "1.1", "1.2", "1.4", "1.499", "1.5", "1.11", "1.12", "1.9", "1.903", "0"};

    Random random;
    final long fileSeed;
    final String fault;
    final boolean comparable;
    /** Puts characters of two UTF-16 units before the marker, which make the translator skip what follows it. */
    final boolean wide;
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
    String algorithmName = "Gen";
    /** Before the body of an algorithm without processes, which only version 1.5 allows. */
    String bodyFairness = "";
    String version = "";
    int names;

    Generator(Random random) {
      this.random = random;
      fileSeed = random.nextLong();
      fault = random.nextInt(100) < 38 ? pick(FAULTS) : "-";
      wide = chance(3);
      comparable = !wide && !ONE_SYNTAX.contains(fault);
      labelRate = pick(new Double[] {0.0, 0.0, 0.4, 0.8, 1.0, 1.0, 1.0});
      tabs = chance(20);
      wild = chance(30);
      algorithm();
      damage();
    }

    <T> T pick(T[] from) { return from[random.nextInt(from.length)]; }

    <T> T pick(List<T> from) { return from.get(random.nextInt(from.size())); }

    boolean chance(int percent) { return random.nextInt(100) < percent; }

    List<String> arguments() {
      List<String> result = new ArrayList<>();
      if (chance(50)) result.add("-label");
      if (chance(20)) result.add(pick(new String[] {"-wf", "-sf", "-wfNext", "-nof"}));
      if (chance(10)) result.addAll(List.of("-labelRoot", pick(new String[] {"step", "L", "a_"})));
      if (chance(30)) result.add(pick(new String[] {"-termination", "-noDoneDisjunct", "-reportLabels", "-nocfg", "-noold", "-unixEOL"}));
      if (chance(6)) result.addAll(List.of("-version", pick(VERSIONS)));
      if (chance(6)) result.addAll(List.of("-lineWidth", String.valueOf(60 + random.nextInt(60))));
      if (!version.isEmpty() && fileOptions.isEmpty()) result.addAll(List.of("-version", version));
      if (chance(2)) result.add(pick(new String[] {"-wf", "-sf", "label", "-wrong", "-version", "-lineWidth", "-labelRoot", "-version 9.9"}));
      return result;
    }

    // Algorithms

    void algorithm() {
      fairAlgorithm = chance(20);
      if (chance(12)) {
        List<String> options = new ArrayList<>(List.of("label", "labelRoot at", "termination", "noDoneDisjunct", "-nocfg", "-noold", "-lineWidth 70",
            "version 1.6", "version 1.8", "-label", "-termination", "version " + pick(VERSIONS), "version " + pick(VERSIONS)));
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
      int count = chance(45) ? 1 + random.nextInt(2) : 0;
      for (int i = 0; i < count; i++) {
        Unit procedure = new Unit("Proc" + i);
        for (int left = random.nextInt(3); left > 0; left--) procedure.parameters.add(declaration(fresh("arg"), globals, false));
        for (int left = random.nextInt(3); left > 0; left--) procedure.variables.add(declaration(fresh("local"), globals, false));
        procedures.add(procedure);
      }
      for (Unit procedure : procedures) {
        Scope scope = scope(procedure);
        scope.procedure = true;
        procedure.body = body(scope, 1 + random.nextInt(4));
        if (chance(85)) procedure.body.add(labelled(scope, new Statement(Kind.RETURN)));
        finish(scope);
      }
      if (chance(50)) {
        Scope scope = scope(new Unit(""));
        main = body(scope, 1 + random.nextInt(6));
        finish(scope);
        return;
      }
      for (int left = 1 + random.nextInt(2); left > 0; left--) {
        Unit process = new Unit(fresh("Proc_"));
        boolean equal = chance(40);
        process.identifier = new Declaration("", equal, equal ? new Box(chance(50) ? "\"id\"" : "7") : chance(70) ? new Box("1..3") : expression(globals, 1));
        process.fairness = pick(new String[] {"", "", "fair", "fair+", "fair +"});
        for (int n = random.nextInt(3); n > 0; n--) process.variables.add(declaration(fresh("mine"), globals, true));
        Scope scope = scope(process);
        scope.readable.add("self");
        process.body = body(scope, 1 + random.nextInt(5));
        finish(scope);
        processes.add(process);
      }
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

    String fresh(String root) { return root + ++names; }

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
      return macro;
    }

    // Statements

    List<Statement> body(Scope scope, int size) {
      List<Statement> result = new ArrayList<>();
      for (int i = 0; i < size; i++) result.add(statement(scope, 0));
      return result;
    }

    Statement labelled(Scope scope, Statement statement) {
      if (scope.with || scope.macro != null || random.nextDouble() >= labelRate) return statement;
      // The names that the translator would give, so that it has to skip some numbers.
      String name = chance(6) ? pick(new String[] {"Lbl_", "step", "L", "at"}) + (1 + random.nextInt(5)) : fresh("a");
      if (scope.labels.contains(name) || every.contains(name)) return statement;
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
      boolean jump = !scope.with || scope.tail || chance(1);
      int roll = random.nextInt(100);
      if (depth >= 4) roll = 30 + roll * 7 / 10;
      if (roll < 10) return labelled(scope, test(scope, depth));
      if (roll < 17) {
        Statement either = labelled(scope, new Statement(Kind.EITHER));
        for (int left = 2 + random.nextInt(2); left > 0; left--) either.bodies.add(branch(scope, depth));
        return either;
      }
      if (roll < 22 && !scope.with && (scope.macro == null || chance(20))) {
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
    boolean careful(Scope scope) { return scope.with || scope.macro != null; }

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
      if (roll < 50 && !readable.isEmpty()) return new Box(pick(readable));
      String name = pick(readable, "x");
      if (roll < 64) return new Box(pick(new String[] {"0", "1", "42", "1.5", "\\b101", "007"}));
      if (roll < 72) return new Box(pick(new String[] {"\"a\"", "\"\"", "\"end; x\"", "\"(* s *)\"", "\"\\\"q\\\"\"", "\"p\"", "\"a \\\\* b\"", tabs ? "\"a\tb\"" : "\"a  b\"", "\")\""}));
      if (roll < 78) return new Box(pick(new String[] {"TRUE", "FALSE", "Limit", "{}", "<<>>"}));
      if (roll < 86) return new Box(name + "[" + (chance(50) ? "1" : pick(readable, "y")) + "]");
      if (roll < 93) return new Box(name + "." + pick(new String[] {"f", "p", "end", "i", "aLongParameter"}));
      if (roll < 95) return new Box("-" + name);
      if (roll < 97) return new Box("~ " + name);
      return new Box(name + "'");
    }

    // Faults

    List<List<Statement>> lists(boolean inWith) {
      List<List<Statement>> result = new ArrayList<>();
      List<List<Statement>> roots = new ArrayList<>();
      if (processes.isEmpty()) roots.add(main);
      for (Unit each : processes) roots.add(each.body);
      for (Unit each : procedures) roots.add(each.body);
      for (List<Statement> root : roots) lists(root, false, inWith, result);
      return result;
    }

    void lists(List<Statement> list, boolean with, boolean wanted, List<List<Statement>> result) {
      if (with == wanted) result.add(list);
      for (Statement each : list) {
        for (List<Statement> body : each.bodies) {
          if (!each.elsif || body != each.bodies.get(1)) lists(body, with || each.kind == Kind.WITH, wanted, result);
        }
      }
    }

    List<Statement> anywhere() { return pick(lists(false)); }

    List<Statement> inWith() {
      List<List<Statement>> found = lists(true);
      if (!found.isEmpty()) return pick(found);
      Statement with = new Statement(Kind.WITH);
      with.names.add("w0");
      with.equal.add(true);
      with.expressions.add(new Box("1"));
      with.bodies.add(new ArrayList<>(List.of(assign("x"))));
      List<Statement> list = anywhere();
      list.add(random.nextInt(list.size() + 1), with);
      return with.bodies.get(0);
    }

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

    Unit someMacro() {
      if (macros.isEmpty()) {
        Unit macro = new Unit("Mac0");
        macro.parameters.add(new Declaration("p", true, null));
        macro.targets.add(true);
        macro.body.add(assign("p"));
        macros.add(macro);
      }
      return pick(macros);
    }

    void damage() {
      switch (fault) {
        case "label in with" -> pick(inWith()).label = "inside";
        case "while in with" -> {
          Statement loop = one(Kind.WHILE, new Box("TRUE"));
          loop.bodies.add(new ArrayList<>(List.of(new Statement(Kind.SKIP))));
          insert(inWith(), loop);
        }
        case "statement after jump in with" -> {
          List<Statement> list = inWith();
          list.add(random.nextInt(list.size()), jump());
        }
        case "second assignment in with" -> {
          List<Statement> list = inWith();
          list.add(0, assign("y"));
          list.add(1 + random.nextInt(list.size()), assign("y"));
        }
        case "label in macro" -> pick(someMacro().body).label = "inside";
        case "undefined macro" -> {
          Statement call = macroCall(scope(new Unit("")), someMacro());
          call.names.set(0, "Missing");
          insert(anywhere(), call);
        }
        case "wrong argument count" -> {
          Statement call = macroCall(scope(new Unit("")), someMacro());
          if (call.expressions.isEmpty() || chance(50)) call.expressions.add(new Box("1")); else call.expressions.remove(0);
          insert(anywhere(), call);
        }
        case "return in the main body" -> insert(processes.isEmpty() ? main : processes.get(0).body, new Statement(Kind.RETURN));
        case "reserved label" -> pick(anywhere()).label = chance(50) ? "Done" : "Error";
        case "either without or" -> {
          Statement either = new Statement(Kind.EITHER);
          either.bodies.add(new ArrayList<>(List.of(new Statement(Kind.SKIP))));
          insert(anywhere(), either);
        }
        case "repeated macro" -> {
          Unit again = new Unit(someMacro().name);
          again.body.add(new Statement(Kind.SKIP));
          macros.add(again);
        }
        case "repeated parameter" -> {
          Unit macro = someMacro();
          macro.parameters.add(new Declaration("twin", true, null));
          macro.parameters.add(new Declaration("twin", true, null));
          macro.targets.addAll(List.of(false, false));
          macro.body.add(one(Kind.PRINT, new Box("twin")));
          Statement call = macroCall(scope(new Unit("")), macro);
          insert(anywhere(), call);
        }
        case "assignment to an expression" -> {
          Unit macro = new Unit("MacT");
          macro.parameters.add(new Declaration("p", true, null));
          macro.body.add(assign("p"));
          macros.add(macro);
          Statement call = one(Kind.MACRO, new Box(pick(new String[] {"1", "(x)", "\"x\"", "{x}", "TRUE"})));
          call.names.add("MacT");
          insert(anywhere(), call);
        }
        case "unclosed bracket" -> insert(anywhere(), one(Kind.PRINT, new Box(pick(new String[] {"(x", "x[1", "{1, 2", "<<1", "f(x, [y]"}))));
        case "extra bracket" -> insert(anywhere(), one(Kind.PRINT, new Box(pick(new String[] {"x]", "1>>", "x + 1]"}))));
        case "unfinished quantifier" -> insert(anywhere(), one(Kind.AWAIT, new Box(pick(new String[] {"\\A i \\in S", "\\E i \\in S, j \\in T"}))));
        case "empty then", "empty body" -> {
          Statement test = one(Kind.IF, new Box("x = 1"));
          test.bodies.add(new ArrayList<>());
          if (fault.equals("empty then")) {
            test.bodies.add(new ArrayList<>(List.of(assign("y"))));
          } else if (chance(75)) {
            test = one(chance(50) ? Kind.WHILE : Kind.WITH, new Box("TRUE"));
            test.names.add("w0");
            test.equal.add(true);
            test.bodies.add(new ArrayList<>());
          }
          insert(anywhere(), test);
        }
        case "empty macro" -> {
          macros.add(new Unit("MacE"));
          Statement call = new Statement(Kind.MACRO);
          call.names.add("MacE");
          if (chance(25)) call.label = "gone";
          if (chance(60)) {
            insert(anywhere(), call);
          } else {
            Statement around = one(pick(new Kind[] {Kind.WHILE, Kind.IF, Kind.WITH}), new Box("TRUE"));
            around.names.add("w0");
            around.equal.add(true);
            around.bodies.add(new ArrayList<>(List.of(chance(50) ? call : new Statement(Kind.SKIP))));
            if (around.kind == Kind.IF) around.bodies.add(new ArrayList<>(List.of(call)));
            insert(anywhere(), around);
          }
        }
        case "two labels" -> {
          Statement statement = pick(anywhere());
          statement.label = "outer";
          statement.twice = true;
        }
        case "odd token" -> insert(anywhere(), one(pick(new Kind[] {Kind.PRINT, Kind.AWAIT}), new Box(pick(ODD))));
        case "odd name" -> {
          String name = pick(ODD_NAMES);
          switch (random.nextInt(8)) {
            case 0 -> algorithmName = name;
            case 1 -> variables.add(random.nextInt(variables.size() + 1), new Declaration(name, true, new Box("1")));
            case 2, 3 -> {
              Unit macro = new Unit(chance(50) ? name : "MacO");
              macro.parameters.add(new Declaration(macro.name.equals("MacO") || chance(30) ? name : "p", true, null));
              macro.body.add(assign(chance(50) ? macro.parameters.get(0).name : "x"));
              macro.body.add(one(Kind.PRINT, new Box(macro.parameters.get(0).name)));
              macros.add(macro);
              Statement call = one(Kind.MACRO, new Box("y"));
              call.names.add(macro.name);
              insert(anywhere(), call);
            }
            case 4 -> {
              Statement jump = jump();
              jump.names.set(0, pick(new String[] {"\"Done\"", "\"a1\"", "Done", name}));
              insert(anywhere(), jump);
            }
            case 5 -> insert(anywhere(), assign(name));
            case 6 -> pick(anywhere()).label = name;
            default -> procedures.add(new Unit(name));
          }
          if (!procedures.isEmpty() && procedures.get(procedures.size() - 1).body.isEmpty()) {
            procedures.get(procedures.size() - 1).body.add(new Statement(Kind.RETURN));
          }
        }
        case "fair in a uniprocess algorithm" -> {
          bodyFairness = pick(new String[] {"fair", "fair+", "fair +"});
          version = pick(new String[] {"1.5", "1.5", "1.50", "1.4", "1.6", "1.5.0", ""});
        }
        case "bad option" -> fileOptions = pick(new String[] {"wrong", "nocfg", "wf, sf", "-lineWidth 10", "labelRoot", "labelRoot 1a", "version 1.4", "version 9.9",
            "version", "spec Other", "reportLabels", "-reportLabels", "-myspec Other",
            "label, wrong, sf", "termination wrong", "sf, version, label", "-debug", "-unixEOL", "-spec", "wrong, spec Other", "labelRoot b-", "-lineWidth +70, sf", "-lineWidth",
            "version 1.9999", "version 1..8", "version .", "version 1.9.0", "--label", "(label)", "label) sf ("});
        default -> {}
      }
    }

    // Printing

    boolean braces;
    List<Piece> pieces;

    String[] pair() { return new String[] {print(false), print(true)}; }

    String print(boolean inBraces) {
      braces = inBraces;
      pieces = new ArrayList<>();
      algorithmText();
      int at = pieces.size() < 4 ? 0 : 1 + random.nextInt(pieces.size() - 1);
      switch (fault) {
        case "drop semicolon" -> {
          List<Integer> found = new ArrayList<>();
          for (int i = 0; i < pieces.size(); i++) if (pieces.get(i).box.lines.get(0).equals(";")) found.add(i);
          if (!found.isEmpty()) pieces.remove((int) pick(found));
        }
        case "drop token" -> pieces.remove(at);
        case "repeat token" -> pieces.add(at, pieces.get(at));
        case "insert token" -> pieces.add(at, new Piece(new Box(pick(WORDS)), false, 0));
        case "swap tokens" -> Collections.swap(pieces, at, Math.max(1, at - 1));
        case "cut" -> pieces.subList(at, pieces.size()).clear();
        default -> {}
      }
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
      more(algorithmName);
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
        if (!bodyFairness.isEmpty()) text(0, bodyFairness);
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
      statements(unit.body, 1);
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
          boolean outside = first.label != null && !first.twice && chance(50);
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
      if (statement.twice && braces) {
        more("{", "inner", ":");
        plain(statement, depth, true);
        text(depth, "}");
        semicolon(last);
        return;
      }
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
          statements(bodies.get(0), depth + 1);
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
        boolean bare = body.size() == 1 && !body.get(0).twice && (closed || !body.get(0).compound()) && chance(50);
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
      // What is around the algorithm is the same for both syntaxes.
      Random own = random;
      random = new Random(fileSeed);
      String module = chance(90) ? "---- MODULE Gen ----\nEXTENDS Naturals, Sequences, TLC\n" : "Some text.\n-------- MODULE Gen --------\n";
      if (!fileOptions.isEmpty()) {
        module += pick(new String[] {"(* PlusCal options (%s) *)", "\\* PlusCal options (%s)", "\\* PlusCal options (%s)", "(* PlusCal\n options\t( %s\n) *)", "PlusCal options(%s)PlusCal options (sf)",
            "The PlusCal algorithm has options. PlusCal options (%s)"}).formatted(fileOptions) + "\n";
      } else if (chance(8)) {
        module += pick(new String[] {"The PlusCal options are below. PlusCal options (sf)", "(PlusCal options (sf))", "PlusCal options", "PlusCal options (label", "PlusCal options1 (sf)", "PlusCal options\u00e9 (sf)",
            "PlusCal options\u2014(sf)", "PlusCal2 options (sf)", "PlusCal_ options (sf)", "PlusCal_options (sf)", "PlusCal options ()", "PlusCal, options (sf)", "NotPlusCal options (sf)",
            "PlusCal PlusCal options (sf)"}) + "\n";
      }
      String translation = pick(new String[] {"\\* BEGIN TRANSLATION\nVARIABLES x, y\nInit == x = 1\n\\* END TRANSLATION\n", "\\* BEGIN TRANSLATION\n\\* END TRANSLATION\n",
          "(* BEGIN \t TRANSLATION *) --algorithm\nx == \"open\n(* PlusCal options (sf) --fair *)\n\\* ENDTRANSLATION (chksum(pcal) = \"1\")\n",
          "\\* BEGIN TRANSLATION and TRANSLATION\na\nb\nc\n  \\* END TRANSLATION\n"}).replace("*) --algorithm", chance(20) ? "*) --algorithm" : "*)");
      if (fault.equals("no end of the translation")) {
        translation = pick(new String[] {"\\* BEGIN TRANSLATION\nx == 1\n", "\\* BEGIN THE TRANSLATION\n", "\\* END TRANSLATION\n\\* BEGIN TRANSLATION\n", "\\* TRANSLATION BEGIN TRANSLATION\n", "\t BEGIN TRANSLATION"});
      }
      int translationPlace = fault.equals("no end of the translation") || chance(18) ? random.nextInt(8) : 8;
      if (translationPlace < 3) module += translation;
      if (chance(8)) module += pick(new String[] {"s == \"open\n", "s == 1 \u00bf 2 `\n", "s == \"a\\q\"\n", "x == (* never closed\n", "a--b --fai r --algorith m\n"});
      write(module);
      write(chance(4) ? "\\* " : pick(new String[] {"(*\n", "(***\n", "(* ", "(*\n  Text \"with it's own; words.\n\n", "(**)\n(*\n(* first *)\n", "(* \u00e9\u2014 "}));
      if (chance(30)) pad(random.nextInt(20));
      if (wide) write(pick(new String[] {"\ud835\udc99 ", "\ud835\udc99\ud835\udc99 "}));
      if (chance(4)) write(pick(new String[] {"text -----", "--fair is not here "}));
      random = own;
      int style = random.nextInt(4);
      int inside = translationPlace == 3 ? 1 + random.nextInt(Math.max(1, pieces.size() - 1)) : -1;
      for (int i = 0; i < pieces.size(); i++) {
        if (i == inside) write("\n" + translation.replace(" --algorithm", ""));
        place(pieces.get(i), i == 0 ? null : pieces.get(i - 1), style);
      }
      if (fault.equals("text after the algorithm")) {
        write(pick(new String[] {" This isn't PlusCal: \"open", "\n ? \\q `text`", "\n end algorithm --algorithm Other begin skip", "\n #### \"a\\q\"", "\n\\",
            " \"closed\" \u00e9 \ud835\udc99", " (* a \"quote in a comment *)", " \\* a \"quote behind this"}));
      }
      write(chance(50) ? "\n*)\n" : " *)\n");
      if (translationPlace > 3 && translationPlace < 8) write(translation);
      write("====\n");
      if (chance(5)) write("(* --algorithm Later begin skip; end algorithm *)\n");
      String result = out.toString();
      return chance(5) ? result.replace("\n", "\r\n") : chance(3) ? result.replace("\n", "\r") : result;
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
        if (chance(3)) write(pick(new String[] {" \\* a comment; \"x\n", " (* one (* two *) *) ", "\n(* a\n   \"b ; *)\n", " \\* end if (* x *)\n",
            " (* \u00e9 \ud835\udc99\t*) "}));
        if (random.nextInt(10_000) == 0) write(" \\* \ud835\udc99 *) \"\n");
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

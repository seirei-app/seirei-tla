import java.io.BufferedOutputStream;
import java.io.IOException;
import java.io.OutputStream;
import java.lang.reflect.Field;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.StandardCopyOption;
import java.util.ArrayList;
import java.util.Comparator;
import java.util.HashSet;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.TreeMap;
import java.util.TreeSet;
import java.util.stream.Collectors;
import java.util.stream.Stream;
import tla2sany.drivers.SANY;
import tla2sany.drivers.SemanticException;
import tla2sany.modanalyzer.ParseUnit;
import tla2sany.modanalyzer.SpecObj;
import tla2sany.output.SanyOutput;
import tla2sany.output.SilentSanyOutput;
import tla2sany.parser.ParseException;
import tla2sany.parser.TLAplusParserTokenManager;
import tla2sany.semantic.ErrorCode;
import tla2sany.semantic.Errors;
import tla2sany.semantic.Errors.ErrorDetails;
import tla2sany.semantic.ModuleNode;
import tla2sany.st.Location;
import tla2sany.st.SyntaxTreeConstants;
import tla2sany.st.TreeNode;
import util.SimpleFilenameToStream;
import util.ToolIO;

/** Runs SANY on many root modules and writes its verdicts, the references it resolved, and its levels. */
public class SanyResolve {
  record Case(String name, Path root, List<Path> libraries) {}

  record Verdict(String codes, String body) {}

  public static void main(String[] args) throws Exception {
    Path out = Path.of(args[1]).toAbsolutePath();
    if (args[0].equals("mutants")) {
      SanyMutants.write(out, args);
      return;
    }
    Path source = Path.of(args[2]).toRealPath();
    List<Path> libraries = new ArrayList<>();
    for (int i = 3; i < args.length; i++) libraries.add(Path.of(args[i]).toRealPath());
    switch (args[0]) {
      case "examples" -> write(out, modulesBelow(source, libraries));
      case "corpus" -> write(out, corpus(source));
      case "quirks" -> write(out, quirks(source));
      default -> throw new IllegalArgumentException(args[0]);
    }
  }

  static List<Case> modulesBelow(Path folder, List<Path> libraries) throws IOException {
    List<Case> cases = new ArrayList<>();
    try (Stream<Path> walk = Files.walk(folder)) {
      for (Path path : walk.filter(SanyResolve::isModule).sorted().toList()) {
        List<Path> search = new ArrayList<>(List.of(path.getParent()));
        search.addAll(libraries);
        cases.add(new Case(folder.relativize(path).toString(), path, search));
      }
    }
    return cases;
  }

  private static List<Case> corpus(Path folder) throws IOException {
    List<Case> cases = new ArrayList<>();
    for (String part : List.of("corpus", "error_corpus")) {
      for (Case module : modulesBelow(folder.resolve(part), List.of())) {
        cases.add(new Case(part + "/" + module.name(), module.root(), module.libraries()));
      }
    }
    return cases;
  }

  /** A case is a file, or each `Root*.tla` of a folder, which can have a library in `lib`. */
  private static List<Case> quirks(Path folder) throws IOException {
    List<Case> cases = new ArrayList<>();
    for (Case module : modulesBelow(folder, List.of())) {
      Path home = module.root().getParent();
      if (home.equals(folder)) {
        cases.add(module);
      } else if (module.root().getFileName().toString().startsWith("Root")) {
        Path library = home.resolve("lib");
        cases.add(Files.isDirectory(library)
            ? new Case(module.name(), module.root(), List.of(home, library)) : module);
      }
    }
    return cases;
  }

  private static boolean isModule(Path path) {
    return path.toString().endsWith(".tla") && Files.isRegularFile(path);
  }

  static Verdict judge(Case test) throws Exception {
    forgetOpenComments();
    ToolIO.setUserDir(test.libraries().get(0).toString());
    Resolver resolver = new Resolver(test.libraries());
    try {
      return judge(new SpecObj(test.root().toString(), resolver), resolver);
    } finally {
      resolver.deleteCopies();
    }
  }

  private static Verdict judge(SpecObj spec, Resolver resolver) {
    SanyOutput silent = new SilentSanyOutput();
    try {
      SANY.frontEndInitialize();
      SANY.frontEndParse(spec, silent, false);
    } catch (ParseException e) {
      return refused(spec, spec.parseErrors, spec.parseErrors.isSuccess());
    } catch (RuntimeException | StackOverflowError e) {
      return refused(spec, spec.parseErrors, true);
    }
    try {
      SANY.frontEndSemanticAnalysis(spec, silent, true);
    } catch (SemanticException e) {
      return refused(spec, spec.semanticErrors, spec.semanticErrors.isSuccess());
    } catch (RuntimeException | StackOverflowError e) {
      return refused(spec, spec.semanticErrors, true);
    }
    if (spec.semanticErrors.isFailure()) return refused(spec, spec.semanticErrors, false);
    Set<String> bundled = new HashSet<>();
    for (ModuleNode module : spec.getExternalModuleTable().getModuleNodes()) {
      String name = module.getName().toString();
      if (resolver.isStandardModule(name)) bundled.add(name);
    }
    ModuleNode[] modules = spec.getExternalModuleTable().getModuleNodes();
    Set<String> lines = new TreeSet<>(SanyReferences.of(modules, bundled));
    lines.addAll(SanyLevels.of(modules, bundled));
    return new Verdict("ok", String.join("", lines));
  }

  private static Verdict refused(SpecObj spec, Errors errors, boolean crashed) {
    Set<String> codes = new TreeSet<>();
    Set<String> lines = new TreeSet<>();
    for (ErrorDetails error : errors.getErrorDetails()) {
      // The parser has no code of its own. It reports that it could not parse a module.
      String code = errors == spec.parseErrors && error.getCode() == ErrorCode.INTERNAL_ERROR
          ? "syntax" : Integer.toString(error.getCode().getStandardValue());
      codes.add(code);
      lines.add(code + '\t' + describe(spec, error.getLocation()) + '\n');
    }
    if (crashed) {
      codes.add("internal");
      lines.add("internal\t-\n");
    }
    return new Verdict(String.join(",", codes), String.join("", lines));
  }

  private static String describe(SpecObj spec, Location place) {
    ParseUnit unit = spec.parseUnitContext.get(place.source());
    if (unit == null) return "-";
    String text = SanyReferences.text(place) + '-' + place.endLine() + ':' + place.endColumn();
    boolean proof = unit.getParseTree() != null && inProof(unit.getParseTree(), place);
    return proof ? text + "\tproof" : text;
  }

  private static boolean inProof(TreeNode node, Location place) {
    if (!node.getLocation().includes(place)) return false;
    return switch (node.getKind()) {
      case SyntaxTreeConstants.N_Proof, SyntaxTreeConstants.N_TerminalProof,
          SyntaxTreeConstants.N_UseOrHide -> true;
      default -> Stream.of(node.heirs()).anyMatch(heir -> inProof(heir, place));
    };
  }

  /** SANY counts open comments in a static field, and a file that ends in a comment leaves it set. */
  static void forgetOpenComments() throws ReflectiveOperationException {
    Field brackets = TLAplusParserTokenManager.class.getDeclaredField("bracketCount");
    brackets.setAccessible(true);
    brackets.setInt(null, 0);
  }

  private static class Resolver extends SimpleFilenameToStream {
    Resolver(List<Path> libraries) {
      super(libraries.stream().map(Path::toString).toArray(String[]::new));
    }

    void deleteCopies() throws IOException {
      try (Stream<Path> walk = Files.walk(tmpDir)) {
        for (Path path : walk.sorted(Comparator.reverseOrder()).toList()) Files.delete(path);
      }
    }
  }

  private static void write(Path file, List<Case> cases) throws Exception {
    List<Verdict> verdicts = new ArrayList<>();
    for (Case test : cases) verdicts.add(judge(test));
    write(file, cases, verdicts, 1);
  }

  /** Judges every `step`th case again in the opposite order, because SANY keeps static state. */
  static void write(Path file, List<Case> cases, List<Verdict> verdicts, int step) throws Exception {
    for (int i = cases.size() - 1; i >= 0; i -= step) {
      if (!judge(cases.get(i)).equals(verdicts.get(i))) {
        throw new IllegalStateException("SANY's answer depends on the order: " + cases.get(i).name());
      }
    }
    Path partial = file.resolveSibling(file.getFileName() + ".partial");
    Map<String, Integer> counts = new TreeMap<>();
    try (OutputStream out = new BufferedOutputStream(Files.newOutputStream(partial))) {
      for (int i = 0; i < cases.size(); i++) {
        write(out, cases.get(i), verdicts.get(i));
        counts.merge(verdicts.get(i).codes(), 1, Integer::sum);
      }
    }
    Files.move(partial, file, StandardCopyOption.ATOMIC_MOVE);
    System.out.println("SANY resolved " + cases.size() + " of " + file.getFileName() + ": " + counts);
  }

  private static void write(OutputStream out, Case test, Verdict verdict) throws IOException {
    byte[] body = verdict.body().getBytes(StandardCharsets.UTF_8);
    String libraries = test.libraries().stream().map(Path::toString).collect(Collectors.joining(":"));
    String header = String.join("\t", test.name(), verdict.codes(), test.root().toString(), libraries,
        Integer.toString(body.length));
    out.write((header + "\n").getBytes(StandardCharsets.UTF_8));
    out.write(body);
  }
}

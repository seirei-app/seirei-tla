import java.io.BufferedOutputStream;
import java.io.ByteArrayInputStream;
import java.io.IOException;
import java.io.OutputStream;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.ArrayList;
import java.util.Collections;
import java.util.HashSet;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.TreeMap;
import java.util.stream.Stream;
import tla2sany.parser.SyntaxTreeNode;
import tla2sany.parser.TLAplusParser;
import tla2sany.st.SyntaxTreeConstants;

/** Writes what SANY's parser makes of each source: its verdict and the shape of its tree. */
public class SanyShapes {
  record Source(String name, byte[] bytes) {
    Source(String name, String text) {
      this(name, text.getBytes(StandardCharsets.UTF_8));
    }
  }

  /**
   * What SANY makes of a source.
   *
   * <p>`accept` and `reject` are its verdicts. `lossy` is an accepted source with a token that is not
   * in the tree, so that the shape is wrong. `malformed` is an accepted source whose tree has a
   * hole. `crash` is followed by the exception that escaped.
   */
  record Verdict(String kind, String shape) {}

  public static void main(String[] args) throws Exception {
    switch (args[0]) {
      case "corpus" -> Files.writeString(Path.of(args[2]), describeCorpus(Path.of(args[1])));
      case "modules" -> {
        Path out = Path.of(args[1]);
        write(out.resolve("examples.cases"), readModules(Path.of(args[2])));
        write(out.resolve("operators.cases"), OperatorCases.all());
        write(out.resolve("quirks.cases"), readQuirks(Path.of(args[3])));
      }
      case "mutants" -> {
        List<Source> cases = Corpus.read(Path.of(args[3])).stream().map(Corpus.Case::source).toList();
        List<Source> mutants = new Mutants(cases, readModules(Path.of(args[2])), Long.parseLong(args[5]))
            .make(Integer.parseInt(args[4]));
        write(Path.of(args[1]).resolve("mutants.cases"), mutants);
      }
      default -> throw new IllegalArgumentException(args[0]);
    }
  }

  static SyntaxTreeNode parse(byte[] source) throws ReflectiveOperationException {
    SanyTokens.forgetOpenComments();
    TLAplusParser parser = new TLAplusParser(new ByteArrayInputStream(source), "UTF-8");
    return parser.parse() ? (SyntaxTreeNode) parser.rootNode() : null;
  }

  static Verdict judge(byte[] source) throws ReflectiveOperationException {
    SyntaxTreeNode root;
    try {
      root = parse(source);
    } catch (RuntimeException | StackOverflowError e) {
      return new Verdict("crash " + e.getClass().getSimpleName(), "");
    }
    if (root == null) return new Verdict("reject", "");
    try {
      return new Verdict(keepsEveryToken(source, root) ? "accept" : "lossy", SanyShape.of(root));
    } catch (SanyShape.Malformed e) {
      return new Verdict("malformed", "");
    } catch (RuntimeException e) {
      throw new IllegalStateException(
          "no shape for:\n" + new String(source, StandardCharsets.UTF_8), e);
    }
  }

  /** SANY can lose a token and also use another one twice, so this counts places. */
  private static boolean keepsEveryToken(byte[] source, SyntaxTreeNode root)
      throws ReflectiveOperationException {
    Set<Place> places = new HashSet<>();
    collectPlaces(root, places);
    return SanyTokens.countInFirstModule(source) == places.size();
  }

  private record Place(int line, int column) {}

  private static void collectPlaces(SyntaxTreeNode node, Set<Place> places) {
    SyntaxTreeNode[] heirs = node.getHeirs();
    for (SyntaxTreeNode heir : heirs) collectPlaces(heir, places);
    if (heirs.length == 0 && isToken(node)) {
      places.add(new Place(node.getLocation().beginLine(), node.getLocation().beginColumn()));
    }
  }

  /** The other nodes without children are empty lists, such as an `EXTENDS` that is not there. */
  private static boolean isToken(SyntaxTreeNode node) {
    return switch (node.getKind()) {
      case SyntaxTreeConstants.N_Extends, SyntaxTreeConstants.N_Body, SyntaxTreeConstants.N_IdPrefix,
          SyntaxTreeConstants.N_MaybeBound -> false;
      default -> true;
    };
  }

  static String describeCorpus(Path directory) throws Exception {
    StringBuilder out = new StringBuilder();
    out.append("SANY's verdict and tree for every case of this folder. oracle/corpus.sh writes this file.\n");
    for (Corpus.Case test : Corpus.read(directory)) {
      Verdict verdict = judge(test.source().bytes());
      out.append("\n=== ").append(test.source().name()).append('\n');
      out.append("corpus: ").append(test.expectsError() ? "reject" : "accept").append('\n');
      out.append("SANY: ").append(verdict.kind()).append('\n').append(verdict.shape());
    }
    return out.toString();
  }

  static List<Source> readModules(Path directory) throws IOException {
    List<Source> modules = new ArrayList<>();
    try (Stream<Path> walk = Files.walk(directory)) {
      for (Path path : walk.filter(p -> p.toString().endsWith(".tla")).sorted().toList()) {
        modules.add(new Source(directory.relativize(path).toString(), Files.readAllBytes(path)));
      }
    }
    return modules;
  }

  /** quirks.txt describes its own format. */
  static List<Source> readQuirks(Path file) throws IOException {
    List<Source> quirks = new ArrayList<>();
    for (String line : Files.readAllLines(file)) {
      if (line.startsWith("\\*")) continue;
      String text = line.replace('\u00b6', '\n');
      quirks.add(new Source(
          line, text.startsWith("\n") ? text.substring(1) : "---- MODULE M ----\n" + text + "\n====\n"));
    }
    return quirks;
  }

  static void write(Path file, List<Source> sources) throws Exception {
    List<Verdict> verdicts = new ArrayList<>();
    for (Source source : sources) verdicts.add(judge(source.bytes()));
    checkOrderDoesNotMatter(sources, verdicts);

    Map<String, Integer> kinds = new TreeMap<>();
    try (OutputStream out = new BufferedOutputStream(Files.newOutputStream(file))) {
      for (int i = 0; i < sources.size(); i++) {
        write(out, sources.get(i), verdicts.get(i));
        kinds.merge(verdicts.get(i).kind(), 1, Integer::sum);
      }
    }
    System.out.println("SANY parsed " + sources.size() + " of " + file.getFileName() + ": " + kinds);
  }

  private static void write(OutputStream out, Source source, Verdict verdict) throws IOException {
    byte[] shape = verdict.shape().getBytes(StandardCharsets.UTF_8);
    String header = String.join("\t", source.name().replace('\t', ' '), verdict.kind(),
        Integer.toString(source.bytes().length), Integer.toString(shape.length));
    out.write((header + "\n").getBytes(StandardCharsets.UTF_8));
    out.write(source.bytes());
    out.write(shape);
  }

  /** SANY keeps static state, so this parses everything again in the opposite order. */
  private static void checkOrderDoesNotMatter(List<Source> sources, List<Verdict> verdicts)
      throws ReflectiveOperationException {
    List<Integer> order = new ArrayList<>();
    for (int i = 0; i < sources.size(); i++) order.add(i);
    Collections.reverse(order);
    for (int i : order) {
      if (!judge(sources.get(i).bytes()).equals(verdicts.get(i))) {
        throw new IllegalStateException("SANY's answer depends on the order: " + sources.get(i).name());
      }
    }
  }
}

import java.io.IOException;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.Random;
import java.util.stream.Collectors;
import java.util.stream.Stream;

/**
 * Edits modules that SANY accepts, and asks SANY again. Arguments: `mutants OUT COUNT SEED PART PARTS
 * CASES...`, where CASES are case files. Mutant i depends only on the seed and on i, so several
 * processes can share the work, and the number of processes does not change the result.
 */
class SanyMutants {
  /** Larger modules take SANY longer and mostly repeat the same names. */
  private static final int MAX_SOURCE = 16_000;
  private static final int MAX_REFERENCES = 16_000;
  private static final int REPEATED = 10;

  private record Base(String name, Path root, List<Path> libraries, List<Path> files) {}

  private final List<List<Base>> sources = new ArrayList<>();
  private final Map<Path, ModuleEdits> edits = new HashMap<>();
  private final Path folder;
  private final long seed;

  private SanyMutants(Path folder, long seed) {
    this.folder = folder;
    this.seed = seed;
  }

  static void write(Path out, String[] args) throws Exception {
    int count = Integer.parseInt(args[2]);
    int part = Integer.parseInt(args[4]);
    int parts = Integer.parseInt(args[5]);
    SanyMutants mutants = new SanyMutants(out.resolveSibling("mutants"), Long.parseLong(args[3]));
    List<Base> withSteps = new ArrayList<>();
    for (int i = 6; i < args.length; i++) {
      List<Base> bases = readBases(Path.of(args[i]));
      mutants.sources.add(bases);
      for (Base base : bases) if (Files.readString(base.root()).contains("<1>")) withSteps.add(base);
    }
    // Few modules have a proof with steps, so those are a source of their own.
    mutants.sources.add(withSteps);
    List<SanyResolve.Case> cases = new ArrayList<>();
    List<SanyResolve.Verdict> verdicts = new ArrayList<>();
    for (int i = part; i < count; i += parts) mutants.add(i, cases, verdicts);
    SanyResolve.write(out, cases, verdicts, REPEATED);
  }

  /** Mutants that SANY cannot parse say nothing about names, so this tries until one parses. */
  private void add(int index, List<SanyResolve.Case> cases, List<SanyResolve.Verdict> verdicts)
      throws Exception {
    Random random = new Random(seed * 1_000_003 + index);
    while (true) {
      List<Base> bases = sources.get(random.nextInt(sources.size()));
      Base base = bases.get(random.nextInt(bases.size()));
      boolean changesRoot = base.files().size() == 1 || random.nextInt(4) > 0;
      Path changed = changesRoot ? base.root() : base.files().get(random.nextInt(base.files().size()));
      ModuleEdits.Edit edit = editsOf(changed).edit(random);
      if (edit == null) continue;

      Path home = Files.createDirectories(folder.resolve(String.format("%05d", index)));
      Path root = home.resolve(base.root().getFileName());
      Files.copy(base.root(), root);
      Files.writeString(home.resolve(changed.getFileName()), edit.text());
      List<Path> libraries = new ArrayList<>(List.of(home));
      libraries.addAll(base.libraries());
      SanyResolve.Case test = new SanyResolve.Case(
          String.format("%05d %s %s", index, edit.kind(), base.name()), root, libraries);
      SanyResolve.Verdict verdict = SanyResolve.judge(test);
      if (!verdict.codes().equals("syntax")) {
        cases.add(test);
        verdicts.add(verdict);
        return;
      }
      for (Path file : List.of(root, home.resolve(changed.getFileName()))) Files.deleteIfExists(file);
    }
  }

  private ModuleEdits editsOf(Path module) throws IOException, ReflectiveOperationException {
    ModuleEdits known = edits.get(module);
    if (known == null) {
      known = new ModuleEdits(Files.readString(module));
      edits.put(module, known);
    }
    return known;
  }

  private static List<Base> readBases(Path caseFile) throws IOException {
    byte[] bytes = Files.readAllBytes(caseFile);
    List<Base> bases = new ArrayList<>();
    int at = 0;
    while (at < bytes.length) {
      int end = at;
      while (bytes[end] != '\n') end++;
      String[] header = new String(bytes, at, end - at, StandardCharsets.UTF_8).split("\t");
      int length = Integer.parseInt(header[4]);
      String body = new String(bytes, end + 1, length, StandardCharsets.UTF_8);
      at = end + 1 + length;
      // We refuse the modules in differences/ on purpose, before any edit of them could matter.
      body = body.lines().filter(SanyMutants::isReference).collect(Collectors.joining("\n"));
      if (!header[1].equals("ok") || body.length() > MAX_REFERENCES || header[0].startsWith("differences/")) continue;
      List<Path> libraries = Stream.of(header[3].split(":")).map(Path::of).toList();
      Path root = Path.of(header[2]);
      List<Path> files = filesOf(root, libraries, body);
      if (!files.isEmpty()) bases.add(new Base(header[0], root, libraries, files));
    }
    return bases;
  }

  private static boolean isReference(String line) {
    return !line.startsWith("level\t") && !line.startsWith("module\t");
  }

  /** The root and the modules beside it that it uses, or nothing when one of them is large. */
  private static List<Path> filesOf(Path root, List<Path> libraries, String body) throws IOException {
    List<Path> files = new ArrayList<>(List.of(root));
    for (String name : body.lines().map(line -> line.substring(0, line.indexOf(':'))).distinct().toList()) {
      Path file = libraries.get(0).resolve(name + ".tla");
      if (Files.isRegularFile(file) && !files.contains(file)) files.add(file);
    }
    for (Path file : files) if (Files.size(file) > MAX_SOURCE) return List.of();
    return files;
  }
}

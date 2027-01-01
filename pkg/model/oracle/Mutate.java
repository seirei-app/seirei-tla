import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.Random;
import java.util.Set;
import java.util.TreeSet;
import java.util.regex.Matcher;
import java.util.regex.Pattern;
import java.util.stream.Collectors;

/**
 * Writes configurations that differ a little from ones that exist. Most are wrong in some way.
 *
 * Usage: java Mutate SEED COUNT INDEX OUT_DIR
 *
 * INDEX has a line with the name, the module and the configuration for each case to start from. OUT_DIR gets the
 * new configurations and cases.tsv, an index of the same form. The same arguments give the same files.
 */
public final class Mutate {
  /** A larger module takes TLC too long to read for what it adds. */
  private static final long LARGEST_MODULE = 30_000;

  private static final List<String> SECTIONS = List.of("INIT", "NEXT", "SPECIFICATION", "INVARIANT", "PROPERTY",
      "CONSTRAINT", "ACTION_CONSTRAINT", "VIEW", "SYMMETRY", "ALIAS", "POSTCONDITION", "_POSSIBLE", "_PERIODIC",
      "_RL_REWARD");
  private static final List<String> SINGLE = List.of("INIT", "NEXT", "SPECIFICATION", "VIEW", "SYMMETRY", "ALIAS",
      "_PERIODIC", "_RL_REWARD");
  /** Names that no module has to define, and operators of the standard modules. */
  private static final List<String> COMMON = List.of("TRUE", "FALSE", "BOOLEAN", "STRING", "Nat", "Int", "+", "<",
      "Len", "Head", "Append", "Seq", "Cardinality", "Permutations", "Any", "Undefined");
  private static final List<String> VALUES = List.of("0", "1", "3", "TRUE", "FALSE", "m", "T_1", "\"a\"", "{}",
      "{1, 2}", "{m, n}", "{T_1, T_2}", "{{1}, {}}", "{1, \"a\"}", "{T_1, U_1}");

  private static final Pattern TOKEN = Pattern.compile(
      "\"[^\"]*\"|<-|[A-Za-z0-9_]*[A-Za-z_][A-Za-z0-9_]*(?:![A-Za-z0-9_]+)*|[0-9]+|\\S");
  private static final Pattern DEFINITION = Pattern.compile(
      "(?m)^\\s*(?:LOCAL\\s+|THEOREM\\s+|LEMMA\\s+|ASSUME\\s+|AXIOM\\s+)?([A-Za-z0-9_]*[A-Za-z][A-Za-z0-9_]*)"
          + "(?:\\([^)=]*\\))?\\s*==(?:\\s*INSTANCE\\s+(\\w+))?");
  private static final Pattern DECLARATION = Pattern.compile("(?m)^\\s*(?:CONSTANT|VARIABLE)S?\\s+(.*)$");
  private static final Pattern MODULE = Pattern.compile("(?m)(?:^\\s*EXTENDS|INSTANCE)\\s+(\\w+(?:\\s*,\\s*\\w+)*)");

  /** One thing that a section lists: a name, or the left side, the sign, the module and the right side. */
  private record Entry(String section, String left, String sign, String module, String right) {
    boolean isConstant() {
      return section.equals("CONSTANT");
    }

    String text() {
      if (!isConstant()) return section + " " + left;
      return "CONSTANT " + left + " " + sign + " " + (module.isEmpty() ? "" : "[" + module + "] ") + right;
    }
  }

  private record Case(String name, Path module, Path config) {}

  private final Random random;
  private List<String> names;
  private List<String> modules;

  private Mutate(long seed) {
    random = new Random(seed);
  }

  public static void main(String[] arguments) throws IOException {
    String seed = arguments[0];
    Path target = Path.of(arguments[3]);
    // Every module has the same chance, however many configurations it has.
    Map<Path, List<Case>> byModule = new LinkedHashMap<>();
    for (String line : Files.readAllLines(Path.of(arguments[2]))) {
      String[] fields = line.split("\t");
      Case start = new Case(fields[0], Path.of(fields[1]), Path.of(fields[2]));
      if (Files.size(start.module) <= LARGEST_MODULE) {
        byModule.computeIfAbsent(start.module, key -> new ArrayList<>()).add(start);
      }
    }
    Mutate mutate = new Mutate(Long.parseLong(seed));
    List<List<Case>> cases = List.copyOf(byModule.values());
    StringBuilder index = new StringBuilder();
    for (int i = 0; i < Integer.parseInt(arguments[1]); i++) {
      Case start = mutate.pick(mutate.pick(cases));
      String name = "Mutant" + seed + "_" + i;
      Path config = target.resolve(name + ".cfg");
      Files.writeString(config, "\\* Made from " + start.name + "\n" + mutate.mutated(start));
      index.append(name).append('\t').append(start.module).append('\t').append(config).append('\n');
    }
    Files.writeString(target.resolve("cases.tsv"), index.toString());
  }

  private String mutated(Case start) throws IOException {
    readNames(start.module);
    List<Entry> entries = parse(Files.readString(start.config));
    int changes = 1 + (random.nextInt(5) < 2 ? 1 + random.nextInt(2) : 0);
    for (int i = 0; i < changes; i++) change(entries);
    return entries.stream().map(entry -> entry.text() + "\n").collect(Collectors.joining());
  }

  private void change(List<Entry> entries) {
    int at = entries.isEmpty() ? -1 : random.nextInt(entries.size());
    int kind = at < 0 ? 0 : random.nextInt(entries.get(at).isConstant() ? 12 : 9);
    if (kind == 0) {
      entries.add(at + 1, random.nextBoolean() ? name(pick(SECTIONS)) : constant());
      return;
    }
    Entry entry = entries.get(at);
    switch (kind) {
      case 1 -> entries.remove(at);
      case 2 -> entries.add(random.nextInt(entries.size() + 1), entry);
      case 3 -> entries.add(entries.remove(random.nextInt(entries.size())));
      case 4 -> {
        int other = random.nextInt(entries.size());
        entries.set(at, withLeft(entry, entries.get(other).left));
        entries.set(other, withLeft(entries.get(other), entry.left));
      }
      case 5 -> entries.set(at, withLeft(entry, misspelled(entry.left)));
      case 6, 7 -> entries.set(at, withLeft(entry, pick(names)));
      case 8 -> entries.set(at, entry.isConstant() ? table(entry) : new Entry(pick(SECTIONS), entry.left, "", "", ""));
      case 9 -> entries.set(at, new Entry(entry.section, entry.left, entry.sign.equals("=") ? "<-" : "=", entry.module,
          random.nextBoolean() ? entry.right : right(entry.sign.equals("=") ? "<-" : "=")));
      case 10 -> entries.set(at, new Entry(entry.section, entry.left, entry.sign,
          entry.module.isEmpty() ? pick(modules) : "", entry.right));
      default -> entries.set(at, new Entry(entry.section, entry.left, entry.sign, entry.module, right(entry.sign)));
    }
  }

  private static Entry withLeft(Entry entry, String left) {
    return new Entry(entry.section, left, entry.sign, entry.module, entry.right);
  }

  private Entry name(String section) {
    return new Entry(section, pick(names), "", "", "");
  }

  private Entry constant() {
    String sign = random.nextBoolean() ? "=" : "<-";
    return new Entry("CONSTANT", pick(names), sign, random.nextInt(3) == 0 ? pick(modules) : "", right(sign));
  }

  private Entry table(Entry entry) {
    String arguments = random.nextInt(4) == 0 ? "(1, 2)" : "(" + pick(VALUES) + ")";
    return new Entry(entry.section, entry.left.replaceAll("\\(.*", "") + arguments, "=", entry.module, pick(VALUES));
  }

  private String right(String sign) {
    return sign.equals("=") ? pick(VALUES) : pick(names);
  }

  private String misspelled(String name) {
    return random.nextBoolean() ? name + "x" : name.toLowerCase().equals(name) ? "X" + name : name.toLowerCase();
  }

  private <T> T pick(List<T> list) {
    return list.get(random.nextInt(list.size()));
  }

  /** What the module and the modules next to it define and declare, by its text alone. */
  private void readNames(Path root) throws IOException {
    Set<String> foundModules = new TreeSet<>();
    Set<String> found = new TreeSet<>();
    readNames(root, "", foundModules, found);
    found.removeAll(SECTIONS);
    // Names of the root count twice, as most mistakes are about them.
    List<String> all = new ArrayList<>(found);
    found.stream().filter(name -> !name.contains("!")).forEach(all::add);
    all.addAll(COMMON);
    names = all;
    foundModules.addAll(List.of("Naturals", "Nowhere"));
    modules = List.copyOf(foundModules);
  }

  private void readNames(Path file, String prefix, Set<String> foundModules, Set<String> found) throws IOException {
    String module = file.getFileName().toString().replaceFirst("\\.tla$", "");
    boolean isNew = foundModules.add(module);
    if (!Files.exists(file) || prefix.chars().filter(c -> c == '!').count() > 1) return;
    String text = Files.readString(file).replaceAll("(?s)\\(\\*.*?\\*\\)", "").replaceAll("\\\\\\*.*", "");
    for (Matcher match = DEFINITION.matcher(text); match.find(); ) {
      found.add(prefix + match.group(1));
      if (match.group(2) != null) {
        readNames(file.resolveSibling(match.group(2) + ".tla"), prefix + match.group(1) + "!", foundModules, found);
      }
    }
    for (Matcher match = DECLARATION.matcher(text); match.find(); ) {
      for (String name : match.group(1).replaceAll("\\([^)]*\\)", "").split("\\W+")) {
        if (!name.isEmpty()) found.add(prefix + name);
      }
    }
    if (!isNew) return;
    for (Matcher match = MODULE.matcher(text); match.find(); ) {
      for (String name : match.group(1).split("\\s*,\\s*")) {
        readNames(file.resolveSibling(name + ".tla"), prefix, foundModules, found);
      }
    }
  }

  private static List<Entry> parse(String text) {
    List<String> tokens = TOKEN.matcher(text.replaceAll("(?s)\\(\\*.*?\\*\\)", " ").replaceAll("\\\\\\*.*", ""))
        .results().map(match -> match.group()).toList();
    List<Entry> entries = new ArrayList<>();
    String section = "";
    for (int i = 0; i < tokens.size(); ) {
      String token = tokens.get(i++);
      String singular = token.replaceFirst("S$", "").replace("PROPERTIE", "PROPERTY");
      if (token.equals("CHECK_DEADLOCK")) {
        i++;
      } else if (singular.equals("CONSTANT") || SECTIONS.contains(singular)) {
        section = singular;
      } else if (!section.equals("CONSTANT")) {
        entries.add(new Entry(section, token, "", "", ""));
        if (SINGLE.contains(section)) section = "";
      } else {
        StringBuilder left = new StringBuilder(token);
        while (i < tokens.size() && !tokens.get(i).matches("=|<-")) left.append(tokens.get(i++));
        if (i == tokens.size()) break;
        String sign = tokens.get(i++);
        String module = "";
        if (i + 2 < tokens.size() && tokens.get(i).equals("[")) {
          module = tokens.get(i + 1);
          i += 3;
        }
        StringBuilder right = new StringBuilder();
        int depth = 0;
        do {
          String part = i < tokens.size() ? tokens.get(i++) : "";
          depth += part.equals("{") ? 1 : part.equals("}") ? -1 : 0;
          right.append(part);
        } while (depth > 0 && i < tokens.size());
        entries.add(new Entry("CONSTANT", left.toString(), sign, module, right.toString()));
      }
    }
    return entries;
  }
}

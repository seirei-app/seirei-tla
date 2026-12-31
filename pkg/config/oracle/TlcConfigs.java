import java.io.ByteArrayOutputStream;
import java.io.File;
import java.io.IOException;
import java.io.StringReader;
import java.lang.reflect.Field;
import java.nio.ByteBuffer;
import java.nio.charset.CodingErrorAction;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.Hashtable;
import java.util.Iterator;
import java.util.List;
import java.util.Map;
import java.util.Random;
import java.util.TreeSet;
import java.util.stream.Stream;
import tla2sany.parser.Operators;
import tla2sany.parser.SimpleCharStream;
import tla2sany.parser.TLAplusParserConstants;
import tla2sany.parser.TLAplusParserTokenManager;
import tla2sany.parser.Token;
import tla2sany.parser.TokenMgrError;
import tlc2.tool.ConfigFileException;
import tlc2.tool.impl.ModelConfig;
import tlc2.util.Vect;
import tlc2.value.impl.BoolValue;
import tlc2.value.impl.IntValue;
import tlc2.value.impl.ModelValue;
import tlc2.value.impl.SetEnumValue;
import tlc2.value.impl.StringValue;
import util.FilenameToStream;

/** Writes what TLC's own configuration parser makes of each file, for corpus_tests.blood to compare. */
public class TlcConfigs implements TLAplusParserConstants {
  static final long SEED = 7;

  /** Stands for malformed UTF-8, so that a real U+FFFD in a file stays distinct from it. */
  static final char MALFORMED = '\uE000';

  static final FilenameToStream FILES = new FilenameToStream() {
    @Override public File resolve(String name, boolean isModule) { return new File(name); }
    @Override public String getFullPath() { return ""; }
    @Override public boolean isStandardModule(String name) { return false; }
  };

  static class StricterRule extends Exception {
    StricterRule(String rule) { super(rule); }
  }

  static Path sources;
  static Path dumps;
  static int written;

  public static void main(String[] args) throws Exception {
    Path out = Path.of(args[0]);
    sources = Files.createDirectories(out.resolve("sources"));
    dumps = Files.createDirectories(out.resolve("dumps"));
    List<List<String>> corpus = new ArrayList<>();
    try (Stream<Path> walk = Files.walk(Path.of(args[1]))) {
      for (Path path : walk.filter(p -> p.toString().endsWith(".cfg")).sorted().toList()) {
        dump("corpus", path);
        corpus.add(tokens(decode(Files.readAllBytes(path))).stream().map(t -> t.image).toList());
      }
    }
    pairs();
    spellings();
    Random random = new Random(SEED);
    for (int left = Integer.parseInt(args[2]); left > 0; left--) {
      save("generated", Generator.file(random, corpus));
    }
  }

  static void pairs() throws Exception {
    for (String first : ModelConfig.ALL_KEYWORDS) {
      for (String second : ModelConfig.ALL_KEYWORDS) {
        String pair = section(first, "a") + section(second, "b");
        save("pairs", pair);
        save("pairs", pair + section(first, "c"));
        save("pairs", pair + section(second, "c"));
        save("pairs", section(first, "c") + pair);
        save("pairs", first + "\n" + second + "\n" + first + "\n");
      }
    }
  }

  static String section(String keyword, String name) {
    String body = keyword.startsWith("CONSTANT") ? name + " = 1" : keyword.equals("CHECK_DEADLOCK") ? "TRUE" : name;
    return keyword + " " + body + "\n";
  }

  static void spellings() throws Exception {
    for (String spelling : symbols()) {
      save("spellings", "CONSTANT a = " + spelling);
      save("spellings", "CONSTANT " + spelling + " <- b");
      save("spellings", "CONSTANT a <- [M]" + spelling + " c!" + spelling + " = 1");
      save("spellings", "INVARIANT a " + spelling + " b");
      save("spellings", "CONSTANT a <- [" + spelling + "]b");
      save("spellings", "INIT " + spelling);
    }
  }

  static TreeSet<String> symbols() throws Exception {
    TreeSet<String> symbols = new TreeSet<>(List.of(
        "\u2115", "\u2124", "\u211D", "\u2200", "\u2203", "\u225C", "\u2237", "\u27E8", "\u27E9", "\u27E9_",
        "\u2192", "\u2190", "\u21A6", "----", "------", "---- MODULE", "-----MODULE", "====", "=====", "x./\\",
        "x1.\\/", "1./\\", "<1>", "<1>a_b", "<+>c", "<*>c.", "<1>.", "<2>*..", "\\b101", "\\O17", "\\hfF", "1", "\"s\"", "1a", "_x"));
    for (Object spelling : ((Map<?, ?>) hidden(Operators.class, "DefinitionTable").get(null)).keySet()) {
      symbols.add(spelling.toString());
    }
    for (String image : tokenImage) {
      if (image.matches("\"\\S+\"") && !image.contains("\\u")) symbols.add(image.substring(1, image.length() - 1).replace("\\\\", "\\"));
    }
    return symbols;
  }

  static void save(String set, String source) throws Exception {
    save(set, source.getBytes(StandardCharsets.UTF_8));
  }

  static void save(String set, byte[] source) throws Exception {
    dump(set, Files.write(sources.resolve(set + "-" + written + ".cfg"), source));
  }

  static void dump(String set, Path path) throws Exception {
    String text = decode(Files.readAllBytes(path));
    List<Token> tokens = tokens(text);
    StringBuilder out = new StringBuilder(set + "\n" + path.toAbsolutePath() + "\n");
    try {
      String tree = tree(path, tokens);
      out.append("accepted\n").append(tree);
    } catch (ConfigFileException | NumberFormatException e) {
      out.append("refused by TLC\n");
    } catch (StricterRule rule) {
      out.append("refused by rule: ").append(rule.getMessage()).append('\n');
    }
    out.append("tokens\n");
    for (Token token : tokens) {
      out.append(token.beginLine).append(':').append(token.beginColumn).append(' ').append(token.image).append('\n');
    }
    Files.writeString(dumps.resolve(written++ + ".dump"), out);
  }

  static String tree(Path path, List<Token> tokens) throws Exception {
    resetComments();
    ModelConfig config = new ModelConfig(path.toString(), FILES);
    config.parse();

    if (!config.getSpec().isEmpty() && !(config.getInit() + config.getNext()).isEmpty()) {
      throw new StricterRule("INIT or NEXT with SPECIFICATION");
    }
    for (Token token : tokens) {
      if (token.image.indexOf(MALFORMED) >= 0) throw new StricterRule("malformed UTF-8");
    }
    StringBuilder out = new StringBuilder();
    names(out, "init", config.getInit());
    names(out, "next", config.getNext());
    names(out, "specification", config.getSpec());
    definitions(out, config);
    names(out, "constraint", config.getConstraints());
    names(out, "action constraint", config.getActionConstraints());
    names(out, "invariant", config.getInvariants());
    names(out, "property", config.getProperties());
    names(out, "postcondition", config.getPostConditions());
    names(out, "possible", config.getPossible());
    names(out, "view", config.getView());
    names(out, "symmetry", config.getSymmetry());
    names(out, "alias", config.getAlias());
    names(out, "periodic", config.getPeriodic());
    names(out, "rl reward", config.getRLReward());
    Object deadlock = ((Hashtable<?, ?>) hidden(ModelConfig.class, "configTbl").get(config)).get(ModelConfig.CheckDeadlock);
    if (deadlock instanceof Boolean) out.append("check deadlock ").append(deadlock).append('\n');
    return out.toString();
  }

  static void names(StringBuilder out, String label, String name) throws Exception {
    if (!name.isEmpty()) names(out, label, new Vect<>(new String[] {name}));
  }

  static void names(StringBuilder out, String label, Vect<?> names) throws Exception {
    for (int i = 0; i < names.size(); i++) {
      String name = (String) names.elementAt(i);
      require(isIdentifier(single(name)), "a name must be an identifier");
      out.append(label).append(' ').append(name).append('\n');
    }
  }

  /** TLC keeps the values and the order of the definitions apart, so this joins them again. */
  static void definitions(StringBuilder out, ModelConfig config) throws Exception {
    Map<String, Iterator<?>> values = new HashMap<>();
    values.put("", config.getConstants().stream().iterator());
    for (Object entry : config.getModConstants().entrySet()) {
      Map.Entry<?, ?> module = (Map.Entry<?, ?>) entry;
      values.put((String) module.getKey(), ((Vect<?>) module.getValue()).stream().iterator());
    }
    Map<String, Map<String, String>> replacements = new HashMap<>();
    for (String section : config.getRawConstants()) {
      for (String line : section.lines().skip(1).toList()) {
        List<Token> raw = tokens(line);
        String name = raw.get(0).image;
        int at = 1;
        require(isIdentifierOrOperator(raw.get(0)), "a constant must be an identifier or an operator");
        for (; raw.get(at).kind == BANG; at += 2) {
          name += "!" + raw.get(at + 1).image;
          require(isIdentifierOrOperator(raw.get(at + 1)), "a constant must be an identifier or an operator");
        }
        boolean replaces = raw.get(at).kind == SUBSTITUTE;
        if (!replaces) {
          // No value can put `=` right before `[`, so this finds a module or stops at the end.
          while (at + 1 < raw.size() && !(raw.get(at).kind == EQUALS && raw.get(at + 1).kind == LSB)) at++;
        }
        String module = "";
        if (at + 1 < raw.size() && raw.get(at + 1).kind == LSB) {
          module = raw.get(at + 2).image;
          require(isIdentifier(raw.get(at + 2)), "a module must be an identifier");
          at += 3;
        }
        out.append("constant [").append(module).append("] ").append(name);
        if (replaces) {
          Token target = raw.get(at + 1);
          require(isIdentifierOrOperator(target), "a replacement must be an identifier or an operator");
          replacements.computeIfAbsent(module, m -> new HashMap<>()).put(name, target.image);
          out.append(" <- ").append(target.image).append('\n');
          continue;
        }
        Vect<?> value = (Vect<?>) values.get(module).next();
        if (!value.elementAt(0).equals(name)) throw new IllegalStateException("lost track at " + line);
        for (int i = 1; i < value.size(); i++) {
          out.append(i == value.size() - 1 ? " = " : " argument ");
          value(out, value.elementAt(i));
        }
        out.append('\n');
      }
    }
    for (Iterator<?> left : values.values()) {
      if (left.hasNext()) throw new IllegalStateException("a value has no definition");
    }
    Map<String, String> root = replacements.remove("");
    if (!config.getOverrides().equals(root == null ? Map.of() : root) || !config.getModOverrides().equals(replacements)) {
      throw new IllegalStateException("the replacements differ from TLC's");
    }
  }

  static void value(StringBuilder out, Object value) throws Exception {
    if (value instanceof IntValue number) {
      out.append(number.val);
    } else if (value instanceof BoolValue bool) {
      out.append(bool.val ? "TRUE" : "FALSE");
    } else if (value instanceof StringValue string) {
      out.append('"').append(string.val).append('"');
    } else if (value instanceof ModelValue model) {
      require(!isDelimiter(single(model.val.toString())), "a model value must not be a delimiter");
      out.append("model ").append(model.val);
    } else {
      SetEnumValue set = (SetEnumValue) value;
      out.append('{');
      for (int i = 0; i < set.elems.size(); i++) {
        if (i > 0) out.append(", ");
        value(out, set.elems.elementAt(i));
      }
      out.append('}');
    }
  }

  static void require(boolean holds, String rule) throws StricterRule {
    if (!holds) throw new StricterRule(rule);
  }

  static boolean isIdentifier(Token token) {
    boolean reserved = token.kind >= ACTION && token.kind <= WITH || token.kind >= op_112 && token.kind <= op_116;
    return token.kind == IDENTIFIER || reserved && Character.isLetter(token.image.charAt(0));
  }

  static boolean isDelimiter(Token token) {
    switch (token.kind) {
      case COMMA: case LBR: case RBR: case LSB: case RSB: case ARSB: case LBC: case RBC: case EQUALS:
      case SUBSTITUTE: case BANG: case LAB: case RAB:
        return true;
      default:
        return false;
    }
  }

  static boolean isIdentifierOrOperator(Token token) {
    return token.kind != NUMBER_LITERAL && token.kind != STRING_LITERAL && !isDelimiter(token);
  }

  static Token single(String image) throws Exception {
    List<Token> tokens = tokens(image);
    if (tokens.size() != 1) throw new IllegalStateException("not one token: " + image);
    return tokens.get(0);
  }

  /** The tokens up to the end of the text or its first lexical error. */
  static List<Token> tokens(String text) throws Exception {
    resetComments();
    TLAplusParserTokenManager manager =
        new TLAplusParserTokenManager(new SimpleCharStream(new StringReader(text + "\n"), 1, 1), SPEC);
    List<Token> tokens = new ArrayList<>();
    try {
      for (Token t = manager.getNextToken(); t.kind != EOF; t = manager.getNextToken()) tokens.add(t);
    } catch (TokenMgrError e) {
      // The caller learns about the error from ModelConfig.
    }
    return tokens;
  }

  /** A comment left open by an earlier file would otherwise change how the next one nests. */
  static void resetComments() throws Exception {
    hidden(TLAplusParserTokenManager.class, "bracketCount").setInt(null, 0);
  }

  static Field hidden(Class<?> owner, String name) throws Exception {
    Field field = owner.getDeclaredField(name);
    field.setAccessible(true);
    return field;
  }

  static String decode(byte[] source) throws IOException {
    String text = StandardCharsets.UTF_8.newDecoder()
        .onMalformedInput(CodingErrorAction.REPLACE)
        .replaceWith(String.valueOf(MALFORMED))
        .decode(ByteBuffer.wrap(source))
        .toString();
    if (new String(source, StandardCharsets.UTF_8).indexOf(MALFORMED) >= 0) {
      throw new IllegalStateException("the source uses the marker for malformed UTF-8");
    }
    return text;
  }

  /** Random configurations. Most follow the grammar, and some are then damaged. */
  static class Generator {
    static final String[] SPACES = {" ", " ", " ", "\n", "\n", "\r\n", "\r", "\t", " \t ", "\n  ", "(* c *)", "(* (* n *) *)",
        "(*) * *)", " \\* c\n", "\\*\r", "(* \u2227\t\uD83D\uDE00 *)", "(*\n*)"};
    static final String[] NAMES = {"a", "b", "x1", "Inv", "1a", "_v", "a_b", "@", "\u2115", "\\cup", "\u222A", "+", "[]", "INIT",
        "NEXT", "CONSTANT", "TRUE", "WF", "SFa", "aWF_b", "EXTENDS", "ENABLED", "<1>a", "Wx./\\"};
    static final String[] VALUES = {"0", "7", "007", "2147483647", "-", "TRUE", "FALSE", "\"\"", "\"s, t\"", "\"\u00e9\t\uFFFD\"", "a", "m1",
        "VIEW", "WF_", "==", "->", "_"};
    static final String[] JUNK = {",", "(", ")", "[", "]", "]_", "{", "}", "=", "!", "!!", "<-", "\u2190", "<<", "\u27E9", ">>", "==",
        "=<", "\\b101", "\\o7", "\\hF", "\\", "/", "*", ".", "---", "----", "WF_", "SF_", "2147483648", "-", "-1", "- 1", "-0", "-2147483648", "\"", "\"a\\n\"", "\"\\q\"",
        "?", ";", "\f", "\u00e9", "\uFEFF", "(*", "(* (*", "(* (* *)", "*)", "\\*", "x./\\", "<1>", "<", "\uD83D\uDE00"};

    static byte[] file(Random random, List<List<String>> corpus) throws IOException {
      List<String> tokens = new ArrayList<>();
      if (random.nextInt(4) == 0) {
        tokens.addAll(pick(random, corpus));
      } else {
        List<String> keywords = new ArrayList<>(List.of(ModelConfig.ALL_KEYWORDS));
        for (int left = random.nextInt(8); left > 0; left--) section(random, tokens, keywords);
      }
      if (random.nextInt(2) == 0) damage(random, tokens);

      ByteArrayOutputStream out = new ByteArrayOutputStream();
      boolean tight = random.nextInt(3) == 0;
      for (String token : tokens) {
        out.write(token.getBytes(StandardCharsets.UTF_8));
        if (random.nextInt(60) == 0) {
          boolean comment = random.nextInt(3) > 0;
          out.write((comment ? "(*" : "\"").getBytes(StandardCharsets.UTF_8));
          for (int left = 1 + random.nextInt(5); left > 0; left--) out.write(128 + random.nextInt(128));
          out.write((comment ? "*)" : "\"").getBytes(StandardCharsets.UTF_8));
        }
        boolean words = Character.isLetterOrDigit(token.charAt(token.length() - 1)) || token.endsWith("_");
        if (words || !tight) out.write(pick(random, SPACES).getBytes(StandardCharsets.UTF_8));
      }
      if (random.nextInt(5) == 0) out.write("\\* no line break".getBytes(StandardCharsets.UTF_8));
      return out.toByteArray();
    }

    static void section(Random random, List<String> out, List<String> keywords) {
      String keyword = pick(random, keywords);
      boolean list = keyword.matches("(CONSTR|ACTION|INV|PROP|POST|_POSS).*");
      out.add(keyword);
      if (keyword.startsWith("CONSTANT")) {
        for (int left = random.nextInt(5); left > 0; left--) definition(random, out);
        return;
      }
      if (list) {
        for (int left = random.nextInt(4); left > 0; left--) out.add(NAMES[random.nextInt(9)]);
        return;
      }
      out.add(keyword.equals("CHECK_DEADLOCK") ? (random.nextBoolean() ? "TRUE" : "FALSE") : name(random));
      if (random.nextInt(8) > 0) keywords.remove(keyword);
      if (keyword.equals("SPECIFICATION") && random.nextInt(8) > 0) keywords.removeAll(List.of("INIT", "NEXT"));
      if (keyword.matches("INIT|NEXT") && random.nextInt(8) > 0) keywords.remove("SPECIFICATION");
    }

    static String name(Random random) { return random.nextInt(10) == 0 ? pick(random, NAMES) : NAMES[random.nextInt(9)]; }

    static void definition(Random random, List<String> out) {
      out.add(random.nextInt(4) == 0 ? NAMES[random.nextInt(13)] : NAMES[random.nextInt(9)]);
      while (random.nextInt(6) == 0) out.addAll(List.of("!", pick(random, NAMES)));
      boolean replaces = random.nextInt(3) == 0;
      if (!replaces && random.nextInt(4) == 0) list(random, out, "(", ")", 1 + random.nextInt(3), 0);
      out.add(replaces ? "<-" : "=");
      if (random.nextInt(4) == 0) out.addAll(List.of("[", NAMES[random.nextInt(9)], "]"));
      if (replaces) out.add(pick(random, NAMES)); else value(random, out, 0);
    }

    static void value(Random random, List<String> out, int depth) {
      if (depth < 4 && random.nextInt(3) == 0) {
        list(random, out, "{", "}", random.nextInt(4), depth + 1);
      } else {
        out.add(pick(random, VALUES));
      }
    }

    static void list(Random random, List<String> out, String open, String close, int size, int depth) {
      out.add(open);
      for (int i = 0; i < size; i++) {
        if (i > 0) out.add(",");
        value(random, out, depth);
      }
      out.add(close);
    }

    static void damage(Random random, List<String> tokens) {
      for (int left = 1 + random.nextInt(2); left > 0 && !tokens.isEmpty(); left--) {
        int at = random.nextInt(tokens.size());
        switch (random.nextInt(5)) {
          case 0 -> tokens.remove(at);
          case 1 -> tokens.add(at, tokens.get(random.nextInt(tokens.size())));
          case 2 -> tokens.set(at, pick(random, JUNK));
          case 3 -> tokens.add(at, pick(random, JUNK));
          default -> tokens.subList(at, tokens.size()).clear();
        }
      }
    }

    static <T> T pick(Random random, T[] from) { return from[random.nextInt(from.length)]; }

    static <T> T pick(Random random, List<T> from) { return from.get(random.nextInt(from.size())); }
  }
}

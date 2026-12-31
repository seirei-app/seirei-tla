import java.io.ByteArrayInputStream;
import java.io.ByteArrayOutputStream;
import java.io.IOException;
import java.lang.reflect.Field;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.ArrayList;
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
import util.UniqueString;

public class SanyTokens implements TLAplusParserConstants {
  static final long SEED = 4;

  static final String[] FRAGMENTS = {
    " ", " ", " ", " ", "\n", "\n", "\r\n", "\r", "\t", "x", "Foo", "a_b", "_", "_x", "1", "42", "1a",
    "0", ".", ".5", "WF_", "SF_", "WF", "S", "W_", "<1>", "<1>2.", "<2>a", "<+>", "<*>", "<+>b_c",
    "<1", "<", ">", "-", "--", "---", "----", "-----", "=", "==", "===", "====", "\n====\n", "|",
    "---- MODULE N ----", "----MODULE", "MODULE", "(", ")", "(*)*)", "(* c *)", "(* (* n *) *)",
    "(*.x*)", "\\* c\n", "\\*\r\n", "(* \u2227\t\uD83D\uDE00 *)", "[", "]", "]_", "[]", "[]ASSUME",
    "[]PROVE", "{", "}", "<<", ">>", ">>_", "\"s\"", "\"a\\n\\\"\\\\b\"", "\"\u00e9\t\"", "\\", "/", "/\\",
    "\\/", "\\b", "\\b01", "\\B1", "\\o", "\\o17", "\\O8", "\\h", "\\hfF", "\\H0g", "\\E", "\\EE", "\\A",
    "\\AA", "\\X", "\\in", "\\inter", "\\sub", "+", "*", "^", "#", "~", ":", "!", "@", "$", "%", "&",
    "'", ",", "\u2115", "\u2124", "\u211D", "\u2200", "\u2203", "\u225C", "\u2237", "\u27E8", "\u27E9",
    "\u27E9_", "\u2192", "\u2190", "\u21A6", "CASE", "LAMBDA", "DEFS", "AXIOM", "SUBSET", "ENABLED",
  };

  static final String[] BAD_FRAGMENTS = {"?", ";", "`", "\"", "\"\\q\"", "(*", "\u00e9", "\f"};

  record Dump(String text, boolean comparable) {}

  static Path sources;
  static Path dumps;
  static int written = 0;

  public static void main(String[] args) throws Exception {
    Path out = Path.of(args[0]);
    sources = Files.createDirectories(out.resolve("sources"));
    dumps = Files.createDirectories(out.resolve("dumps"));

    int examples = 0;
    try (Stream<Path> walk = Files.walk(Path.of(args[1]))) {
      for (Path path : walk.filter(p -> p.toString().endsWith(".tla")).sorted().toList()) {
        Dump dump = dump(Files.readAllBytes(path));
        if (!dump.comparable()) throw new IllegalStateException("not comparable: " + path);
        write(path, dump);
        examples++;
      }
    }

    int operators = operatorCase();

    int generated = Integer.parseInt(args[2]);
    Random random = new Random(SEED);
    for (int made = 0; made < generated; ) {
      byte[] source = generate(random);
      Dump dump = dump(source);
      if (!dump.comparable()) continue;
      write(Files.write(sources.resolve("generated-" + made + ".tla"), source), dump);
      made++;
    }
    System.out.printf(
        "SANY lexed %d example files, %d operator spellings and %d generated files%n",
        examples, operators, generated);
  }

  static void write(Path source, Dump dump) throws IOException {
    String text = source.toAbsolutePath() + "\n" + dump.text();
    Files.writeString(dumps.resolve(written++ + ".tokens"), text);
  }

  static TreeSet<String> operatorSpellings() throws ReflectiveOperationException {
    Field table = Operators.class.getDeclaredField("DefinitionTable");
    table.setAccessible(true);
    TreeSet<String> spellings = new TreeSet<>();
    for (Object spelling : ((Map<?, ?>) table.get(null)).keySet()) spellings.add(spelling.toString());
    return spellings;
  }

  static int operatorCase() throws Exception {
    TreeSet<String> spellings = operatorSpellings();
    String source = "---- MODULE Operators ----\n" + String.join("\n", spellings) + "\n====\n";
    Dump dump = dump(source.getBytes(StandardCharsets.UTF_8));
    long lines = dump.text().lines().count();
    if (lines != spellings.size() + 4) {
      throw new IllegalStateException("an operator is not one token:\n" + dump.text());
    }
    write(Files.writeString(sources.resolve("operators.tla"), source), dump);
    return spellings.size();
  }

  static byte[] generate(Random random) throws IOException {
    ByteArrayOutputStream source = new ByteArrayOutputStream();
    StringBuilder text = new StringBuilder();
    if (random.nextInt(8) == 0) text.append("--->\nx ");
    text.append("---- MODULE M ----\n");
    for (int left = 1 + random.nextInt(30); left > 0; left--) {
      String[] from = random.nextInt(120) == 0 ? BAD_FRAGMENTS : FRAGMENTS;
      text.append(from[random.nextInt(from.length)]);
      if (random.nextInt(3) == 0) text.append(' ');
      if (random.nextInt(12) == 0) {
        byte[] malformed = new byte[1 + random.nextInt(6)];
        for (int i = 0; i < malformed.length; i++) malformed[i] = (byte) (128 + random.nextInt(128));
        source.write(text.append("(*").toString().getBytes(StandardCharsets.UTF_8));
        source.write(malformed);
        text = new StringBuilder("*)");
      }
    }
    source.write(text.append('\n').toString().getBytes(StandardCharsets.UTF_8));
    return source.toByteArray();
  }

  /** A comment left open by an earlier file would otherwise change how the next one nests. */
  static void forgetOpenComments() throws ReflectiveOperationException {
    Field brackets = TLAplusParserTokenManager.class.getDeclaredField("bracketCount");
    brackets.setAccessible(true);
    brackets.setInt(null, 0);
  }

  static int countInFirstModule(byte[] source) throws ReflectiveOperationException {
    forgetOpenComments();
    TLAplusParserTokenManager manager =
        new TLAplusParserTokenManager(new SimpleCharStream(new ByteArrayInputStream(source)));
    int depth = 0;
    int found = 0;
    do {
      Token token = manager.getNextToken();
      if (token.kind == _BM0 || token.kind == _BM1 || token.kind == _BM2) depth++;
      if (depth > 0) found++;
      if (token.kind == END_MODULE) depth--;
    } while (found == 0 || depth > 0);
    return found;
  }

  static Dump dump(byte[] source) throws Exception {
    forgetOpenComments();
    TLAplusParserTokenManager manager =
        new TLAplusParserTokenManager(
            new SimpleCharStream(new ByteArrayInputStream(source), "UTF-8", 1, 1));
    StringBuilder out = new StringBuilder();
    int depth = 0;
    try {
      while (true) {
        Token token = manager.getNextToken();
        if (token.kind == EOF) return new Dump(out.toString(), true);
        if (token.kind == DEFBREAK || token.kind == BAND || token.kind == BOR) {
          return new Dump("", false);
        }
        if (token.kind == _BM0 || token.kind == _BM1 || token.kind == _BM2) depth++;
        if (depth == 0) continue;
        out.append(token.beginLine).append(':').append(token.beginColumn).append('\t');
        out.append(classOf(token)).append('\t').append(token.image).append('\n');
        if (token.kind == END_MODULE && --depth == 0) manager.SwitchTo(DEFAULT);
      }
    } catch (TokenMgrError e) {
      return new Dump("error\n", true);
    }
  }

  static String classOf(Token token) {
    switch (token.kind) {
      case _BM0: case _BM1: case _BM2: return "start";
      case END_MODULE: return "end";
      case SEPARATOR: return "separator";
      case NUMBER_LITERAL: return "integer";
      case STRING_LITERAL: return "string";
      case IDENTIFIER: return token.image.equals("@") ? "punctuation" : "identifier";
      case ProofStepLexeme: return "step named";
      case ProofImplicitStepLexeme: return "step implicit";
      case ProofStepDotLexeme: return "step dotted";
      case BareLevelLexeme: return "step bare";
      case UnnumberedStepLexeme: return "step unnamed";
      case EXISTS: case FORALL: case T_EXISTS: case T_FORALL: return "punctuation";
      default:
    }
    if (token.kind >= ACTION && token.kind <= WITH) return "keyword";
    if (token.kind >= COMMA && token.kind <= MAPTO) return "punctuation";
    if (token.kind >= op_57 && token.kind <= op_119) {
      return "operator " + Operators.resolveSynonym(UniqueString.uniqueStringOf(token.image));
    }
    throw new IllegalStateException("unclassified token " + tokenImage[token.kind]);
  }
}

import java.io.StringReader;
import java.nio.charset.StandardCharsets;
import java.util.ArrayList;
import java.util.LinkedHashSet;
import java.util.List;
import java.util.Random;
import java.util.Set;
import tla2sany.parser.SimpleCharStream;
import tla2sany.parser.SyntaxTreeNode;
import tla2sany.parser.TLAplusParserConstants;
import tla2sany.parser.TLAplusParserTokenManager;
import tla2sany.parser.Token;
import tla2sany.parser.TokenMgrError;
import tla2sany.st.Location;
import tla2sany.st.SyntaxTreeConstants;

/**
 * Small modules with a few random edits, most often one. They are corpus cases and pieces cut from
 * larger modules, so that an error in one place does not hide the rest.
 */
final class Mutants implements SyntaxTreeConstants, TLAplusParserConstants {
  static final int FRAGMENTS = 6000;
  static final int LEAST_TOKENS = 5;
  static final int MOST_TOKENS = 60;
  static final String HEADER = "---- MODULE M ----\n";
  static final String FOOTER = "\n====\n";

  static final String[] INSERTIONS = {
    "ACTION", "ASSUME", "[]ASSUME", "ASSUMPTION", "AXIOM", "BY", "CASE", "CHOOSE", "CONSTANT", "DEF",
    "DEFINE", "ELSE", "EXCEPT", "EXTENDS", "HAVE", "HIDE", "IF", "IN", "INSTANCE", "LAMBDA", "LEMMA",
    "LET", "LOCAL", "MODULE", "NEW", "OBVIOUS", "OMITTED", "ONLY", "OTHER", "PICK", "PROOF", "PROVE",
    "[]PROVE", "QED", "RECURSIVE", "SF_", "STATE", "SUFFICES", "TAKE", "TEMPORAL", "THEN", "THEOREM",
    "USE", "VARIABLE", "WF_", "WITH", "WITNESS", "TRUE", "x", "y", "f", "1", "2.5", "\\b1", "\"s\"", "@",
    "F(x)", "lab ::", "lab(x) ::", "x ==", "f[x \\in S] ==", "x + y ==", "I == INSTANCE M", "y <- 1",
    "NEW x \\in S,", "LAMBDA x : x", "\\A x \\in S :", "\\E x, y :", "\\AA x :", "\\EE x :", "<<x, y>>",
    "<<x, y>> \\in S", "{x \\in S}", "{x : x \\in S}", "[x \\in S |-> x]", "[x |-> 1]", "[x : S]", "[S -> T]",
    "[f EXCEPT ![1] = 2]", "[A]_x", "<<A>>_x", "WF_x(A)", "SF_<<x, y>>(A)", "I!", "!x", "!(x)", "!<<", "!>>",
    "!:", "!@", "!1", ".x", "[x]", "'", "^+", "(", ")", "[", "]", "]_", "{", "}", "<<", ">>", ">>_", ",", ":",
    "::", "==", "!", ".", "_", "->", "<-", "|->", "-", "-.", "~", "[]", "<>", "ENABLED", "UNCHANGED",
    "SUBSET", "UNION", "DOMAIN", "/\\", "\\/", "\\land", "\\lor", "=>", "=", "#", "<", ">", "\\in", "\\notin",
    "\\cup", "\\", "+", "*", "/", "^", "\\X", "\\times", "..", "\\o", "@@", ":>", "|", "<1>", "<1>a", "<1>a.",
    "<1>.", "<2>1", "<0>", "<*>", "<*>a", "<+>", "<+>a", "<1> QED", "<1>a QED", "<*> QED", "<2> QED",
    "<1>b. TAKE x \\in S", "<1>c. PICK x : x", "<1>d. HAVE x", "<1>e. CASE x", "<1> USE x DEF y", "----",
    "====", "---- MODULE N ----", "\\* c\n", "(* c *)",
  };

  private final Random random;
  private final List<SanyShapes.Source> cases;
  private final List<SanyShapes.Source> fragments = new ArrayList<>();

  Mutants(List<SanyShapes.Source> cases, List<SanyShapes.Source> modules, long seed)
      throws ReflectiveOperationException {
    this.cases = cases;
    this.random = new Random(seed);
    List<List<SanyShapes.Source>> byKind = List.of(new ArrayList<>(), new ArrayList<>(), new ArrayList<>());
    for (SanyShapes.Source module : modules) {
      String text = withoutTabs(new String(module.bytes(), StandardCharsets.UTF_8));
      SyntaxTreeNode root = SanyShapes.parse(text.getBytes(StandardCharsets.UTF_8));
      cut(root, new Fragmenter(module.name(), text.split("\n", -1)), byKind);
    }
    Set<String> seen = new LinkedHashSet<>();
    for (List<SanyShapes.Source> kind : byKind) {
      for (int taken = 0; taken < FRAGMENTS / byKind.size() && !kind.isEmpty(); ) {
        SanyShapes.Source picked = kind.remove(random.nextInt(kind.size()));
        if (!seen.add(new String(picked.bytes(), StandardCharsets.UTF_8))) continue;
        if (SanyShapes.parse(picked.bytes()) == null) continue;
        fragments.add(picked);
        taken++;
      }
    }
  }

  List<SanyShapes.Source> make(int count) throws ReflectiveOperationException {
    List<SanyShapes.Source> made = new ArrayList<>();
    while (made.size() < count) {
      List<SanyShapes.Source> pool = random.nextInt(3) == 0 ? cases : fragments;
      SanyShapes.Source original = pool.get(random.nextInt(pool.size()));
      String text = new String(original.bytes(), StandardCharsets.UTF_8);
      do text = edit(text); while (random.nextInt(3) == 0);
      made.add(new SanyShapes.Source("mutant " + made.size() + " of " + original.name(), text));
    }
    return made;
  }

  /** Cuts whole lines and columns out of a module, because columns decide how a junction list nests. */
  private record Fragmenter(String name, String[] lines) {
    String cut(SyntaxTreeNode node) {
      Location place = node.getLocation();
      StringBuilder text = new StringBuilder();
      for (int line = place.beginLine(); line <= place.endLine(); line++) {
        String source = lines[line - 1];
        int from = line == place.beginLine() ? place.beginColumn() - 1 : 0;
        int to = line == place.endLine() ? Math.min(place.endColumn(), source.length()) : source.length();
        text.append(" ".repeat(from)).append(source, from, to).append('\n');
      }
      return text.toString();
    }
  }

  private static void cut(SyntaxTreeNode node, Fragmenter from, List<List<SanyShapes.Source>> byKind) {
    for (SyntaxTreeNode heir : node.getHeirs()) cut(heir, from, byKind);
    int kind = kindOf(node);
    if (kind < 0) return;
    int tokens = leaves(node, MOST_TOKENS + 1);
    if (tokens < LEAST_TOKENS || tokens > MOST_TOKENS) return;
    String text = from.cut(node);
    if (kind == 1) {
      boolean last = node.getHeirs()[1].isKind(N_QEDStep);
      String step = node.getHeirs()[0].getImage();
      text = "THEOREM TRUE\n" + text + (last ? "" : step.substring(0, step.indexOf('>') + 1) + " QED\n");
    } else if (kind == 2) {
      text = "x ==\n" + text;
    }
    Location place = node.getLocation();
    byKind.get(kind).add(new SanyShapes.Source(from.name() + ":" + place.beginLine(), HEADER + text + FOOTER.substring(1)));
  }

  private static int kindOf(SyntaxTreeNode node) {
    return switch (node.getKind()) {
      case N_VariableDeclaration, N_ParamDeclaration, N_Recursive, N_OperatorDefinition,
          N_FunctionDefinition, N_ModuleDefinition, N_Instance, N_Assumption, N_Theorem, N_UseOrHide,
          N_Module -> 0;
      case N_ProofStep -> 1;
      case N_ConjList, N_DisjList, N_InfixExpr, N_PrefixExpr, N_Case, N_IfThenElse, N_LetIn, N_BoundQuant,
          N_UnboundQuant, N_UnboundOrBoundChoose, N_Except, N_FcnConst, N_SetOfFcns, N_SetOfAll, N_SubsetOf,
          N_RcdConstructor, N_SetOfRcds, N_FcnAppl, N_ActionExpr, N_FairnessExpr, N_Times, N_Label,
          N_OpApplication, N_RecordComponent -> 2;
      default -> -1;
    };
  }

  private static int leaves(SyntaxTreeNode node, int limit) {
    SyntaxTreeNode[] heirs = node.getHeirs();
    if (heirs.length == 0) return 1;
    int found = 0;
    for (SyntaxTreeNode heir : heirs) {
      if (found >= limit) break;
      found += leaves(heir, limit - found);
    }
    return found;
  }

  private static String withoutTabs(String text) {
    StringBuilder out = new StringBuilder();
    int column = 0;
    for (char c : text.replace("\r\n", "\n").replace('\r', '\n').toCharArray()) {
      if (c == '\t') {
        do {
          out.append(' ');
          column++;
        } while (column % 8 != 0);
      } else {
        out.append(c);
        column = c == '\n' ? 0 : column + 1;
      }
    }
    return out.toString();
  }

  private record Piece(int start, int end) {}

  /** The place of each token after the header, or nothing when the text does not lex. */
  private static List<Piece> pieces(String text) throws ReflectiveOperationException {
    SanyTokens.forgetOpenComments();
    List<Integer> lineStarts = new ArrayList<>(List.of(0));
    for (int i = 0; i < text.length(); i++) if (text.charAt(i) == '\n') lineStarts.add(i + 1);
    TLAplusParserTokenManager manager = new TLAplusParserTokenManager(
        new SimpleCharStream(new StringReader(text), 1, 1));
    List<Piece> pieces = new ArrayList<>();
    try {
      for (Token token = manager.getNextToken(); token.kind != EOF; token = manager.getNextToken()) {
        pieces.add(new Piece(
            lineStarts.get(token.beginLine - 1) + token.beginColumn - 1,
            lineStarts.get(token.endLine - 1) + token.endColumn));
      }
    } catch (TokenMgrError e) {
      return List.of();
    }
    return pieces.size() > 4 ? pieces.subList(3, pieces.size() - 1) : List.of();
  }

  private String edit(String text) throws ReflectiveOperationException {
    List<Piece> pieces = pieces(text);
    if (pieces.isEmpty()) return text;
    int at = random.nextInt(pieces.size());
    Piece here = pieces.get(at);
    Piece there = pieces.get(random.nextInt(3) == 0 || at + 1 == pieces.size()
        ? random.nextInt(pieces.size()) : at + 1);
    String image = text.substring(here.start(), here.end());
    String other = text.substring(there.start(), there.end());
    String inserted = INSERTIONS[random.nextInt(INSERTIONS.length)];
    return switch (random.nextInt(12)) {
      case 0, 1 -> replace(text, here, " ".repeat(image.length()));
      case 2 -> replace(text, here, image + " " + image);
      case 3 -> replace(text, here, other);
      case 4 -> here.start() < there.start()
          ? replace(replace(text, there, image), here, other)
          : replace(replace(text, here, other), there, image);
      case 5, 6 -> replace(text, here, inserted);
      case 7, 8 -> replace(text, here, inserted + " " + image);
      case 9 -> replace(text, here, "\n" + " ".repeat(random.nextInt(12)) + image);
      default -> shiftLine(text, here);
    };
  }

  private static String replace(String text, Piece piece, String by) {
    return text.substring(0, piece.start()) + by + text.substring(piece.end());
  }

  private String shiftLine(String text, Piece piece) {
    int start = text.lastIndexOf('\n', piece.start() - 1) + 1;
    int indent = start;
    while (text.charAt(indent) == ' ') indent++;
    int by = 1 + random.nextInt(3);
    return random.nextBoolean()
        ? text.substring(0, start) + " ".repeat(by) + text.substring(start)
        : text.substring(0, start) + text.substring(Math.min(indent, start + by));
  }
}

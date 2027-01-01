import java.io.ByteArrayInputStream;
import java.nio.charset.StandardCharsets;
import java.util.ArrayList;
import java.util.List;
import java.util.Map;
import java.util.Random;
import java.util.Set;
import java.util.TreeMap;
import java.util.TreeSet;
import tla2sany.parser.TLAplusParser;
import tla2sany.parser.TLAplusParserConstants;
import tla2sany.st.SyntaxTreeConstants;
import tla2sany.st.TreeNode;

/** The places of one module where an edit can change what names mean, which levels there are, or a proof. */
class ModuleEdits implements SyntaxTreeConstants {
  record Edit(String kind, String text) {}

  private record Piece(int start, int end) {}

  private record Items(Piece whole, List<Piece> items, boolean arguments) {}

  private interface Operation {
    String apply(Random random);
  }

  private static final String[] SELECTORS = {"!1", "!2", "!<<", "!>>", "!:", "!lab", "!1!1", "!(1)", "!@"};

  private static final String[] OPERATORS = {
    "LAMBDA p : p", "LAMBDA p, q : p", "=", "\\in", "SUBSET", "ENABLED", "1", "{}", "TRUE'",
  };

  /** `#` stands for the expression. */
  private static final String[] LEVELS = {
    "(#)'", "[](#)", "<>(#)", "ENABLED (#)", "UNCHANGED (#)", "[][#]_(#)", "[#]_(#)", "<<#>>_(#)", "WF_(#)(#)",
    "(#) ~> (#)", "{#}", "(#) /\\ [](#)",
  };

  private static final String[] INFIX = {"/\\", "\\/", "=>", "<=>", "~>", "-+->", "=", "#", "\\in", "\\cdot"};

  private static final String[] STEPS = {"HAVE ", "CASE ", "SUFFICES ", "WITNESS ", "PICK new : ", "USE ", "HIDE "};

  private static final String[] DECLARATIONS = {
    "NEW ", "NEW STATE ", "NEW ACTION ", "NEW TEMPORAL ", "NEW VARIABLE ", "CONSTANT ",
  };

  private final String text;
  private final List<Integer> lineStarts = new ArrayList<>(List.of(0));
  private final List<Piece> uses = new ArrayList<>();
  private final List<Piece> declarations = new ArrayList<>();
  private final List<Piece> parameters = new ArrayList<>();
  private final List<Piece> expressions = new ArrayList<>();
  private final List<Piece> applicable = new ArrayList<>();
  private final List<Piece> targets = new ArrayList<>();
  private final List<Piece> infixes = new ArrayList<>();
  private final List<Piece> operands = new ArrayList<>();
  private final List<Piece> stepNames = new ArrayList<>();
  private final List<Piece> claims = new ArrayList<>();
  private final List<Piece> newNames = new ArrayList<>();
  private final List<Items> lists = new ArrayList<>();
  private final List<List<Piece>> bodies = new ArrayList<>();
  private final Set<String> names = new TreeSet<>();
  private final Map<String, Operation> operations = new TreeMap<>();
  private final List<String> aboutLevels = new ArrayList<>();

  ModuleEdits(String text) throws ReflectiveOperationException {
    this.text = text;
    for (int i = 0; i < text.length(); i++) if (text.charAt(i) == '\n') lineStarts.add(i + 1);
    SanyResolve.forgetOpenComments();
    TLAplusParser parser = new TLAplusParser(
        new ByteArrayInputStream(text.getBytes(StandardCharsets.UTF_8)), "UTF-8");
    if (!parser.parse()) throw new IllegalArgumentException("SANY cannot parse the module");
    collect(parser.rootNode());
    nameOperations();
    nameListOperations();
    nameBodyOperations();
    nameExpressionOperations();
    Set<String> others = Set.copyOf(operations.keySet());
    nameLevelOperations();
    nameProofOperations();
    for (String kind : operations.keySet()) if (!others.contains(kind)) aboutLevels.add(kind);
  }

  /** One edit, or null when it changes nothing. Half of them are about levels and proofs. */
  Edit edit(Random random) {
    List<String> kinds = random.nextBoolean() && !aboutLevels.isEmpty()
        ? aboutLevels : List.copyOf(operations.keySet());
    String kind = kinds.get(random.nextInt(kinds.size()));
    String edited = operations.get(kind).apply(random);
    return edited == null || edited.equals(text) ? null : new Edit(kind, edited);
  }

  private void nameOperations() {
    offer("rename-use", uses, random -> replace(pick(uses, random), otherName(random)));
    offer("rename-declaration", declarations,
        random -> replace(pick(declarations, random), otherName(random)));
    offer("unknown-name", uses, random -> replace(pick(uses, random), "Nowhere"));
    offer("swap-names", uses, random -> swap(pick(uses, random), pick(uses, random)));
    offer("rename-target", targets, random -> replace(pick(targets, random), otherName(random)));
  }

  private void nameListOperations() {
    List<Items> arguments = lists.stream().filter(Items::arguments).toList();
    offer("drop-argument", arguments, random -> dropItem(pick(arguments, random), random));
    offer("add-argument", arguments, random -> addItem(pick(arguments, random), random));
    offer("drop-item", lists, random -> dropItem(pick(lists, random), random));
    offer("add-item", lists, random -> addItem(pick(lists, random), random));
    offer("operator-argument", arguments, random ->
        replace(pick(pick(arguments, random).items(), random), OPERATORS[random.nextInt(OPERATORS.length)]));
    offer("parameter-arity", parameters, random -> {
      Piece parameter = pick(parameters, random);
      return text.startsWith("(", parameter.end()) ? null : insert(parameter.end(), "(_)");
    });
  }

  private void nameBodyOperations() {
    offer("drop-definition", bodies, random -> replace(pick(pick(bodies, random), random), ""));
    offer("repeat-definition", bodies, random -> {
      List<Piece> body = pick(bodies, random);
      return insert(pick(body, random).start(), read(pick(body, random)) + "\n");
    });
    offer("swap-definitions", bodies, random -> {
      List<Piece> body = pick(bodies, random);
      return swap(pick(body, random), pick(body, random));
    });
    offer("toggle-local", bodies, random -> {
      Piece unit = pick(pick(bodies, random), random);
      return read(unit).startsWith("LOCAL ")
          ? replace(new Piece(unit.start(), unit.start() + 6), "") : insert(unit.start(), "LOCAL ");
    });
    offer("declare-recursive", bodies, random -> {
      String arity = random.nextBoolean() ? "" : random.nextBoolean() ? "(_)" : "(_, _)";
      return insert(pick(pick(bodies, random), random).start(), "RECURSIVE " + name(random) + arity + "\n");
    });
  }

  private void nameExpressionOperations() {
    offer("select", applicable, random ->
        insert(pick(applicable, random).end(), SELECTORS[random.nextInt(SELECTORS.length)]));
    offer("label", expressions, random -> {
      String parameters = random.nextBoolean() ? "" : "(" + name(random) + ")";
      Piece piece = pick(expressions, random);
      return replace(piece, "(lab" + parameters + ":: " + read(piece) + ")");
    });
    offer("bind", expressions, random -> {
      Piece piece = pick(expressions, random);
      return replace(piece, "(CHOOSE " + name(random) + " \\in {1} : " + read(piece) + ")");
    });
    offer("at", expressions, random -> replace(pick(expressions, random), "@"));
    offer("move-expression", expressions, random ->
        replace(pick(expressions, random), "(" + read(pick(expressions, random)) + ")"));
  }

  private void nameLevelOperations() {
    offer("level", expressions, random -> level(pick(expressions, random), random));
    // The domains of binders, the values of substitutions and the subscripts of actions.
    offer("operand-level", operands, random -> level(pick(operands, random), random));
    offer("infix", infixes, random -> replace(pick(infixes, random), INFIX[random.nextInt(INFIX.length)]));
  }

  private void nameProofOperations() {
    offer("step-name", stepNames, random -> replace(pick(stepNames, random), read(pick(stepNames, random))));
    offer("step-kind", claims, random -> insert(pick(claims, random).start(), STEPS[random.nextInt(STEPS.length)]));
    offer("new-level", newNames, random ->
        replace(pick(newNames, random), DECLARATIONS[random.nextInt(DECLARATIONS.length)]));
  }

  private String level(Piece piece, Random random) {
    return replace(piece, "(" + LEVELS[random.nextInt(LEVELS.length)].replace("#", read(piece)) + ")");
  }

  private void offer(String kind, List<?> places, Operation operation) {
    if (!places.isEmpty()) operations.put(kind, operation);
  }

  private void collect(TreeNode node) {
    switch (node.getKind()) {
      case TLAplusParserConstants.ProofStepLexeme, TLAplusParserConstants.ProofStepDotLexeme ->
          stepNames.add(piece(node));
      case N_AssertStep -> claims.add(piece(node));
      case N_NewSymb -> {
        int last = 0;
        while (!node.heirs()[last].isKind(N_IdentDecl) && last + 1 < node.heirs().length) last++;
        if (last > 0) newNames.add(new Piece(piece(node).start(), piece(node.heirs()[last]).start()));
      }
      case N_InfixExpr -> infixes.add(piece(node.heirs()[1]));
      case N_QuantBound, N_MaybeBound, N_ActionExpr -> {
        TreeNode[] heirs = node.heirs();
        if (heirs.length > 0) operands.add(piece(heirs[heirs.length - 1]));
      }
      case TLAplusParserConstants.IDENTIFIER -> {
        declarations.add(piece(node));
        names.add(node.getImage());
      }
      case N_GeneralId -> {
        TreeNode name = node.heirs()[1];
        expressions.add(piece(node));
        applicable.add(piece(node));
        if (name.isKind(TLAplusParserConstants.IDENTIFIER) && !name.getImage().equals("@")) {
          uses.add(piece(name));
          names.add(name.getImage());
        }
        collect(node.heirs()[0]);
        return;
      }
      case N_Body, N_LetDefinitions -> {
        if (node.heirs().length > 0) bodies.add(pieces(node.heirs()));
      }
      case N_IdentDecl -> parameters.add(piece(node));
      case N_Substitution -> {
        targets.add(piece(node.heirs()[0]));
        operands.add(piece(node.heirs()[2]));
      }
      case N_OpApplication -> applicable.add(piece(node));
      default -> { }
    }
    if (isExpression(node)) expressions.add(piece(node));
    collectList(node);
    for (TreeNode heir : node.heirs()) collect(heir);
  }

  private static boolean isExpression(TreeNode node) {
    return switch (node.getKind()) {
      case N_OpApplication, N_InfixExpr, N_Number, N_String, N_Tuple, N_SetEnumerate, N_ParenExpr,
          N_FcnAppl, N_IfThenElse, N_RecordComponent, N_PostfixExpr, N_FcnConst, N_SetOfAll -> true;
      default -> false;
    };
  }

  private void collectList(TreeNode node) {
    TreeNode[] heirs = node.heirs();
    List<TreeNode> items = new ArrayList<>();
    for (int i = 1; i < heirs.length; i++) {
      boolean afterComma = heirs[i - 1].getImage().equals(",");
      boolean beforeComma = i + 1 < heirs.length && heirs[i + 1].getImage().equals(",");
      if (afterComma || beforeComma) items.add(heirs[i]);
    }
    boolean arguments = node.isKind(N_OpArgs);
    if (arguments && items.isEmpty()) items.add(heirs[1]);
    if (!items.isEmpty()) {
      lists.add(new Items(piece(node), pieces(items.toArray(TreeNode[]::new)), arguments));
    }
  }

  private String dropItem(Items list, Random random) {
    List<Piece> items = list.items();
    if (items.size() == 1) return replace(list.whole(), "");
    int at = random.nextInt(items.size());
    return at == 0 ? replace(new Piece(items.get(0).start(), items.get(1).start()), "")
        : replace(new Piece(items.get(at - 1).end(), items.get(at).end()), "");
  }

  private String addItem(Items list, Random random) {
    return insert(pick(list.items(), random).end(), ", " + read(pick(list.items(), random)));
  }

  private String otherName(Random random) {
    return random.nextInt(8) == 0 ? "Nowhere" : name(random);
  }

  private String name(Random random) {
    return pick(List.copyOf(names), random);
  }

  private static <T> T pick(List<T> list, Random random) {
    return list.get(random.nextInt(list.size()));
  }

  private String read(Piece piece) {
    return text.substring(piece.start(), piece.end());
  }

  private String insert(int at, String added) {
    return text.substring(0, at) + added + text.substring(at);
  }

  private String replace(Piece piece, String replacement) {
    return text.substring(0, piece.start()) + replacement + text.substring(piece.end());
  }

  private String swap(Piece one, Piece other) {
    if (one.start() > other.start()) return swap(other, one);
    if (one.end() > other.start()) return null;
    return text.substring(0, one.start()) + read(other) + text.substring(one.end(), other.start())
        + read(one) + text.substring(other.end());
  }

  private List<Piece> pieces(TreeNode[] nodes) {
    List<Piece> pieces = new ArrayList<>();
    for (TreeNode node : nodes) pieces.add(piece(node));
    return pieces;
  }

  private Piece piece(TreeNode node) {
    TreeNode last = node;
    while (last.heirs().length > 0) last = last.heirs()[last.heirs().length - 1];
    var first = SanyReferences.start(node);
    var end = last.getLocation();
    return new Piece(lineStarts.get(first.beginLine() - 1) + first.beginColumn() - 1,
        lineStarts.get(end.endLine() - 1) + end.endColumn());
  }
}

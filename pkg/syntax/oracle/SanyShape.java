// Ported from tlaplus/tlaplus: tlatools/org.lamport.tlatools/test/tla2sany/parser/TlaPlusParserOutputTranslator.java
// MIT license, see THIRD-PARTY-NOTICES.md

import tla2sany.parser.Operators;
import tla2sany.parser.SyntaxTreeNode;
import tla2sany.parser.TLAplusParserConstants;
import tla2sany.st.SyntaxTreeConstants;
import util.UniqueString;

/**
 * Prints the tree of SANY's parser as an S-expression that shows every grouping. shape_tests.blood
 * prints our tree in the same form.
 */
final class SanyShape implements SyntaxTreeConstants, TLAplusParserConstants {
  static final String ABSENT = "-";

  private final StringBuilder out = new StringBuilder();

  static String of(SyntaxTreeNode module) {
    SanyShape shape = new SanyShape();
    shape.module(module);
    return shape.out.append('\n').toString();
  }

  /** The children of a node, read from left to right. */
  private static final class Heirs {
    final SyntaxTreeNode parent;
    final SyntaxTreeNode[] nodes;
    int next = 0;

    Heirs(SyntaxTreeNode parent) {
      this.parent = parent;
      this.nodes = parent.getHeirs();
    }

    boolean done() {
      return next == nodes.length;
    }

    boolean at(int kind) {
      return !done() && nodes[next].isKind(kind);
    }

    boolean skip(int kind) {
      if (!at(kind)) return false;
      next++;
      return true;
    }

    SyntaxTreeNode take() {
      if (done()) throw unexpected(parent, "it has too few children");
      return nodes[next++];
    }

    SyntaxTreeNode take(int kind) {
      if (!at(kind)) throw unexpected(parent, "child " + next + " is not of kind " + kind);
      return nodes[next++];
    }

    void end() {
      if (!done()) throw unexpected(parent, "child " + next + " is not expected");
    }
  }

  /** SANY's grammar accepted something that means nothing, and left it to its semantic phase. */
  static final class Malformed extends RuntimeException {
    Malformed(String why) {
      super(why);
    }
  }

  static IllegalStateException unexpected(SyntaxTreeNode node, String why) {
    return new IllegalStateException(
        "SANY tree node of kind " + node.getKind() + " `" + node.getImage() + "` at "
            + node.getLocation() + ": " + why);
  }

  private void open(String tag) {
    space();
    out.append('(').append(tag);
  }

  private void close() {
    out.append(')');
  }

  private void atom(String text) {
    space();
    out.append(text);
  }

  private void line() {
    out.append('\n');
  }

  private void space() {
    if (out.length() == 0) return;
    char last = out.charAt(out.length() - 1);
    if (last != '\n') out.append(' ');
  }

  private void module(SyntaxTreeNode node) {
    Heirs heirs = new Heirs(node);
    SyntaxTreeNode begin = heirs.take(N_BeginModule);
    SyntaxTreeNode extended = heirs.take(N_Extends);
    SyntaxTreeNode body = heirs.take(N_Body);
    heirs.take(N_EndModule);
    heirs.end();
    open("module");
    symbol(begin.getHeirs()[1]);
    open("extends");
    Heirs names = new Heirs(extended);
    if (names.skip(EXTENDS)) names(names);
    names.end();
    close();
    for (SyntaxTreeNode unit : body.getHeirs()) {
      if (unit.isKind(SEPARATOR)) continue;
      line();
      unit(unit);
    }
    close();
  }

  private void unit(SyntaxTreeNode node) {
    Heirs heirs = new Heirs(node);
    switch (node.getKind()) {
      case N_Module:
        module(node);
        return;
      case N_VariableDeclaration:
        heirs.take(VARIABLE);
        open("variables");
        names(heirs);
        break;
      case N_ParamDeclaration:
        heirs.take(N_ConsDecl);
        open("constants");
        declarations(heirs);
        break;
      case N_Recursive:
        recursive(node);
        return;
      case N_OperatorDefinition:
      case N_FunctionDefinition:
      case N_ModuleDefinition:
        definition(node);
        return;
      case N_Instance: {
        boolean local = heirs.skip(LOCAL);
        if (local) open("local");
        instance(heirs.take(N_NonLocalInstance));
        heirs.end();
        if (local) close();
        return;
      }
      case N_Assumption:
        if (!heirs.skip(ASSUME)) heirs.take(ASSUMPTION);
        open("assume");
        optionalName(heirs);
        expression(heirs.take());
        break;
      case N_Theorem:
        if (!heirs.skip(THEOREM)) heirs.take(PROPOSITION);
        open("theorem");
        optionalName(heirs);
        assertion(heirs.take());
        optionalProof(heirs);
        break;
      case N_UseOrHide:
        facts(node);
        return;
      default:
        throw unexpected(node, "it is not a unit");
    }
    heirs.end();
    close();
  }

  private void recursive(SyntaxTreeNode node) {
    Heirs heirs = new Heirs(node);
    heirs.take(RECURSIVE);
    open("recursive");
    declarations(heirs);
    heirs.end();
    close();
  }

  private void optionalName(Heirs heirs) {
    if (heirs.nodes.length > heirs.next + 1 && heirs.nodes[heirs.next + 1].isKind(DEF)) {
      symbol(heirs.take(IDENTIFIER));
      heirs.take(DEF);
    } else {
      atom(ABSENT);
    }
  }

  private void names(Heirs heirs) {
    do symbol(heirs.take(IDENTIFIER)); while (heirs.skip(COMMA));
  }

  private void nameList(String tag, Heirs heirs) {
    open(tag);
    names(heirs);
    close();
  }

  private void declarations(Heirs heirs) {
    do declaration(heirs.take()); while (heirs.skip(COMMA));
  }

  private void declaration(SyntaxTreeNode node) {
    SyntaxTreeNode name = null;
    int arity = 0;
    for (SyntaxTreeNode heir : node.getHeirs()) {
      switch (heir.getKind()) {
        case US: arity++; break;
        case LBR: case RBR: case COMMA: break;
        case IDENTIFIER: case N_NonExpPrefixOp: case N_InfixOp: case N_PostfixOp: name = heir; break;
        default: throw unexpected(heir, "it is not part of a declaration");
      }
    }
    open("declare");
    symbol(name);
    atom(Integer.toString(arity));
    close();
  }

  private void definition(SyntaxTreeNode node) {
    Heirs heirs = new Heirs(node);
    boolean local = heirs.skip(LOCAL);
    if (local) open("local");
    if (node.isKind(N_FunctionDefinition)) {
      open("define-function");
      symbol(heirs.take(IDENTIFIER));
      heirs.take(LSB);
      bounds(heirs);
      heirs.take(RSB);
      heirs.take(DEF);
      expression(heirs.take());
    } else {
      open(node.isKind(N_ModuleDefinition) ? "define-instance" : "define");
      leftSide(heirs.take());
      heirs.take(DEF);
      if (node.isKind(N_ModuleDefinition)) instance(heirs.take(N_NonLocalInstance));
      else expression(heirs.take());
    }
    heirs.end();
    close();
    if (local) close();
  }

  private void leftSide(SyntaxTreeNode node) {
    SyntaxTreeNode[] heirs = node.getHeirs();
    switch (node.getKind()) {
      case N_IdentLHS: {
        Heirs rest = new Heirs(node);
        symbol(rest.take(IDENTIFIER));
        open("parameters");
        if (rest.skip(LBR)) {
          declarations(rest);
          rest.take(RBR);
        }
        rest.end();
        close();
        return;
      }
      case N_PrefixLHS: operands(heirs[0], heirs[1]); return;
      case N_InfixLHS: operands(heirs[1], heirs[0], heirs[2]); return;
      case N_PostfixLHS: operands(heirs[1], heirs[0]); return;
      default: throw unexpected(node, "it is not the left side of a definition");
    }
  }

  private void operands(SyntaxTreeNode operator, SyntaxTreeNode... names) {
    symbol(operator);
    open("parameters");
    for (SyntaxTreeNode name : names) {
      open("declare");
      symbol(name);
      atom("0");
      close();
    }
    close();
  }

  private void instance(SyntaxTreeNode node) {
    Heirs heirs = new Heirs(node);
    heirs.take(INSTANCE);
    open("instance");
    symbol(heirs.take(IDENTIFIER));
    if (heirs.skip(WITH)) {
      do {
        Heirs substitution = new Heirs(heirs.take(N_Substitution));
        open("substitute");
        symbol(substitution.take());
        substitution.take(SUBSTITUTE);
        expression(substitution.take());
        substitution.end();
        close();
      } while (heirs.skip(COMMA));
    }
    heirs.end();
    close();
  }

  private void symbol(SyntaxTreeNode node) {
    switch (node.getKind()) {
      case IDENTIFIER: atom(node.getImage()); return;
      case ProofStepLexeme:
      case ProofImplicitStepLexeme:
        atom(step(node.getImage()));
        return;
      default: operator(node, false);
    }
  }

  private void operator(SyntaxTreeNode node, boolean prefix) {
    String image = node.getImage();
    if (Operators.getOperator(UniqueString.uniqueStringOf(image)) == null) {
      throw unexpected(node, "it is not an operator");
    }
    String canonical = Operators.resolveSynonym(UniqueString.uniqueStringOf(image)).toString();
    atom("op:" + (prefix && canonical.equals("-") ? "-." : canonical));
  }

  /** SANY replaces `*` in a definition of a step, but leaves the leading zeros of a reference. */
  private static String step(String image) {
    int close = image.indexOf('>');
    return "<" + Integer.parseInt(image.substring(1, close)) + image.substring(close);
  }

  private void bounds(Heirs heirs) {
    do bound(heirs.take(N_QuantBound)); while (heirs.skip(COMMA));
  }

  private void bound(SyntaxTreeNode node) {
    Heirs heirs = new Heirs(node);
    open("in");
    binder(heirs);
    heirs.take(T_IN);
    expression(heirs.take());
    heirs.end();
    close();
  }

  private void binder(Heirs heirs) {
    if (heirs.at(N_IdentifierTuple)) {
      Heirs tuple = new Heirs(heirs.take());
      tuple.take(LAB);
      open("tuple-names");
      if (!tuple.at(RAB)) names(tuple);
      tuple.take(RAB);
      tuple.end();
      close();
    } else {
      nameList("names", heirs);
    }
  }

  private void operator(String tag, SyntaxTreeNode operator, boolean prefix, SyntaxTreeNode... operands) {
    open(tag);
    operator(operator.getHeirs()[1], prefix);
    for (SyntaxTreeNode operand : operands) expression(operand);
    close();
  }

  private void expressions(Heirs heirs) {
    do expression(heirs.take()); while (heirs.skip(COMMA));
  }

  private void arguments(SyntaxTreeNode opArgs) {
    Heirs heirs = new Heirs(opArgs);
    heirs.take(LBR);
    expressions(heirs);
    heirs.take(RBR);
    heirs.end();
  }

  private void expression(SyntaxTreeNode node) {
    Heirs heirs = new Heirs(node);
    switch (node.getKind()) {
      case N_ParenExpr:
        expression(heirs.nodes[1]);
        return;
      case N_GeneralId:
        path(node, null);
        return;
      case N_OpApplication:
        path(heirs.take(N_GeneralId), heirs.take(N_OpArgs));
        heirs.end();
        return;
      case N_GenInfixOp:
      case N_GenNonExpPrefixOp:
      case N_GenPostfixOp:
        symbol(heirs.nodes[1]);
        return;
      case N_Number:
        number(node);
        return;
      case N_Real:
        open("decimal");
        out.append(' ');
        for (SyntaxTreeNode part : heirs.nodes) out.append(part.getImage());
        close();
        return;
      case N_String:
        string(node.getImage());
        return;
      case N_PrefixExpr:
        operator("prefix", heirs.nodes[0], true, heirs.nodes[1]);
        return;
      case N_InfixExpr:
        operator("infix", heirs.nodes[1], false, heirs.nodes[0], heirs.nodes[2]);
        return;
      case N_PostfixExpr:
        operator("postfix", heirs.nodes[1], false, heirs.nodes[0]);
        return;
      case N_Times:
        open("product");
        for (int i = 0; i < heirs.nodes.length; i += 2) expression(heirs.nodes[i]);
        close();
        return;
      case N_ConjList:
      case N_DisjList:
        open(node.isKind(N_ConjList) ? "conjunction" : "disjunction");
        for (SyntaxTreeNode item : heirs.nodes) expression(item.getHeirs()[1]);
        close();
        return;
      case N_Tuple:
        open("tuple");
        heirs.take(LAB);
        if (!heirs.at(RAB)) expressions(heirs);
        heirs.take(RAB);
        break;
      case N_SetEnumerate:
        open("set");
        heirs.take(LBC);
        if (!heirs.at(RBC)) expressions(heirs);
        heirs.take(RBC);
        break;
      case N_SubsetOf:
        open("filter");
        heirs.take(LBC);
        open("in");
        binder(heirs);
        heirs.take(T_IN);
        expression(heirs.take());
        close();
        heirs.take(COLON);
        expression(heirs.take());
        heirs.take(RBC);
        break;
      case N_SetOfAll:
        open("map");
        heirs.take(LBC);
        expression(heirs.take());
        heirs.take(COLON);
        bounds(heirs);
        heirs.take(RBC);
        break;
      case N_FcnConst:
        open("function");
        heirs.take(LSB);
        bounds(heirs);
        heirs.take(MAPTO);
        expression(heirs.take());
        heirs.take(RSB);
        break;
      case N_SetOfFcns:
        open("function-set");
        heirs.take(LSB);
        expression(heirs.take());
        heirs.take(ARROW);
        expression(heirs.take());
        heirs.take(RSB);
        break;
      case N_FcnAppl:
        if (heirs.at(LSB)) throw new Malformed("`[x]` without a function");
        open("index");
        expression(heirs.take());
        heirs.take(LSB);
        expressions(heirs);
        heirs.take(RSB);
        break;
      case N_RcdConstructor:
      case N_SetOfRcds:
        open(node.isKind(N_RcdConstructor) ? "record" : "record-set");
        heirs.take(LSB);
        do {
          SyntaxTreeNode[] field = heirs.take().getHeirs();
          open("field");
          symbol(field[0]);
          expression(field[2]);
          close();
        } while (heirs.skip(COMMA));
        heirs.take(RSB);
        break;
      case N_RecordComponent:
        open("member");
        expression(heirs.take());
        heirs.take(DOT);
        symbol(heirs.take(IDENTIFIER));
        break;
      case N_Except:
        open("except");
        heirs.take(LSB);
        expression(heirs.take());
        heirs.take(EXCEPT);
        do update(heirs.take(N_ExceptSpec)); while (heirs.skip(COMMA));
        heirs.take(RSB);
        break;
      case N_ActionExpr:
        action(heirs);
        break;
      case N_FairnessExpr:
        open("fair");
        atom(heirs.take().isKind(WF) ? "weak" : "strong");
        expression(heirs.take());
        heirs.take(LBR);
        expression(heirs.take());
        heirs.take(RBR);
        break;
      case N_IfThenElse:
        open("if");
        for (int i = 1; i < 6; i += 2) expression(heirs.nodes[i]);
        close();
        return;
      case N_Case:
        open("case");
        heirs.take(CASE);
        do {
          boolean other = heirs.at(N_OtherArm);
          SyntaxTreeNode[] arm = heirs.take().getHeirs();
          open(other ? "other" : "arm");
          if (!other) expression(arm[0]);
          expression(arm[2]);
          close();
        } while (heirs.skip(CASESEP));
        break;
      case N_LetIn:
        open("let");
        open("items");
        for (SyntaxTreeNode item : heirs.nodes[1].getHeirs()) {
          if (item.isKind(N_Recursive)) recursive(item);
          else definition(item);
        }
        close();
        expression(heirs.nodes[3]);
        close();
        return;
      case N_BoundQuant:
        open("quantified");
        atom(quantifier(heirs.take()));
        bounds(heirs);
        heirs.take(COLON);
        expression(heirs.take());
        break;
      case N_UnboundQuant: {
        SyntaxTreeNode quantifier = heirs.take();
        boolean temporal = quantifier.isKind(T_EXISTS) || quantifier.isKind(T_FORALL);
        open(temporal ? "temporal" : "unbounded");
        atom(quantifier(quantifier));
        nameList("names", heirs);
        heirs.take(COLON);
        expression(heirs.take());
        break;
      }
      case N_UnboundOrBoundChoose: {
        heirs.take(CHOOSE);
        open("choose");
        binder(heirs);
        SyntaxTreeNode[] domain = heirs.take(N_MaybeBound).getHeirs();
        if (domain.length == 0) atom(ABSENT);
        else expression(domain[1]);
        heirs.take(COLON);
        expression(heirs.take());
        break;
      }
      case N_Lambda:
        heirs.take(LAMBDA);
        open("lambda");
        nameList("names", heirs);
        heirs.take(COLON);
        expression(heirs.take());
        break;
      case N_Label:
        label(heirs);
        break;
      default:
        throw unexpected(node, "it is not an expression");
    }
    heirs.end();
    close();
  }

  private void number(SyntaxTreeNode node) {
    String image = node.getHeirs()[0].getImage();
    int radix = 10;
    if (image.startsWith("\\")) {
      radix = switch (Character.toLowerCase(image.charAt(1))) {
        case 'b' -> 2;
        case 'o' -> 8;
        default -> 16;
      };
      image = image.substring(2);
    }
    open("integer");
    atom(Integer.toString(radix));
    atom(image);
    close();
  }

  private void string(String quoted) {
    space();
    out.append('"');
    for (char c : quoted.substring(1, quoted.length() - 1).toCharArray()) {
      switch (c) {
        case '"': out.append("\\\""); break;
        case '\\': out.append("\\\\"); break;
        case '\n': out.append("\\n"); break;
        case '\r': out.append("\\r"); break;
        case '\t': out.append("\\t"); break;
        case '\f': out.append("\\f"); break;
        default: out.append(c);
      }
    }
    out.append('"');
  }

  private static String quantifier(SyntaxTreeNode node) {
    return node.isKind(FORALL) || node.isKind(T_FORALL) ? "forall" : "exists";
  }

  private void action(Heirs heirs) {
    boolean box = heirs.skip(LSB);
    if (!box) heirs.take(LAB);
    if (heirs.at(ARAB)) throw new Malformed("`<<>>_v` without an action");
    open(box ? "box" : "angle");
    expression(heirs.take());
    if (heirs.at(COMMA)) throw new Malformed("`<<a, b>>_v` with two actions");
    heirs.take(box ? ARSB : ARAB);
    expression(heirs.take());
  }

  private void update(SyntaxTreeNode node) {
    Heirs heirs = new Heirs(node);
    heirs.take(BANG);
    open("update");
    while (heirs.at(N_ExceptComponent)) {
      Heirs component = new Heirs(heirs.take());
      if (component.skip(DOT)) {
        open("at-field");
        symbol(component.take(IDENTIFIER));
      } else {
        component.take(LSB);
        open("at-index");
        expressions(component);
        component.take(RSB);
      }
      component.end();
      close();
    }
    heirs.take(T_EQUAL);
    expression(heirs.take());
    heirs.end();
    close();
  }

  private void label(Heirs heirs) {
    SyntaxTreeNode label = heirs.take();
    heirs.take(COLONCOLON);
    open("label");
    labelName(label);
    expression(heirs.take());
  }

  private void labelName(SyntaxTreeNode label) {
    boolean applied = label.isKind(N_OpApplication);
    SyntaxTreeNode[] name = (applied ? label.getHeirs()[0] : label).getHeirs();
    if (name[0].getHeirs().length > 0) throw new Malformed("`A!b(x) ::`, a label with a path");
    symbol(name[1]);
    open("names");
    if (applied) {
      Heirs arguments = new Heirs(label.getHeirs()[1]);
      arguments.take(LBR);
      do symbol(arguments.take(N_GeneralId).getHeirs()[1]); while (arguments.skip(COMMA));
      arguments.take(RBR);
      arguments.end();
    }
    close();
  }

  /** SANY splits `F(a)!G(b)` into the prefix `F(a)!`, the name `G` and the arguments `(b)`. */
  private void path(SyntaxTreeNode generalId, SyntaxTreeNode arguments) {
    SyntaxTreeNode[] prefix = generalId.getHeirs()[0].getHeirs();
    SyntaxTreeNode last = generalId.getHeirs()[1];
    if (last.isKind(N_IdentifierTuple)) {
      // The `<<x, y>>` of `{<<x, y>> \in S}`, which SANY first reads as the start of a filter.
      Heirs tuple = new Heirs(last);
      tuple.take(LAB);
      open("tuple");
      if (!tuple.at(RAB)) names(tuple);
      tuple.take(RAB);
      close();
      return;
    }
    if (prefix.length == 0) {
      if (arguments == null) {
        symbol(last);
        return;
      }
      open("apply");
      symbol(last);
      arguments(arguments);
      close();
      return;
    }
    open("select");
    for (int i = 0; i < prefix.length; i++) {
      Heirs heirs = new Heirs(prefix[i]);
      SyntaxTreeNode name = heirs.take();
      selector(i == 0, name, heirs.at(N_OpArgs) ? heirs.take() : null);
      heirs.take(BANG);
      heirs.end();
    }
    selector(false, last, arguments);
    close();
  }

  private void selector(boolean first, SyntaxTreeNode name, SyntaxTreeNode arguments) {
    if (!first && arguments == null && name.isKind(IDENTIFIER) && name.getImage().equals("@")) {
      // The `!@` of a subscript, as in `WF_v!@(A)`. Anywhere else SANY makes it a N_StructOp.
      open("at");
      atom("@");
      close();
    } else if (name.isKind(N_OpArgs)) {
      if (arguments != null) throw unexpected(name, "it has two argument lists");
      open("arguments");
      arguments(name);
      close();
    } else if (name.isKind(N_StructOp)) {
      if (arguments != null) throw unexpected(name, "it has arguments");
      open("at");
      if (name.getHeirs().length > 0) number(name.getHeirs()[0]);
      else atom(navigation(name.getImage()));
      close();
    } else if (arguments == null) {
      open("name");
      symbol(name);
      close();
    } else {
      open("call");
      symbol(name);
      arguments(arguments);
      close();
    }
  }

  private static String navigation(String image) {
    return switch (image) {
      case "\u27E8" -> "<<";
      case "\u27E9" -> ">>";
      default -> image;
    };
  }

  private void assertion(SyntaxTreeNode node) {
    if (isSequent(node)) sequent(node);
    else expression(node);
  }

  private static boolean isSequent(SyntaxTreeNode node) {
    return node.isKind(N_AssumeProve)
        || node.isKind(N_Label) && node.getHeirs()[2].isKind(N_AssumeProve);
  }

  private void sequent(SyntaxTreeNode node) {
    open("sequent");
    if (node.isKind(N_Label)) {
      SyntaxTreeNode label = node.getHeirs()[0];
      if (!label.isKind(N_GeneralId)) throw unexpected(label, "a sequent label has parameters");
      symbol(label.getHeirs()[1]);
      node = node.getHeirs()[2];
    } else {
      atom(ABSENT);
    }
    Heirs heirs = new Heirs(node);
    boolean boxed = heirs.skip(BOXASSUME);
    if (!boxed) heirs.take(ASSUME);
    open(boxed ? "box-assume" : "assume");
    do {
      SyntaxTreeNode assumption = heirs.take();
      if (assumption.isKind(N_NewSymb)) declareNew(assumption);
      else assertion(assumption);
    } while (heirs.skip(COMMA));
    close();
    boxed = heirs.skip(BOXPROVE);
    if (!boxed) heirs.take(PROVE);
    open(boxed ? "box-prove" : "prove");
    expression(heirs.take());
    close();
    heirs.end();
    close();
  }

  private void declareNew(SyntaxTreeNode node) {
    Heirs heirs = new Heirs(node);
    boolean isNew = heirs.skip(NEW);
    String level = "constant";
    if (heirs.skip(VARIABLE)) level = "variable";
    else if (heirs.skip(STATE)) level = "state";
    else if (heirs.skip(ACTION)) level = "action";
    else if (heirs.skip(TEMPORAL)) level = "temporal";
    else if (!heirs.skip(CONSTANT) && !isNew) throw unexpected(node, "it has no level");
    open("new");
    atom(level);
    declaration(heirs.take());
    if (heirs.done()) {
      atom(ABSENT);
    } else {
      // SANY keeps the operator kind of this `\in`, unlike the one of a bound.
      heirs.take(IN);
      expression(heirs.take());
    }
    heirs.end();
    close();
  }

  private void optionalProof(Heirs heirs) {
    if (heirs.done()) atom(ABSENT);
    else proof(heirs.take());
  }

  private void proof(SyntaxTreeNode node) {
    if (node.isKind(N_TerminalProof)) {
      SyntaxTreeNode[] heirs = node.getHeirs();
      SyntaxTreeNode last = heirs[heirs.length - 1];
      if (last.isKind(OBVIOUS)) atom("obvious");
      else if (last.isKind(OMITTED)) atom("omitted");
      else facts(node);
      return;
    }
    if (!node.isKind(N_Proof)) throw unexpected(node, "it is not a proof");
    Heirs heirs = new Heirs(node);
    heirs.skip(PROOF);
    open("steps");
    while (!heirs.done()) step(heirs.take(N_ProofStep), node.getProofLevel());
    close();
  }

  private void step(SyntaxTreeNode node, int level) {
    Heirs heirs = new Heirs(node);
    String start = heirs.take().getImage();
    line();
    open("step");
    atom(Integer.toString(level));
    String name = start.substring(start.indexOf('>') + 1).replaceAll("[.*-]+$", "");
    atom(name.isEmpty() ? ABSENT : name);
    stepBody(heirs.take());
    optionalProof(heirs);
    heirs.end();
    close();
  }

  private void stepBody(SyntaxTreeNode node) {
    Heirs heirs = new Heirs(node);
    switch (node.getKind()) {
      case N_UseOrHide:
        facts(node);
        return;
      case N_NonLocalInstance:
        instance(node);
        return;
      case N_QEDStep:
        atom("qed");
        return;
      case N_DefStep:
        heirs.skip(DEFINE);
        open("definitions");
        while (!heirs.done()) definition(heirs.take());
        break;
      case N_HaveStep:
        heirs.take(HAVE);
        open("have");
        expression(heirs.take());
        break;
      case N_TakeStep:
        heirs.take(TAKE);
        open("take");
        namesOrBounds(heirs);
        break;
      case N_WitnessStep:
        heirs.take(WITNESS);
        open("witness");
        expressions(heirs);
        break;
      case N_PickStep:
        heirs.take(PICK);
        open("pick");
        namesOrBounds(heirs);
        heirs.take(COLON);
        expression(heirs.take());
        break;
      case N_CaseStep:
        heirs.take(CASE);
        open("case-step");
        expression(heirs.take());
        break;
      case N_AssertStep:
        open(heirs.skip(SUFFICES) ? "suffices" : "assert");
        assertion(heirs.take());
        break;
      default:
        throw unexpected(node, "it is not a proof step");
    }
    heirs.end();
    close();
  }

  private void namesOrBounds(Heirs heirs) {
    if (heirs.at(IDENTIFIER)) nameList("names", heirs);
    else bounds(heirs);
  }

  private void facts(SyntaxTreeNode node) {
    Heirs heirs = new Heirs(node);
    heirs.skip(PROOF);
    open(heirs.skip(BY) ? "by" : heirs.skip(USE) ? "use" : "hide");
    if (node.isKind(N_UseOrHide)) heirs.skip(HIDE);
    atom(heirs.skip(ONLY) ? "only" : ABSENT);
    open("facts");
    if (!heirs.done() && !heirs.at(DF)) factList(heirs);
    close();
    open("definitions");
    if (heirs.skip(DF)) factList(heirs);
    close();
    heirs.end();
    close();
  }

  private void factList(Heirs heirs) {
    do {
      if (heirs.skip(MODULE)) {
        open("module");
        symbol(heirs.take(IDENTIFIER));
        close();
      } else {
        expression(heirs.take());
      }
    } while (heirs.skip(COMMA));
  }
}

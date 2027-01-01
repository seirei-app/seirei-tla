import java.lang.reflect.Field;
import java.util.Collections;
import java.util.IdentityHashMap;
import java.util.Set;
import java.util.TreeSet;
import tla2sany.parser.Operators;
import tla2sany.semantic.ASTConstants;
import tla2sany.semantic.AssumeNode;
import tla2sany.semantic.AssumeProveNode;
import tla2sany.semantic.AtNode;
import tla2sany.semantic.ExternalModuleTable;
import tla2sany.semantic.FormalParamNode;
import tla2sany.semantic.InstanceNode;
import tla2sany.semantic.LabelNode;
import tla2sany.semantic.LetInNode;
import tla2sany.semantic.ModuleNode;
import tla2sany.semantic.NewSymbNode;
import tla2sany.semantic.OpApplNode;
import tla2sany.semantic.OpArgNode;
import tla2sany.semantic.OpDefNode;
import tla2sany.semantic.SemanticNode;
import tla2sany.semantic.Subst;
import tla2sany.semantic.SubstInNode;
import tla2sany.semantic.SymbolNode;
import tla2sany.semantic.TheoremNode;
import tla2sany.semantic.ThmOrAssumpDefNode;
import tla2sany.st.Location;
import tla2sany.st.SyntaxTreeConstants;
import tla2sany.st.TreeNode;
import util.UniqueString;

/** Reads every reference from the nodes that SANY resolved. It never looks up a name. */
class SanyReferences implements ASTConstants, SyntaxTreeConstants {
  private static final UniqueString LAMBDA = UniqueString.of("LAMBDA");

  private final Set<String> bundled;
  private final Set<String> lines = new TreeSet<>();
  private final Set<Object> visited = Collections.newSetFromMap(new IdentityHashMap<>());

  private SanyReferences(Set<String> bundled) {
    this.bundled = bundled;
  }

  static String of(ExternalModuleTable modules, Set<String> bundled) {
    SanyReferences references = new SanyReferences(bundled);
    for (ModuleNode module : modules.getModuleNodes()) {
      if (!bundled.contains(module.getName().toString())) references.visitModule(module);
    }
    return String.join("", references.lines);
  }

  private void visitModule(ModuleNode module) {
    if (!visited.add(module)) return;
    for (OpDefNode definition : module.getOpDefs()) visitDefinition(definition);
    for (AssumeNode assumption : module.getAssumptions()) visit(assumption.getAssume());
    for (TheoremNode theorem : module.getTheorems()) visit(theorem.getTheorem());
    for (InstanceNode instance : module.getInstances()) visitInstance(instance);
    for (ModuleNode inner : module.getInnerModules()) visitModule(inner);
  }

  private void visitDefinition(OpDefNode definition) {
    if (definition.getKind() == UserDefinedOpKind) visit(definition.getBody());
  }

  private void visitInstance(InstanceNode instance) {
    if (!visited.add(instance)) return;
    for (Subst substitution : (Subst[]) read(InstanceNode.class, "substs", instance)) {
      if (!substitution.isImplicit()) visit(substitution.getExpr());
    }
  }

  private void visit(SemanticNode node) {
    if (node == null || !visited.add(node)) return;
    if (node instanceof OpApplNode application) {
      visitApplication(application);
    } else if (node instanceof OpArgNode argument) {
      visitOperatorArgument(argument);
    } else if (node instanceof LetInNode let) {
      for (OpDefNode definition : let.getLets()) visitDefinition(definition);
      for (InstanceNode instance : (InstanceNode[]) read(LetInNode.class, "insts", let)) {
        visitInstance(instance);
      }
      visit(let.getBody());
    } else if (node instanceof LabelNode label) {
      visit(label.getBody());
    } else if (node instanceof AssumeProveNode sequent) {
      for (SemanticNode assumption : sequent.getAssumes()) visit(assumption);
      visit(sequent.getProve());
    } else if (node instanceof NewSymbNode declaration) {
      visit(declaration.getSet());
    } else if (node instanceof AtNode at) {
      TreeNode update = at.getExceptComponentRef().getTreeNode();
      TreeNode[] parts = update.heirs();
      addAts(parts[parts.length - 1], start(update));
    }
  }

  private void visitApplication(OpApplNode application) {
    SymbolNode operator = application.getOperator();
    TreeNode use = application.getTreeNode();
    boolean selects = operator.getName() == OP_nop || operator.getName() == LAMBDA;
    if (selects) {
      SymbolNode owner = application.subExpressionOf;
      SemanticNode selected = operator.getName() == OP_nop
          ? application.getArgs()[0] : ((OpDefNode) operator).getBody();
      add(use, owner);
      addSelection(use, owner.getName(), selected);
      if (operator.getName() == OP_nop) return;
    } else if (namesItsOperator(use)) {
      add(operatorOf(use), operator);
    }
    for (SemanticNode argument : application.getArgs()) visit(argument);
    for (SemanticNode bound : application.getBdedQuantBounds()) visit(bound);
  }

  private void visitOperatorArgument(OpArgNode argument) {
    TreeNode use = argument.getTreeNode();
    if (argument.getOp().getName() != LAMBDA) {
      add(use, argument.getOp());
    } else if (use.isKind(N_Lambda)) {
      visitDefinition((OpDefNode) argument.getOp());
    } else {
      addSelection(use, LAMBDA, ((OpDefNode) argument.getOp()).getBody());
    }
  }

  private static boolean namesItsOperator(TreeNode use) {
    return switch (use.getKind()) {
      case N_InfixExpr, N_PrefixExpr, N_PostfixExpr, N_GeneralId, N_OpApplication -> true;
      default -> false;
    };
  }

  private static TreeNode operatorOf(TreeNode use) {
    return use.isKind(N_InfixExpr) || use.isKind(N_PostfixExpr) ? use.heirs()[1] : use;
  }

  private void add(TreeNode use, SymbolNode symbol) {
    String kind = switch (symbol.getKind()) {
      case ConstantDeclKind -> "constant";
      case VariableDeclKind -> "variable";
      case UserDefinedOpKind, ThmOrAssumpDefKind -> "definition";
      case BuiltInKind -> "builtin";
      case FormalParamKind, NewConstantKind, NewVariableKind, NewStateKind, NewActionKind,
          NewTemporalKind -> "local";
      default -> throw new IllegalStateException("a reference to kind " + symbol.getKind());
    };
    add(start(use), kind, symbol.getName(), kind.equals("builtin") ? null : declared(symbol));
  }

  private void addSelection(TreeNode use, UniqueString owner, SemanticNode selected) {
    while (true) {
      if (selected instanceof SubstInNode substitution) {
        selected = substitution.getBody();
      } else if (selected instanceof LabelNode label) {
        selected = label.getBody();
      } else {
        break;
      }
    }
    add(start(use), "selection", owner, start(selected.getTreeNode()));
  }

  /** SANY's node for `@` has no place of its own, only the update that it stands in. */
  private void addAts(TreeNode node, Location update) {
    TreeNode[] heirs = node.heirs();
    if (node.isKind(N_GeneralId) && heirs[0].heirs().length == 0 && heirs[1].getImage().equals("@")) {
      add(start(node), "local", heirs[1].getUS(), update);
    }
    int count = node.isKind(N_ExceptSpec) ? heirs.length - 1 : heirs.length;
    for (int i = 0; i < count; i++) addAts(heirs[i], update);
  }

  private void add(Location use, String kind, UniqueString name, Location target) {
    if (bundled.contains(use.source())) return;
    String line = text(use) + '\t' + kind + '\t' + name;
    lines.add((target == null ? line : line + '\t' + text(target)) + '\n');
  }

  static String text(Location place) {
    return place.source() + ':' + place.beginLine() + ':' + place.beginColumn();
  }

  private static Location declared(SymbolNode symbol) {
    SymbolNode source = symbol instanceof OpDefNode definition ? definition.getSource()
        : symbol instanceof ThmOrAssumpDefNode fact ? fact.getSource() : symbol;
    TreeNode declaration = source.getTreeNode();
    TreeNode name = find(declaration, source.getName());
    // SANY gives the parameter of an unbounded CHOOSE the place of the word CHOOSE.
    if (name == null && source instanceof FormalParamNode) {
      name = find(((tla2sany.parser.SyntaxTreeNode) declaration).getParent(), source.getName());
    }
    if (name == null) throw new IllegalStateException("no place for " + source.getName());
    return name.getLocation();
  }

  private static TreeNode find(TreeNode node, UniqueString name) {
    if (node.heirs().length == 0) {
      return Operators.resolveSynonym(node.getUS()) == Operators.resolveSynonym(name) ? node : null;
    }
    for (TreeNode heir : node.heirs()) {
      TreeNode found = find(heir, name);
      if (found != null) return found;
    }
    return null;
  }

  private static Location start(TreeNode node) {
    TreeNode token = firstToken(node);
    if (token == null) throw new IllegalStateException("no token in " + node.getLocation());
    return token.getLocation();
  }

  private static TreeNode firstToken(TreeNode node) {
    if (node.heirs().length == 0) return node.isKind(N_IdPrefix) ? null : node;
    for (TreeNode heir : node.heirs()) {
      TreeNode token = firstToken(heir);
      if (token != null) return token;
    }
    return null;
  }

  private static Object read(Class<?> owner, String name, Object object) {
    try {
      Field field = owner.getDeclaredField(name);
      field.setAccessible(true);
      return field.get(object);
    } catch (ReflectiveOperationException e) {
      throw new IllegalStateException(e);
    }
  }
}

import java.io.ByteArrayOutputStream;
import java.io.IOException;
import java.io.PrintStream;
import java.lang.reflect.Method;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.Arrays;
import java.util.Comparator;
import java.util.HashMap;
import java.util.HashSet;
import java.util.LinkedHashSet;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.TreeSet;
import java.util.stream.Collectors;
import java.util.stream.Stream;

import tla2sany.semantic.APSubstInNode;
import tla2sany.semantic.ExprNode;
import tla2sany.semantic.FormalParamNode;
import tla2sany.semantic.LabelNode;
import tla2sany.semantic.LetInNode;
import tla2sany.semantic.OpApplNode;
import tla2sany.semantic.OpArgNode;
import tla2sany.semantic.OpDeclNode;
import tla2sany.semantic.OpDefNode;
import tla2sany.semantic.SemanticNode;
import tla2sany.semantic.Subst;
import tla2sany.semantic.SubstInNode;
import tla2sany.semantic.SymbolNode;
import tlc2.TLCGlobals;
import tlc2.output.EC;
import tlc2.output.MP;
import tlc2.overrides.TLAPlusOperator;
import tlc2.tool.Action;
import tlc2.tool.ModelChecker;
import tlc2.tool.PossibleAction;
import tlc2.tool.TLCState;
import tlc2.tool.fp.FPSetConfiguration;
import tlc2.tool.fp.FPSetFactory;
import tlc2.tool.impl.FastTool;
import tlc2.tool.impl.SpecProcessor;
import tlc2.tool.impl.TLARegistry;
import tlc2.tool.impl.Tool;
import tlc2.util.Context;
import tlc2.util.FP64;
import tlc2.util.NoopStateWriter;
import tlc2.util.Vect;
import tlc2.value.impl.EvaluatingValue;
import tlc2.value.impl.IntValue;
import tlc2.value.impl.LazyValue;
import tlc2.value.impl.MethodValue;
import tlc2.value.impl.OpRcdValue;
import tlc2.value.impl.Value;
import util.Assert.TLCRuntimeException;
import util.SimpleFilenameToStream;
import util.ToolIO;

/**
 * Records what TLC binds for one module and one configuration.
 *
 * Usage: java -cp tla2tools.jar:CLASSES Bind [--values] MODULE.tla CONFIG.cfg BINDINGS [LIBRARY]...
 *
 * It writes the format that ../corpus/README.md describes. With --values, it also evaluates the parts in a few
 * states, and says where TLC crashed. TLC keeps its names, its model values and the
 * variables of the state in static fields, so every case needs its own JVM.
 */
public final class Bind {
  /** The warnings that SpecProcessor gives about a configuration. TLC has many others. */
  private static final Set<Integer> WARNINGS = Set.of(
      EC.TLC_COULD_NOT_DETERMINE_SUBSCRIPT, EC.TLC_SUBSCRIPT_CONTAIN_NO_STATE_VAR, EC.TLC_INVARIANT_CONSTANT_LEVEL,
      EC.TLC_LIVE_FORMULA_STATE_LEVEL, EC.TLC_LIVE_FORMULA_AND_FAIRNESS_TAUTOLOGY);
  private static final int STATES = 4;

  /** TLC prints a warning once, however often it finds the reason for it. */
  private final Set<String> warnings = new LinkedHashSet<>();
  private final StringBuilder lines = new StringBuilder();
  /** The bindings when the assumption that TLC evaluates now has no end, or null before the assumptions. */
  private volatile String answerIfLate;
  private final boolean withValues;
  /** The symbols that the body of a definition mentions and does not bind itself. */
  private final Map<OpDefNode, Set<SymbolNode>> mentionedByDefinition = new HashMap<>();

  private Bind(boolean withValues) {
    this.withValues = withValues;
  }

  public static void main(String[] all) {
    boolean withValues = all[0].equals("--values");
    String[] arguments = withValues ? Arrays.copyOfRange(all, 1, all.length) : all;
    ByteArrayOutputStream log = new ByteArrayOutputStream();
    PrintStream sink = new PrintStream(log, true, StandardCharsets.UTF_8);
    ToolIO.out = sink;
    ToolIO.err = sink;
    int status = 0;
    try {
      Bind bind = new Bind(withValues);
      bind.stopLate(arguments[1], Path.of(arguments[2]));
      String[] libraries = Arrays.copyOfRange(arguments, 3, arguments.length);
      String bindings = bind.record(Path.of(arguments[0]), Path.of(arguments[1]), libraries);
      Files.writeString(Path.of(arguments[2]), bindings);
    } catch (Throwable e) {
      System.err.println(arguments[1] + ": " + e + "\n" + log.toString(StandardCharsets.UTF_8));
      e.printStackTrace();
      status = 1;
    }
    // A module that an assumption calls can leave threads behind.
    System.exit(status);
  }

  /**
   * TLC has no limit for the time that a constant or an assumption takes, and one example needs hours. What is bound
   * by then is still an answer.
   */
  private void stopLate(String config, Path bindings) {
    String seconds = System.getenv().getOrDefault("CASE_SECONDS", "120");
    Thread watch = new Thread(() -> {
      try {
        Thread.sleep(Long.parseLong(seconds) * 1000);
        if (answerIfLate != null) Files.writeString(bindings, answerIfLate);
      } catch (InterruptedException | IOException e) {
        System.err.println(config + ": " + e);
      }
      if (answerIfLate == null) System.err.println(config + ": not bound after " + seconds + " seconds");
      Runtime.getRuntime().halt(answerIfLate == null ? 1 : 0);
    });
    watch.setDaemon(true);
    watch.start();
  }

  private String record(Path module, Path config, String[] libraries) {
    ToolIO.setUserDir(module.toAbsolutePath().getParent().toString());
    FP64.Init(0);
    MP.setRecorder((code, parameters) -> {
      if (WARNINGS.contains(code)) warnings.add(line("warning", code, Arrays.stream(parameters)));
    });
    FastTool tool;
    try {
      tool = new FastTool(module.getFileName().toString().replaceFirst("\\.tla$", ""),
          config.toAbsolutePath().toString().replaceFirst("\\.cfg$", ""), new SimpleFilenameToStream(libraries),
          Tool.Mode.MC, new HashMap<>());
    } catch (Throwable e) {
      String error = line("error", codeOf(e), EC.ExitStatus.errorConstantToExitStatus(codeOf(e)));
      return withValues && codeOf(e) == EC.GENERAL ? error + line(crash(e)) : error;
    }
    lines.append("ok\n");
    constants(tool);
    parts(tool);
    lazyParts(tool);
    warnings.forEach(lines::append);
    assumptions(tool);
    if (withValues) values(tool);
    return lines.toString();
  }

  /** The code that `TLC.process` prints for what stops TLC. */
  private static int codeOf(Throwable e) {
    if (e instanceof StackOverflowError) return EC.SYSTEM_STACK_OVERFLOW;
    if (e instanceof OutOfMemoryError) return EC.SYSTEM_OUT_OF_MEMORY;
    return e instanceof TLCRuntimeException failed ? failed.errorCode : EC.GENERAL;
  }

  /** In the order of their names. SANY lists them in another order, and nothing depends on it. */
  private void constants(Tool tool) {
    OpDeclNode[] constants = tool.getSpecProcessor().getRootModule().getConstantDecls().clone();
    Arrays.sort(constants, Comparator.comparing(constant -> constant.getName().toString()));
    for (OpDeclNode constant : constants) {
      Object meaning = constant.getToolObject(tool.getId());
      if (meaning instanceof OpRcdValue) {
        add("constant", constant.getName(), "table");
      } else if (operatorName(meaning) instanceof String name) {
        add("constant", constant.getName(), "definition", name);
      } else if (meaning instanceof Value value) {
        add("constant", constant.getName(), "value", value);
      } else {
        throw new IllegalStateException(constant.getName() + " is " + meaning);
      }
    }
  }

  private void parts(Tool tool) {
    Vect<Action> init = tool.getInitStateSpec();
    for (int i = 0; i < init.size(); i++) part(init.elementAt(i), "init");
    if (tool.getNextStateSpec() != null) part(tool.getNextStateSpec(), "next");
    for (Action temporal : tool.getTemporals()) part(temporal, "temporal");
    properties("invariant", tool.getInvNames(), tool.getInvariants());
    properties("implied-init", tool.getImpliedInitNames(), tool.getImpliedInits());
    properties("implied-action", tool.getImpliedActNames(), tool.getImpliedActions());
    properties("implied-temporal", tool.getImpliedTemporalNames(), tool.getImpliedTemporals());
    constraints("constraint", tool.getModelConstraints());
    constraints("action-constraint", tool.getActionConstraints());
    if (tool.getPeriodic() != null) add("periodic", place(tool.getPeriodic()));
    if (tool.getRLReward() != null) add("rl-reward", place(tool.getRLReward()));
  }

  private void properties(String kind, String[] names, Action[] properties) {
    for (int i = 0; i < names.length; i++) part(properties[i], kind, names[i], properties[i].getName());
  }

  private void constraints(String kind, ExprNode[] constraints) {
    for (ExprNode constraint : constraints) {
      // For _POSSIBLE, TLC writes a module with constraints that count. Its name is different in every run.
      if (constraint.getLocation().source().startsWith("_PossibleModule_")) continue;
      add(kind, place(constraint));
    }
  }

  /**
   * What TLC looks up on its first use. The constructor of the tool has already looked up VIEW and SYMMETRY, so
   * a mistake there is the error of the whole case.
   */
  private void lazyParts(Tool tool) {
    SpecProcessor processor = tool.getSpecProcessor();
    if (tool.getViewSpec() != null) add("view", place(tool.getViewSpec()));
    String symmetry = tool.getModelConfig().getSymmetry();
    if (!symmetry.isEmpty()) {
      add("symmetry", place(((OpDefNode) processor.getUnprocessedDefns().get(symmetry)).getBody()));
    }
    if (tool.hasAlias()) orError("alias", () -> add("alias", place(tool.getAliasSpec())));
    orError("postcondition", () -> {
      for (Action action : tool.getPostConditionSpecs()) {
        add(action instanceof PossibleAction ? "possible" : "postcondition", place(action.getPred()));
      }
    });
  }

  private void orError(String kind, Runnable lookUp) {
    try {
      lookUp.run();
    } catch (TLCRuntimeException e) {
      add(kind, "error", e.errorCode, EC.ExitStatus.errorConstantToExitStatus(e.errorCode));
    }
  }

  /** `Tool.checkAssumptions`, which stops at the first assumption that does not hold. */
  private void assumptions(FastTool tool) {
    ExprNode[] assumptions = tool.getAssumptions();
    if (assumptions.length > 0) startChecker(tool);
    for (int i = 0; i < assumptions.length; i++) {
      String outcome;
      answerIfLate = lines + line("assume", place(assumptions[i]), "timeout");
      try {
        outcome = tool.getAssumptionIsAxiom()[i] ? "axiom" : String.valueOf(tool.isValidAssumption(assumptions[i]));
      } catch (Exception e) {
        outcome = "error";
      } catch (StackOverflowError e) {
        outcome = "overflow";
      }
      add("assume", place(assumptions[i]), outcome);
      if (!outcome.equals("true") && !outcome.equals("axiom")) return;
    }
  }

  /** Where TLC's own code failed. Code 1000 alone could be any mistake. */
  private static Stream<String> crash(Throwable e) {
    StackTraceElement at = Arrays.stream(e.getStackTrace()).filter(frame -> frame.getClassName().startsWith("tlc2."))
        .findFirst().orElse(e.getStackTrace()[0]);
    return Stream.of("crash", e.getClass().getSimpleName(), at.getMethodName());
  }

  /**
   * The values of the parts that need no second state. In state N, the variable number K has the value N * K % 4.
   * The variables are in the order of their names.
   */
  private void values(FastTool tool) {
    OpDeclNode[] variables = tool.getSpecProcessor().getVariablesNodes().clone();
    Arrays.sort(variables, Comparator.comparing(variable -> variable.getName().toString()));
    TLCState[] states = new TLCState[STATES];
    for (int state = 0; state < STATES; state++) {
      states[state] = TLCState.Empty.createEmpty();
      for (int i = 0; i < variables.length; i++) {
        states[state].bind(variables[i].getName(), IntValue.gen(state * (i + 1) % 4));
      }
    }
    Vect<Action> init = tool.getInitStateSpec();
    for (int i = 0; i < init.size(); i++) values(tool, states, "init", i, init.elementAt(i).pred, init.elementAt(i).con);
    values(tool, states, "invariant", tool.getInvariants());
    values(tool, states, "implied-init", tool.getImpliedInits());
    ExprNode[] constraints = tool.getModelConstraints();
    for (int i = 0; i < constraints.length; i++) values(tool, states, "constraint", i, constraints[i], Context.Empty);
  }

  private void values(FastTool tool, TLCState[] states, String kind, Action[] parts) {
    for (int i = 0; i < parts.length; i++) values(tool, states, kind, i, parts[i].pred, parts[i].con);
  }

  private void values(FastTool tool, TLCState[] states, String kind, int index, SemanticNode formula, Context context) {
    for (int state = 0; state < STATES; state++) {
      Object value;
      try {
        value = tool.eval(formula, context, states[state]);
      } catch (IndexOutOfBoundsException e) {
        value = crash(e);
      } catch (Exception | StackOverflowError e) {
        // An operator in Java turns a crash in its argument into an error with the same message.
        boolean isCrash = String.valueOf(e.getMessage()).matches("(?s).*Index -?\\d+ out of bounds for length \\d+\\s*");
        value = isCrash ? Stream.of("crash", "IndexOutOfBoundsException", "unknown") : "error";
      }
      add("value", kind, index + 1, state, value);
    }
  }

  /**
   * `TLCGet("config")` asks the model checker, which TLC makes before it checks the assumptions. Making it can
   * fail, because it turns the temporal properties into tableaus. TLC then stops, and the assumptions have no
   * answer. Here they are evaluated anyway, as the configuration is bound.
   */
  private static void startChecker(FastTool tool) {
    try {
      String states = Files.createTempDirectory("states").toString();
      TLCGlobals.mainChecker = new ModelChecker(tool, states, new NoopStateWriter(),
          tool.getModelConfig().getCheckDeadlock(), null,
          FPSetFactory.getFPSetInitialized(new FPSetConfiguration(), states, tool.getRootName()), 0);
    } catch (Exception | StackOverflowError e) {
      TLCGlobals.mainChecker = null;
    }
  }

  private void part(Action action, Object... fields) {
    Set<String> parameters = new TreeSet<>();
    parameters(action.pred, action.con, parameters, new HashSet<>());
    add(Stream.of(Arrays.stream(fields), Stream.of(place(action.pred)), parameters.stream())
        .flatMap(stream -> stream).toArray());
  }

  /**
   * The entries of the context that the value of the expression depends on. TLC never removes an entry, so the
   * context also holds parameters of operators that the expression is not in.
   */
  private void parameters(SemanticNode expression, Context context, Set<String> found, Set<List<Object>> seen) {
    for (SymbolNode symbol : mentioned(expression)) {
      Object meaning = symbol instanceof FormalParamNode ? context.lookup(symbol) : null;
      if (meaning == null || !seen.add(List.of(symbol, System.identityHashCode(meaning)))) continue;
      if (meaning instanceof LazyValue lazy) {
        found.add(symbol.getName() + "=" + place(lazy.expr));
        parameters(lazy.expr, lazy.con, found, seen);
      } else if (meaning instanceof OpDefNode operator && operator.getName().toString().equals("LAMBDA")) {
        found.add(symbol.getName() + "=" + place(operator.getBody()));
        parameters(operator.getBody(), context, found, seen);
      } else if (operatorName(meaning) instanceof String name) {
        found.add(symbol.getName() + "=" + name);
      } else if (meaning instanceof OpRcdValue) {
        found.add(symbol.getName() + "=table");
      } else {
        found.add(symbol.getName() + ":=" + meaning);
      }
    }
  }

  /** The symbols that an expression mentions and does not bind itself, also through the operators that it uses. */
  private Set<SymbolNode> mentioned(SemanticNode node) {
    Set<SymbolNode> symbols = new LinkedHashSet<>();
    if (node instanceof OpApplNode application) {
      symbols.addAll(mentionedBySymbol(application.getOperator()));
      for (SemanticNode argument : application.getArgs()) if (argument != null) symbols.addAll(mentioned(argument));
      Stream.ofNullable(application.getBdedQuantSymbolLists()).flatMap(Stream::of).flatMap(Stream::of)
          .forEach(symbols::remove);
      Stream.ofNullable(application.getUnbdedQuantSymbols()).flatMap(Stream::of).forEach(symbols::remove);
      for (ExprNode bound : application.getBdedQuantBounds()) symbols.addAll(mentioned(bound));
    } else if (node instanceof OpArgNode argument) {
      symbols.addAll(mentionedBySymbol(argument.getOp()));
    } else if (node instanceof LetInNode let) {
      symbols.addAll(mentioned(let.getBody()));
    } else if (node instanceof LabelNode label) {
      symbols.addAll(mentioned(label.getBody()));
    } else if (node instanceof SubstInNode instance) {
      symbols.addAll(substituted(instance.getBody(), instance.getSubsts()));
    } else if (node instanceof APSubstInNode instance) {
      symbols.addAll(substituted(instance.getBody(), instance.getSubsts()));
    }
    return symbols;
  }

  private Set<SymbolNode> substituted(SemanticNode body, Subst[] substitutions) {
    Set<SymbolNode> symbols = mentioned(body);
    Set<SymbolNode> result = new LinkedHashSet<>(symbols);
    for (Subst substitution : substitutions) result.remove(substitution.getOp());
    for (Subst substitution : substitutions) {
      if (symbols.contains(substitution.getOp())) result.addAll(mentioned(substitution.getExpr()));
    }
    return result;
  }

  private Set<SymbolNode> mentionedBySymbol(SymbolNode symbol) {
    if (!(symbol instanceof OpDefNode definition)) return Set.of(symbol);
    if (definition.getBody() == null) return Set.of();
    Set<SymbolNode> known = mentionedByDefinition.get(definition);
    if (known != null) return known;
    // A recursive definition adds nothing to what its body mentions outside of the recursion.
    mentionedByDefinition.put(definition, Set.of());
    Set<SymbolNode> symbols = mentioned(definition.getBody());
    for (FormalParamNode parameter : definition.getParams()) symbols.remove(parameter);
    mentionedByDefinition.put(definition, symbols);
    return symbols;
  }

  /** The TLA+ name of an operator that stands for a constant or a parameter, or null for a value. */
  private static String operatorName(Object meaning) {
    if (meaning instanceof OpDefNode definition) return definition.getName().toString();
    if (meaning instanceof EvaluatingValue nativeOperator) return nativeOperator.getOpDef().getName().toString();
    if (!(meaning instanceof MethodValue)) return null;
    try {
      var field = MethodValue.class.getDeclaredField("md");
      field.setAccessible(true);
      Method method = (Method) field.get(meaning);
      TLAPlusOperator annotation = method.getAnnotation(TLAPlusOperator.class);
      return annotation != null ? annotation.identifier() : TLARegistry.mapName(method.getName());
    } catch (ReflectiveOperationException e) {
      throw new IllegalStateException(e);
    }
  }

  private static String place(SemanticNode node) {
    SemanticNode inner = node;
    while (true) {
      if (inner instanceof SubstInNode instance) inner = instance.getBody();
      else if (inner instanceof APSubstInNode instance) inner = instance.getBody();
      else return inner.getLocation().toString();
    }
  }

  private void add(Object... fields) {
    lines.append(line(fields));
  }

  private static String line(Object... fields) {
    return Arrays.stream(fields).flatMap(field -> field instanceof Stream<?> more ? more : Stream.of(field))
        .map(field -> escape(String.valueOf(field))).collect(Collectors.joining("\t")) + "\n";
  }

  private static String escape(String text) {
    return text.replace("%", "%25").replace("\t", "%09").replace("\n", "%0A").replace("\r", "%0D");
  }
}

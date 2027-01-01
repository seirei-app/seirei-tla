import java.io.ByteArrayOutputStream;
import java.io.IOException;
import java.io.PrintStream;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.Comparator;
import java.util.List;
import java.util.Objects;
import java.util.stream.Collectors;

import tla2sany.semantic.OpDefNode;
import tlc2.TLCGlobals;
import tlc2.output.EC;
import tlc2.tool.EvalException;
import tlc2.tool.FingerprintException;
import tlc2.tool.StateVec;
import tlc2.tool.TLCState;
import tlc2.tool.impl.FastTool;
import tlc2.tool.impl.TLARegistry;
import tlc2.util.Context;
import tlc2.util.FP64;
import util.WrongInvocationException;
import util.Assert.TLCRuntimeException;
import util.InternTable;
import util.SimpleFilenameToStream;
import util.ToolIO;
import util.UniqueString;

/**
 * Records what TLC answers for the cases of one module.
 *
 * Usage: java -cp tla2tools.jar:CLASSES Record FOLDER MODULE ANSWERS NAMES
 *
 * It reads MODULE.tla and MODULE.cfg of FOLDER, and writes the formats that ../corpus/README.md describes.
 * TLC keeps its intern table and its model values in static fields, so every module needs its own JVM.
 */
public final class Record {
  /**
   * A level of recursion looks names up in a context that every level makes longer, so a runaway recursion
   * costs the square of its depth. This stack is at least eight times the default one, and takes seconds.
   */
  private static final long STACK_BYTES = 16L << 20;

  /** The cases that crash TLC or have another message in every run. The format has no class for them. */
  private static final List<String> unanswered = new ArrayList<>();

  private static int status = 0;

  public static void main(String[] arguments) throws Exception {
    Thread thread = new Thread(null, () -> run(arguments), "record", STACK_BYTES);
    thread.start();
    thread.join();
    System.exit(status);
  }

  private static void run(String[] arguments) {
    ByteArrayOutputStream log = new ByteArrayOutputStream();
    PrintStream sink = new PrintStream(log, true, StandardCharsets.UTF_8);
    ToolIO.out = sink;
    ToolIO.err = sink;
    TLCGlobals.warn = false;
    try {
      record(arguments[0], arguments[1], Path.of(arguments[2]), Path.of(arguments[3]));
    } catch (Throwable e) {
      System.err.println(arguments[1] + ": " + e + "\n" + log.toString(StandardCharsets.UTF_8));
      status = 1;
    }
  }

  private static void record(String folder, String module, Path answers, Path names) throws Exception {
    FP64.Init(0);
    FastTool tool = new FastTool(folder, module, module, new SimpleFilenameToStream(folder));
    Files.writeString(names, internedNames());
    TLCState state = TLCState.Empty;
    if (tool.getSpecProcessor().getVariablesNodes().length > 0) {
      StateVec states = tool.getInitStates();
      if (states.size() != 1) throw new IllegalStateException(states.size() + " initial states");
      state = states.elementAt(0);
    }
    List<OpDefNode> cases = Arrays.stream(tool.getSpecProcessor().getRootModule().getOpDefs())
        .filter(d -> d.getArity() == 0 && d.getName().toString().startsWith("E"))
        .sorted(Comparator.comparingInt((OpDefNode d) -> d.getLocation().beginLine())
            .thenComparingInt(d -> d.getLocation().beginColumn()))
        .toList();
    StringBuilder lines = new StringBuilder();
    for (OpDefNode definition : cases) {
      lines.append(definition.getName()).append('\t').append(answer(tool, definition, state)).append('\n');
    }
    if (!unanswered.isEmpty()) throw new IllegalStateException("no answer for\n" + String.join("\n", unanswered));
    Files.writeString(answers, lines.toString());
  }

  private static String answer(FastTool tool, OpDefNode definition, TLCState state) {
    try {
      return "value\t" + escape(tool.eval(definition.getBody(), Context.Empty, state).toString());
    } catch (Throwable e) {
      Throwable root = e;
      while (root instanceof FingerprintException && root.getCause() != null) root = root.getCause();
      return failure(definition, root);
    }
  }

  private static String failure(OpDefNode definition, Throwable root) {
    String message = String.valueOf(root.getMessage());
    // TLC prints the identity of a Java object in this one, which differs in every run.
    boolean isStable = !message.contains("$Enumerator@");
    if (root instanceof StackOverflowError) return "overflow";
    if (root instanceof EvalException && isStable) return "error\teval\t" + escape(message);
    if (root instanceof TLCRuntimeException failed && isStable) {
      if (failed.errorCode != EC.TLC_MODULE_VALUE_JAVA_METHOD_OVERRIDE) return "error\tassert\t" + escape(message);
      // A failure inside a native operator. MethodValue puts the stack trace where there is no message.
      if (failed.parameters[1].startsWith("Cannot cast ")) return "cast\t" + operator(failed.parameters[0]);
      if (failed.parameters[1].startsWith("java.lang.StackOverflowError")) return "overflow";
    }
    // TLC refuses to build a set of more than 1,000,000 elements. To a caller this is like `Assert.fail`.
    if (root instanceof WrongInvocationException) return "error\tassert\t" + escape(message);
    unanswered.add(definition.getName() + ": " + root.getClass().getSimpleName() + ": " + message);
    return "";
  }

  /** `+` for `public static ... tlc2.module.Integers.Plus(...)`. */
  private static String operator(String method) {
    String path = method.substring(0, method.indexOf('('));
    return TLARegistry.mapName(path.substring(path.lastIndexOf('.') + 1));
  }

  /** Every text of TLC's intern table, in the order of its numbers. */
  static String internedNames() throws ReflectiveOperationException {
    var field = InternTable.class.getDeclaredField("table");
    field.setAccessible(true);
    return Arrays.stream((UniqueString[]) field.get(UniqueString.internTbl))
        .filter(Objects::nonNull)
        .sorted(Comparator.comparingInt(UniqueString::getTok))
        .map(name -> escape(name.toString()) + "\n")
        .collect(Collectors.joining());
  }

  private static String escape(String text) {
    return text.replace("%", "%25").replace("\t", "%09").replace("\n", "%0A").replace("\r", "%0D");
  }
}

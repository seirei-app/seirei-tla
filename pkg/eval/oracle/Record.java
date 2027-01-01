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
import tlc2.tool.StateVec;
import tlc2.tool.TLCState;
import tlc2.tool.impl.FastTool;
import tlc2.util.Context;
import tlc2.util.FP64;
import tlc2.util.IdThread;
import tlc2.value.RandomEnumerableValues;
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
  /** The cases that crash TLC or have another message in every run. The format has no class for them. */
  private static final List<String> unanswered = new ArrayList<>();

  /** What TLC printed since the last case. */
  private static final ByteArrayOutputStream log = new ByteArrayOutputStream();

  private static int status = 0;

  public static void main(String[] arguments) throws Exception {
    // TLCSet and TLCGet use the registers of a worker. The size of its stack comes from -Xss, see tlc.sh.
    Thread thread = new IdThread(() -> run(arguments), "record", 0);
    thread.start();
    thread.join();
    System.exit(status);
  }

  private static void run(String[] arguments) {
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
        .filter(d -> d.getOriginallyDefinedInModuleNode().getName().toString().equals(module))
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
    log.reset();
    RandomEnumerableValues.setSeed(0);
    String outcome = outcome(tool, definition, state);
    String printed = log.toString(StandardCharsets.UTF_8);
    return printed.isEmpty() ? outcome : outcome + "\tprinted\t" + escape(printed);
  }

  private static String outcome(FastTool tool, OpDefNode definition, TLCState state) {
    try {
      return "value\t" + escape(tool.eval(definition.getBody(), Context.Empty, state).toString());
    } catch (Throwable e) {
      Failure failure = Failure.of(e);
      return switch (failure.kind()) {
        case "cast", "crash" -> failure.kind() + "\t" + failure.text();
        case "overflow" -> "overflow";
        case "unknown" -> {
          unanswered.add(definition.getName() + ": " + failure.text());
          yield "";
        }
        default -> "error\t" + failure.kind() + "\t" + failure.text();
      };
    }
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

  static String escape(String text) {
    return text.replace("%", "%25").replace("\t", "%09").replace("\n", "%0A").replace("\r", "%0D");
  }
}

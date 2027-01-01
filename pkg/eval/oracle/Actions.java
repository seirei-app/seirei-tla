import java.io.ByteArrayOutputStream;
import java.io.PrintStream;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.regex.Matcher;
import java.util.regex.Pattern;
import java.util.stream.Collectors;

import tla2sany.semantic.OpDeclNode;
import tla2sany.semantic.OpDefNode;
import tlc2.output.EC;
import tlc2.output.MP;
import tlc2.tool.Action;
import tlc2.tool.INextStateFunctor;
import tlc2.tool.TLCState;
import tlc2.tool.impl.FastTool;
import tlc2.util.FP64;
import tlc2.util.IdThread;
import util.SimpleFilenameToStream;
import util.ToolIO;
import util.Assert.TLCRuntimeException;

/**
 * Records the initial states, the actions and the next states that TLC generates for one module.
 *
 * Usage: java -cp tla2tools.jar:CLASSES Actions FOLDER MODULE STATES
 *
 * It reads MODULE.tla and MODULE.cfg of FOLDER, and writes the format that ../actions/README.md describes, without
 * the line for the exit status. TLC keeps its variables in static fields, so every module needs its own JVM.
 *
 * `TLCGlobals.warn` keeps its default `true`, unlike in Record. With it TLC only evaluates what is left of an action
 * once every variable has a value, as a user's run does. Without it a disjunction there generates a state for each
 * disjunct that is true.
 */
public final class Actions {
  private static final Pattern LIMIT = Pattern.compile("^\\\\\\* LIMIT (\\d+)$", Pattern.MULTILINE);
  private static final int DEFAULT_LIMIT = 200;

  /** What `Print` and `PrintT` wrote since the last line. */
  private static final StringBuilder printed = new StringBuilder();

  private final StringBuilder lines = new StringBuilder();
  /** The state and the action that are at work. */
  private String step = "-\t-";
  /** The distinct states in the order of their numbers, which start at 1. */
  private final List<TLCState> states = new ArrayList<>();
  private final Map<Long, Integer> numbers = new HashMap<>();
  private final Map<String, Long> fingerprints = new HashMap<>();
  private OpDeclNode[] variables;

  private static int status = 0;

  public static void main(String[] arguments) throws Exception {
    run(arguments);
    System.exit(status);
  }

  private static void run(String[] arguments) {
    ByteArrayOutputStream log = new ByteArrayOutputStream();
    PrintStream sink = new PrintStream(log, true, StandardCharsets.UTF_8) {
      @Override
      public void println(String text) {
        super.println(text);
        // TLC itself writes progress and warnings here, too.
        String module = tlc2.module.TLC.class.getName();
        if (StackWalker.getInstance().walk(calls -> calls.anyMatch(call -> call.getClassName().equals(module)))) {
          printed.append(text).append('\n');
        }
      }
    };
    ToolIO.out = sink;
    ToolIO.err = sink;
    try {
      Actions actions = new Actions();
      actions.record(arguments[0], arguments[1]);
      Files.writeString(Path.of(arguments[2]), actions.lines.toString());
    } catch (Throwable e) {
      System.err.println(arguments[1] + ": " + e + "\n" + log.toString(StandardCharsets.UTF_8));
      status = 1;
    }
  }

  private void record(String folder, String module) throws Exception {
    FP64.Init(0);
    Matcher comment = LIMIT.matcher(Files.readString(Path.of(folder, module + ".cfg")));
    int limit = comment.find() ? Integer.parseInt(comment.group(1)) : DEFAULT_LIMIT;
    FastTool tool;
    try {
      tool = new FastTool(folder, module, module, new SimpleFilenameToStream(folder));
    } catch (TLCRuntimeException e) {
      if (e.errorCode == EC.TLC_PARSING_FAILED || e.errorCode == EC.TLC_PARSING_FAILED2) throw e;
      // TLC splits `Next` into actions before it does anything else.
      failed(e);
      return;
    }
    flushPrinted();
    // Only a worker has registers for TLCSet. So a constant definition cannot set one, as in a real run. The size of the
    // stack comes from -Xss, see tlc.sh.
    Throwable[] thrown = new Throwable[1];
    Thread worker = new IdThread(() -> {
      try {
        generate(tool, limit);
      } catch (Throwable e) {
        thrown[0] = e;
      }
    }, "actions", 0);
    worker.start();
    worker.join();
    if (thrown[0] != null) throw new IllegalStateException(thrown[0]);
  }

  private void generate(FastTool tool, int limit) {
    variables = tool.getSpecProcessor().getVariablesNodes();
    line("variables", Arrays.stream(variables).map(v -> v.getName().toString()).collect(Collectors.joining("\t")));
    Action[] actions = tool.getActions();
    for (int i = 0; i < actions.length; i++) line("action", i + 1, describe(actions[i]));
    try {
      tool.getInitStates(state -> {
        if (state.allAssigned()) line("init", number(state));
        else line("incomplete", step, message(EC.TLC_INITIAL_STATE, "current state is not a legal state", state.toString()));
        return null;
      });
    } catch (Throwable e) {
      failed(e);
    }
    flushPrinted();
    for (int from = 1; from <= Math.min(states.size(), limit); from++) {
      for (int i = 0; i < actions.length; i++) takeAction(tool, actions, i, from);
    }
  }

  private void takeAction(FastTool tool, Action[] actions, int index, int from) {
    step = from + "\t" + (index + 1);
    INextStateFunctor functor = new INextStateFunctor() {
      @Override
      public Object addElement(TLCState current, Action action, TLCState next) {
        if (next.allAssigned()) line("next", step, number(next));
        else line("incomplete", step, unassigned(next, action, actions.length));
        return null;
      }
    };
    try {
      tool.getNextStates(functor, states.get(from - 1), actions[index]);
    } catch (Throwable e) {
      failed(e);
    }
    flushPrinted();
  }

  private void line(Object... cells) {
    flushPrinted();
    append(cells);
  }

  private void flushPrinted() {
    if (printed.isEmpty()) return;
    append("printed", step, Record.escape(printed.toString()));
    printed.setLength(0);
  }

  private void append(Object... cells) {
    lines.append(Arrays.stream(cells).map(Object::toString).collect(Collectors.joining("\t"))).append('\n');
  }

  private void failed(Throwable thrown) {
    Failure failure = Failure.of(thrown);
    if (failure.kind().equals("unknown")) throw new IllegalStateException(step + ": " + failure.text(), thrown);
    line("error", step, failure.kind(), failure.text());
  }

  /** The number of a state. A new one gets its line first. */
  private int number(TLCState state) {
    state.deepNormalize();
    long fingerprint = state.fingerPrint();
    String text = Arrays.stream(variables)
        .map(v -> Record.escape(state.lookup(v.getName()).toString())).collect(Collectors.joining("\t"));
    Long known = fingerprints.putIfAbsent(text, fingerprint);
    Integer number = numbers.get(fingerprint);
    if ((known != null && known != fingerprint) || (known == null && number != null)) {
      throw new IllegalStateException("the printed text does not identify the state " + text);
    }
    if (number != null) return number;
    states.add(state);
    numbers.put(fingerprint, states.size());
    line("state", states.size(), text);
    return states.size();
  }

  /** The name, the parameters and the location, which `getLocation` prints in one text. */
  private static String describe(Action action) {
    String place = action.pred.getLocation().toString();
    String printed = action.getLocation("");
    String parameters = printed.substring(1, printed.length() - place.length() - 2);
    return action.getName() + "\t" + Record.escape(parameters) + "\t" + place;
  }

  /** What `tlc2.tool.Worker` prints. */
  private static String unassigned(TLCState state, Action action, int actions) {
    List<String> names = state.getUnassigned().stream().map(v -> v.getName().toString()).toList();
    String verb = names.size() > 1 ? "s are" : " is";
    String list = String.join(", ", names);
    return actions == 1
        ? message(EC.TLC_STATE_NOT_COMPLETELY_SPECIFIED_NEXT, verb, list)
        : message(EC.TLC_STATE_NOT_COMPLETELY_SPECIFIED_NEXT, action.getName().toString(), verb, list);
  }

  private static String message(int code, String... parameters) {
    return Record.escape(MP.getMessage(code, parameters));
  }
}

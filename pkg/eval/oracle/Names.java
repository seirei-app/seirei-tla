import java.io.ByteArrayOutputStream;
import java.io.PrintStream;
import java.nio.file.Files;
import java.nio.file.Path;

import tlc2.TLCGlobals;
import tlc2.tool.impl.FastTool;
import util.SimpleFilenameToStream;
import util.ToolIO;

/**
 * Records the order in which TLC interns the texts of a module.
 *
 * Usage: java -cp tla2tools.jar:CLASSES Names FOLDER MODULE CONFIG NAMES [LIBRARY...]
 */
public final class Names {
  /** SANY needs less. What TLC evaluates afterwards can take hours, and comes after the names of the files. */
  private static final long LIMIT_MILLISECONDS = 15_000;

  public static void main(String[] arguments) throws Exception {
    ToolIO.out = new PrintStream(new ByteArrayOutputStream());
    ToolIO.err = ToolIO.out;
    TLCGlobals.warn = false;
    String[] library = java.util.Arrays.copyOfRange(arguments, 4, arguments.length);
    Throwable[] failure = new Throwable[1];
    Thread thread = new Thread(null, () -> {
      try {
        new FastTool(arguments[0], arguments[1], arguments[2], new SimpleFilenameToStream(library));
      } catch (Throwable e) {
        failure[0] = e;
      }
    }, "names", 16L << 20);
    thread.setDaemon(true);
    thread.start();
    thread.join(LIMIT_MILLISECONDS);
    String names = Record.internedNames();
    // SANY makes this node after it has read every file, and before it analyzes them.
    if (!names.contains("\nnullLabelNode\n")) {
      System.err.println(arguments[1] + ": SANY did not finish: " + failure[0]);
      System.exit(1);
    }
    Files.writeString(Path.of(arguments[3]), names);
    // A refused specification has an incomplete table. A failure of TLC after that does not matter.
    if (failure[0] != null) System.err.println(arguments[1] + ": " + failure[0].toString().lines().findFirst().orElse(""));
    System.exit(0);
  }
}

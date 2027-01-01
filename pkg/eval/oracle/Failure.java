import tlc2.tool.EvalException;
import tlc2.tool.FingerprintException;
import tlc2.tool.impl.TLARegistry;
import util.Assert.TLCRuntimeException;
import util.WrongInvocationException;

/**
 * How TLC fails. `kind` is `eval`, `assert`, `cast`, `crash` or `overflow`, as in ../corpus/README.md. `text` is the
 * escaped message, or the operator of a `cast` or a `crash`. The formats have no class for the kind `unknown`: TLC
 * crashes in another way, or its message differs in every run.
 */
record Failure(String kind, String text) {
  /** How TLC wraps the failure of an operator that it has in Java: the method comes between the first two. */
  private static final String WRAPPER = "Attempted to apply the operator overridden by the Java method\n";
  private static final String WRAPPER_END = ",\nbut it produced the following error:\n";

  static Failure of(Throwable thrown) {
    Throwable root = thrown;
    while (root instanceof FingerprintException && root.getCause() != null) root = root.getCause();
    String message = String.valueOf(root.getMessage());
    if (root instanceof StackOverflowError) return new Failure("overflow", "");
    // TLC refuses to build a set of more than 1,000,000 elements. To a caller this is like `Assert.fail`.
    // So is the refusal to count or list a `kSubset` that is too large.
    boolean isKnown = root instanceof EvalException || root instanceof TLCRuntimeException
        || root instanceof WrongInvocationException || root instanceof IllegalArgumentException
            && message.matches("Subset too large\\.|k=-?\\d+ and n=\\d+");
    String method = null;
    while (message.startsWith(WRAPPER)) {
      int end = message.indexOf(WRAPPER_END);
      method = message.substring(WRAPPER.length(), end);
      message = message.substring(end + WRAPPER_END.length());
    }
    if (method != null) {
      // Where Java has no message, MethodValue puts the stack trace, and EvaluatingValue the name of the class.
      if (message.startsWith("java.lang.StackOverflowError")) return new Failure("overflow", "");
      if (message.startsWith("Cannot cast ") || message.matches("(?s)class \\S+ cannot be cast to class .*")) {
        return new Failure("cast", operator(method));
      }
      if (message.matches("(?s)(Cannot (invoke|read|load) |Index -?\\d+ out of bounds|Index: -?\\d+, Size: |/ by zero).*")) {
        return new Failure("crash", operator(method));
      }
    }
    // TLC prints the identity of a Java object in this one, which differs in every run.
    if (!isKnown || message.contains("$Enumerator@") || message.contains("<Java Method: ")) {
      return new Failure("unknown", root.getClass().getSimpleName() + ": " + message);
    }
    boolean isWrapped = method != null;
    return new Failure(root instanceof EvalException && !isWrapped ? "eval" : "assert", Record.escape(message));
  }

  /** `+` for `public static ... tlc2.module.Integers.Plus(...)`. */
  private static String operator(String method) {
    String path = method.substring(0, method.indexOf('('));
    return TLARegistry.mapName(path.substring(path.lastIndexOf('.') + 1));
  }
}

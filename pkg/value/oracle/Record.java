import java.util.ArrayList;
import java.util.Arrays;
import java.util.Collections;
import java.util.List;
import java.util.Random;

import tlc2.module.Integers;
import tlc2.util.FP64;
import tlc2.value.Values;
import tlc2.value.impl.BoolValue;
import tlc2.value.impl.FcnRcdValue;
import tlc2.value.impl.IntValue;
import tlc2.value.impl.IntervalValue;
import tlc2.value.impl.ModelValue;
import tlc2.value.impl.RecordValue;
import tlc2.value.impl.SetEnumValue;
import tlc2.value.impl.StringValue;
import tlc2.value.impl.TupleValue;
import tlc2.value.impl.Value;
import util.UniqueString;

/**
 * Records what TLC's own value classes answer for a random corpus.
 *
 * Usage: java -cp tla2tools.jar Record.java SEED PAIRS
 *
 * Every line is tab separated. Values are written in the prefix notation that
 * README.md describes, so that both sides build the same representation.
 */
public final class Record {
  // The intern order. It is deliberately not alphabetical.
  static final String[] STRINGS = { "zq1", "ab7", "mm3", "b", "a", "x y", "WF_x", "SF_", "7", "_", "q\"t", "s\\t",
      "l\nf", "t\tb", "r\rn", "f\ff", "\u00e9t", "\ud835\udcb3", "", "k_9" };
  static final String[] MODELS = { "m1", "x_1", "y_1", "k", "x_2", "x_" };
  static final String[] FIELDS = { "b", "zq1", "a", "ab7" };
  static final int[] EDGES = { Integer.MIN_VALUE, -7, -1, 0, 1, 2, 7, 46341, Integer.MAX_VALUE };

  static Random random;

  interface Node {
    Value build();
  }

  record Atom(String text, java.util.function.Supplier<Value> make) implements Node {
    public Value build() {
      return make.get();
    }

    public String toString() {
      return text;
    }
  }

  record Many(String kind, List<Node> items) implements Node {
    public Value build() {
      final Value[] values = items.stream().map(Node::build).toArray(Value[]::new);
      return kind.equals("set") ? new SetEnumValue(values, false) : new TupleValue(values);
    }

    public String toString() {
      return kind + " " + items.size() + join(items);
    }
  }

  record Pairs(List<Node> keys, List<Node> items) implements Node {
    public Value build() {
      return new FcnRcdValue(keys.stream().map(Node::build).toArray(Value[]::new),
          items.stream().map(Node::build).toArray(Value[]::new), false);
    }

    public String toString() {
      final StringBuilder sb = new StringBuilder("fcn " + keys.size());
      for (int i = 0; i < keys.size(); i++) {
        sb.append(' ').append(keys.get(i)).append(' ').append(items.get(i));
      }
      return sb.toString();
    }
  }

  record Ranged(int low, List<Node> items) implements Node {
    public Value build() {
      return new FcnRcdValue(new IntervalValue(low, low + items.size() - 1),
          items.stream().map(Node::build).toArray(Value[]::new));
    }

    public String toString() {
      return "ran " + low + " " + items.size() + join(items);
    }
  }

  record Fields(List<String> names, List<Node> items) implements Node {
    public Value build() {
      return new RecordValue(names.stream().map(UniqueString::of).toArray(UniqueString[]::new),
          items.stream().map(Node::build).toArray(Value[]::new), false);
    }

    public String toString() {
      final StringBuilder sb = new StringBuilder("rcd " + names.size());
      for (int i = 0; i < names.size(); i++) {
        sb.append(' ').append(escape(names.get(i))).append(' ').append(items.get(i));
      }
      return sb.toString();
    }
  }

  static String join(final List<Node> items) {
    final StringBuilder sb = new StringBuilder();
    items.forEach(n -> sb.append(' ').append(n));
    return sb.toString();
  }

  /** Percent-escapes control characters, '%' and, inside a value, spaces. */
  static String escape(final String s) {
    return s.isEmpty() ? "%" : escapeText(s).replace(" ", "%20");
  }

  static String escapeText(final String s) {
    final StringBuilder sb = new StringBuilder();
    for (final char c : s.toCharArray()) {
      sb.append(c < ' ' || c == '%' ? String.format("%%%02X", (int) c) : String.valueOf(c));
    }
    return sb.toString();
  }

  static <T> T pick(final T[] from) {
    return from[random.nextInt(from.length)];
  }

  static Node integer(final int i) {
    return new Atom("int " + i, () -> IntValue.gen(i));
  }

  static Node string(final String s) {
    return new Atom("str " + escape(s), () -> new StringValue(s));
  }

  static Node model(final String s) {
    return new Atom("mod " + s, () -> ModelValue.make(s));
  }

  static Node interval(final int lo, final int hi) {
    return new Atom("ivl " + lo + " " + hi, () -> new IntervalValue(lo, hi));
  }

  /** A type of values. Values of one type are comparable unless a slip occurs. */
  sealed interface Type permits Base, SetOf, SeqOf, FcnOf, RcdOf {
  }

  enum Base implements Type {
    BOOL, INT, STR, MODEL
  }

  record SetOf(Type item) implements Type {
  }

  record SeqOf(Type item) implements Type {
  }

  record FcnOf(Type key, Type item) implements Type {
  }

  record RcdOf(Type item) implements Type {
  }

  static Type type(final int depth) {
    if (depth == 0 || random.nextInt(4) == 0) {
      return pick(new Type[] { Base.INT, Base.INT, Base.STR, Base.BOOL, Base.MODEL });
    }
    switch (random.nextInt(5)) {
    case 0:
      return new SetOf(Base.INT);
    case 1:
      return new SetOf(type(depth - 1));
    case 2:
      return new SeqOf(type(depth - 1));
    case 3:
      return new FcnOf(type(depth - 1), type(depth - 1));
    default:
      return new RcdOf(type(depth - 1));
    }
  }

  static List<Node> nodes(final Type t, final int count, final int width) {
    final List<Node> res = new ArrayList<>();
    for (int i = 0; i < count; i++) {
      res.add(node(t, width));
    }
    return res;
  }

  static Node node(Type t, final int width) {
    if (random.nextInt(25) == 0) {
      t = type(1); // a slip: a value of another type
    } else if (random.nextInt(25) == 0) {
      return model(pick(MODELS));
    }
    final int n = random.nextInt(width + 1);
    if (t instanceof Base b) {
      switch (b) {
      case BOOL:
        final boolean v = random.nextBoolean();
        return new Atom(v ? "yes" : "no", () -> new BoolValue(v));
      case INT:
        return integer(random.nextInt(20) == 0 ? EDGES[random.nextInt(EDGES.length)] : random.nextInt(4));
      case STR:
        return string(random.nextBoolean() ? pick(STRINGS) : pick(FIELDS));
      default:
        return model(pick(MODELS));
      }
    }
    if (t instanceof SetOf s) {
      if (s.item() == Base.INT && random.nextBoolean()) {
        if (random.nextInt(30) == 0) {
          return interval(Integer.MIN_VALUE, random.nextInt(3));
        }
        final int lo = random.nextInt(3);
        return interval(lo, lo + random.nextInt(4) - 1);
      }
      return new Many("set", nodes(s.item(), n, width));
    }
    if (t instanceof SeqOf s) {
      final List<Node> items = nodes(s.item(), n, width);
      switch (random.nextInt(3)) {
      case 0:
        return new Many("tup", items);
      case 1:
        return new Ranged(1, items);
      default:
        final List<Node> keys = new ArrayList<>();
        for (int i = 1; i <= n; i++) {
          keys.add(integer(i));
        }
        Collections.shuffle(keys, random);
        return new Pairs(keys, items);
      }
    }
    if (t instanceof FcnOf f) {
      if (f.key() == Base.INT && random.nextBoolean()) {
        return new Ranged(random.nextInt(3), nodes(f.item(), n, width));
      }
      return new Pairs(nodes(f.key(), n, width), nodes(f.item(), n, width));
    }
    final List<String> names = new ArrayList<>(Arrays.asList(FIELDS));
    Collections.shuffle(names, random);
    final int m = Math.min(n, names.size());
    final List<Node> items = nodes(((RcdOf) t).item(), m, width);
    if (random.nextBoolean()) {
      return new Fields(names.subList(0, m), items);
    }
    return new Pairs(names.subList(0, m).stream().map(Record::string).toList(), items);
  }

  /** Another way to write the same value, so that equal pairs are common. */
  static Node reshape(final Node n) {
    if (n instanceof Many m) {
      final List<Node> items = new ArrayList<>(m.items().stream().map(Record::reshape).toList());
      if (m.kind().equals("set")) {
        if (!items.isEmpty() && random.nextInt(3) == 0) {
          items.add(items.get(0));
        }
        Collections.shuffle(items, random);
        return new Many("set", items);
      }
      return sequence(items);
    }
    if (n instanceof Ranged r) {
      final List<Node> items = r.items().stream().map(Record::reshape).toList();
      if (r.low() == 1) {
        return sequence(items);
      }
      final List<Node> keys = new ArrayList<>();
      for (int i = 0; i < items.size(); i++) {
        keys.add(integer(r.low() + i));
      }
      return new Pairs(keys, items);
    }
    if (n instanceof Fields f) {
      return new Pairs(f.names().stream().map(Record::string).toList(), f.items().stream().map(Record::reshape).toList());
    }
    if (n instanceof Pairs p) {
      final List<Integer> order = new ArrayList<>();
      for (int i = 0; i < p.keys().size(); i++) {
        order.add(i);
      }
      Collections.shuffle(order, random);
      return new Pairs(order.stream().map(i -> reshape(p.keys().get(i))).toList(),
          order.stream().map(i -> reshape(p.items().get(i))).toList());
    }
    if (n.build() instanceof IntervalValue v && v.high < 100 && v.low > -100) {
      final List<Node> items = new ArrayList<>();
      for (int i = v.low; i <= v.high; i++) {
        items.add(integer(i));
      }
      Collections.shuffle(items, random);
      return new Many("set", items);
    }
    return n;
  }

  static Node sequence(final List<Node> items) {
    if (random.nextBoolean()) {
      return new Many("tup", items);
    }
    return new Ranged(1, items);
  }

  interface Answer {
    Object get() throws Exception;
  }

  static String ask(final Answer answer) {
    try {
      return escapeText(String.valueOf(answer.get()));
    } catch (final Exception e) {
      return "!" + escapeText(String.valueOf(e.getMessage()));
    }
  }

  static void line(final String head, final Answer answer) {
    System.out.println(head + "\t" + ask(answer));
  }

  static void arithmetic() {
    for (final int x : EDGES) {
      final IntValue a = IntValue.gen(x);
      line("neg\t" + x + "\t0", () -> Integers.Neg(a));
      for (final int y : EDGES) {
        final IntValue b = IntValue.gen(y);
        line("add\t" + x + "\t" + y, () -> Integers.Plus(a, b));
        line("sub\t" + x + "\t" + y, () -> Integers.Minus(a, b));
        line("mul\t" + x + "\t" + y, () -> Integers.Times(a, b));
        line("div\t" + x + "\t" + y, () -> Integers.Divide(a, b));
        line("mod\t" + x + "\t" + y, () -> Integers.Mod(a, b));
        // 1^2147483647 takes TLC seconds, so only small exponents are recorded.
        if (y <= 7) {
          line("pow\t" + x + "\t" + y, () -> Integers.Expt(a, b));
        }
      }
    }
  }

  /** Interns every name of the corpus and records the order. */
  static void names() {
    final StringBuilder names = new StringBuilder("names");
    int last = 0;
    for (final String s : STRINGS) {
      final int token = UniqueString.of(s).getTok();
      if (token <= last) {
        throw new IllegalStateException("interned out of order: " + s);
      }
      last = token;
      names.append('\t').append(escape(s));
    }
    for (final String s : MODELS) {
      ModelValue.make(s);
      names.append('\t').append(escape(s));
    }
    System.out.println(names);
  }

  public static void main(final String[] args) {
    random = new Random(Long.parseLong(args[0]));
    final int pairs = Integer.parseInt(args[1]);
    FP64.Init(0);
    names();

    arithmetic();
    for (int i = 0; i < pairs; i++) {
      final Type t = type(3);
      final Node a = node(t, 3);
      final Node b = switch (random.nextInt(8)) {
      case 0 -> node(type(2), 3);
      case 1, 2, 3 -> reshape(a);
      default -> node(t, 3);
      };
      final String order = ask(() -> Integer.signum(a.build().compareTo(b.build())));
      line("rel\t" + a + "\t" + b + "\t" + order, () -> a.build().equals(b.build()));
      if (i % 3 == 0) {
        line("raw\t" + a, () -> a.build().toString());
        line("nrm\t" + a, () -> {
          final Value v = a.build();
          v.fingerPrint(FP64.New());
          return v.toString();
        });
      }
      if (i % 6 == 0) {
        final Node wide = node(type(3), 7);
        line("fit\t" + wide, () -> Values.ppr(wide.build().toString()));
      }
    }
  }
}

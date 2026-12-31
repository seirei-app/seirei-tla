import java.lang.reflect.InvocationHandler;
import java.lang.reflect.Proxy;
import java.util.ArrayList;
import java.util.Collections;
import java.util.List;
import java.util.Random;
import java.util.Set;
import java.util.function.Supplier;

import tla2sany.semantic.FormalParamNode;
import tla2sany.semantic.OpDeclNode;
import tla2sany.semantic.SemanticNode;
import tla2sany.semantic.SymbolNode;
import tlc2.TLCGlobals;
import tlc2.module.AnySet;
import tlc2.module.Integers;
import tlc2.module.Naturals;
import tlc2.module.Sequences;
import tlc2.module.Strings;
import tlc2.tool.ITool;
import tlc2.tool.StateVec;
import tlc2.tool.TLCState;
import tlc2.util.Context;
import tlc2.util.FP64;
import tlc2.value.IValue;
import tlc2.value.impl.BoolValue;
import tlc2.value.impl.Enumerable;
import tlc2.value.impl.FcnRcdValue;
import tlc2.value.impl.IntValue;
import tlc2.value.impl.ModelValue;
import tlc2.value.impl.RecordValue;
import tlc2.value.impl.Reducible;
import tlc2.value.impl.SetCapValue;
import tlc2.value.impl.SetCupValue;
import tlc2.value.impl.SetDiffValue;
import tlc2.value.impl.SetEnumValue;
import tlc2.value.impl.SetOfFcnsValue;
import tlc2.value.impl.SetOfRcdsValue;
import tlc2.value.impl.SetOfTuplesValue;
import tlc2.value.impl.SetPredValue;
import tlc2.value.impl.StringValue;
import tlc2.value.impl.SubsetValue;
import tlc2.value.impl.TupleValue;
import tlc2.value.impl.UnionValue;
import tlc2.value.impl.Value;
import tlc2.value.impl.ValueEnumeration;
import tlc2.value.impl.ValueVec;
import util.UniqueString;

/**
 * Records what TLC's own set classes answer for a random corpus of lazy sets.
 *
 * Usage: java -cp tla2tools.jar:CLASSES RecordLazy SEED SETS
 *
 * The lines and the notation are the ones that README.md describes. The sets
 * are combined the way tlc2.tool.impl.Tool evaluates the operators.
 */
public final class RecordLazy {
  /** Sets with a larger part, and longer lines, are left out of the corpus. */
  static final int LARGEST_PART = 100;
  static final int LONGEST_LINE = 600;

  static final FormalParamNode BOUND = new FormalParamNode(UniqueString.of("x"), 0, null, null, null);

  /** A predicate that stands for the body of a filtered set. */
  static final class Predicate extends SemanticNode {
    final String name;

    Predicate(final String name) {
      super(0, null);
      this.name = name;
    }

    boolean holds(final Value v) {
      switch (name) {
      case "all":
        return true;
      case "none":
        return false;
      case "two":
        return v instanceof Enumerable && v.size() == 2;
      default:
        return v.toString().length() % 2 == 0;
      }
    }

    @Override
    public String toString() {
      return name;
    }

    @Override
    public String levelDataToString() {
      return "";
    }
  }

  static final String[] PREDICATES = { "even", "even", "even", "all", "none", "two" };

  /** An evaluator that can evaluate a Predicate and nothing else. */
  static final ITool TOOL = (ITool) Proxy.newProxyInstance(RecordLazy.class.getClassLoader(),
      new Class<?>[] { ITool.class }, (InvocationHandler) (proxy, method, args) -> {
        if (!method.getName().equals("eval")) {
          throw new UnsupportedOperationException(method.getName());
        }
        final Value v = (Value) ((Context) args[1]).lookup(BOUND);
        return ((Predicate) args[0]).holds(v) ? BoolValue.ValTrue : BoolValue.ValFalse;
      });

  /** SetPredValue copies the state it is given, and nothing looks at it. */
  static final class NoState extends TLCState {
    public TLCState bind(final UniqueString name, final IValue value) {
      return this;
    }

    public TLCState bind(final SymbolNode id, final IValue value) {
      return this;
    }

    public TLCState unbind(final UniqueString name) {
      return this;
    }

    public IValue lookup(final UniqueString var) {
      return null;
    }

    public boolean containsKey(final UniqueString var) {
      return false;
    }

    public TLCState copy() {
      return this;
    }

    public TLCState deepCopy() {
      return this;
    }

    public StateVec addToVec(final StateVec states) {
      return states;
    }

    public void deepNormalize() {
    }

    public long fingerPrint() {
      return 0;
    }

    public boolean allAssigned() {
      return true;
    }

    public Set<OpDeclNode> getUnassigned() {
      return Collections.emptySet();
    }

    public TLCState createEmpty() {
      return this;
    }

    public String toString() {
      return "";
    }

    public String toString(final TLCState last) {
      return "";
    }

    public String toString(final UniqueString[] vars, final TLCState last) {
      return "";
    }
  }

  // The operators as Tool evaluates them: OPCODE_cup, OPCODE_cap,
  // OPCODE_setdiff and OPCODE_sso.

  static Value cup(final Value l, final Value r) {
    if (l instanceof Reducible x) {
      return x.cup(r);
    }
    return r instanceof Reducible y ? y.cup(l) : new SetCupValue(l, r);
  }

  static Value cap(final Value l, final Value r) {
    if (l instanceof Reducible x) {
      return x.cap(r);
    }
    return r instanceof Reducible y ? y.cap(l) : new SetCapValue(l, r);
  }

  static Value diff(final Value l, final Value r) {
    return l instanceof Reducible x ? x.diff(r) : new SetDiffValue(l, r);
  }

  static Value filter(final Value base, final Predicate p) {
    if (!(base instanceof Reducible)) {
      return new SetPredValue(BOUND, base, p, TOOL, Context.Empty, new NoState(), null, 0);
    }
    final ValueVec kept = new ValueVec();
    final ValueEnumeration all = ((Enumerable) base).elements();
    Value v;
    while ((v = all.nextElement()) != null) {
      if (p.holds(v)) {
        kept.addElement(v);
      }
    }
    return new SetEnumValue(kept, base.isNormalized());
  }

  static Record.Node node(final String text, final Supplier<Value> make) {
    return new Record.Atom(text, make);
  }

  static Record.Node pair(final String kind, final Record.Node l, final Record.Node r,
      final java.util.function.BinaryOperator<Value> make) {
    return node(kind + " " + l + " " + r, () -> make.apply(l.build(), r.build()));
  }

  static final Record.Node[] ENDLESS = { node("nats", Naturals::Nat), node("ints", Integers::Int),
      node("strs", Strings::STRING), node("any", AnySet::ANY) };

  /** What the elements of a generated set look like. */
  sealed interface Type permits Atoms, Sets, Functions, Sequence, Fields {
  }

  enum Atoms implements Type {
    BOOL, INT, STR, MODEL
  }

  record Sets(Type item) implements Type {
  }

  record Functions(Type key, Type item) implements Type {
  }

  record Sequence(List<Type> items) implements Type {
  }

  record Fields(List<String> names, List<Type> items) implements Type {
  }

  static Type type(final int depth) {
    final Random random = Record.random;
    if (depth == 0 || random.nextInt(5) == 0) {
      return Record.pick(new Type[] { Atoms.INT, Atoms.INT, Atoms.INT, Atoms.STR, Atoms.BOOL, Atoms.MODEL });
    }
    switch (random.nextInt(5)) {
    case 0:
    case 1:
      return new Sets(type(depth - 1));
    case 2:
      return new Functions(type(0), type(depth - 1));
    case 3:
      final List<Type> items = new ArrayList<>();
      for (int i = 0; i < 2 + random.nextInt(2); i++) {
        items.add(type(depth - 1));
      }
      return new Sequence(items);
    default:
      final List<String> names = new ArrayList<>(List.of(Record.FIELDS));
      Collections.shuffle(names, random);
      final List<String> some = names.subList(0, 1 + random.nextInt(2));
      return new Fields(some, some.stream().map(n -> type(depth - 1)).toList());
    }
  }

  static Record.Node value(Type t) {
    final Random random = Record.random;
    if (random.nextInt(40) == 0) {
      t = type(1); // a slip: a value of another type
    }
    switch (t) {
    case Atoms a:
      switch (a) {
      case BOOL:
        final boolean b = random.nextBoolean();
        return node(b ? "yes" : "no", () -> b ? BoolValue.ValTrue : BoolValue.ValFalse);
      case INT:
        return Record.integer(random.nextInt(25) == 0 ? -1 : random.nextInt(5));
      case STR:
        return Record.string(Record.pick(Record.FIELDS));
      default:
        return Record.model(Record.pick(Record.MODELS));
      }
    case Sets s:
      return explicit(s.item(), random.nextInt(4));
    case Functions f:
      final List<Record.Node> keys = values(f.key(), random.nextInt(3));
      return new Record.Pairs(keys, keys.stream().map(k -> value(f.item())).toList());
    case Sequence s:
      return new Record.Many("tup", s.items().stream().map(RecordLazy::value).toList());
    case Fields f:
      final List<Record.Node> items = f.items().stream().map(RecordLazy::value).toList();
      return random.nextInt(3) > 0 ? new Record.Fields(f.names(), items)
          : new Record.Pairs(f.names().stream().map(Record::string).toList(), items);
    }
  }

  static List<Record.Node> values(final Type t, final int count) {
    final List<Record.Node> res = new ArrayList<>();
    for (int i = 0; i < count; i++) {
      res.add(value(t));
    }
    return res;
  }

  static Record.Node explicit(final Type t, final int count) {
    return new Record.Many("set", values(t, count));
  }

  /** A set whose elements have this type, unless a slip occurs. */
  static Record.Node set(final Type t, final int depth) {
    final Random random = Record.random;
    if (random.nextInt(30) == 0) {
      return random.nextInt(4) == 0 ? value(type(1)) : Record.pick(ENDLESS); // a slip
    }
    if (depth > 0 && random.nextInt(2) == 0) {
      switch (random.nextInt(5)) {
      case 0:
        return pair("cup", set(t, depth - 1), set(t, depth - 1), RecordLazy::cup);
      case 1:
        return pair("cap", set(t, depth - 1), set(t, depth - 1), RecordLazy::cap);
      case 2:
        return pair("dif", set(t, depth - 1), set(t, depth - 1), RecordLazy::diff);
      case 3:
        final Record.Node family = random.nextInt(3) == 0 ? set(new Sets(t), depth - 1) : family(t, depth - 1);
        return node("uni " + family, () -> UnionValue.union(family.build()));
      default:
        final Predicate p = new Predicate(Record.pick(PREDICATES));
        final Record.Node base = set(t, depth - 1);
        return node("flt " + p + " " + base, () -> filter(base.build(), p));
      }
    }
    if (depth > 0 && !(t instanceof Atoms) && random.nextInt(8) > 0) {
      return product(t, depth);
    }
    if (t == Atoms.INT && random.nextInt(2) == 0) {
      final int low = random.nextInt(3);
      return Record.interval(low, low + random.nextInt(4) - 1);
    }
    if (t == Atoms.BOOL && random.nextInt(3) > 0) {
      return node("bools", () -> new SetEnumValue(new Value[] { BoolValue.ValFalse, BoolValue.ValTrue }, true));
    }
    if (random.nextInt(15) == 0) {
      return t == Atoms.INT ? ENDLESS[random.nextInt(2)] : t == Atoms.STR ? ENDLESS[2] : ENDLESS[3];
    }
    return explicit(t, random.nextInt(4));
  }

  /** An explicit set of sets, some of them lazy. */
  static Record.Node family(final Type t, final int depth) {
    final List<Record.Node> sets = new ArrayList<>();
    for (int i = 0; i < Record.random.nextInt(4); i++) {
      sets.add(set(t, depth));
    }
    return new Record.Many("set", sets);
  }

  /** The kind of lazy set that values of this composite type come from. */
  static Record.Node product(final Type t, final int depth) {
    switch (t) {
    case Sets s:
      final Record.Node base = set(s.item(), depth - 1);
      return node("pow " + base, () -> new SubsetValue(base.build()));
    case Functions f:
      return functions(set(f.key(), depth - 1), set(f.item(), depth - 1));
    case Sequence s:
      if (Record.random.nextInt(5) == 0) {
        final Record.Node range = set(s.items().get(0), depth - 1);
        if (Record.random.nextBoolean()) {
          return functions(Record.interval(1, s.items().size()), range);
        }
        return node("seq " + range, () -> Sequences.Seq(range.build()));
      }
      final List<Record.Node> sets = s.items().stream().map(i -> set(i, depth - 1)).toList();
      return node("prd " + sets.size() + Record.join(sets),
          () -> new SetOfTuplesValue(sets.stream().map(Record.Node::build).toArray(Value[]::new)));
    case Fields f:
      final List<String> names = new ArrayList<>(f.names());
      if (Record.random.nextInt(25) == 0) {
        names.set(names.size() - 1, names.get(0)); // a slip: maybe a repeated name
      }
      final List<Record.Node> ranges = f.items().stream().map(i -> set(i, depth - 1)).toList();
      final StringBuilder text = new StringBuilder("rcs " + names.size());
      for (int i = 0; i < names.size(); i++) {
        text.append(' ').append(names.get(i)).append(' ').append(ranges.get(i));
      }
      return node(text.toString(),
          () -> new SetOfRcdsValue(names.stream().map(UniqueString::of).toArray(UniqueString[]::new),
              ranges.stream().map(Record.Node::build).toArray(Value[]::new), false));
    case Atoms a:
      throw new IllegalArgumentException(a.name());
    }
  }

  static Record.Node functions(final Record.Node domain, final Record.Node range) {
    return node("fns " + domain + " " + range, () -> new SetOfFcnsValue(domain.build(), range.build()));
  }

  /** The notation of a value that TLC made. */
  static Record.Node spell(final Value v) {
    if (v instanceof BoolValue b) {
      return node(b.val ? "yes" : "no", () -> b.val ? BoolValue.ValTrue : BoolValue.ValFalse);
    }
    if (v instanceof IntValue i) {
      return Record.integer(i.val);
    }
    if (v instanceof StringValue s) {
      return Record.string(s.val.toString());
    }
    if (v instanceof ModelValue m) {
      return Record.model(m.val.toString());
    }
    if (v instanceof TupleValue t) {
      return new Record.Many("tup", spellAll(t.elems));
    }
    if (v instanceof RecordValue r) {
      return new Record.Fields(List.of(r.names).stream().map(UniqueString::toString).toList(), spellAll(r.values));
    }
    if (v instanceof FcnRcdValue f) {
      if (f.intv != null) {
        return new Record.Ranged(f.intv.low, spellAll(f.values));
      }
      return new Record.Pairs(spellAll(f.domain), spellAll(f.values));
    }
    final List<Record.Node> items = new ArrayList<>(spellAll(((SetEnumValue) v.toSetEnum()).elems.toArray()));
    Collections.shuffle(items, Record.random);
    return new Record.Many("set", items);
  }

  static List<Record.Node> spellAll(final Value[] vs) {
    return List.of(vs).stream().map(RecordLazy::spell).toList();
  }

  /** The number of elements, or `most + 1` if there are more. */
  static int count(final ValueEnumeration all, final int most) {
    int n = 0;
    while (n <= most && all.nextElement() != null) {
      n++;
    }
    return n;
  }

  /** Whether no set inside `v` is large, so that replaying a line stays fast. */
  static boolean isLight(final Value v) {
    final List<Value> parts;
    switch (v) {
    case SubsetValue s -> parts = List.of(s.set);
    case SetOfFcnsValue s -> parts = List.of(s.domain, s.range);
    case SetOfRcdsValue s -> parts = List.of(s.values);
    case SetOfTuplesValue s -> parts = List.of(s.sets);
    case SetCupValue s -> parts = List.of(s.set1, s.set2);
    case SetCapValue s -> parts = List.of(s.set1, s.set2);
    case SetDiffValue s -> parts = List.of(s.set1, s.set2);
    case SetPredValue s -> parts = List.of(s.inVal);
    case UnionValue s -> parts = List.of(s.set);
    case SetEnumValue s -> parts = List.of(s.elems.toArray());
    default -> parts = List.of();
    }
    if (!parts.stream().allMatch(RecordLazy::isLight)) {
      return false;
    }
    try {
      return !(v instanceof Enumerable e) || count(e.elements(), LARGEST_PART) <= LARGEST_PART;
    } catch (final RuntimeException e) {
      return true; // recorded as a failure to enumerate
    }
  }

  /** Lines that are too long, or that show a Java object id, say nothing. */
  static void line(final String text) {
    if (text.length() <= LONGEST_LINE && !text.contains("$Enumerator@")) {
      System.out.println(text);
    }
  }

  /** The three ways in which Tool.java enumerates a set. */
  enum Order {
    /** `x \in S` when it generates states. */
    WRITTEN,
    /** Quantifiers and everything else that goes through Tool.contexts. */
    NORMAL,
    /** CHOOSE, which normalizes the set first (OPCODE_bc). */
    CHOICE
  }

  static ValueEnumeration elements(final Value set, final Order order) {
    if (order == Order.WRITTEN) {
      return ((Enumerable) set).elements();
    }
    if (order == Order.CHOICE) {
      set.normalize();
    }
    return ((Enumerable) set).elements(Enumerable.Ordering.NORMALIZED);
  }

  static void list(final String kind, final Record.Node set, final boolean sizeFirst, final Order order) {
    final StringBuilder sb = new StringBuilder(kind + "\t" + set);
    final String end = Record.ask(() -> {
      final Value v = set.build();
      if (sizeFirst) {
        Record.ask(v::size);
      }
      final ValueEnumeration all = elements(v, order);
      Value e;
      while ((e = all.nextElement()) != null) {
        final String text = e.toString(); // may fail, and then adds no field
        sb.append('\t').append(Record.escapeText(text));
      }
      return "";
    });
    line(end.isEmpty() ? sb.toString() : sb + "\t" + end);
  }

  static void relate(final Record.Node l, final Record.Node r) {
    line("rel\t" + l + "\t" + r + "\t" + Record.ask(() -> Integer.signum(l.build().compareTo(r.build()))) + "\t"
        + Record.ask(() -> l.build().equals(r.build())));
  }

  /** The elements that CHOOSE sees when no set may grow beyond `bound`. */
  static void limit(final Record.Node set, final int bound) {
    final int before = TLCGlobals.setBound;
    TLCGlobals.setBound = bound;
    try {
      line("lim\t" + bound + "\t" + set + "\t" + Record.ask(() -> {
        return count(elements(set.build(), Order.CHOICE), Integer.MAX_VALUE - 1);
      }));
    } finally {
      TLCGlobals.setBound = before;
    }
  }

  /** Records everything about one set. `other` has the same type of elements. */
  static void record(final Type t, final Record.Node set, final Record.Node other) {
    Value built = null;
    try {
      built = set.build();
    } catch (final RuntimeException e) {
      line("siz\t" + set + "\t" + Record.ask(set::build));
      return;
    }
    if (!isLight(built)) {
      return;
    }
    line("siz\t" + set + "\t" + Record.ask(() -> set.build().size()));
    line("raw\t" + set + "\t" + Record.ask(() -> set.build().toString()));
    line("nrm\t" + set + "\t" + Record.ask(() -> {
      final Value v = set.build();
      v.fingerPrint(FP64.New());
      return v.toString();
    }));
    line("mem\t" + set + "\t" + set + "\t" + Record.ask(() -> set.build().member(set.build())));
    for (int i = 0; i < 2; i++) {
      member(set, value(t));
    }
    relate(set, other);
    relate(set, set);
    if (!(built instanceof Enumerable)) {
      return;
    }
    list("all", set, false, Order.WRITTEN);
    list("aft", set, true, Order.WRITTEN);
    list("qua", set, false, Order.NORMAL);
    list("cho", set, false, Order.CHOICE);
    limit(set, 1 + Record.random.nextInt(14));
    final Record.Node same;
    final List<Value> elements;
    try {
      same = spell(set.build());
      elements = ((Enumerable) set.build()).elements().all();
    } catch (final RuntimeException e) {
      return;
    }
    relate(set, same);
    relate(same, set);
    for (int i = 0; i < 2 && !elements.isEmpty(); i++) {
      member(set, spell(elements.get(Record.random.nextInt(elements.size()))));
    }
  }

  static void member(final Record.Node set, final Record.Node element) {
    line("mem\t" + set + "\t" + element + "\t" + Record.ask(() -> set.build().member(element.build())));
  }

  public static void main(final String[] args) {
    Record.random = new Random(Long.parseLong(args[0]));
    final int sets = Integer.parseInt(args[1]);
    FP64.Init(0);
    Record.names();
    for (int i = 0; i < sets; i++) {
      final int depth = 1 + Record.random.nextInt(3);
      final Type t = type(depth);
      Record.Node a = set(t, depth);
      while (a instanceof Record.Many || a.toString().startsWith("ivl")) {
        a = set(t, depth); // Record covers explicit sets and intervals
      }
      record(t, a, set(t, depth));
    }
  }
}

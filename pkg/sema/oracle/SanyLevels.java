import java.lang.reflect.Field;
import java.util.Arrays;
import java.util.Collection;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.TreeSet;
import java.util.stream.Collectors;
import tla2sany.semantic.Errors;
import tla2sany.semantic.FormalParamNode;
import tla2sany.semantic.LevelNode;
import tla2sany.semantic.ModuleNode;
import tla2sany.semantic.OpDefNode;
import tla2sany.semantic.SymbolNode;
import tla2sany.semantic.ThmOrAssumpDefNode;

/** Reads the levels that SANY computed for every definition. It never checks a level itself. */
class SanyLevels {
  private final Set<String> bundled;
  private final Set<String> lines = new TreeSet<>();

  private SanyLevels(Set<String> bundled) {
    this.bundled = bundled;
  }

  static Set<String> of(ModuleNode[] modules, Set<String> bundled) {
    SanyLevels levels = new SanyLevels(bundled);
    for (ModuleNode module : modules) {
      if (!bundled.contains(module.getName().toString())) levels.addModule(module);
    }
    return levels.lines;
  }

  private void addModule(ModuleNode module) {
    boolean isConstant = module.isConstant(new Errors());
    lines.add("module\t" + module.getName() + '\t' + (isConstant ? "constant" : "other") + '\n');
    for (OpDefNode definition : module.getOpDefs()) {
      add(module, definition, definition.getSource(), definition.getParams(), OpDefNode.class);
    }
    for (ThmOrAssumpDefNode fact : module.getThmOrAssDefs()) {
      add(module, fact, fact.getSource(), fact.getParams(), ThmOrAssumpDefNode.class);
    }
    for (ModuleNode inner : module.getInnerModules()) addModule(inner);
  }

  private void add(ModuleNode module, SymbolNode definition, SymbolNode source, FormalParamNode[] formals,
      Class<?> kind) {
    if (bundled.contains(source.getTreeNode().getLocation().source())) return;
    lines.add(String.join("\t", "level", module.getName().toString(), definition.getName().toString(),
        Integer.toString(definition.getLevel()), parameters(definition, formals.length, kind),
        free(definition)) + '\n');
  }

  private static String parameters(SymbolNode definition, int count, Class<?> kind) {
    if (count == 0) return "-";
    int[] maxima = (int[]) read(kind, "maxLevels", definition);
    int[] weights = (int[]) read(kind, "weights", definition);
    boolean[] leibniz = (boolean[]) read(kind, "isLeibnizArg", definition);
    int[][] minima = (int[][]) read(kind, "minMaxLevel", definition);
    boolean[][][] conditions = (boolean[][][]) read(kind, "opLevelCond", definition);
    StringBuilder all = new StringBuilder();
    for (int i = 0; i < count; i++) {
      Set<String> places = new TreeSet<>();
      for (int j = 0; j < count; j++) {
        for (int k = 0; k < conditions[i][j].length; k++) if (conditions[i][j][k]) places.add(j + "/" + k);
      }
      if (i > 0) all.append(';');
      all.append(maxima[i]).append(',').append(weights[i]).append(',').append(leibniz[i] ? 1 : 0).append(',')
          .append(Arrays.stream(minima[i]).mapToObj(Integer::toString).collect(Collectors.joining()))
          .append(',').append(String.join("+", places));
    }
    return all.toString();
  }

  private static String free(SymbolNode definition) {
    String all = String.join(";", names(definition.getLevelParams()),
        joined(((Map<?, ?>) definition.getLevelConstraints()).entrySet().stream()
            .map(entry -> ((SymbolNode) entry.getKey()).getName() + "=" + entry.getValue()).toList()),
        joined(((Map<?, ?>) definition.getArgLevelConstraints()).entrySet().stream()
            .map(entry -> path(entry.getKey(), "param", "position") + "=" + entry.getValue()).toList()),
        joined(((Collection<?>) definition.getArgLevelParams()).stream()
            .map(one -> path(one, "op", "i", "param")).toList()),
        names(definition.getAllParams()), names(definition.getNonLeibnizParams()));
    return all.equals(";;;;;") ? "-" : all;
  }

  private static String names(Collection<SymbolNode> symbols) {
    return joined(symbols.stream().map(symbol -> symbol.getName().toString()).toList());
  }

  private static String joined(List<String> items) {
    return String.join(",", new TreeSet<>(items));
  }

  /** The fields of one of SANY's private records, with `/` between them. */
  private static String path(Object record, String... fields) {
    return Arrays.stream(fields).map(field -> read(record.getClass(), field, record))
        .map(value -> value instanceof SymbolNode symbol ? symbol.getName().toString() : value.toString())
        .collect(Collectors.joining("/"));
  }

  static Object read(Class<?> owner, String name, Object object) {
    try {
      Field field = owner.getDeclaredField(name);
      field.setAccessible(true);
      return field.get(object);
    } catch (ReflectiveOperationException e) {
      throw new IllegalStateException(e);
    }
  }
}

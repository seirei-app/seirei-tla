import java.util.ArrayList;
import java.util.List;
import java.util.TreeSet;
import tla2sany.parser.Operator;
import tla2sany.parser.Operators;
import util.UniqueString;

/** One module for each way that two operators can meet. */
final class OperatorCases {
  static List<SanyShapes.Source> all() throws ReflectiveOperationException {
    List<String> prefix = new ArrayList<>();
    List<String> infix = new ArrayList<>();
    List<String> postfix = new ArrayList<>();
    TreeSet<String> synonyms = new TreeSet<>();
    for (String spelling : SanyTokens.operatorSpellings()) {
      UniqueString name = UniqueString.uniqueStringOf(spelling);
      Operator operator = Operators.getOperator(name);
      if (spelling.equals("[") || spelling.equals(".")) continue;
      if (!Operators.resolveSynonym(name).toString().equals(spelling)) synonyms.add(spelling);
      else if (operator.isPrefix()) prefix.add(spelling.equals("-.") ? "-" : spelling);
      else if (operator.isPostfix()) postfix.add(spelling);
      else infix.add(spelling);
    }

    List<String> expressions = new ArrayList<>();
    for (String left : infix) {
      for (String right : infix) expressions.add("a " + left + " b " + right + " c");
      for (String before : prefix) {
        expressions.add(before + " a " + left + " b");
        expressions.add("a " + left + " " + before + " b");
        expressions.add("a " + left + " " + before + " b " + left + " c");
      }
      for (String after : postfix) {
        expressions.add("a " + after + " " + left + " b");
        expressions.add("a " + left + " b " + after);
      }
      expressions.add("a " + left + " b.c[d]");
      expressions.add("F(" + left + ", " + left + "(a, b))");
      expressions.add("a " + left + " (b " + left + " c) " + left + " d");
      expressions.add("(a " + left + " b) " + left + " c");
    }
    for (String outer : prefix) {
      for (String inner : prefix) expressions.add(outer + " " + inner + " a");
      for (String after : postfix) expressions.add(outer + " a " + after);
      expressions.add(outer + " a.b[c]");
    }
    for (String first : postfix) {
      for (String second : postfix) expressions.add("a " + first + " " + second);
      expressions.add("a[b] " + first + " [c].d " + first);
    }
    // `\X` and `\times` build one n-ary product together.
    expressions.add("a \\X b \\times c \u00d7 d");
    expressions.add("(a \\X b) \\X c \\X (d \\X e)");
    for (String synonym : synonyms) {
      Operator operator = Operators.getOperator(UniqueString.uniqueStringOf(synonym));
      expressions.add(
          operator.isPrefix() ? synonym + " a"
              : operator.isPostfix() ? "a " + synonym
              : "a " + synonym + " b");
    }

    List<SanyShapes.Source> sources = new ArrayList<>();
    for (String expression : expressions) {
      sources.add(new SanyShapes.Source(
          expression, "---- MODULE M ----\nx == " + expression + "\n====\n"));
    }
    return sources;
  }
}

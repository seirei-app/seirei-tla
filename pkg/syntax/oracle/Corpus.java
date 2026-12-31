import java.nio.file.Files;
import java.nio.file.Path;
import java.util.ArrayList;
import java.util.List;
import java.util.stream.Stream;

/**
 * The vendored syntax corpus. A case is a name between two `===|||` lines, its source, a `---|||`
 * line and the tree that the corpus expects.
 */
final class Corpus {
  record Case(SanyShapes.Source source, boolean expectsError) {}

  static List<Case> read(Path directory) throws Exception {
    List<Case> cases = new ArrayList<>();
    try (Stream<Path> walk = Files.walk(directory)) {
      for (Path path : walk.filter(Files::isRegularFile).sorted().toList()) {
        String text = Files.readString(path);
        if (isBar(text.lines().findFirst().orElse(""), '=')) {
          readFile(directory.relativize(path).toString(), text, cases);
        }
      }
    }
    if (cases.isEmpty()) throw new IllegalStateException("no corpus in " + directory);
    return cases;
  }

  private static void readFile(String file, String text, List<Case> cases) {
    String[] lines = text.split("\n", -1);
    int at = 0;
    while (at < lines.length) {
      if (!isBar(lines[at], '=')) {
        at++;
        continue;
      }
      String name = lines[++at];
      boolean expectsError = false;
      while (!isBar(lines[++at], '=')) expectsError |= lines[at].startsWith(":error");
      StringBuilder source = new StringBuilder();
      while (!isBar(lines[++at], '-')) source.append(lines[at]).append('\n');
      cases.add(new Case(new SanyShapes.Source(file + ": " + name, source.toString()), expectsError));
    }
  }

  private static boolean isBar(String line, char mark) {
    int length = line.length() - 3;
    return length >= 3 && line.endsWith("|||") && line.substring(0, length).chars().allMatch(c -> c == mark);
  }
}

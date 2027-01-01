import java.io.File;
import java.lang.reflect.InvocationTargetException;
import java.lang.reflect.Method;
import java.net.URL;
import java.net.URLClassLoader;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.ArrayList;
import java.util.List;
import java.util.Set;
import java.util.TreeSet;
import java.util.regex.Matcher;
import java.util.regex.Pattern;
import java.util.stream.Stream;

/**
 * Runs the command line of the PlusCal translator on the cases that files.sh prepared. Every run loads
 * the translator again, so it starts like a new process, without the time that a new process takes.
 */
public class PcalFiles {
    private static final Pattern LABEL =
        Pattern.compile("^  ([A-Za-z][A-Za-z0-9_]*) at line ([0-9]+), column ([0-9]+)", Pattern.MULTILINE);

    private static final Pattern CHECKSUMS =
        Pattern.compile("^\\\\\\* BEGIN TRANSLATION \\(chksum\\(pcal\\) = \"[0-9a-f]+\" /", Pattern.MULTILINE);

    public static void main(String[] args) throws Exception {
        URL jar = new File(args[0]).toURI().toURL();
        List<Path> cases;
        try (Stream<Path> found = Files.list(Path.of(args[1]))) {
            cases = found.sorted().toList();
        }
        // The translator is recursive.
        Thread thread = new Thread(null, () -> runAll(jar, cases), "translator", 64L << 20);
        thread.start();
        thread.join();
        if (failure != null) throw failure;
    }

    private static Exception failure;

    private static void runAll(URL jar, List<Path> cases) {
        try {
            for (Path folder : cases) {
                StringBuilder results = new StringBuilder();
                for (String run : Files.readAllLines(folder.resolve("runs"))) {
                    String[] words = run.split(" ");
                    words[words.length - 1] = folder.resolve(words[words.length - 1]).toString();
                    results.append(run(jar, words));
                }
                List<Path> modules;
                try (Stream<Path> found = Files.list(folder)) {
                    modules = found.filter(file -> file.toString().matches(".*\\.(tla|TLA|old)")).sorted().toList();
                }
                for (Path module : modules) {
                    results.append("divergence " + module.getFileName() + " Divergence." + divergence(jar, module) + "\n");
                }
                Files.writeString(folder.resolve("results"), results);
            }
        } catch (Exception e) {
            failure = e;
        }
    }

    /** What the check of the translator finds, with the names that our `Divergence` has. */
    private static String divergence(URL jar, Path module) throws Exception {
        String text = new String(Files.readAllBytes(module), StandardCharsets.UTF_8);
        // The translator looks for the algorithm only after it knows where the module is.
        if (!text.contains("--algorithm") && !text.contains("--fair")) return "NoAlgorithm";
        try (URLClassLoader loader = new URLClassLoader(new URL[] {jar}, ClassLoader.getPlatformClassLoader())) {
            Class<?> output = loader.loadClass("util.ToolIO");
            output.getMethod("setMode", int.class).invoke(null, output.getField("TOOL").getInt(null));
            Method validate = loader.loadClass("pcal.Validator").getDeclaredMethod("validate", List.class);
            validate.setAccessible(true);
            Set<String> found = new TreeSet<>();
            for (Object result : (Set<?>) validate.invoke(null, text.lines().toList())) found.add(result.toString());
            return switch (String.join(" ", found)) {
                case "NO_DIVERGENCE" -> "UpToDate";
                case "PCAL_DIVERGENCE_EXISTS", "ERROR_ENCOUNTERED" -> "AlgorithmChanged";
                case "TLA_DIVERGENCE_EXISTS" -> "TranslationChanged";
                case "PCAL_DIVERGENCE_EXISTS TLA_DIVERGENCE_EXISTS" -> "BothChanged";
                case "NO_TRANSLATION_EXISTS", "NO_PCAL_CHECKSUMS_EXIST NO_TRANSLATION_EXISTS" -> "NoTranslation";
                // It removes the comments first, up to the `*)` behind the algorithm. When there is none, or
                // only one behind a `\*`, it also removes the line with the checksums.
                case "NO_PCAL_CHECKSUMS_EXIST" -> CHECKSUMS.matcher(text).find() ? "Unread" : "NoChecksums";
                default -> found.toString();
            };
        } catch (InvocationTargetException e) {
            // It looks for the checksums in line -1 when only the second marker is there.
            if (e.getCause() instanceof ArrayIndexOutOfBoundsException) return "NoTranslation";
            throw e;
        }
    }

    /** What the translator prints, in the form that file_runs_tests.blood gives to our reports. */
    private static String run(URL jar, String[] arguments) throws Exception {
        try (URLClassLoader loader = new URLClassLoader(new URL[] {jar}, ClassLoader.getPlatformClassLoader())) {
            Class<?> output = loader.loadClass("util.ToolIO");
            // In the other mode, the translator ends the whole process.
            output.getMethod("setMode", int.class).invoke(null, output.getField("TOOL").getInt(null));
            Method translate = loader.loadClass("pcal.trans").getDeclaredMethod("runMe", String[].class);
            translate.setAccessible(true);
            int status;
            try {
                status = (int) translate.invoke(null, (Object) arguments);
            } catch (InvocationTargetException e) {
                status = -1;
            }
            String printed = String.join("\n", (String[]) output.getMethod("getAllMessages").invoke(null));
            StringBuilder result = new StringBuilder(status == 0 ? "accepted\n" : "refused\n");
            Matcher label = LABEL.matcher(printed);
            while (label.find()) {
                result.append("label " + label.group(1) + " " + label.group(2) + ":" + label.group(3) + "\n");
            }
            if (printed.contains("already contains SPECIFICATION")) result.append("own specification\n");
            return result.toString();
        }
    }
}

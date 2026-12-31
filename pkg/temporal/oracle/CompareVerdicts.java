import java.io.ByteArrayOutputStream;
import java.io.PrintStream;
import java.net.URL;
import java.net.URLClassLoader;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.List;
import java.util.stream.IntStream;

/**
 * Runs TLC on every case folder and compares its verdict with ours.
 *
 * <p>A case folder holds {@code Case.tla}, {@code Case.cfg} and {@code verdict}, which is
 * {@code violated} or {@code holds}. Arguments: the TLC jar, the folder of cases, and which share of
 * the cases to run, as an index and a number of shares.
 */
public final class CompareVerdicts {
    private static final int SUCCESS = 0;
    /** {@code TLC_TEMPORAL_PROPERTY_VIOLATED} in {@code tlc2.output.EC}. */
    private static final int VIOLATED = 2116;

    public static void main(String[] args) throws Exception {
        URL jar = Path.of(args[0]).toUri().toURL();
        List<Path> all;
        try (var listing = Files.list(Path.of(args[1]))) {
            all = listing.sorted().toList();
        }
        int share = Integer.parseInt(args[2]);
        int shares = Integer.parseInt(args[3]);
        List<Path> cases = IntStream.range(0, all.size()).filter(i -> i % shares == share).mapToObj(all::get).toList();
        PrintStream console = System.out;
        PrintStream errors = System.err;
        int violated = 0;
        int holds = 0;
        int differences = 0;
        for (Path folder : cases) {
            String ours = Files.readString(folder.resolve("verdict")).strip();
            ByteArrayOutputStream log = new ByteArrayOutputStream();
            int status;
            PrintStream capture = new PrintStream(log, true);
            System.setOut(capture);
            System.setErr(capture);
            try {
                status = check(jar, folder);
            } finally {
                System.setOut(console);
                System.setErr(errors);
            }
            String theirs;
            if (status == VIOLATED) {
                theirs = "violated";
                violated++;
            } else if (status == SUCCESS) {
                theirs = "holds";
                holds++;
            } else {
                theirs = "error " + status;
            }
            if (!ours.equals(theirs)) {
                differences++;
                console.println(folder + ": ours " + ours + ", TLC " + theirs);
                console.println(log);
            }
        }
        console.printf(
                "%d cases: TLC finds %d violated and %d that hold, %d differences%n",
                cases.size(), violated, holds, differences);
        System.exit(differences == 0 && !cases.isEmpty() ? 0 : 1);
    }

    /**
     * TLC keeps its state in static fields, so every case gets its own copy of the classes. The class
     * loader stays open, because a thread of TLC can outlive the check.
     */
    private static int check(URL jar, Path folder) throws Exception {
        var loader = new URLClassLoader(new URL[] {jar}, ClassLoader.getPlatformClassLoader());
        Thread.currentThread().setContextClassLoader(loader);
        Class<?> type = loader.loadClass("tlc2.TLC");
        Object tlc = type.getConstructor().newInstance();
        String[] arguments = {
            "-workers", "1", "-noGenerateSpecTE", "-metadir", folder.resolve("states").toString(),
            folder.resolve("Case.tla").toString(),
        };
        if (!(boolean) type.getMethod("handleParameters", String[].class).invoke(tlc, (Object) arguments)) {
            return -1;
        }
        return (int) type.getMethod("process").invoke(tlc);
    }
}

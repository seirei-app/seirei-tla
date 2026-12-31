// Records what TLC computes, for the tests in this package. Its output is tlc-1.8.0.txt, made with
// tla2tools.jar from https://github.com/tlaplus/tlaplus/releases/tag/v1.8.0 and a JDK 21:
//
//   java -Xmx8g -cp tla2tools.jar oracle/Record.java > oracle/tlc-1.8.0.txt
//
// Lines:
//   budget FPMEM MAXIMUM BYTES          the memory -fpmem gives when the JVM may use MAXIMUM bytes
//   polynomials COUNT
//   fp N BYTES FINGERPRINT              -fp N, bytes in hex ("-" when empty)
//   rolling FINGERPRINT                 h = h * 31 + fp(bytes 0..255) over all N
//   optimistic DISTINCT GENERATED BITS TEXT
//   text BITS TEXT                      how a probability is printed
//   observed DISTANCE TEXT              for the least distance between two fingerprints
//   report N GENERATED SIZE DISTANCE OPTIMISTIC [OBSERVED]
//                                       TLC's default set after inserting fp 0 of 0..N-1, each as
//                                       eight little-endian bytes

import java.io.ByteArrayOutputStream;
import java.io.PrintStream;
import java.lang.reflect.Method;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.ArrayList;
import java.util.List;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

import tlc2.tool.AbstractChecker;
import tlc2.tool.ModelChecker;
import tlc2.tool.fp.FPSet;
import tlc2.tool.fp.FPSetConfiguration;
import tlc2.tool.fp.FPSetFactory;
import tlc2.util.FP64;
import util.TLCRuntime;
import util.ToolIO;

public class Record {
    interface Report {
        void print() throws Exception;
    }

    static String hex(byte[] bytes) {
        StringBuilder s = new StringBuilder();
        for (byte b : bytes) s.append(String.format("%02x", b & 0xff));
        return s.isEmpty() ? "-" : s.toString();
    }

    static String bits(double v) {
        return String.format("%016x", Double.doubleToLongBits(v));
    }

    static byte[] littleEndian(long v) {
        byte[] b = new byte[8];
        for (int k = 0; k < 8; k++) b[k] = (byte) (v >>> (8 * k));
        return b;
    }

    static String values(Report report) throws Exception {
        PrintStream before = ToolIO.out;
        ByteArrayOutputStream text = new ByteArrayOutputStream();
        ToolIO.out = new PrintStream(text);
        try {
            report.print();
        } finally {
            ToolIO.out.flush();
            ToolIO.out = before;
        }
        List<String> values = new ArrayList<>();
        Matcher m = Pattern.compile("val = (\\S+)").matcher(text.toString());
        while (m.find()) values.add(m.group(1));
        return String.join(" ", values);
    }

    public static void main(String[] args) throws Exception {
        long maximum = Runtime.getRuntime().maxMemory();
        for (double fpmem : new double[] {0.25, 0.1, 0.7, 1.0, 1.5, 0.0, 0.001, 3000000000.75, 8589934591.0, 8589934592.0, 1.0E300}) {
            System.out.println("budget " + fpmem + " " + maximum + " " + TLCRuntime.getInstance().getFPMemSize(fpmem));
        }
        byte[] all = new byte[256];
        for (int i = 0; i < 256; i++) all[i] = (byte) i;
        byte[][] inputs = {
            {}, {0}, {(byte) 0xff}, "a".getBytes("UTF-8"), "seirei-tla".getBytes("UTF-8"),
            new byte[8], {1, 2, 3, 4, 5, 6, 7, 8}, all,
        };
        System.out.println("polynomials " + FP64.Polys.length);
        for (int n : new int[] {0, 1, 51, 130}) {
            FP64.Init(n);
            for (byte[] b : inputs) System.out.printf("fp %d %s %016x%n", n, hex(b), FP64.New(b));
        }
        long h = 0;
        for (int n = 0; n < FP64.Polys.length; n++) {
            FP64.Init(n);
            h = h * 31 + FP64.New(all);
        }
        System.out.printf("rolling %016x%n", h);

        Method text = AbstractChecker.class.getDeclaredMethod("ProbabilityToString", double.class, int.class);
        text.setAccessible(true);
        long[][] runs = {
            {0, 0}, {1, 1}, {16, 97}, {1000, 5000}, {100000, 300000}, {10000000L, 20000000L},
            {4294967296L, 8589934592L}, {3000000000L, 9000000000L}, {50000000L, 1000000000L},
        };
        for (long[] r : runs) {
            double v = AbstractChecker.calculateOptimisticProbability(r[0], r[1]);
            System.out.println("optimistic " + r[0] + " " + r[1] + " " + bits(v) + " " + text.invoke(null, v, 2));
        }
        double[] probabilities = {
            1.0, 0.5, 0.25, 0.125, 0.0996, 0.00996, 0.001, 0.000999, 9.96E-5, 9.94E-5, 1.05E-9, 1.0E-10,
            5.0E-19, 5.0E-4, 1.0E-4, 1.254E-4, 0.012345, 0.999, 0.996, 1.0 / 3, 9.96, 12.75, 1234567.5,
        };
        for (double v : probabilities) System.out.println("text " + bits(v) + " " + text.invoke(null, v, 2));

        long[] distances = {
            1, 3, 8, 97, 1000, 2388838508163934L, Long.MAX_VALUE,
            645161290322580645L, 645161290322580646L, 645161290322580700L,
        };
        for (long d : distances) {
            String both = values(() -> AbstractChecker.reportSuccess(2, d, 2000000000L));
            System.out.println("observed " + d + " " + both.split(" ")[1]);
        }

        FP64.Init(0);
        for (int n : new int[] {2, 1000, 100000, 1000000}) {
            for (long factor : new long[] {3, 100000}) {
                Path dir = Files.createTempDirectory("record");
                FPSet set = FPSetFactory.getFPSet(new FPSetConfiguration());
                set.init(1, dir.toString(), "record");
                for (int i = 0; i < n; i++) set.put(FP64.New(littleEndian(i)));
                String printed = values(() -> ModelChecker.reportSuccess(set, n * factor));
                System.out.println("report " + n + " " + n * factor + " " + set.size() + " " + set.checkFPs() + " " + printed);
                set.close();
                try (var files = Files.walk(dir)) {
                    for (Path p : files.sorted(java.util.Comparator.reverseOrder()).toList()) Files.delete(p);
                }
            }
        }
        System.exit(0);
    }
}

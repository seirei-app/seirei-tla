package tlc2.overrides;

/**
 * Takes the place of the class with this name in the jar of the community modules, which tells TLC what that jar has in
 * Java. That list has a `Json` too, and it would replace the one of TLC itself. It reads a JSON number that needs more
 * than 32 bits as another number, where TLC 1.8.0 refuses it. So `Json` is missing here.
 */
public class TLCOverrides implements ITLCOverrides {
  @SuppressWarnings("rawtypes")
  @Override
  public Class[] get() {
    return new Class[] {
      IOUtils.class, SVG.class, SequencesExt.class, Bitwise.class, FiniteSetsExt.class, Functions.class, CSV.class,
      Combinatorics.class, BagsExt.class, DyadicRationals.class, Statistics.class, VectorClocks.class, GraphViz.class,
      Graphs.class, UndirectedGraphs.class, CBOR.class
    };
  }
}

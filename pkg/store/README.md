# store

What a model checking run keeps outside of the values: a codec that turns a state into bytes, and a
`Store` with the queue of states to explore and the trace of the states found. The queue spills to disk,
and both survive a crash. A `Graph` keeps the behavior graph that a check of temporal properties needs.

- `encode` gives equal states the same bytes and different states different ones, whatever the arena and
  the order in which names were interned. Fingerprint these bytes.
- `decode` gives the values back in normal form, for any arena and any `value.Strings`. It does not change the
  strings: its caller numbers a text that they do not have, with `eval.World.number` if there is an evaluator.
- `encode_written` and `decode_written` do the same for the queue, but keep how a value is written. Never
  fingerprint these bytes, since equal states can have different ones.
- `Store.record` adds a state to the trace: its fingerprint and the state it was found from.
- `Store.push` and `Store.pop` are the queue, first in first out. Each entry has the bytes of a state and
  its `Position` in the trace.
- `Store.path` gives the fingerprints from an initial state to a position, and `Store.fingerprint` the one of the
  position with a given number.
- `Store.commit` makes everything so far durable. `Store.open` goes back to the last commit.

```blood
let s = Store.open(dir, memory)?
let root = s.record(.None, fingerprint)?
s.push(root, bytes)?
s.commit()?
```

## Behavior graph

`Graph.add` takes one `Node` for each explored state: its position, its labels, and an `Edge` with labels for each step.
A label is a number, and its meaning is up to the caller. There can be any number of them.

```blood
let g = Graph.new(path, state_labels, step_labels, memory)
g.add(Node { at, labels: [0, 2], edges: [Edge { target, labels: [1] }] })?
let reader = g.reader()?
while g.next(mut reader)? is .Some(node) { visit(node) }
```

The records wait in memory until they take `memory` bytes, and then go to the file as one block. A reader holds one block
at a time. So a graph can be much larger than its memory. Reading starts at the first state and can happen again after more
states came. It does not change what is there.

A graph belongs to one run. It does not survive a crash, it makes its file only when it has something to write, and it
refuses a path where a file is already. If the file is not what the graph wrote, `reader` or `next` fails with `Damaged`.

## What the codec loses

`encode` normalizes, so a state loses how it was written. A record comes back as a function, `{1, 2}` as
`1..2`, and a lazy set as the set of its elements. A set without end, such as `Nat`, has no bytes.

To show a trace as the model wrote it, run the model again: start from the initial states and follow
the successors whose fingerprints `Store.path` lists.

Whether a set has a normal form can depend on the order in which names were interned. Of the records
`[type |-> "a", val |-> 1]` and `[type |-> "b", val |-> "c"]`, one is smaller if `type` came first, but
`1` and `"c"` do not compare if `val` did. `decode` takes the set either way: it orders what does not
compare by kind, and model values of different types by name.

`decode` and `decode_written` fail with `std.Malformed` on bytes that stand for no state, and on values nested more
than 1000 deep. `decode` expects what `encode` wrote and does not notice every other spelling of a state.

## What the written form keeps

`encode_written` keeps the kind of every value, the order of its parts, and whether it is sorted. So `{1, 2}` and
`1..2` both come back as they were, print the same, and `encode` gives the same bytes for them as before.

It does not sort, so call `eval.sort` on a state first. It builds a lazy set or a function that is not built yet,
which comes back as an explicit one. It fails with `TooDeep` for a value that `decode_written` would refuse.

`decode_written` compares nothing. It takes the word of the bytes that a value is sorted, and the order of names is
that in which they were interned. So these bytes are good for one run only, with the same `value.Strings` and the same
numbers for late names.

## Bytes of a state

The values of the variables follow each other in declaration order, without a count. Every value
begins with a tag. Numbers are big-endian, and an integer has its sign bit flipped.

| Tag | Value | Then |
|---|---|---|
| 1 | Boolean | One byte, 0 or 1 |
| 2 | Integer | 4 bytes |
| 3 | String | Length in 4 bytes, UTF-8 text |
| 4 | Model value | Length in 4 bytes, UTF-8 name |
| 5 | Interval of two or more integers | First and last, 4 bytes each |
| 6 | Any other set | Count in 4 bytes, the elements |
| 7 | Tuple, or the empty function | Count in 4 bytes, the items |
| 8 | Function on consecutive integers that do not start at 1 | First key in 4 bytes, count in 4 bytes, the items |
| 9 | Any other function | Count in 4 bytes, a key and a value for each |

Elements and pairs ascend by their bytes.

A written state has the same tags and some more. There the elements and pairs of 6 and 9 are in the order of the
values, and an interval can have any bounds.

| Tag | Value | Then |
|---|---|---|
| 10 | Record | Count in 4 bytes, for each field the length of its name in 4 bytes, the name and the value |
| 11, 12, 13 | Set, function and record that are not sorted | As for 6, 9 and 10 |

## Crashes

A commit writes the waiting states to page files, then the rest of the trace, and last the manifest,
which replaces the old one in one step. So a crash at any moment leaves the last commit or the one in
progress. `Store.open` removes what came later. `Store.close` does not commit.

A page that was read stays on disk until the next commit, because the last one still needs it. Commit
now and then, also to free disk space.

After an `IoError` the store goes on as if the call had not been made, and the call can be tried again.
A commit that failed may still be what `Store.open` finds after a crash.

`Damaged` names a file whose content is not what a commit left. A missing page or trace is an `IoError`,
and without a manifest the store starts empty. The checksums cover the pages and the manifest. The trace
has none: `Store.open` checks its length and `Store.path` its links, and a changed fingerprint shows when
the model is run again.

A directory belongs to one store at a time. Nothing checks that.

## Files

The integers in these files are little-endian and take 8 bytes. Checksums are XXH64.

| File | Content |
|---|---|
| `manifest` | Format version 1, first page, offset of the first waiting entry in it, page after the last one, number of waiting states, number of trace records, checksum |
| `N.page` | Entries: length of the state, position in the trace, the bytes. Then a checksum with the seed `N` |
| `trace` | Records: position of the parent plus 1, or 0 for an initial state, then the fingerprint |

The file of a `Graph` is apart from these, at the path that the caller gives. It consists of blocks: the length of the
records, the records, and a checksum of both with the number of the block as the seed. A record has the position of the
state, the number of its steps, the labels of the state, and for each step the position of its target and its labels. The
positions and the two counts take 8 bytes. The labels of a state or of a step take one bit each, lowest first, in as many
bytes as the number of possible labels needs.

The queue holds two pages in memory, one to pop from and one to push to. Each takes up to half of the
memory limit, or a single state that is larger. A queue that fits in memory writes pages only when it
commits. The trace keeps up to 256 KiB in memory on top of the limit.

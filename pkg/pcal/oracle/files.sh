#!/bin/sh
# Runs the PlusCal translator and ours on the same files, and compares the .tla, .cfg and .old files
# byte for byte. It also compares which runs are refused, what each one reports, and which files have a
# translation that is out of date.
#
# The cases are the ones below and every model with an algorithm in the two checkouts.
set -eu

examples_commit=edebd2a47f09eb49e8c5a2fe6ea02259bed252f2
tlaplus_commit=76957193632dfd942458f266b907ed32d591e4fd
jar_sha256=31fe0a81bb10c68f42b1a3fbfb9b3134122e866bfe6191869291b4d41a55191c

[ $# -eq 3 ] || { echo "usage: files.sh EXAMPLES_CHECKOUT TLAPLUS_CHECKOUT TLA2TOOLS_JAR" >&2; exit 2; }
examples=$(cd "$1" && pwd)
tlaplus=$(cd "$2" && pwd)
jar=$(cd "$(dirname "$3")" && pwd)/$(basename "$3")
package=$(cd "$(dirname "$0")/.." && pwd)
workspace=$(cd "$package/../.." && pwd)
blood=$(command -v "${BLOOD:-blood}")
case $blood in /*) ;; *) blood=$PWD/$blood ;; esac

pinned() {
  found=$(git -C "$1" rev-parse HEAD)
  [ "$found" = "$2" ] || { echo "$1 is at $found, expected $2" >&2; exit 1; }
  [ -z "$(git -C "$1" status --porcelain)" ] || { echo "$1 has local changes" >&2; exit 1; }
}
pinned "$examples" "$examples_commit"
pinned "$tlaplus" "$tlaplus_commit"
# The v1.8.0 release is rebuilt in place, so the tag alone does not identify the jar.
echo "$jar_sha256  $jar" | sha256sum -c --quiet - || {
  echo "$jar is not the pinned build of the translator" >&2; exit 1; }

out=$(mktemp -d "${TMPDIR:-/tmp}/pcal-files.XXXXXX")
trap 'rm -rf "$out"' EXIT
mkdir "$out/cases"

# Starts a case. Each RUN has flags and a path, and the runs follow each other on the same files.
new() {
  dir=$out/cases/$1
  shift
  mkdir "$dir"
  for run; do printf '%s\n' "$run"; done > "$dir/runs"
  cat > "$dir/M.tla" <<'EOF'
---- MODULE M ----
EXTENDS Integers
(* --algorithm A {
  variables x = 0, y;
  { a: x := 1;
    b: x := 2; }
} *)
Inv == x \in 0..2
====
EOF
}
edit() { sed "$@" "$dir/M.tla" > "$dir/edited"; mv "$dir/edited" "$dir/M.tla"; }
config() { printf "$1" > "$dir/M.cfg"; }
without_default() { edit 's/, y;/;/'; }
# Gives the module an old translation whose BEGIN line is $1.
translated() {
  begin=$1 awk '{ print } $0 == "} *)" { print ENVIRON["begin"]; print "VARIABLE old"; print "\\* END TRANSLATION" }' \
    "$dir/M.tla" > "$dir/edited"
  mv "$dir/edited" "$dir/M.tla"
}

new plain M.tla
new without-extension M
new twice M.tla M.tla
new no-config '-nocfg M.tla'; config 'INVARIANT Inv\n'
new no-old '-noold M.tla'
new no-old-keeps-the-last-one '-noold M.tla'; echo older > "$dir/M.old"
new replaces-the-old-one M.tla; echo older > "$dir/M.old"
new termination '-termination M.tla'
new termination-off-again '-termination M.tla' M.tla
new termination-without-default '-termination M.tla'; without_default
new without-default M.tla; without_default
new unix-line-ends '-unixEOL M.tla'; edit 's/$/\r/'
new all-flags '-termination -nocfg -noold -unixEOL -reportLabels -sf M.tla'
new report-labels '-reportLabels M.tla'; edit 's/a: x/x/; s/b: x/x/'
new report-one-label '-reportLabels M.tla'; edit 's/b: x/x/'
new report-no-label '-reportLabels M.tla'
new add-labels '-label M.tla'; edit 's/b: x/x/'
new missing-label M.tla; edit 's/b: x/x/'
new fair M.tla; edit 's/--algorithm/--fair algorithm/'
new options-in-the-file 'M.tla'; edit '2s/$/ \\* PlusCal options (-nocfg, -noold, termination)/'
new label-option-in-the-file '-reportLabels M.tla'; edit '2s/$/ \\* PlusCal options (-labelRoot L)/; s/b: x/x/'
new wrong-option-in-the-file 'M.tla'; edit '2s/$/ \\* PlusCal options (-nocfg what -noold)/'

new config-empty M.tla; config ''
new config-of-the-author M.tla; config 'INVARIANT Inv\nCONSTANT N = 1'
new config-with-delimiter '-termination M.tla'
config 'SPECIFICATION Old\nINVARIANT Above\n\\* Add statements after this line.\nINVARIANT Below\n'
new config-with-two-delimiters M.tla
config 'A\n\\* Add statements after this line.\nB\n\\* Add statements after this line.\nC\n'
new config-with-text-around-delimiter M.tla; config 'A\nB \\* Add statements after this line. C\nD\n'
new config-with-other-delimiter M.tla; config 'A\n\\* add statements after this line.\nB\n'
new config-with-specification '-termination M.tla'; config 'SPECIFICATION Mine\n'
new config-with-specification-below M.tla; config '\\* Add statements after this line.\nSPECIFICATION Mine\n'
new config-with-specification-and-comment M.tla; config 'SPECIFICATION Mine \\* mine\n'
new config-with-specification-in-comment M.tla; config '\\* SPECIFICATION Mine\n'
new config-with-specification-in-block M.tla; config '(* SPECIFICATION Mine *)\n'
new config-with-specification-in-word M.tla; config 'CONSTANT MY_SPECIFICATIONS = 1\n'
new config-with-windows-lines M.tla; config 'A\r\n\\* Add statements after this line.\r\nB\r\n\tC\rD'

number=0
while IFS= read -r begin; do
  number=$((number + 1))
  new "begin-$number" M.tla; translated "$begin"
done <<'EOF'
\* BEGIN TRANSLATION (chksum(pcal) = "1" /\ chksum(tla) = "2")
\* BEGIN TRANSLATION (checksum(pcal) = "1" /\ checksum(tla) = "2")
\* BEGIN TRANSLATION (chksum(pluscal) = "1" /\ chksum(tla+) = "2")
\* BEGIN TRANSLATION (CHECKSUM(PlusCal) = "1" /\ ChkSum(TLA+) = "2")
\* BEGIN TRANSLATION(chksum(pcal) = "1" /\ chksum(tla) = "2")
\* BEGIN TRANSLATION   (  chksum(pcal)="AbC"/\chksum(tla)=""  ) and more
\* BEGIN TRANSLATION (chksum(pcal) \in STRING /\ chksum(tla) \in STRING)
\* BEGIN TRANSLATION (chksum(pcal) \inSTRING /\ chksum(tla) = "2")
\* BEGIN TRANSLATION (chksum(pcal) = "1" /\ chksum(tla) \in   STRING)
\* BEGIN TRANSLATION (chksum(pcal) = "1" /\ chksum(tla) \in string)
\* BEGIN TRANSLATION (chksum(pcal) = "1")
\* BEGIN TRANSLATION (chksum(tla) = "1" /\ chksum(pcal) = "2")
\* BEGIN TRANSLATION (chksum(pcal) = "xyz" /\ chksum(tla) = "2")
\* BEGIN TRANSLATION (chksum(pcal) = "1 " /\ chksum(tla) = "2")
\* BEGIN TRANSLATION (chksum (pcal) = "1" /\ chksum(tla) = "2")
\* BEGIN TRANSLATION (chksum(pcal) = "1" \/ chksum(tla) = "2")
\* BEGIN TRANSLATION - the hash (chksum(pcal) = "1" /\ chksum(tla) = "2")
\* BEGIN TRANSLATION \* BEGIN TRANSLATION (chksum(pcal) = "1" /\ chksum(tla) = "2") \* BEGIN TRANSLATION (chksum(pcal) = "1" /\ chksum(tla) = "2")
\* BEGIN TRANSLATION
  prose \* BEGIN TRANSLATION prose
\*  BEGIN TRANSLATION (chksum(pcal) = "1" /\ chksum(tla) = "2")
\* BEGIN  TRANSLATION (chksum(pcal) = "1" /\ chksum(tla) = "2")
(* BEGIN TRANSLATION *)
BEGINTRANSLATION
\* é 😀 BEGIN TRANSLATION
\* BEGIN TRANSLATION	(chksum(pcal)	=	"1"	/\	chksum(tla)	=	"2"	)
	\* BEGIN	TRANSLATION	(chksum(pcal) = "1" /\ chksum(tla) = "2")
EOF

# The checksums of the algorithm and of the old translation that `translated` writes.
number=0
for pcal in '= "2e16f5d7"' '= "2E16F5D7"' '= "1"' '\in STRING'; do
  for tla in '= "ce810541"' '= "1"' '\in STRING'; do
    number=$((number + 1))
    new "divergence-$number" M.tla
    translated "\\* BEGIN TRANSLATION (chksum(pcal) $pcal /\\ chksum(tla) $tla)"
  done
done
new divergence-without-a-valid-algorithm M.tla; translated '\* BEGIN TRANSLATION (chksum(pcal) = "2e16f5d7" /\ chksum(tla) = "ce810541")'
edit 's/x := 1/x = 1/'
new divergence-needs-a-flag '-label M.tla'; edit 's/b: x/x/'
new edited-by-hand M.tla M.tla; translated '\* BEGIN TRANSLATION (chksum(pcal) = "1" /\ chksum(tla) = "2")'
new tabs M.tla M.tla; edit 's/^  /\t/; s/ := /\t:=\t/; $s/$/\tend/'
new windows-lines M.tla; edit 's/$/\r/'
new old-mac-lines M.tla; tr '\n' '\r' < "$dir/M.tla" > "$dir/edited"; mv "$dir/edited" "$dir/M.tla"
new mixed-lines M.tla; edit '3,5s/$/\r/'; printf '\r\r\n\n' >> "$dir/M.tla"
new no-last-line-end M.tla; printf %s "$(cat "$dir/M.tla")" > "$dir/edited"; mv "$dir/edited" "$dir/M.tla"
new unicode M.tla; edit '2s/$/ \\* é ≤ 😀/; $s/$/ 😀/'
new byte-order-mark M.tla; printf '\357\273\277' > "$dir/edited"; cat "$dir/M.tla" >> "$dir/edited"; mv "$dir/edited" "$dir/M.tla"

# Puts the algorithm of the module after $1, and a translation before it.
behind() {
  { printf -- '---- MODULE M ----\n%s\nVARIABLE old\n\\* END TRANSLATION\n' "$1"; sed 1,2d "$dir/M.tla"; } > "$dir/edited"
  mv "$dir/edited" "$dir/M.tla"
}
new algorithm-after-translation M.tla M.tla; behind '\* BEGIN TRANSLATION (chksum(pcal) = "1" /\ chksum(tla) = "2")'
new algorithm-after-module M.tla; translated '\* BEGIN TRANSLATION'; edit '/^(\*/,/^}/d'
printf -- '--algorithm A {\n  variable s = "*)";\n  { a: s := "(*" }\n}\n' >> "$dir/M.tla"
new algorithm-before-module M.tla
{ sed -n '3,7p' "$dir/M.tla"; sed '3,7d' "$dir/M.tla"; } > "$dir/edited"; mv "$dir/edited" "$dir/M.tla"
new empty-translation M.tla; translated '\* BEGIN TRANSLATION'; edit '/VARIABLE old/d'
new only-end-marker M.tla; translated x; edit '/^x$/d'
new end-before-begin M.tla; translated '\* BEGIN TRANSLATION'; edit '2s/$/ \\* END TRANSLATION/'
new two-translations M.tla
translated '\* BEGIN TRANSLATION'; printf '\\* BEGIN TRANSLATION\nz\n\\* END TRANSLATION\n' >> "$dir/M.tla"
new two-algorithms M.tla; printf '(* --algorithm B { { skip } } *)\n' >> "$dir/M.tla"
new comment-after-algorithm M.tla; edit 's/^} \*)$/} *) \\* note/'
new comment-goes-on M.tla; edit 's/^} \*)$/}\n prose (* inner *) prose\n *)   /'
new comment-in-line-comment M.tla; edit 's/^} \*)$/}\n\\* *)/'
new open-quote-behind-line-comment M.tla; edit 's/^} \*)$/}\n\\* *)/; $s/$/\nAn "open quote/'
new comment-in-comment M.tla; edit 's/^(\* --/(* (* x *) --/'
new string-opens-comment M.tla; edit 's/x = 0/x = "(*"/'; printf 'Later *)\n====\n' >> "$dir/M.tla"

new no-algorithm M.tla; edit 's/--algorithm/algorithm/'
new empty M.tla; : > "$dir/M.tla"
new outside-comment M.tla; edit 's/^} \*)$/}/'
new nested-comment-is-open M.tla; edit 's/^} \*)$/} (* *)/'
new text-after-comment M.tla; edit 's/^} \*)$/} *) Foo == 1/'
new comment-after-comment M.tla; edit 's/^} \*)$/} *) (* note *)/'
new string-closes-comment M.tla; edit 's/x = 0/x = "*)"/'
new no-end-marker M.tla; translated '\* BEGIN TRANSLATION'; edit '/END TRANSLATION/d'
new syntax-error M.tla; edit 's/x := 1/x = 1/'; config 'INVARIANT Inv\n'; echo older > "$dir/M.old"
new not-utf8 M.tla; printf '\\* \377\n' >> "$dir/M.tla"
new wrong-flag '-what M.tla'
new two-fairness-flags '-wf -sf M.tla'
new wrong-extension M.cfg; config 'x\n'
new no-such-file N.tla
new upper-case-extension M.TLA
new upper-case-file N.TLA; mv "$dir/M.tla" "$dir/N.TLA"

new fair-with-a-missing-label '-label M.tla' '-label M.tla'; edit 's/--algorithm/--fair algorithm/; s/b: x/x/'
cases_with() { cat > "$dir/M.tla"; }
new rows-left-of-a-process-set M.tla; cases_with <<'EOF'
---- MODULE M ----
(* --algorithm A
process P \in {1,
  2}
variables a = 1, b \in {a, 2};
begin l: b := a; end process;
end algorithm *)
====
EOF
new renamed-before-a-long-argument M.tla; cases_with <<'EOF'
---- MODULE M ----
(* --algorithm A
variable x = 0;
macro check(p) begin await count = p; end macro;
process P = 1 variable count = 0; begin
  a: check(x
          + 1
 + 2);
end process;
process Q = 2 variable count = 0; begin b: check(1); end process;
end algorithm *)
====
EOF
new empty-macro-beside-a-goto M.tla; cases_with <<'EOF'
---- MODULE M ----
(* --algorithm A
variables x = 0;
macro m() begin end macro;
begin
a: either goto c; or m(); end either;
b: x := 1;
c: x := 2;
end algorithm *)
====
EOF

# A module with the translation of a fair algorithm, and one with steps that the checksum leaves out.
fair() {
  new "$1" M.tla
  cases_with <<'EOF'
---- MODULE M ----
EXTENDS Integers
(* --fair algorithm A {
  variable x = 0;
  fair process (P = 1) { a: x := 1 }
  process (Q = 2) { b: x := 2 }
} *)
\* BEGIN TRANSLATION (chksum(pcal) = "7c28162a" /\ chksum(tla) = "5ccc49cf")
VARIABLES pc, x

vars == << pc, x >>

ProcSet == {1} \cup {2}

Init == (* Global variables *)
        /\ x = 0
        /\ pc = [self \in ProcSet |-> CASE self = 1 -> "a"
                                        [] self = 2 -> "b"]

a == /\ pc[1] = "a"
     /\ x' = 1
     /\ pc' = [pc EXCEPT ![1] = "Done"]

P == a

b == /\ pc[2] = "b"
     /\ x' = 2
     /\ pc' = [pc EXCEPT ![2] = "Done"]

Q == b

(* Allow infinite stuttering to prevent deadlock on termination. *)
Terminating == /\ \A self \in ProcSet: pc[self] = "Done"
               /\ UNCHANGED vars

Next == P \/ Q
           \/ Terminating

Spec == /\ Init /\ [][Next]_vars
        /\ WF_vars(Next)
        /\ WF_vars(P)

Termination == <>(\A self \in ProcSet: pc[self] = "Done")

\* END TRANSLATION 
====
EOF
}
nested() {
  new "$1" M.tla
  cases_with <<'EOF'
---- MODULE M ----
(* --algorithm A {
  variable x = 0;
  { a: if (x = 0) { if (x = 1) { b: x := 2 } else { c: x := 3 } } else { skip };
    d: skip }
} *)
\* BEGIN TRANSLATION (chksum(pcal) = "33320e7c" /\ chksum(tla) = "20f7778c")
VARIABLES pc, x

vars == << pc, x >>

Init == (* Global variables *)
        /\ x = 0
        /\ pc = "a"

a == /\ pc = "a"
     /\ IF x = 0
           THEN /\ IF x = 1
                      THEN /\ pc' = "b"
                      ELSE /\ pc' = "c"
           ELSE /\ TRUE
                /\ pc' = "d"
     /\ x' = x

b == /\ pc = "b"
     /\ x' = 2
     /\ pc' = "d"

c == /\ pc = "c"
     /\ x' = 3
     /\ pc' = "d"

d == /\ pc = "d"
     /\ TRUE
     /\ pc' = "Done"
     /\ x' = x

(* Allow infinite stuttering to prevent deadlock on termination. *)
Terminating == pc = "Done" /\ UNCHANGED vars

Next == a \/ b \/ c \/ d
           \/ Terminating

Spec == Init /\ [][Next]_vars

Termination == <>(pc = "Done")

\* END TRANSLATION 
====
EOF
}
# The author changed the algorithm in all of the stale ones. The translator does not see it.
fair fair-as-it-was
fair fair-moved; edit '1s/$/\n\n\\* A note./'
fair fair-no-more; edit '3s/--fair //'
fair stale-fair-step; edit '6s/x := 2/x := 3/'
fair stale-fair-process; edit '5s/fair process/process/'
fair stale-more-fair; edit '6s/process/fair process/'
fair stale-strong-process; edit '5s/fair process/fair+ process/'
fair stale-strong-label; edit '5s/a:/a:+/'
fair stale-no-done-disjunct; edit '3s/(\* --/(* PlusCal options (noDoneDisjunct)\n--/'
nested nested-as-it-was
nested stale-no-done-disjunct-plain; edit '2s/(\* --/(* PlusCal options (noDoneDisjunct)\n--/'
new no-done-disjunct-flag '-noDoneDisjunct M.tla'
nested stale-nested-step; edit '4s/x := 2/x := 4/'

# We refuse these before the first write. The translator writes some files, and then it fails or the
# module is not TLA+.
new refused-config-not-utf8 M.tla; config 'A \377\n'
new refused-empty-body M.tla; edit '/a: x := 1/d; s/b: x := 2; }/{ }/'
new refused-empty-then M.tla; edit 's/a: x := 1;/a: if (x = 1) { } else { skip };/'
new refused-empty-clause M.tla; edit 's/(\* --algorithm A {/(* --algorithm A/; s/variables x = 0, y;/variable x = 0; macro m() begin end macro;/
s/{ a: x := 1;/begin a: either x := 1; or m(); end either;/; s/b: x := 2; }/b: x := 2;/; s/^} \*)$/end algorithm *)/'
new refused-algorithm-after-its-comment M.tla; edit 's/x := 1;/x := 1 + \\* *)\n  2;/'

number=0
for folder in "$examples" "$tlaplus/tlatools/org.lamport.tlatools/test-model/pcal"; do
  find "$folder" -name '*.tla' -type f -print0 | sort -z | xargs -0 grep -lE -- '--(fair )?algorithm' > "$out/models" || :
  while IFS= read -r model; do
    number=$((number + 1))
    name=$(basename "$model" .tla)
    new "model-$number-$name" "-label $name.tla" "-nocfg -label -termination $name.tla"
    rm "$dir/M.tla"
    cp "$model" "$dir/$name.tla"
    config=${model%.tla}.cfg
    [ ! -f "$config" ] || cp "$config" "$dir"
    chmod u+w "$dir"/*
  done < "$out/models"
done

cp -r "$out/cases" "$out/theirs"
cp -r "$out/cases" "$out/ours"

"${JAVA:-java}" -Xmx1g -XX:+UseSerialGC "$package/oracle/PcalFiles.java" "$jar" "$out/theirs" &
translator=$!

# `pcal` needs `syntax` beside it, and the tests of `syntax` need `checkout`.
mkdir -p "$out/workspace/pkg/pcal" "$out/workspace/pkg/syntax" "$out/workspace/pkg/checkout"
cp "$workspace/workspace.blood" "$out/workspace"
cp "$workspace"/pkg/syntax/*.blood "$out/workspace/pkg/syntax"
cp "$workspace"/pkg/checkout/*.blood "$out/workspace/pkg/checkout"
cp "$package"/*.blood "$out/workspace/pkg/pcal"
cp "$package/oracle/package.blood" "$package/oracle/file_runs_tests.blood" "$out/workspace/pkg/pcal"
(
  cd "$out/workspace/pkg/pcal"
  SEIREI_PCAL_FILES="$out/ours" "$blood" --db "$out/store" test --release --show-output file_runs_tests.blood
)
wait "$translator"

cases=0
different=0
unread=0
stale=0
flagged=0
for dir in "$out"/theirs/*; do
  name=$(basename "$dir")
  cases=$((cases + 1))
  ours=$out/ours/$name
  theirs=$dir
  case $name in
    refused-*)
      # Nothing may change, so the translator's files do not matter.
      { echo refused; grep '^divergence' "$ours/results"; } > "$out/cases/$name/results"
      theirs=$out/cases/$name ;;
  esac
  grep '^  ' "$ours/results" > "$out/reasons" || :
  sed -i '/^  /d' "$ours/results"
  # The translator has checksums here that it does not find, and ours finds them.
  for file in $(sed -n 's/^divergence \(.*\) Divergence.Unread$/\1/p' "$theirs/results"); do
    unread=$((unread + 1))
    sed -i "/^divergence $file /d" "$theirs/results" "$ours/results"
  done
  # Only we compare the translation with a new one. The lines of `divergence-1` were never one.
  case $name in
    stale-* | divergence-1)
      stale=$((stale + 1))
      sed -i 's/^divergence M.old Divergence.UpToDate$/stale/' "$theirs/results"
      sed -i 's/^divergence M.old Divergence.AlgorithmChanged$/stale/' "$ours/results"
      grep -q '^stale$' "$theirs/results" || echo 'the translator sees the change' >> "$theirs/results" ;;
  esac
  # A flag leaves no trace in the file, so only we see what the file does not ask for.
  case $(cat "$dir/runs") in
    *-termination* | *-wf* | *-sf* | *-nof* | *-noDoneDisjunct*)
      for file in $(sed -n 's/^divergence \(.*\) Divergence.AlgorithmChanged$/\1/p' "$ours/results"); do
        grep -q "^divergence $file Divergence.UpToDate$" "$theirs/results" || continue
        flagged=$((flagged + 1))
        sed -i "/^divergence $file /d" "$theirs/results" "$ours/results"
      done ;;
  esac
  if ! diff -r "$theirs" "$ours" > "$out/difference"; then
    different=$((different + 1))
    echo "$name differs, < is the translator:"
    sed 20q "$out/difference"
    cat "$out/reasons"
  fi
done
accepted=$(cat "$out"/theirs/*/results | grep -c accepted || :)
echo "$cases cases, $accepted accepted runs, $different different, $unread files with checksums that the translator does not find, $stale changed algorithms that only we find, $flagged files with an option from a flag"
# A run that compares little must not pass.
[ "$accepted" -ge 340 ] || { echo "expected 340 accepted runs" >&2; exit 1; }
[ "$unread" -le 21 ] || { echo "expected at most 21 such files" >&2; exit 1; }
[ "$different" -eq 0 ]

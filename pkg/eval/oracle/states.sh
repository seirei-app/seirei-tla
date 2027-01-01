# Records what TLC generates for modules with actions. `use_tlc` comes first.

# Usage: record_actions FOLDER TARGET. Records every module of FOLDER that has a configuration.
record_actions() {
  for_each_module "$1" record_module "$1" "$2"
}

record_module() {
  case $3 in
    Cdot*)
      record_states "$1" "$2/$3.states" "$3" -Dtlc2.tool.impl.Tool.cdot=true || return 1
      check_meanings "$3" "$2/$3.states" || return 1
      record_states "$1" "$2/$3.refused" "$3" -Dtlc2.tool.impl.Tool.cdot=false ;;
    *) record_states "$1" "$2/$3.states" "$3" -Dtlc2.tool.impl.Tool.cdot=false ;;
  esac
}

# Usage: record_states FOLDER FILE MODULE JAVA_OPTION
record_states() {
  tlc "$4" Actions "$1" "$3" "$2" || return 1
  run=$(mktemp -d "$out/tmp/XXXXXX")
  status=0
  tlc "$4" tlc2.TLC -workers 1 -deadlock -noGenerateSpecTE -metadir "$run" -dump "$run/states" "$1/$3.tla" \
    > "$run/log" 2>&1 || status=$?
  printf 'status\t%s\n' "$status" >> "$2"
  check_states "$1/$3.cfg" "$2" "$status" "$run/states.dump" || { cat "$run/log" >&2; return 1; }
}

# The recorder uses TLC without its model checker. It must find the states that a real run finds.
# Usage: check_states CONFIG FILE STATUS DUMP
check_states() {
  if grep -q '^error\|^incomplete' "$2"; then
    [ "$3" -ne 0 ] || { echo "$2 has an error, and TLC has none" >&2; return 1; }
    return 0
  fi
  [ "$3" -eq 0 ] || { echo "TLC ends with $3, and $2 has no error" >&2; return 1; }
  # With a limit TLC finds more.
  if grep -q '^\\\* LIMIT ' "$1"; then return 0; fi
  awk 'BEGIN { RS = ""; FS = "\n"; OFS = "\t" } { $1 = "state"; print }' "$4" | sort > "$4.found"
  as_dump "$2" | sort | cmp - "$4.found" || { echo "$2 has other states than TLC" >&2; return 1; }
}

# Each `state` line as the lines that `-dump` writes, with tabs between them.
as_dump() {
  awk -F '\t' '
    $1 == "variables" { count = NF - 1; for (i = 1; i <= count; i++) name[i] = $(i + 1) }
    $1 == "state" {
      text = "state"
      for (i = 1; i <= count; i++) text = text "\t" (count > 1 ? "/\\ " : "") name[i] " = " $(i + 2)
      gsub("%0A", "\n", text); gsub("%0D", "\r", text); gsub("%09", "\t", text); gsub("%25", "%", text)
      print text
    }' "$1"
}

# In a module named Cdot*, the action XMeans says what X means without `\cdot`. Both must have the same next
# states. In CdotDiffers* they must have different ones, because there TLC does not follow the semantics.
# Usage: check_meanings MODULE FILE
check_meanings() {
  awk -F '\t' -v module="$1" '
    $1 == "action" { names[$3] = 1; name[$2] = $3 }
    $1 == "next" || $1 == "incomplete" || $1 == "error" {
      result = $2 SUBSEP $1 SUBSEP $4 SUBSEP $5
      steps[name[$3], result] = name[$3]
      results[name[$3], result] = result
    }
    END {
      for (step in steps) {
        action = steps[step]
        sub(/Means$/, "", action)
        other = steps[step] == action ? action "Means" : action
        if (!((other, results[step]) in steps)) differs[action] = 1
      }
      for (action in names) {
        if (action ~ /Means$/) continue
        if (!((action "Means") in names)) problem = "has no meaning to compare with"
        else if ((action in differs) && module !~ /^CdotDiffers/) problem = "differs from its meaning"
        else if (!(action in differs) && module ~ /^CdotDiffers/) problem = "agrees with its meaning"
        else continue
        print module ": " action " " problem
        status = 1
      }
      exit status
    }' "$2" >&2
}

# Remembers which monitor each workspace lives on, separately for every monitor
# scenario. A scenario is the number of external monitors plus the number of
# active built-in screens, so a closed lid is its own scenario. Externals are
# told apart by position (left to right), never by name: identical models share
# names, and unassigned desks change them.

state_dir="${XDG_STATE_HOME:-$HOME/.local/state}/aerospace-layout"
poll_seconds=2

declare -A slot_of_monitor monitor_of_slot
scenario=""

# Fills scenario, slot_of_monitor and monitor_of_slot from the attached monitors.
read_monitors() {
  local id name externals=0 builtins=0 slot
  slot_of_monitor=()
  monitor_of_slot=()
  # AeroSpace numbers monitors by position, so externals keep a stable order.
  while IFS='|' read -r id name; do
    if [[ $name == Built-in* ]]; then
      builtins=$((builtins + 1))
      slot=builtin
    else
      externals=$((externals + 1))
      slot="external$externals"
    fi
    slot_of_monitor[$id]=$slot
    monitor_of_slot[$slot]=$id
  done < <(aerospace list-monitors --format '%{monitor-id}|%{monitor-name}')
  scenario="${externals}-external-${builtins}-builtin"
}

# Prints "workspace slot visible focused" for every workspace.
snapshot() {
  local ws id visible focused
  while IFS='|' read -r ws id visible focused; do
    echo "$ws ${slot_of_monitor[$id]:-unknown} $visible $focused"
  done < <(aerospace list-workspaces --all \
    --format '%{workspace}|%{monitor-id}|%{workspace-is-visible}|%{workspace-is-focused}')
}

save() {
  local expected=$1 file tmp
  read_monitors
  [[ $scenario == "$expected" ]] || return 0
  file="$state_dir/$scenario"
  tmp="$file.tmp"
  snapshot > "$tmp"
  # Monitors can change between the two queries; such a snapshot is mixed.
  read_monitors
  if [[ $scenario != "$expected" ]] || grep -q ' unknown ' "$tmp"; then
    rm -f "$tmp"
  elif cmp -s "$tmp" "$file"; then
    rm -f "$tmp"
  else
    mv "$tmp" "$file"
  fi
}

move_all_to() {
  local target=$1 ws
  while read -r ws; do
    aerospace move-workspace-to-monitor --workspace "$ws" "$target"
  done < <(aerospace list-workspaces --all --format '%{workspace}')
}

restore() {
  local file="$state_dir/$scenario" ws slot visible focused focus_ws=""
  declare -A exists=()
  while read -r ws; do exists[$ws]=1; done < <(aerospace list-workspaces --all --format '%{workspace}')

  # Moving a workspace makes it visible on its new monitor, so the saved
  # visible workspaces are brought back to front afterwards.
  while read -r ws slot visible focused; do
    [[ -n ${exists[$ws]:-} && -n ${monitor_of_slot[$slot]:-} ]] || continue
    aerospace move-workspace-to-monitor --workspace "$ws" "${monitor_of_slot[$slot]}"
  done < "$file"
  while read -r ws slot visible focused; do
    [[ -n ${exists[$ws]:-} && $visible == true ]] || continue
    aerospace workspace "$ws"
    if [[ $focused == true ]]; then focus_ws=$ws; fi
  done < "$file"
  if [[ -n $focus_ws ]]; then aerospace workspace "$focus_ws"; fi
}

# A scenario seen for the first time starts with every workspace on the
# built-in screen, or on the leftmost monitor while the lid is closed. At
# startup the current layout is kept instead, so installing this changes nothing.
apply() {
  local first_run=$1
  read_monitors
  if [[ -f $state_dir/$scenario ]]; then
    restore
  elif [[ $first_run == false ]]; then
    move_all_to "${monitor_of_slot[builtin]:-1}"
  fi
}

watch() {
  local current last="" pending="" first_run=true
  mkdir -p "$state_dir"
  while true; do
    # AeroSpace may still be starting, or restarting after a config reload.
    if read_monitors 2>/dev/null; then
      current=$scenario
      if [[ $current == "$last" ]]; then
        save "$current" || true
      elif [[ $current == "$pending" ]]; then
        # Monitors settle over a few seconds when docking or closing the lid.
        if apply "$first_run"; then
          echo "$(date '+%F %T') entered $current"
          last=$current
          first_run=false
          save "$current" || true
        fi
        pending=""
      else
        pending=$current
      fi
    fi
    sleep "$poll_seconds"
  done
}

case "${1:-}" in
  watch) watch ;;
  scenario) read_monitors && echo "$scenario" ;;
  *) echo "usage: aerospace-layout watch|scenario" >&2; exit 2 ;;
esac

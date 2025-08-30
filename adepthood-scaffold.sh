#!/usr/bin/env bash
set -euo pipefail

# adepthood_scaffold.sh
# Usage:
#   adepthood_scaffold.sh /path/to/obsidian/vault YYYY-MM-DD
#   adepthood_scaffold.sh /path/to/obsidian/vault YYYY-MM-DD return
#
# Examples:
#   adepthood_scaffold.sh "$HOME/Obsidian/Adepthood" 2025-08-25
#   adepthood_scaffold.sh "$HOME/Obsidian/Adepthood" 2025-09-22 return

if [[ $# -lt 2 || $# -gt 3 ]]; then
  echo "Usage: $0 VAULT_ROOT YYYY-MM-DD [return]"
  exit 1
fi

VAULT_ROOT="$1"
START_DATE="$2"
MODE="${3:-stages}"   # "stages" (default) or "return"

if ! [[ "$START_DATE" =~ ^[0-9]{4}-[0-9]{2}-[0-9]{2}$ ]]; then
  echo "Error: start date must be YYYY-MM-DD"
  exit 1
fi

date_add() {
  local base="$1" days="$2"
  if command -v gdate >/dev/null 2>&1; then
    gdate -d "$base + $days day" +%F
  elif command -v python3 >/dev/null 2>&1; then
    python3 - <<PY
from datetime import date, timedelta
print((date.fromisoformat("$base") + timedelta(days=$days)).isoformat())
PY
  else
    # BSD/macOS fallback
    date -j -f "%Y-%m-%d" "$base" -v+"$days"d +%F
  fi
}

ensure_file() {
  local path="$1"
  if [[ -e "$path" ]]; then
    return 0
  fi
  mkdir -p "$(dirname "$path")"
  printf -- "---\ncreated: %s\n---\n\n" "$(date +%F)" > "$path"
  echo "Created: $path"
}

generate_stage_files() {
  local stage_dir="$1"       # e.g., /Vault/01-BEIGE
  local start_date="$2"      # YYYY-MM-DD
  local duration="$3"        # 21 or 42

  local date_dir="$stage_dir/$start_date"
  mkdir -p "$date_dir"

  local journal_index=1
  for (( day=1; day<=duration; day++ )); do
    local this_date
    this_date="$(date_add "$start_date" $((day-1)))"

    if (( day % 7 == 0 )) && (( day < duration )); then
      local wnum=$((day/7))
      ensure_file "$date_dir/${this_date}-w${wnum}.md"
      ((journal_index++))  # you moved this outside the if; this preserves your intent that weekly recap advances the journal count
    elif (( day == duration )); then
      ensure_file "$date_dir/${this_date}-s.md"
      # no need to bump the counter; loop ends
    else
      printf -v jnum "%02d" "$journal_index"
      ensure_file "$date_dir/${this_date}-${jnum}.md"
      ((journal_index++))
    fi
  done
}

generate_return_files() {
  local return_root="$VAULT_ROOT/00-RETURN"
  local start_date="$1"      # YYYY-MM-DD
  local duration=35          # 5 weeks
  mkdir -p "$return_root"

  local date_dir="$return_root/$start_date"
  mkdir -p "$date_dir"

  local journal_index=1
  for (( day=1; day<=duration; day++ )); do
    local this_date
    this_date="$(date_add "$start_date" $((day-1)))"

    if (( day % 7 == 0 )) && (( day < duration )); then
      local wnum=$((day/7))
      ensure_file "$date_dir/${this_date}-w${wnum}.md"
      ((journal_index++))  # weekly recap consumes a journal number so the next journal is +1
    elif (( day == duration )); then
      ensure_file "$date_dir/${this_date}-r.md"  # Return Recap
    else
      printf -v jnum "%02d" "$journal_index"
      ensure_file "$date_dir/${this_date}-${jnum}.md"
      ((journal_index++))
    fi
  done
}

if [[ "$MODE" == "return" ]]; then
  generate_return_files "$START_DATE"
  echo "All done. RETURN scaffold created under: $VAULT_ROOT/00-RETURN/$START_DATE"
  exit 0
fi

declare -a STAGE_CODES=("01" "02" "03" "04" "05" "06" "07" "08" "09" "10")
declare -a STAGE_NAMES=("BEIGE" "PURPLE" "RED" "BLUE" "ORANGE" "GREEN" "YELLOW" "TEAL" "ULTRAVIOLET" "CLEAR LIGHT")
declare -a STAGE_DURATIONS=(21 21 21 21 21 21 21 21 42 42)

current_start="$START_DATE"
for i in "${!STAGE_NAMES[@]}"; do
  code="${STAGE_CODES[$i]}"
  name="${STAGE_NAMES[$i]}"
  duration="${STAGE_DURATIONS[$i]}"

  stage_folder="$VAULT_ROOT/${code}-${name}"
  mkdir -p "$stage_folder"

  generate_stage_files "$stage_folder" "$current_start" "$duration"

  current_start="$(date_add "$current_start" "$duration")"
done

echo "All done. Scaffolded stages under: $VAULT_ROOT"

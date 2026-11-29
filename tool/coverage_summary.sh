#!/usr/bin/env bash
# Summarize line coverage from an lcov file. Generated files are excluded.
set -euo pipefail

lcov_file="${1:-coverage/lcov.info}"

if [[ ! -f "$lcov_file" ]]; then
  echo "Coverage file not found: $lcov_file" >&2
  exit 1
fi

is_generated() {
  local base
  base="${1##*/}"
  case "$base" in
    *.g.dart | *.freezed.dart | app_localizations.dart | app_localizations_*.dart)
      return 0
      ;;
  esac
  return 1
}

normalize_path() {
  local path="$1"
  case "$path" in
    lib/*) printf '%s\n' "$path" ;;
    *)
      local rest="${path#*\/lib/}"
      if [[ "$rest" != "$path" ]]; then
        printf 'lib/%s\n' "$rest"
      else
        printf '%s\n' "$path"
      fi
      ;;
  esac
}

percent() {
  local covered="$1"
  local total="$2"
  if [[ "$total" -eq 0 ]]; then
    printf '0.0'
  else
    awk -v covered="$covered" -v total="$total" \
      'BEGIN { printf "%.1f", (covered * 100) / total }'
  fi
}

work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
records="$work/records"
seen="$work/seen"
: >"$records"
: >"$seen"

current=""
skip=1
covered=0
total=0

flush_record() {
  if [[ -z "$current" || "$skip" -eq 1 ]]; then
    return
  fi
  printf '%s %s %s\n' "$current" "$covered" "$total" >>"$records"
  printf '%s\n' "$current" >>"$seen"
}

while IFS= read -r line || [[ -n "$line" ]]; do
  case "$line" in
    SF:*)
      flush_record
      current=$(normalize_path "${line#SF:}")
      covered=0
      total=0
      if [[ "$current" == lib/* ]] && ! is_generated "$current"; then
        skip=0
      else
        skip=1
      fi
      ;;
    DA:*)
      if [[ "$skip" -eq 0 ]]; then
        total=$((total + 1))
        hits="${line##*,}"
        if [[ "$hits" -gt 0 ]]; then
          covered=$((covered + 1))
        fi
      fi
      ;;
    end_of_record)
      flush_record
      current=""
      skip=1
      covered=0
      total=0
      ;;
  esac
done <"$lcov_file"
flush_record

echo "| File | Covered | Lines | % |"
echo "| --- | --- | --- | --- |"

grand_covered=0
grand_total=0
if [[ -s "$records" ]]; then
  sort "$records" | while IFS=' ' read -r path file_covered file_total; do
    printf '| %s | %s | %s | %s%% |\n' \
      "$path" \
      "$file_covered" \
      "$file_total" \
      "$(percent "$file_covered" "$file_total")"
  done
  grand_covered=$(awk '{ sum += $2 } END { print sum + 0 }' "$records")
  grand_total=$(awk '{ sum += $3 } END { print sum + 0 }' "$records")
fi

echo
printf '**Total: %s%% (%s/%s lines)**\n' \
  "$(percent "$grand_covered" "$grand_total")" \
  "$grand_covered" \
  "$grand_total"

echo
echo "Not loaded by any test"
echo

if [[ -d lib ]]; then
  find lib -name '*.dart' -type f | sort | while IFS= read -r path; do
    if is_generated "$path"; then
      continue
    fi
    if ! grep -Fxq "$path" "$seen"; then
      echo "- $path"
    fi
  done
fi

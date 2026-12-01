#!/usr/bin/env bash
set -euo pipefail

dir="$(dirname "${BASH_SOURCE[0]}")"
source "$dir/scripts/lib.sh"

start=$SECONDS
current=""

on_error() {
  printf '\n'
  fail "Setup failed during: $current"
  fail "Fix the error above, then rerun ./setup.sh (it skips what is already done)"
}
trap on_error ERR

logo

for script in base hyprland; do
  current="$script.sh"
  "$dir/scripts/$script.sh"
done

trap - ERR
elapsed=$((SECONDS - start))
printf '\n%s%s%s %s' "$C_GREEN$C_BOLD" "$S_OK" "$C_RESET" "$C_BOLD"
gradient "All done in $((elapsed / 60))m $((elapsed % 60))s" 0 0 "$C_GREEN$C_BOLD"
printf '\n\n'

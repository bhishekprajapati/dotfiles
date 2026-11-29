#!/usr/bin/env bash
set -euo pipefail

dir="$(dirname "${BASH_SOURCE[0]}")"

"$dir/scripts/base.sh"
"$dir/scripts/hyprland.sh"

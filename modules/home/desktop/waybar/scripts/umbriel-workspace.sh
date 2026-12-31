#!/usr/bin/env bash
set -euo pipefail

ACTIVE_COLOR="${1:-#c795ae}"
INACTIVE_COLOR="${2:-#848d96}"
PREV=""

umbriel subscribe workspaces | jq --unbuffered -c \
  --arg active "$ACTIVE_COLOR" \
  --arg inactive "$INACTIVE_COLOR" '
  {
    text: (
      .data
      | sort_by((if .output == "DP-2" then 0 elif .output == "HDMI-A-1" then 1 else 2 end), .index)
      | map(
          if .active then
            "<span foreground=\"" + $active + "\">●</span>"
          else
            "<span foreground=\"" + $inactive + "\">●</span>"
          end
        )
      | join(" ")
    )
  }
' | while IFS= read -r line; do
  if [ "$line" != "$PREV" ]; then
    printf '%s\n' "$line"
    PREV="$line"
  fi
done

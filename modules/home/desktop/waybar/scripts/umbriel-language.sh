#!/usr/bin/env bash
set -euo pipefail

umbriel subscribe keyboard_layout | while IFS= read -r line; do
  case "$line" in
    *'"current_index":1'*) echo "🇷🇺" ;;
    *) echo "🇺🇸" ;;
  esac
done

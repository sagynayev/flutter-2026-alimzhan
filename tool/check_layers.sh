#!/usr/bin/env sh
set -eu

bad_http=$(grep -rl "package:http" lib/ 2>/dev/null | grep -v -e "core/api" -e "_repository.dart" || true)
bad_material=$(grep -rEl "package:flutter/material|package:material_ui/" lib/ 2>/dev/null | grep -e "_model.dart" -e "_repository.dart" -e "core/api" || true)

if [ -n "$bad_http$bad_material" ]; then
  [ -n "$bad_http" ] && printf '%s\n' "$bad_http"
  [ -n "$bad_material" ] && printf '%s\n' "$bad_material"
  exit 1
fi

#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
network=$(grep -rl 'package:http' lib/ | grep -v -e 'lib/core/api/' -e '_repository.dart$' || :)
material=$(grep -rl 'package:flutter/material' lib/ | grep -e '_model.dart$' -e '_repository.dart$' -e 'lib/core/api/' || :)
for matches in "$network" "$material"; do
  if [ -n "$matches" ]; then
    printf '%s\n' "$matches"
    exit 1
  fi
done

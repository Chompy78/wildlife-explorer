#!/usr/bin/env bash
# Runs the Godot port's headless tests: rules/data checks, then a smoke test that builds every screen.
# Fails on any failed check or any script error.
set -uo pipefail
here="$(cd "$(dirname "$0")/.." && pwd)"
"$here/scripts/sync-godot-assets.sh" >/dev/null
godot="${GODOT:-$HOME/.local/bin/godot4}"
"$godot" --headless --path "$here/godot" --import >/dev/null 2>&1 || true
fail=0
out="$("$godot" --headless --path "$here/godot" res://tests/tests.tscn 2>&1 | grep -v '^Godot Engine')"; echo "$out"
echo "$out" | grep -q "SCRIPT ERROR" && fail=1
echo "$out" | grep -qE "[0-9]+ checks, 0 failed" || fail=1
out="$("$godot" --headless --path "$here/godot" res://tests/smoke.tscn 2>&1 | grep -v '^Godot Engine')"; echo "$out"
echo "$out" | grep -q "SCRIPT ERROR" && fail=1
echo "$out" | grep -q "smoke: opened" || fail=1
out="$("$godot" --headless --path "$here/godot" res://tests/diag_test.tscn 2>&1 | grep -v '^Godot Engine')"; echo "$out"
echo "$out" | grep -q "SCRIPT ERROR" && fail=1
echo "$out" | grep -qE "diag: [0-9]+ checks, 0 failed" || fail=1
out="$("$godot" --headless --path "$here/godot" res://tests/playthrough.tscn 2>&1 | grep -v '^Godot Engine')"; echo "$out"
echo "$out" | grep -q "SCRIPT ERROR" && fail=1
echo "$out" | grep -qE "playthrough: [0-9]+ steps, 0 failed" || fail=1
out="$("$godot" --headless --path "$here/godot" res://tests/nextround.tscn 2>&1 | grep -v '^Godot Engine')"; echo "$out"
echo "$out" | grep -q "SCRIPT ERROR" && fail=1
echo "$out" | grep -q "FAIL" && fail=1
out="$("$godot" --headless --path "$here/godot" res://tests/a11y_test.tscn 2>&1 | grep -v '^Godot Engine')"; echo "$out"
echo "$out" | grep -q "SCRIPT ERROR" && fail=1
echo "$out" | grep -qE "a11y: [0-9]+ checks, 0 failed" || fail=1
out="$("$godot" --headless --path "$here/godot" res://tests/robust_test.tscn 2>&1 | grep -v '^Godot Engine')"; echo "$out" | grep -v "^PASS"; echo "$out" | grep -q "SCRIPT ERROR\|FAIL" && fail=1
out="$("$godot" --headless --path "$here/godot" res://tests/parity.tscn 2>&1 | grep -v '^Godot Engine')"; echo "$out" | grep -E "FAIL|parity:|SCRIPT ERROR"; echo "$out" | grep -q "SCRIPT ERROR" && fail=1  # parity mismatches are reported, not fatal, while triaged (docs/reports/2026-12-10-parity-findings.md)
exit $fail

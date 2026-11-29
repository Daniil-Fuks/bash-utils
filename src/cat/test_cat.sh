
#!/bin/sh

# Integration tests for s21_cat
# Run from repository root:
# sh test_cat.sh

set -u

BIN="${BIN:-./s21_cat}"
REF_CAT="${REF_CAT:-cat}"

if [ ! -x "$BIN" ]; then
    echo "ERROR: executable not found: $BIN"
    echo "Build the project first."
    exit 1
fi

if ! command -v "$REF_CAT" >/dev/null 2>&1; then
    echo "ERROR: reference cat not found: $REF_CAT"
    exit 1
fi

TMP_DIR=$(mktemp -d) || exit 1

trap 'rm -rf "$TMP_DIR"' EXIT HUP INT TERM

PASS=0
FAIL=0
TOTAL=0

ACTUAL="$TMP_DIR/actual"
EXPECTED="$TMP_DIR/expected"
ACTUAL_ERR="$TMP_DIR/actual.err"
EXPECTED_ERR="$TMP_DIR/expected.err"

# --------------------------------------------------
# Test runner
# --------------------------------------------------

run_case() {
    NAME="$1"
    shift

    TOTAL=$((TOTAL + 1))

    "$BIN" "$@" > "$ACTUAL" 2> "$ACTUAL_ERR"
    ACTUAL_STATUS=$?

    "$REF_CAT" "$@" > "$EXPECTED" 2> "$EXPECTED_ERR"
    EXPECTED_STATUS=$?

    if [ "$ACTUAL_STATUS" -eq "$EXPECTED_STATUS" ] &&
       cmp -s "$ACTUAL" "$EXPECTED"; then
        PASS=$((PASS + 1))
        printf "PASS: %s\n" "$NAME"
    else
        FAIL=$((FAIL + 1))
        printf "FAIL: %s\n" "$NAME"

        echo "Expected exit code: $EXPECTED_STATUS"
        echo "Actual exit code:   $ACTUAL_STATUS"

        if ! cmp -s "$ACTUAL" "$EXPECTED"; then
            echo "--- Expected output ---"
            cat "$EXPECTED"
            echo "--- Actual output ---"
            cat "$ACTUAL"
        fi
    fi
}

# Compare long options against their short equivalents.
# This also works with BusyBox as the reference cat.

run_long_case() {
    NAME="$1"
    LONG_FLAG="$2"
    SHORT_FLAG="$3"
    FILE="$4"

    TOTAL=$((TOTAL + 1))

    "$BIN" "$LONG_FLAG" "$FILE" > "$ACTUAL" 2> "$ACTUAL_ERR"
    ACTUAL_STATUS=$?

    "$REF_CAT" "$SHORT_FLAG" "$FILE" > "$EXPECTED" 2> "$EXPECTED_ERR"
    EXPECTED_STATUS=$?

    if [ "$ACTUAL_STATUS" -eq "$EXPECTED_STATUS" ] &&
       cmp -s "$ACTUAL" "$EXPECTED"; then
        PASS=$((PASS + 1))
        printf "PASS: %s\n" "$NAME"
    else
        FAIL=$((FAIL + 1))
        printf "FAIL: %s\n" "$NAME"
    fi
}

# --------------------------------------------------
# Prepare test files
# --------------------------------------------------

printf "First line\nSecond line\nThird line\n" > "$TMP_DIR/basic.txt"

: > "$TMP_DIR/empty.txt"

printf "Hello world" > "$TMP_DIR/no_newline.txt"

printf "First\n\n\nSecond\n\n\n\nThird\n" > "$TMP_DIR/blank.txt"

printf "One\nTwo\n\nThree\n" > "$TMP_DIR/number.txt"

printf "Line with\ttab\nAnother\tline\n" > "$TMP_DIR/tabs.txt"

printf "Normal\n\001\002\007\010\033\177\n" > "$TMP_DIR/control.txt"

printf "Text\n\000Binary\n\377End\n" > "$TMP_DIR/binary.txt"

printf "File A\n" > "$TMP_DIR/a.txt"
printf "File B\n" > "$TMP_DIR/b.txt"
printf "File C\n" > "$TMP_DIR/c.txt"

printf "Before\n\n" > "$TMP_DIR/before.txt"
printf "\n\nAfter\n" > "$TMP_DIR/after.txt"

# --------------------------------------------------
# 1. Basic output
# --------------------------------------------------

echo
echo "=== Basic output ==="

run_case "plain file" "$TMP_DIR/basic.txt"
run_case "empty file" "$TMP_DIR/empty.txt"
run_case "file without newline" "$TMP_DIR/no_newline.txt"
run_case "blank lines" "$TMP_DIR/blank.txt"
run_case "tabs" "$TMP_DIR/tabs.txt"
run_case "control characters" "$TMP_DIR/control.txt"
run_case "binary file" "$TMP_DIR/binary.txt"

# --------------------------------------------------
# 2. Numbering flags
# --------------------------------------------------

echo
echo "=== Numbering flags ==="

run_case "-n: number all lines" -n "$TMP_DIR/number.txt"
run_case "-b: number non-empty lines" -b "$TMP_DIR/number.txt"

run_case "-n with blank lines" -n "$TMP_DIR/blank.txt"
run_case "-b with blank lines" -b "$TMP_DIR/blank.txt"

run_case "-n on empty file" -n "$TMP_DIR/empty.txt"
run_case "-b on empty file" -b "$TMP_DIR/empty.txt"

# --------------------------------------------------
# 3. Squeeze blank lines
# --------------------------------------------------

echo
echo "=== Squeeze blank lines ==="

run_case "-s" -s "$TMP_DIR/blank.txt"
run_case "-s on empty file" -s "$TMP_DIR/empty.txt"
run_case "-s without blank lines" -s "$TMP_DIR/basic.txt"

# --------------------------------------------------
# 4. End of line and tab flags
# --------------------------------------------------

echo
echo "=== EOL and TAB flags ==="

run_case "-E" -E "$TMP_DIR/basic.txt"
run_case "-E with blank lines" -E "$TMP_DIR/blank.txt"
run_case "-T" -T "$TMP_DIR/tabs.txt"

# --------------------------------------------------
# 5. Non-printing characters
# --------------------------------------------------

echo
echo "=== Non-printing characters ==="

run_case "-v" -v "$TMP_DIR/control.txt"
run_case "-v on binary file" -v "$TMP_DIR/binary.txt"

# --------------------------------------------------
# 6. Combined flags
# --------------------------------------------------

echo
echo "=== Combined flags ==="

run_case "-e" -e "$TMP_DIR/control.txt"
run_case "-t" -t "$TMP_DIR/tabs.txt"

run_case "-bse" -bse "$TMP_DIR/blank.txt"
run_case "-nvet" -nvet "$TMP_DIR/control.txt"
run_case "-sET" -sET "$TMP_DIR/tabs.txt"

run_case "-nb" -nb "$TMP_DIR/number.txt"
run_case "-bn" -bn "$TMP_DIR/number.txt"

run_case "-sbn" -sbn "$TMP_DIR/blank.txt"
run_case "-sbe" -sbe "$TMP_DIR/blank.txt"

run_case "repeated flags" -nnss "$TMP_DIR/blank.txt"

# --------------------------------------------------
# 7. Multiple files
# --------------------------------------------------

echo
echo "=== Multiple files ==="

run_case "two files" "$TMP_DIR/a.txt" "$TMP_DIR/b.txt"

run_case "three files" "$TMP_DIR/a.txt" "$TMP_DIR/b.txt" "$TMP_DIR/c.txt"

run_case "-n across files" -n "$TMP_DIR/a.txt" "$TMP_DIR/b.txt"

run_case "-b across files" -b "$TMP_DIR/a.txt" "$TMP_DIR/b.txt"

run_case "-s across files" -s "$TMP_DIR/before.txt" "$TMP_DIR/after.txt"

run_case "empty file between files" \
    "$TMP_DIR/a.txt" "$TMP_DIR/empty.txt" "$TMP_DIR/b.txt"

# --------------------------------------------------
# 8. Standard input
# --------------------------------------------------

echo
echo "=== Standard input ==="

TOTAL=$((TOTAL + 1))

printf "stdin line 1\nstdin line 2\n" |
    "$BIN" > "$ACTUAL" 2> "$ACTUAL_ERR"
ACTUAL_STATUS=$?

printf "stdin line 1\nstdin line 2\n" |
    "$REF_CAT" > "$EXPECTED" 2> "$EXPECTED_ERR"
EXPECTED_STATUS=$?

if [ "$ACTUAL_STATUS" -eq "$EXPECTED_STATUS" ] &&
   cmp -s "$ACTUAL" "$EXPECTED"; then
    PASS=$((PASS + 1))
    echo "PASS: read from stdin"
else
    FAIL=$((FAIL + 1))
    echo "FAIL: read from stdin"
fi

TOTAL=$((TOTAL + 1))

printf "stdin line 1\n\n\nstdin line 2\n" |
    "$BIN" -s > "$ACTUAL" 2> "$ACTUAL_ERR"
ACTUAL_STATUS=$?

printf "stdin line 1\n\n\nstdin line 2\n" |
    "$REF_CAT" -s > "$EXPECTED" 2> "$EXPECTED_ERR"
EXPECTED_STATUS=$?

if [ "$ACTUAL_STATUS" -eq "$EXPECTED_STATUS" ] &&
   cmp -s "$ACTUAL" "$EXPECTED"; then
    PASS=$((PASS + 1))
    echo "PASS: squeeze blank lines from stdin"
else
    FAIL=$((FAIL + 1))
    echo "FAIL: squeeze blank lines from stdin"
fi

# --------------------------------------------------
# 9. Long options
# --------------------------------------------------

echo
echo "=== Long options ==="

run_long_case "--number" "--number" "-n" "$TMP_DIR/number.txt"

run_long_case "--number-nonblank" \
    "--number-nonblank" "-b" "$TMP_DIR/number.txt"

run_long_case "--squeeze-blank" \
    "--squeeze-blank" "-s" "$TMP_DIR/blank.txt"

# --------------------------------------------------
# 10. Error handling
# --------------------------------------------------

echo
echo "=== Error handling ==="

run_case "nonexistent file" "$TMP_DIR/does_not_exist.txt"

run_case "missing file between valid files" \
    "$TMP_DIR/a.txt" \
    "$TMP_DIR/does_not_exist.txt" \
    "$TMP_DIR/b.txt"

run_case "invalid option" -Z "$TMP_DIR/basic.txt"

# --------------------------------------------------
# Final report
# --------------------------------------------------

echo
echo "================================"
echo "         TEST RESULTS"
echo "================================"

echo "Total:  $TOTAL"
echo "Passed: $PASS"
echo "Failed: $FAIL"

echo "================================"

if [ "$FAIL" -eq 0 ]; then
    echo "ALL TESTS PASSED"
    exit 0
else
    echo "SOME TESTS FAILED"
    exit 1
fi

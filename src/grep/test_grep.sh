
#!/bin/sh

# Путь к тестируемой программе
BIN=${1:-./s21_grep}
REF_GREP=${REF_GREP:-grep}

# Преобразуем относительный путь к программе в абсолютный
case "$BIN" in
    /*) ;;
    */*)
        BIN="$(cd "$(dirname "$BIN")" && pwd)/$(basename "$BIN")"
        ;;
    *)
        BIN=$(command -v "$BIN") || exit 1
        ;;
esac

if [ ! -x "$BIN" ]; then
    echo "ERROR: s21_grep not found or not executable: $BIN"
    exit 1
fi

if ! command -v "$REF_GREP" >/dev/null 2>&1; then
    echo "ERROR: reference grep not found"
    exit 1
fi

TMP_DIR=$(mktemp -d) || exit 1

trap 'rm -rf "$TMP_DIR"' 0 HUP INT TERM

cd "$TMP_DIR" || exit 1

PASSED=0
FAILED=0

# --------------------------------------------------
# Создание тестовых файлов
# --------------------------------------------------

cat > file1.txt << 'EOF'
hello world
Hello World
goodbye
hello again
Good morning
123 numbers
HELLO AGAIN
apple orange
hello world again

EOF

cat > file2.txt << 'EOF'
Goodbye world
hello there
banana
999
HELLO
good morning
test line
EOF

cat > empty.txt << 'EOF'
EOF

printf 'hello\nworld\nhello' > no_newline.txt

# --------------------------------------------------
# Функция сравнения результатов
# --------------------------------------------------

run_test() {
    TEST_NAME=$1
    shift

    "$BIN" "$@" > actual.out 2> actual.err
    ACTUAL_STATUS=$?

    "$REF_GREP" "$@" > expected.out 2> expected.err
    EXPECTED_STATUS=$?

    if cmp -s actual.out expected.out &&
       [ "$ACTUAL_STATUS" -eq "$EXPECTED_STATUS" ]; then

        PASSED=$((PASSED + 1))
        printf '[PASS] %s\n' "$TEST_NAME"

    else
        FAILED=$((FAILED + 1))
        printf '\n[FAIL] %s\n' "$TEST_NAME"

        echo "Arguments: $*"
        echo "Expected exit code: $EXPECTED_STATUS"
        echo "Actual exit code:   $ACTUAL_STATUS"

        echo "--- Expected output ---"
        cat expected.out

        echo "--- Actual output ---"
        cat actual.out

        echo "--- Difference ---"
        diff -u expected.out actual.out

        echo "-----------------------"
    fi
}

# --------------------------------------------------
# 1. Все 64 комбинации обязательных флагов
#
# Биты:
# 0 = -e
# 1 = -i
# 2 = -v
# 3 = -c
# 4 = -l
# 5 = -n
# --------------------------------------------------

echo ""
echo "=== ALL FLAG COMBINATIONS ==="

MASK=0

while [ "$MASK" -lt 64 ]; do

    set --

    # -e
    if [ $((MASK & 1)) -ne 0 ]; then
        set -- "$@" -e "hello"
    fi

    # -i
    if [ $((MASK & 2)) -ne 0 ]; then
        set -- "$@" -i
    fi

    # -v
    if [ $((MASK & 4)) -ne 0 ]; then
        set -- "$@" -v
    fi

    # -c
    if [ $((MASK & 8)) -ne 0 ]; then
        set -- "$@" -c
    fi

    # -l
    if [ $((MASK & 16)) -ne 0 ]; then
        set -- "$@" -l
    fi

    # -n
    if [ $((MASK & 32)) -ne 0 ]; then
        set -- "$@" -n
    fi

    # Если -e не использовался,
    # первый позиционный аргумент является шаблоном
    if [ $((MASK & 1)) -eq 0 ]; then
        set -- "$@" "hello"
    fi

    # Два файла для проверки вывода имён файлов
    set -- "$@" file1.txt file2.txt

    run_test "Flag combination: mask=$MASK" "$@"

    MASK=$((MASK + 1))

done

# --------------------------------------------------
# 2. Различные шаблоны
# --------------------------------------------------

echo ""
echo "=== PATTERN TESTS ==="

run_test "Simple pattern" hello file1.txt

run_test "Pattern with spaces" -e "hello world" file1.txt

run_test "Pattern with uppercase" -e "HELLO" file1.txt

run_test "Pattern with leading dash" -e "-hello" file1.txt

run_test "Pattern with anchors start" -e "^hello" file1.txt

run_test "Pattern with anchors end" -e "world$" file1.txt

run_test "Pattern with dot" -e "h.llo" file1.txt

run_test "Pattern with star" -e "hello.*" file1.txt

run_test "Pattern with character class" -e "[0-9][0-9]*" file1.txt

run_test "Empty pattern" -e "" file1.txt

run_test "Nonexistent pattern" nonexistent file1.txt

# --------------------------------------------------
# 3. Несколько шаблонов через -e
# --------------------------------------------------

echo ""
echo "=== MULTIPLE PATTERNS ==="

run_test "Two patterns" \
    -e hello -e goodbye file1.txt

run_test "Three patterns" \
    -e hello -e goodbye -e apple file1.txt

run_test "Patterns with spaces" \
    -e "hello world" -e "Good morning" file1.txt

run_test "Multiple patterns with -i" \
    -i -e HELLO -e GOODBYE file1.txt

run_test "Multiple patterns with -v" \
    -v -e hello -e goodbye file1.txt

run_test "Multiple patterns with -n" \
    -n -e hello -e goodbye file1.txt

run_test "Multiple patterns with -c" \
    -c -e hello -e goodbye file1.txt

# --------------------------------------------------
# 4. Проверка отдельных флагов
# --------------------------------------------------

echo ""
echo "=== INDIVIDUAL FLAGS ==="

run_test "Flag -i" -i hello file1.txt

run_test "Flag -v" -v hello file1.txt

run_test "Flag -c" -c hello file1.txt

run_test "Flag -l" -l hello file1.txt file2.txt

run_test "Flag -n" -n hello file1.txt

# --------------------------------------------------
# 5. Проверка разных входных данных
# --------------------------------------------------

echo ""
echo "=== INPUT DATA TESTS ==="

run_test "Empty file" hello empty.txt

run_test "File without final newline" hello no_newline.txt

run_test "Empty file with -v" -v hello empty.txt

run_test "No matches" nonexistent file1.txt

run_test "All lines match" -e "" file1.txt

run_test "Multiple files" hello file1.txt file2.txt

run_test "Multiple files with -c" -c hello file1.txt file2.txt

run_test "Multiple files with -n" -n hello file1.txt file2.txt

run_test "Multiple files with -l" -l hello file1.txt file2.txt

# --------------------------------------------------
# 6. Комбинации флагов в разном порядке
# --------------------------------------------------

echo ""
echo "=== FLAG ORDER TESTS ==="

run_test "Order: -i -n" -i -n hello file1.txt

run_test "Order: -n -i" -n -i hello file1.txt

run_test "Order: -v -i" -v -i hello file1.txt

run_test "Order: -i -v" -i -v hello file1.txt

run_test "Order: -c -n" -c -n hello file1.txt

run_test "Order: -n -c" -n -c hello file1.txt

run_test "Order: -e -i" -e hello -i file1.txt

run_test "Order: -i -e" -i -e hello file1.txt

# --------------------------------------------------
# Результаты
# --------------------------------------------------

echo ""
echo "================================"
echo "             RESULTS"
echo "================================"

echo "PASSED: $PASSED"
echo "FAILED: $FAILED"
echo "TOTAL:  $((PASSED + FAILED))"

if [ "$FAILED" -eq 0 ]; then
    echo ""
    echo "ALL TESTS PASSED!"
    exit 0
else
    echo ""
    echo "SOME TESTS FAILED!"
    exit 1
fi

#!/usr/bin/env sh
# Functional tests for asdf-to-mise-helper
# Usage: ./test.sh

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
PASS=0
FAIL=0

# Colors (if terminal supports it)
if [ -t 1 ]; then
    RED='\033[0;31m'
    GREEN='\033[0;32m'
    NC='\033[0m'
else
    RED=''
    GREEN=''
    NC=''
fi

pass() {
    PASS=$((PASS + 1))
    printf "${GREEN}PASS${NC}: %s\n" "$1"
}

fail() {
    FAIL=$((FAIL + 1))
    printf "${RED}FAIL${NC}: %s\n" "$1"
}

info() {
    printf "INFO: %s\n" "$1"
}

# Source the script
# shellcheck source=asdf-to-mise.sh
. "$SCRIPT_DIR/asdf-to-mise.sh"

echo "=== asdf-to-mise-helper tests ==="
echo ""

# Test 1: Quiet mode suppresses output
echo "--- Testing quiet mode ---"
unset ASDF_TO_MISE_QUIET
output=$(_asdf_to_mise_log "test message")
if [ "$output" = "test message" ]; then
    pass "Quiet mode OFF: message is printed"
else
    fail "Quiet mode OFF: expected 'test message', got '$output'"
fi

export ASDF_TO_MISE_QUIET=1
output=$(_asdf_to_mise_log "test message")
if [ -z "$output" ]; then
    pass "Quiet mode ON: message is suppressed"
else
    fail "Quiet mode ON: expected empty, got '$output'"
fi
unset ASDF_TO_MISE_QUIET

# Test 2: Check if mise is available
echo ""
echo "--- Testing mise availability ---"
if command -v mise >/dev/null 2>&1; then
    pass "mise is installed"
else
    fail "mise is NOT installed (required for full functionality)"
fi

# Test 3: Check if asdf is available (optional)
echo ""
echo "--- Testing asdf availability ---"
if command -v asdf >/dev/null 2>&1; then
    pass "asdf is installed (fall-through will work)"
else
    info "asdf is NOT installed (fall-through commands will fail)"
fi

# Test 4: Function exists after sourcing
echo ""
echo "--- Testing function availability ---"
if type asdf >/dev/null 2>&1; then
    pass "asdf function is defined"
else
    fail "asdf function is NOT defined"
fi

if type _asdf_to_mise_log >/dev/null 2>&1; then
    pass "_asdf_to_mise_log helper is defined"
else
    fail "_asdf_to_mise_log helper is NOT defined"
fi

# Test 5: Shellcheck compliance
echo ""
echo "--- Testing shellcheck compliance ---"
if command -v shellcheck >/dev/null 2>&1; then
    if shellcheck "$SCRIPT_DIR/asdf-to-mise.sh" >/dev/null 2>&1; then
        pass "shellcheck passes on asdf-to-mise.sh"
    else
        fail "shellcheck found issues in asdf-to-mise.sh"
    fi
    if shellcheck -x "$SCRIPT_DIR/test.sh" >/dev/null 2>&1; then
        pass "shellcheck passes on test.sh"
    else
        fail "shellcheck found issues in test.sh"
    fi
else
    info "shellcheck not installed, skipping"
fi

# Summary
echo ""
echo "=== Summary ==="
printf "Passed: ${GREEN}%d${NC}\n" "$PASS"
printf "Failed: ${RED}%d${NC}\n" "$FAIL"

if [ "$FAIL" -gt 0 ]; then
    exit 1
fi
exit 0

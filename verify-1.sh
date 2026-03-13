#!/bin/bash

GREEN='\033[0;32m'; RED='\033[0;31m'; BOLD='\033[1m'; NC='\033[0m'
PASS=0; FAIL=0

[ ! -f "payroll.sh" ] && echo "Error: payroll.sh not found!" && exit 1
[ ! -x "payroll.sh" ] && echo "Error: payroll.sh not executable. Run: chmod +x payroll.sh" && exit 1

check() {
    local name="$1" expected="$2" actual="$3"
    if [ "$expected" = "$actual" ]; then
        echo -e "  ${GREEN}✓ PASS${NC} — $name"; ((PASS++))
    else
        echo -e "  ${RED}✗ FAIL${NC} — $name"
        echo -e "    ${BOLD}Expected:${NC} $expected"
        echo -e "    ${BOLD}Got:${NC}      $actual"
        ((FAIL++))
    fi
}

echo ""; echo -e "${BOLD}=== Part 1: Data Shape and Output Count Tests ===${NC}"; echo ""

echo "[ output-values ] Command output values"

EXPECTED="$(printf 'Frank 115000\nPeggy 110000\nCarol 105000\nKarl 98000\nNiaj 96000')"
ACTUAL="$(./payroll.sh top-earners 2>&1)"
check "top-earners" "$EXPECTED" "$ACTUAL"

EXPECTED="$(printf 'Grace\nMallory\nSara')"
ACTUAL="$(./payroll.sh find-inactive 2>&1)"
check "find-inactive" "$EXPECTED" "$ACTUAL"

EXPECTED="121,,Operations,58000,2024-01-15,active"
ACTUAL=$(./payroll.sh missing-fields 2>&1)
check "missing-fields" "$EXPECTED" "$ACTUAL"

echo ""; echo -e "  Results: ${GREEN}${PASS} passed${NC}  ${RED}${FAIL} failed${NC}"; echo ""
exit $FAIL

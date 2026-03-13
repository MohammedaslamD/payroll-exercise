#!/bin/bash

GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
BOLD='\033[1m'
NC='\033[0m'

PASS=0
FAIL=0

if [ ! -f "payroll.sh" ]; then
    echo "Error: payroll.sh not found!"
    exit 1
fi

if [ ! -x "payroll.sh" ]; then
    echo "Error: payroll.sh is not executable. Run: chmod +x payroll.sh"
    exit 1
fi

check() {
    local name="$1"
    local expected="$2"
    local actual="$3"

    if [ "$expected" = "$actual" ]; then
        echo -e "  ${GREEN}✓ PASS${NC} — $name"
        ((PASS++))
    else
        echo -e "  ${RED}✗ FAIL${NC} — $name"
        echo -e "    ${BOLD}Expected:${NC}"
        echo "$expected" | sed 's/^/      /'
        echo -e "    ${BOLD}Got:${NC}"
        echo "$actual" | sed 's/^/      /'
        ((FAIL++))
    fi
}

echo ""
echo -e "${BOLD}=== Part 2: HR Payroll — Verification ===${NC}"
echo ""

echo "[ count-by-dept ] Total employees per department"
EXPECTED=$(printf "Engineering 5\nFinance 4\nHR 4\nMarketing 4\nOperations 4")
ACTUAL=$(./payroll.sh count-by-dept 2>&1)
check "count-by-dept" "$EXPECTED" "$ACTUAL"

echo "[ avg-salary-by-dept ] Average salary per department"
EXPECTED=$(printf "Engineering 104600\nFinance 90250\nHR 70500\nMarketing 76500\nOperations 63000")
ACTUAL=$(./payroll.sh avg-salary-by-dept 2>&1)
check "avg-salary-by-dept" "$EXPECTED" "$ACTUAL"

echo ""
echo -e "  Results: ${GREEN}${PASS} passed${NC}  ${RED}${FAIL} failed${NC}"
echo ""

if [ "$FAIL" -eq 0 ]; then
    echo -e "${YELLOW}  ★ All Part 2 tests passing!${NC}"
    echo ""
fi

exit $FAIL

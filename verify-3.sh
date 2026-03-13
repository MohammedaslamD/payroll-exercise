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
echo -e "${BOLD}=== Part 3: HR Payroll — Verification ===${NC}"
echo ""

echo "[ total-payroll ] Sum of all salaries"
EXPECTED="1724000"
ACTUAL=$(./payroll.sh total-payroll 2>&1)
check "total-payroll" "$EXPECTED" "$ACTUAL"

echo "[ dept-payroll ] Salary subtotal per department"
EXPECTED="Engineering 523000"
ACTUAL=$(./payroll.sh dept-payroll 2>&1 | head -1)
check "dept-payroll" "$EXPECTED" "$ACTUAL"

echo "[ bonus-calc ] Department bonus totals from rates.csv"
EXPECTED=$(printf "Engineering 78450\nFinance 43320\nHR 22560\nMarketing 30600\nOperations 25200")
ACTUAL=$(./payroll.sh bonus-calc 2>&1)
check "bonus-calc" "$EXPECTED" "$ACTUAL"

echo "[ generate-report ] Summary written to payroll-report.txt"
OUTPUT=$(./payroll.sh generate-report 2>&1)
if [ -f payroll-report.txt ]; then
    echo -e "  ${GREEN}✓ PASS${NC} — generate-report"
    ((PASS++))
else
    echo -e "  ${RED}✗ FAIL${NC} — generate-report (payroll-report.txt not found)"
    echo -e "    ${BOLD}Output:${NC} $OUTPUT"
    ((FAIL++))
fi

echo ""
echo -e "  Results: ${GREEN}${PASS} passed${NC}  ${RED}${FAIL} failed${NC}"
echo ""

if [ "$FAIL" -eq 0 ]; then
    echo -e "${YELLOW}  ★ All Part 3 tests passing!${NC}"
    echo ""
fi

exit $FAIL

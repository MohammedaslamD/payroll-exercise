#!/bin/bash

EMPLOYEES="${EMPLOYEES:-employees.csv}"
RATES="${RATES:-rates.csv}"

case "$1" in
    count-by-dept)
        # Output format (one line per dept):
        # Engineering 5
        # Finance 4
        tail -n +2 "$EMPLOYEES" | cut -d',' -f3 | sort | uniq -c | awk '{print $2, $1}' | sort
        ;;

    avg-salary-by-dept)
        # Output format (avg salary per dept, alphabetical):
        # Engineering 104600
        # Finance 90250
        tail -n +2 "$EMPLOYEES" | awk -F',' '{dept[$3]+=$4; count[$3]++} END {for (d in dept) printf "%s %d\n", d, dept[d]/count[d]}' | sort -n | awk '{printf "%s %d\n", $1, int($2)}'
        ;;

    top-earners)
        # Output format (top 5, descending salary):
        # Frank 115000
        # Peggy 110000
        tail -n +2 "$EMPLOYEES" | awk -F',' '{print $2, $4}' | sort -k2 -rn | head -5
        ;;

    find-inactive)
        # Output format (one name per line, alphabetical):
        # Grace
        # Mallory
        tail -n +2 "$EMPLOYEES" | awk -F',' '$6 == "inactive" {print $2}' | sort
        ;;

    missing-fields)
        # Output format: print the full raw CSV row that has an empty field
        tail -n +2 "$EMPLOYEES" | awk -F',' '
            ($1 == "" || $2 == "" || $3 == "" || $4 == "" || $5 == "" || $6 == "") {
                print $0
            }
        '
        ;;

    total-payroll)
        # Output format: single number
        # 1724000
        tail -n +2 "$EMPLOYEES" | awk -F',' '{sum += $4} END {print sum}'
        ;;

    dept-payroll)
        # Output format (one line per dept, alphabetical):
        # Engineering 523000
        # Finance 361000
        tail -n +2 "$EMPLOYEES" | awk -F',' '{dept[$3] += $4} END {for (d in dept) printf "%s %d\n", d, dept[d]}' | sort
        ;;

    bonus-calc)
        # Join employees.csv with rates.csv on department
        # bonus = salary * bonus_rate
        # Output format (dept total bonus, alphabetical):
        # Engineering 78450
        # Finance 43320
        awk -F',' '
            FNR == NR {
                if (NR > 1) {
                    bonus_rate[$1] = $2
                }
                next
            }
            {
                dept = $3
                salary = $4
                if (dept in bonus_rate) {
                    dept_bonus[dept] += salary * bonus_rate[dept]
                }
            }
            END {
                for (d in dept_bonus) {
                    printf "%s %d\n", d, int(dept_bonus[d])
                }
            }
        ' "$RATES" <(tail -n +2 "$EMPLOYEES") | sort
        ;;

    tenure-check)
        # Count employees who joined on or before 2023-03-12
        # Output format: single number
        # 18
        tail -n +2 "$EMPLOYEES" | awk -F',' '
            $5 <= "2023-03-12" {count++}
            END {print count}
        '
        ;;

    generate-report)
        # Write payroll-report.txt with:
        #   - report date
        #   - total employee count (active vs inactive)
        #   - total payroll
        #   - per-department salary breakdown
        {
            echo "=== PAYROLL REPORT ==="
            echo "Report Date: $(date +'%Y-%m-%d %H:%M:%S')"
            echo ""
            
            # Employee counts
            total_employees=$(tail -n +2 "$EMPLOYEES" | wc -l)
            active_count=$(tail -n +2 "$EMPLOYEES" | awk -F',' '$6 == "active" {count++} END {print count+0}')
            inactive_count=$((total_employees - active_count))
            
            echo "Employee Summary:"
            echo "  Total Employees: $total_employees"
            echo "  Active: $active_count"
            echo "  Inactive: $inactive_count"
            echo ""
            
            # Total payroll
            total_payroll=$(tail -n +2 "$EMPLOYEES" | awk -F',' '{sum += $4} END {print sum}')
            echo "Total Payroll: \$$total_payroll"
            echo ""
            
            # Department breakdown
            echo "Department Salary Breakdown:"
            tail -n +2 "$EMPLOYEES" | awk -F',' '{dept[$3] += $4} END {for (d in dept) printf "  %s: $%d\n", d, dept[d]}' | sort
        } > payroll-report.txt
        echo "Report generated: payroll-report.txt"
        ;;

    *)
        echo "Usage: $0 <command>"
        echo "Commands: count-by-dept, avg-salary-by-dept, top-earners, find-inactive, missing-fields,"
        echo "          total-payroll, dept-payroll, bonus-calc, tenure-check, generate-report"
        exit 1
        ;;
esac

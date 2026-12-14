# D1: First Robot Test and Router Console Connection

## Summary

* Learn the 4 sections of a `.robot` file: `Settings`, `Variables`, `Test Cases`, `Keywords`.
* Connect to R1 over Telnet (GNS3 console) and read `show ip interface brief`.

## Testbed

* GNS3, R1 console `localhost:5004`

## Files

| File | What it teaches |
|---|---|
| `day01_first_test.robot` | `Log`, `Set Variable`, `Should Be Equal` (no router) |
| `day01_router_connectivity.robot` | Telnet: `Open Connection`, `Set Prompt`, `Write`, `Read Until Prompt`, `Execute Command`, `Close Connection`, `Should Match Regexp` |

## How to run

```powershell
cd robot_tests
robot --outputdir day01/results day01/day01_first_test.robot
robot --outputdir day01/results day01/day01_router_connectivity.robot
robot --outputdir day01/results --test "INT-001*" day01/day01_router_connectivity.robot
```

Open `day01/results/log.html` to see every keyword step.

## Tests

| ID | Checks |
|---|---|
| INT-001 | Console answers with the `R1#` prompt |
| INT-002 | `Port-channel1` row is `up up` (regex) |
| INT-003 | Same as INT-002, using `Write` + `Read Until Prompt` |
| INT-004 | Output contains `GigabitEthernet` |

## Key concepts learned

* `(?m)^R1#\s*$` is a regex prompt; `(?m)` lets `^` and `$` match each line.
* In Robot, a backslash must be doubled: `\\s` in Robot means `\s` in the regex.
* `[Teardown]` runs even when the test fails, so the connection always closes.

## ⚠️ Gaps to fix (good practice for Day 3)

1. Every test opens its own connection, so the connect code is copied 4 times.
   Use `Suite Setup` once instead.
2. INT-002 sends `show ip interface brief` and then runs it again with `Execute Command`.
   That duplicates work.
3. INT-004 hard-codes `localhost` and `5004` instead of using `${R1_HOST}` / `${R1_PORT}`.
4. INT-002 and INT-003 test the same thing. One test should check one thing.
5. `terminal length 0` is not sent, so long outputs may stop at `--More--`.

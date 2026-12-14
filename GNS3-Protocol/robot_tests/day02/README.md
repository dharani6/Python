# D2: Two Routers, Ping and ARP

## Summary

* Connect to **R1 and R2 at the same time** using connection aliases.
* Validate that R1 and R2 ping each other over Port-channel1 (10.10.10.0/24)
  and learn each other's MAC address (ARP).

## Testbed

* R1 `localhost:5004` (10.10.10.1), R2 `localhost:5005` (10.10.10.2), linked by Port-channel1

## File

`day02_r1_r2_arp_ping.robot`

## How to run

```powershell
cd robot_tests
robot --outputdir day02/results day02/day02_r1_r2_arp_ping.robot
```

## Tests

| ID          | Checks |
|-------------|-------------------------------------------------------------|
| dummy R1/R2 | The command runs and the output contains `Interface`        |
| TC001       | R1 pings R2 at 100%, and R2's ARP entry is not `Incomplete` |
| TC002       | Same check, from R2 to R1                                   |

## Key concepts learned

* `Suite Setup` / `Suite Teardown` connect once for all tests and close at the end.
* `alias=R1` with `Switch Connection R1` lets one suite talk to many devices.
* A `FOR` loop with 3 values per round (alias, port, prompt).
* Your own keyword `Execute Router Command` with `[Arguments]` and `RETURN`.
* `terminal length 0` stops the `--More--` paging.
* `Read` before `Write` clears old text left in the console.

## ⚠️ Gaps to fix (good practice for Day 3)

1. `Connect To Routers` lives inside this file, so Day 3 would have to copy it.
   Move it to `robot_tests/resources/common.resource`.
2. The ping test expects exactly 100%. The first ping often loses 1 packet
   while ARP resolves, so the test can be flaky.
3. `Sleep 2s` is a fixed wait. A smarter wait reads until the prompt appears.
4. `${R1_HOST}` and `${R2_HOST}` are defined but not used (`localhost` is hard-coded).
5. "dummy test" names are not real test IDs. Use IDs like `D2-01`.

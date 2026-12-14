# D3: Multi-Link IP Addressing and Port-Channels

## Summary

* Give every R1-R2 link its **own subnet** and prove each one works (ping).
* Build a **4-port port-channel (Po2)** and test it one case at a time.
* Negative test: R1 **cannot** reach R2's loopback yet, because there is no routing
  protocol. That is why OSPF comes next.

## Testbed

* GNS3, 2 x Cisco c7200 (IOS 15.2), direct cables, no switch
* R1 console `localhost:5004`, R2 console `localhost:5005`

---

## D3.0 Discovery results (real output, 13-Dec-2026)

| # | Fact                                         | Evidence (command)                          |
|---|----------------------------------------------|---------------------------------------------|
| 1 | Po1 IP: R1 = 10.10.10.1/24, R2 = .2/24, up/up| `show ip interfacebrief`                   |
| 2 | R1 Po1 members = Gi1/0 + Gi2/0               | `show running-config interface Gi1/0, Gi20` |
| 3 | R2 Po1 members = Gi1/0 only (BUG-01, fixed)  | `show running-config interface Gi2/0`       |
| 4 | R2 Po1: 1 member before fix, 2 after         | `show interfaces port-channel1`             |
| 5 | Ethernet4/0 - 4/7 are admin down, no IP      | `show ip interface brief`                   |
| 6 | `show etherchannel summary` is not supported | `% Invalid input detected`                  |
| 7 | Only connected routes (C / L) exist          | `show ip route`                             |

### 🐞 Bug found by discovery: BUG-01 (see `../bug.md`)

R2 Gi2/0 was missing `channel-group 1`. It is now fixed. D3-04 will re-create it on purpose
to prove the test catches it.

### ❓ Still open

* Which channel modes does this IOS support? In config mode, on R1:
  `interface Ethernet4/0` then `channel-group 2 mode ?`. Paste the output.

---

## Topology

```text
   R1                                                 R2
 (Lo0 1.1.1.1)                                    (Lo0 2.2.2.2)

 Gi1/0 + Gi2/0  ===== Po1  10.10.10.0/24  =====  Gi1/0 + Gi2/0
 Et4/0 - Et4/3  ===== Po2  10.20.20.0/30  =====  Et4/0 - Et4/3   (4 ports, NEW)
 Et4/4          ----- 10.44.0.0/30 ---------- Et4/4  (OSPF later)
 Et4/5          ----- 10.45.0.0/30 ---------- Et4/5  (IS-IS later)
 Et4/6          ----- 10.46.0.0/30 ---------- Et4/6  (BGP later)
 Et4/7          ----- 10.47.0.0/30 ---------- Et4/7  (spare, failure tests)
```

### Address table (R1 = .1, R2 = .2)

| Link      | Members        | Subnet         | R1 IP       | R2 IP       | Use        |
|-----------|----------------|----------------|-------------|-------------|------------|
| Po1       | Gi1/0, Gi2/0   | 10.10.10.0/24  | 10.10.10.1  | 10.10.10.2  | exists     |
| Po2       | Et4/0 - Et4/3  | 10.20.20.0/30  | 10.20.20.1  | 10.20.20.2  | 4-port PC  |
| Et4/4     | -              | 10.44.0.0/30   | 10.44.0.1   | 10.44.0.2   | OSPF       |
| Et4/5     | -              | 10.45.0.0/30   | 10.45.0.1   | 10.45.0.2   | IS-IS      |
| Et4/6     | -              | 10.46.0.0/30   | 10.46.0.1   | 10.46.0.2   | BGP        |
| Et4/7     | -              | 10.47.0.0/30   | 10.47.0.1   | 10.47.0.2   | spare      |
| Loopback0 | -              | /32            | 1.1.1.1     | 2.2.2.2     | router-id  |

---

## Configuration (R1 shown; on R2 use .2 and 2.2.2.2)

First time: type it by hand. Later the automation pushes it.

```text
interface Loopback0
 ip address 1.1.1.1 255.255.255.255
!
interface Ethernet4/4
 ip address 10.44.0.1 255.255.255.252
 no shutdown
!   ... same for Et4/5, Et4/6, Et4/7
!
interface Port-channel2
 ip address 10.20.20.1 255.255.255.252
!
interface range Ethernet4/0 - 3
 channel-group 2
 no shutdown
```

---

## Test cases (we do them one by one)

| ID     | Test                            | Command                           | Pass when                                  |
|--------|---------------------------------|-----------------------------------|--------------------------------------------|
| D3-01  | Interface IP and up/up          | `show ip interface brief`         | correct IP, `up up`                         |
| D3-02  | Ping on every link              | `ping <peer ip>`                  | `Success rate is 100 percent`               |
| D3-03  | Po2 has 4 active members        | `show interfaces port-channel2`   | `No. of active members in this channel: 4` |
| D3-04  | Po1 members match on R1 and R2  | `show running-config interface …` | same `channel-group` on both sides         |
| D3-05  | No route to peer loopback       | `ping 2.2.2.2`                    | ping **fails** (negative test)              |
| D3-06  | 1 Po2 member down               | `shutdown` R2 Et4/0               | Po2 up, 3 members, ping OK                 |
| D3-07  | 3 Po2 members down              | `shutdown` R2 Et4/0 - Et4/2       | Po2 up, 1 member                           |
| D3-08  | All Po2 members down            | `shutdown` R2 Et4/0 - Et4/3       | Po2 down, ping fails                       |
| D3-09  | Wrong IP on one side            | R2 Et4/4 = 10.44.1.2              | D3-01 / D3-02 fail with a clear message    |

## Cleanup

* Remove today's config. **Never touch Po1** (except the bug fix, if you decide to).
* `show ip interface brief` must match the D3.0 sample again.

## Files you build

```text
robot_tests/resources/common.resource   # shared keywords: connect, run command, close
robot_tests/day03/samples/              # saved real outputs (test data)
robot_tests/day03/EXERCISES.md          # 5 Python warm-ups
robot_tests/day03/day03_links.robot     # D3-01 ...
```

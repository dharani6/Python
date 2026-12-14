# Bug Log

| ID     | Title                                        | Found      | Status | Test to catch it |
|--------|----------------------------------------------|------------|--------|------------------|
| BUG-01 | R2 Gi2/0 missing from Po1 (member mismatch)  | 13-Dec-2026 | Fixed  | D3-04 (to build) |

---

## BUG-01: R2 GigabitEthernet2/0 not in Port-channel1

**Severity:** Medium. Po1 still worked, but with half the bandwidth and no redundancy.

**Found by:** manual discovery (D3.0), before any automation existed.

### Expected

Both routers have Gi1/0 and Gi2/0 in Po1, so Po1 has 2 active members on each side.

### Actual (before fix)

| Router | Gi1/0              | Gi2/0              | Po1 active members |
|--------|--------------------|--------------------|--------------------|
| R1     | `channel-group 1`  | `channel-group 1`  | 2 (from config)    |
| R2     | `channel-group 1`  | **missing**        | **1**              |

Evidence (R2, before):

```text
R2#show running-config interface GigabitEthernet2/0
interface GigabitEthernet2/0
 no ip address
 negotiation auto
end

R2#show interfaces port-channel1
    No. of active members in this channel: 1
        Member 0 : GigabitEthernet1/0 , Full-duplex, 1000Mb/s
```

### Why the ping still worked

Po1 stayed up because 1 member was enough, so a ping-only test would **not** catch this.
Lesson: "it pings" does not mean "it is configured correctly".

### Possible cause

A missed config line, or a lost config in the GNS3 / Dynamips simulator
(for example, a config not saved with `write memory` before a reload). Not confirmed.

### Fix (applied on R2)

```text
interface GigabitEthernet2/0
 channel-group 1
```

Evidence (R2, after):

```text
R2#show interfaces port-channel1
  MTU 1500 bytes, BW 2000000 Kbit/sec, DLY 10 usec,
    No. of active members in this channel: 2
        Member 0 : GigabitEthernet1/0 , Full-duplex, 1000Mb/s
        Member 1 : GigabitEthernet2/0 , Full-duplex, 1000Mb/s
```

Note: BW changed from 1000000 to 2000000 Kbit/sec, which is a second proof that both members are in.

### To prove D3-04 catches it (when the test is ready)

1. On R2: `interface GigabitEthernet2/0` then `no channel-group 1`  (re-create the bug)
2. Run D3-04. It must **FAIL** with a clear message.
3. On R2: `channel-group 1` (fix it again)
4. Run D3-04. It must **PASS**.

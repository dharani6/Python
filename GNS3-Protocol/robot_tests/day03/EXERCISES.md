# D3 Python Exercises (do them yourself, then show me)

Rules:

* Put all 5 functions in **`robot_tests/day03/d3_helpers.py`**. No router connection.
* Test each one by pasting the sample text into the file and printing the result.
* Later these become Robot keywords (`Library  d3_helpers.py`).
* Don't use AI to write them. Ask me for **hints**.

---

## Ex 1: Read one interface row

```python
def get_interface_status(output, interface):
    ...
```

* Input: `show ip interface brief` text, and `"Port-channel1"`
* Return: `{"ip": "10.10.10.1", "status": "up", "protocol": "up"}`
* Return `None` if the interface is not found.
* Trap: `administratively down` is **two** words. Test it with `Ethernet4/0`.
* Learn: `splitlines()`, `split()`, `for`, `if`, list index `[-1]`

## Ex 2: Ping success rate

```python
def get_ping_success_rate(output):
    ...
```

* Input: the text of an IOS `ping` command
* Return: an `int`, e.g. `100`. Return `None` if the line is not there.
* Learn: `"text" in line`, `int()`

## Ex 3: Count port-channel members

```python
def get_active_member_count(output):
    ...
```

* Input: `show interfaces port-channel1` (use your R2 sample)
* Return: `1` (from `No. of active members in this channel: 1`)
* Bonus: return a list of member names: `["GigabitEthernet1/0"]`
* Learn: `split(":")`, `strip()`

## Ex 4: Find the channel-group of an interface

```python
def get_channel_group(running_config):
    ...
```

* Input: `show running-config interface GigabitEthernet2/0`
* Return: `1` for R1, `None` for R2 (that's the bug you found!)
* Then: `members_match(r1_text, r2_text)` returns `True` or `False`
* Learn: `startswith()`, returning `None`

## Ex 5: Build the config commands for one link

**Goal:** instead of typing config by hand on R1 and R2, Python *creates* the
commands. Later Robot sends them to the router.

```python
def build_interface_config(interface, subnet, router):
    ...
```

### Inputs (3 strings)

| Input       | Meaning                       | Example          |
|-------------|-------------------------------|------------------|
| `interface` | which port to configure       | `"Ethernet4/4"`  |
| `subnet`    | the network of this link      | `"10.44.0.0/30"` |
| `router`    | which side of the link        | `"R1"` or `"R2"` |

### Output: a list of 3 strings (the CLI lines)

Example 1: `build_interface_config("Ethernet4/4", "10.44.0.0/30", "R1")`

```python
["interface Ethernet4/4",
 " ip address 10.44.0.1 255.255.255.252",
 " no shutdown"]
```

Example 2: `build_interface_config("Ethernet4/4", "10.44.0.0/30", "R2")`

```python
["interface Ethernet4/4",
 " ip address 10.44.0.2 255.255.255.252",
 " no shutdown"]
```

The only difference is the IP: **R1 gets the 1st usable IP, R2 gets the 2nd.**

### Steps (in words)

1. From `"10.44.0.0/30"`, find the usable IPs → `10.44.0.1`, `10.44.0.2`
2. From `"10.44.0.0/30"`, find the mask → `255.255.255.252`
3. Pick the IP: R1 → first one, R2 → second one
4. Build the 3 strings with f-strings and return the list

### Explore first (type in the `python` prompt, look at what prints)

```python
import ipaddress
net = ipaddress.ip_network("10.44.0.0/30")
list(net.hosts())
net.netmask
str(net.netmask)
```

### Edge cases to handle

* `router` is not `"R1"` or `"R2"` → `raise ValueError("Unknown router: ...")`
* Bad subnet like `"10.44.0.1/30"` (host bits set) → see what `ip_network` does, and decide.

Learn: `import ipaddress`, `ip_network()`, `.hosts()`, `.netmask`, `str()`, f-strings, `raise`

---

## When done

Run `python d3_helpers.py`. Each print must show the expected result.
Then tell me, for each exercise: **which Robot test (D3-01 … D3-09) will use it?**

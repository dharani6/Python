# robot_tests: GNS3 Router Automation with Robot Framework

## Lab

| Router | Console          | Po1 IP     |
|--------|------------------|------------|
| R1     | `localhost:5004` | 10.10.10.1 |
| R2     | `localhost:5005` | 10.10.10.2 |

GNS3 must be running with both routers started before any test.

## Setup (once)

```powershell
cd C:\Python_Learning\GNS3-Protocol\robot_tests
python -m pip install -r requirements.txt
```

## How to run

Always run from the `robot_tests` folder and always use `--outputdir`,
so log files don't end up in random folders.

```powershell
# one suite
robot --outputdir day02/results day02/day02_r1_r2_arp_ping.robot

# one test only (wildcards are allowed)
robot --outputdir day01/results --test "INT-001*" day01/day01_router_connectivity.robot

# by tag
robot --outputdir results --include smoke .

# more detail on the console
robot --outputdir results --loglevel DEBUG lacp.robot

# only re-run the tests that failed last time
robot --outputdir results --rerunfailed results/output.xml lacp.robot

# check syntax without touching routers
robot --dryrun day03/
```

After a run, open `<outputdir>/log.html` (every step) or `report.html` (summary).

---

## What is done so far

| Day / File                        | Style                      | What it does                              | Notes                    |
|-----------------------------------|----------------------------|-------------------------------------------|--------------------------|
| `day01/`                          | Robot + Telnet library     | First test, R1 console, show ip int brief | see `day01/README.md`    |
| `day02/`                          | Robot + Telnet, 2 routers  | R1 ↔ R2 ping + ARP over Po1               | see `day02/README.md`    |
| `day03/`                          | in progress                | Multi-link IPs, 4-port Po2                | see `day03/README.md`    |
| `connection_check_telnet.robot`   | Robot + Telnet             | Console check R1 / R2                     | early practice           |
| `portchannel_tests.robot`         | Robot + Telnet             | Po1 check on R2                           | early practice           |
| `connectivity.robot`              | Robot + Python library     | Connect check via Netmiko                 | uses RouterConnectionLib |
| `lacp.robot`                      | Robot + Python library     | Po1 up, ping, ARP on both routers         | AI-assisted, to rebuild  |
| `show.robot` + `show_command.py`  | Robot + Python library     | show version                              | ⚠️ see gaps              |
| `RouterConnectionLibrary.py`      | Python                     | Opens / closes Netmiko connections        | shared                   |
| `LacpLibrary.py`                  | Python                     | Po1 / ping / ARP checks                   |                          |
| `generate_markdown_report.py`     | Python                     | Turns output.xml into results/README.md   |                          |
| `Learned_know_keywords.txt`       | notes                      | Template for keyword notes                | move to ../docs          |

## Two styles used (know this for interviews)

1. **Pure Robot + Telnet library** (Day 1-2): easy to start, but the connection
   code gets copied into every file.
2. **Robot + your own Python library** (lacp.robot): Python does the work and
   Robot reads like plain English. This scales better.

Day 3 goal: move shared keywords into `resources/common.resource` (step 1),
then into Python keywords (step 2).

## Known gaps

* `show_command.py` holds class `ShowCommandLibrary`. Robot expects the class name
  to match the file name (`show_command`), so its keywords may not load.
  Check with `robot --dryrun show.robot`.
* Connection logic is repeated in day01, day02, connection_check and portchannel_tests.
* BUG-01: R2 Gi2/0 was missing `channel-group 1`. Now fixed; see `bug.md`.

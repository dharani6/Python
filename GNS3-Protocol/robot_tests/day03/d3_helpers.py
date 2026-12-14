
from pathlib import Path
import ipaddress

SAMPLE_DIR = Path(__file__).parent / "sample"

def get_interface_status(output, interface):
    interface_dict = {}
    for port in output.splitlines():
        cols = port.split()
        if not cols:
            continue
        if interface == port.split()[0]:
                port_lst = port.split()
                interface_dict["ip"] = port_lst[1]
                interface_dict["status"] = port_lst[-2] 
                interface_dict["protocol"] = port_lst[-1]
        except Exception as Error:
            print(f"Exception as {Error}")

        if interface_dict.items() == {}:
           return None
    return interface_dict





def get_ping_success_rate(output):
    ping_result = []
    for line in output.splitlines():
        if "Success rate" in line:
            ping_result = line.split()
            if (int(ping_result[3])) >= 80:
                return int(ping_result[3])
            else:
                return int(ping_result[3])


def get_active_member_count(output):
    no_of_active_links = 0
    port_members = []
    for line in output.splitlines():
        if "No. of active members in this channel:" in line:
             no_of_active_links = int(line.split(":")[-1])
        if "member" in line.lower().split():
            port_members.append(line.split()[3])
    return no_of_active_links, port_members
            

def get_channel_group(running_config):
    po_channel = 0
    try:
        for line in running_config.splitlines():
            if "channel-group" in line:
                po_channel = int(line.split()[-1])
    except Exception as error:
            print(error)
    return po_channel

def read_sample(file_name):
    """Return the text of one file from the sample folder."""
    path = SAMPLE_DIR / file_name
    with open(path, "r", encoding="utf-8") as f:
        return f.read()


def build_interface_config(interface, subnet, router):
    result = []
    net = ipaddress.ip_network(subnet)
    try:
        if router == "R2":
            lst_ip = list(net.hosts())[1]
        elif router == "R1":
            lst_ip = list(net.hosts())[0]
        else:
            print("lst_ip is not in the know Router R1 or R2")

        net_mask = str(net.netmask)
        result.extend([("interface " + str(interface)), " ip address "+str(lst_ip) + " " + net_mask, "no shutdown"])
    except Exception as Error:
        print(f"Exception as {Error}")
        return None

    return result
if __name__ == "__main__":

    ping_text = read_sample("ping.txt")

    rate = get_ping_success_rate(ping_text)
    print("ping rate:", rate)

    assert rate == 100, f"expected 100 got {rate}"


    interf_status = read_sample("show_ip_int_brief.txt")

    result = get_interface_status(interf_status,"Port-channel1")
    print("result", result)

    assert result == {"ip": "10.10.10.2", "status": "up", "protocol": "up"}

    active_member = read_sample("show_int_po1.txt")

    
    memebr = get_active_member_count(active_member)
    print(memebr)

    assert memebr == (2, ['GigabitEthernet1/0', 'GigabitEthernet2/0'])
    
    group = read_sample("show_run_int_gi2_0.txt")

    group_1 = get_channel_group(group)
    print(group_1)
    
    ip_add = build_interface_config("Ethernet4/0","10.44.0.0/30", "R2")
    print(ip_add)
    assert ip_add == ['interface Ethernet4/0', ' ip address 10.44.0.2 255.255.255.252', 'no shutdown']
    ip_add_R1 = build_interface_config("Ethernet4/0","10.44.0.0/30", "R1")
    print(ip_add_R1)
    assert ip_add_R1 == ['interface Ethernet4/0', ' ip address 10.44.0.1 255.255.255.252', 'no shutdown']
    ip_add_R3 = build_interface_config("Ethernet4/0","10.44.0.0/30", "R3")
    print(ip_add_R3)
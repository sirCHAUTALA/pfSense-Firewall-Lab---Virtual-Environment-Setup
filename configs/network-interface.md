# Network Interface Configuration

## Interface Overview

pfSense requires at least two network interfaces for basic firewall operation:
- **WAN (Wide Area Network)**: External/Internet-facing interface
- **LAN (Local Area Network)**: Internal network interface

---

## Interface Assignments

### Physical to Logical Mapping

```
┌──────────────┬─────────────┬──────────────┬──────────────────┐
│ VirtualBox   │ FreeBSD     │ pfSense      │ Purpose          │
│ Adapter      │ Device      │ Assignment   │                  │
├──────────────┼─────────────┼──────────────┼──────────────────┤
│ Adapter 1    │ em0         │ WAN (wan)    │ Internet access  │
│ Adapter 2    │ em1         │ LAN (lan)    │ Internal network │
└──────────────┴─────────────┴──────────────┴──────────────────┘
```

### Console Display

```
WAN (wan) -> em0 -> v4/DHCP4: 10.0.2.15/24
                 -> v6/DHCP6: fd17:625c:f037::a00:27ff:fe9b:5277264

LAN (lan) -> em1 -> v4: 192.168.1.1/24
```

---

## WAN Interface (em0)

### Configuration Details

```yaml
Interface Name: WAN
pfSense Assignment: wan
Physical Device: em0
VirtualBox Adapter: Adapter 1 (NAT)
Connection Type: NAT
MAC Address: 08:00:27:9B:52:77

IPv4 Configuration:
  Type: DHCP
  Address: 10.0.2.15
  Subnet Mask: 255.255.255.0 (/24)
  Gateway: 10.0.2.2
  
IPv6 Configuration:
  Type: DHCP6
  Address: fd17:625c:f037::a00:27ff:fe9b:5277264
  
MTU: 1500
MSS: Auto

Status: Up
Speed: 1000baseT <full-duplex>
```

### NAT Network Details

```yaml
Network: 10.0.2.0/24
Gateway: 10.0.2.2
DHCP Server: 10.0.2.2
DNS Servers: Provided by host
IP Range: 10.0.2.15 - 10.0.2.254
```

### WAN Interface Settings (Web UI)

**Path:** Interfaces → WAN

```yaml
General Configuration:
  Enable: ✓
  Description: WAN
  
IPv4 Configuration Type: DHCP

DHCP Client Configuration:
  Options:
    - Hostname: [blank]
    - Alias IPv4 address: [none]
    - Reject leases from: [none]
  
  DHCP VLAN Priority:
    - 802.1p: Be (Best Effort)
  
  Protocol Timing:
    - Timeout: 60 seconds
    - Retry: 3600 seconds
  
  Option Modifiers:
    - Send options: [none]
    - Request options: [default]

Reserved Networks:
  - Block private networks: ✓
  - Block bogon networks: ✓

MAC Address:
  - MAC Address: [auto]
  - Advanced options: [default]
```

### WAN Security Settings

**Firewall Rules:**
```
Default Rule: Block all inbound
Action: Deny
Protocol: Any
Source: Any
Destination: Any
State: Stateful (return traffic allowed)
```

**Why block inbound?**
- Prevents unauthorized access from internet
- Protects internal network
- Allows outbound-initiated connections
- Standard security practice

---

## LAN Interface (em1)

### Configuration Details

```yaml
Interface Name: LAN
pfSense Assignment: lan
Physical Device: em1
VirtualBox Adapter: Adapter 2 (Internal Network)
Connection Type: Internal Network (intnet)
MAC Address: 08:00:27:E9:5B:45

IPv4 Configuration:
  Type: Static
  Address: 192.168.1.1
  Subnet Mask: 255.255.255.0 (/24)
  Gateway: None (this is the gateway)
  
IPv6 Configuration:
  Type: None (disabled)
  
MTU: 1500
MSS: Auto

Status: Up
Speed: 1000baseT <full-duplex>
```

### LAN Network Details

```yaml
Network: 192.168.1.0/24
Gateway: 192.168.1.1 (pfSense LAN interface)
Network Address: 192.168.1.0
Broadcast Address: 192.168.1.255
Usable IP Range: 192.168.1.1 - 192.168.1.254
Total Hosts: 254
```

### LAN Interface Settings (Web UI)

**Path:** Interfaces → LAN

```yaml
General Configuration:
  Enable: ✓
  Description: LAN
  
IPv4 Configuration Type: Static IPv4

Static IPv4 Configuration:
  IPv4 Address: 192.168.1.1 / 24
  IPv4 Upstream gateway: None

Reserved Networks:
  - Block private networks: ✗ (disabled)
  - Block bogon networks: ✗ (disabled)

MAC Address:
  - MAC Address: [auto]
```

### LAN Firewall Rules

**Default Rules:**
```
Rule 1: Anti-Lockout Rule
  Action: Pass
  Interface: LAN
  Protocol: Any
  Source: LAN net
  Destination: LAN address
  Port: 443 (HTTPS), 22 (SSH)
  Description: Allow access to web interface

Rule 2: Default Allow LAN to Any
  Action: Pass
  Interface: LAN
  Protocol: Any
  Source: LAN net
  Destination: Any
  Description: Allow all outbound traffic
```

---

## DHCP Server Configuration

### LAN DHCP Server

**Path:** Services → DHCP Server → LAN

```yaml
General Options:
  Enable: ✓
  Deny unknown clients: ✗
  Ignore client identifiers: ✗
  Ignore denied clients: ✗

Range:
  From: 192.168.1.100
  To: 192.168.1.200
  Total Addresses: 101

Servers:
  DNS Servers:
    - Primary: 192.168.1.1 (pfSense)
    - Secondary: [inherit from WAN or manual]
  
  Gateway: 192.168.1.1
  Domain Name: home.arpa
  
  Time Servers: [none]
  WINS Servers: [none]

Other Options:
  Default Lease Time: 7200 seconds (2 hours)
  Maximum Lease Time: 86400 seconds (24 hours)
  
  Boot Options:
    - Enable network booting: ✗
  
  Additional Options: [none]
```

### DHCP Static Mappings

Reserve specific IPs for important devices:

```yaml
# Example static mapping
Device: Ubuntu Server
MAC Address: 08:00:27:AB:CD:EF
IP Address: 192.168.1.50
Hostname: ubuntu-server
Description: Ubuntu server VM
```

**Path:** Services → DHCP Server → LAN → DHCP Static Mappings

---

## IP Address Allocation Plan

### Recommended IP Scheme

```
192.168.1.0/24 Network Layout:
├── 192.168.1.1          pfSense LAN Gateway
├── 192.168.1.2-50       Reserved for static servers
├── 192.168.1.51-99      Reserved for network devices
├── 192.168.1.100-200    DHCP Pool (101 addresses)
├── 192.168.1.201-230    Reserved for printers/IoT
└── 192.168.1.231-254    Reserved for testing
```

### Specific Assignments

```yaml
Network Infrastructure:
  192.168.1.1:    pfSense firewall/gateway
  192.168.1.2:    DNS server (if separate)
  192.168.1.3:    RADIUS server (if used)
  192.168.1.4-10: Reserved for future network services

Servers:
  192.168.1.11-20:  Linux servers
  192.168.1.21-30:  Windows servers
  192.168.1.31-40:  Database servers
  192.168.1.41-50:  Web servers

Network Devices:
  192.168.1.51-60:  Switches
  192.168.1.61-70:  Access points
  192.168.1.71-80:  Security cameras
  192.168.1.81-99:  Other network equipment

DHCP Pool:
  192.168.1.100-200: Workstations and laptops

Printers/IoT:
  192.168.1.201-220: Printers
  192.168.1.221-230: IoT devices

Testing:
  192.168.1.231-254: Lab/testing devices
```

---

## Interface Status and Monitoring

### Check Interface Status

**Console Option 2:**
```
Enter an option: 2
Available interfaces:
1 - WAN (em0)
2 - LAN (em1)
Enter the number of the interface to configure: 1

WAN Configuration:
  IPv4: DHCP
  Current IP: 10.0.2.15/24
  Gateway: 10.0.2.2
  Status: up
```

**Shell Commands:**
```bash
# View interface details
ifconfig em0
ifconfig em1

# View all interfaces
ifconfig -a

# Show interface statistics
netstat -i

# Show routing table
netstat -rn

# Real-time traffic monitoring
systat -ifstat
```

### Web UI Monitoring

**Path:** Status → Interfaces

Shows for each interface:
- Status (up/down)
- IP address
- Subnet mask
- Gateway
- MAC address
- Media type and speed
- Packets in/out
- Errors
- Collisions

---

## Adding Additional Interfaces

### Optional Third Interface (DMZ)

For more advanced configurations:

```yaml
VirtualBox Adapter 3:
  Type: Internal Network
  Name: dmz-net
  
pfSense Assignment:
  Interface: OPT1 (renamed to DMZ)
  Device: em2
  IP: 192.168.2.1/24
  
Purpose:
  - Isolated network for public-facing servers
  - Separate from internal LAN
  - Different firewall rules
```

### How to Add Interface

1. **Add Network Adapter in VirtualBox:**
   ```
   Settings → Network → Adapter 3
   └── Enable Network Adapter: ✓
   └── Attached to: Internal Network
   └── Name: dmz-net
   ```

2. **Assign Interface in pfSense:**
   ```
   Console: Option 1 (Assign Interfaces)
   └── Assign em2 to OPT1
   
   Web UI: Interfaces → Assignments
   └── Add em2 as OPT1
   └── Rename to DMZ
   ```

3. **Configure Interface:**
   ```
   Interfaces → OPT1 (DMZ)
   └── Enable interface: ✓
   └── IPv4 Configuration: Static
   └── IPv4 Address: 192.168.2.1 / 24
   └── Description: DMZ
   ```

---

## Troubleshooting Interface Issues

### Interface Down

**Symptoms:**
```
Status: no carrier
Speed: no carrier
```

**Solutions:**
1. Check VirtualBox "Cable Connected"
2. Verify adapter type compatibility
3. Restart network: Option 11
4. Check physical layer (VirtualBox settings)

### No IP Address on WAN

**Check DHCP Client:**
```bash
# Release and renew
dhclient -r em0
dhclient em0

# Check DHCP status
cat /var/db/dhclient.leases.em0
```

### Interface Assignment Mismatch

**Symptoms:**
- WAN and LAN swapped
- Wrong IPs on interfaces

**Fix from Console:**
```
Option 1: Assign Interfaces

Do VLANs need to be set up? n

Enter WAN interface name: em0
Enter LAN interface name: em1
Enter Optional interface name: [Enter]

Confirm? y
```

---

## Network Performance

### Check Link Speed

```bash
# View interface speed
ifconfig em0 | grep media
# Expected: media: Ethernet autoselect (1000baseT <full-duplex>)

# View interface statistics
netstat -I em0 -w 1
```

### Monitor Traffic

```bash
# Real-time traffic per interface
systat -ifstat

# Packet count
netstat -i

# Active connections
sockstat -4
```

---

## Security Best Practices

### Interface Hardening

1. **WAN Interface:**
   - Block private networks: ✓
   - Block bogon networks: ✓
   - No inbound rules (except necessary services)
   - Rate limiting on inbound

2. **LAN Interface:**
   - Restrict management access to specific IPs
   - Implement port-based VLANs if needed
   - Monitor for unusual traffic
   - Regular firewall rule review

### MAC Address Spoofing Prevention

```yaml
Firewall → Advanced → Networking
└── MAC Address Spoofing:
    └── Check for duplicate MAC addresses: ✓
```

---

**Configuration Version:** 1.0  
**Last Updated:** February 13, 2026  
**pfSense Version:** 2.8.1-RELEASE
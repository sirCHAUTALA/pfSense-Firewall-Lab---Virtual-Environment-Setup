# pfSense Troubleshooting Guide

## Table of Contents
1. [Installation Issues](#installation-issues)
2. [Network Connectivity Issues](#network-connectivity-issues)
3. [Web Interface Issues](#web-interface-issues)
4. [VirtualBox Issues](#virtualbox-issues)
5. [Performance Issues](#performance-issues)
6. [Common Error Messages](#common-error-messages)
7. [Diagnostic Tools](#diagnostic-tools)

---

## Installation Issues

### Issue: Installation ISO Won't Boot

**Symptoms:**
- VM shows black screen
- "Operating system not found" error
- Boot loop

**Solutions:**

1. **Verify ISO Attachment:**
   ```
   Settings → Storage → Controller: IDE
   └── Ensure ISO is attached to optical drive
   └── Check "Live CD/DVD" option
   ```

2. **Check Boot Order:**
   ```
   Settings → System → Motherboard → Boot Order
   ├── 1. Optical ✓
   ├── 2. Hard Disk ✓
   └── 3. Floppy ✗
   ```

3. **Re-download ISO:**
   - Original file may be corrupted
   - Verify SHA256 checksum
   - Download from official source only

4. **Try Different Virtual Drive:**
   - Change IDE to SATA
   - Or change SATA to IDE

---

### Issue: Installation Hangs at "Loading Kernel"

**Symptoms:**
- Installation freezes during boot
- Last message: "Loading kernel..."

**Solutions:**

1. **Increase VM Resources:**
   ```
   Memory: Increase to 4096 MB
   CPU: Increase to 4 cores
   ```

2. **Disable Hardware Features:**
   ```
   Settings → System → Acceleration
   └── Disable Nested Paging (temporarily)
   ```

3. **Check Host Resources:**
   - Close other running VMs
   - Free up RAM on host system
   - Ensure sufficient disk space

---

### Issue: "No Suitable Disk Found" Error

**Symptoms:**
- Installer can't find hard disk
- No installation destination available

**Solutions:**

1. **Verify Virtual Disk:**
   ```
   Settings → Storage
   └── Ensure virtual disk is attached
   └── Check disk size (minimum 8 GB)
   ```

2. **Change Storage Controller:**
   ```
   Try changing from:
   - IDE to SATA
   - SATA to IDE
   - Add AHCI controller
   ```

3. **Recreate Virtual Disk:**
   - Delete existing disk
   - Create new VDI disk
   - Ensure "Dynamically allocated"

---

## Network Connectivity Issues

### Issue: WAN Interface Has No IP Address

**Symptoms:**
```
WAN (wan) -> em0 -> v4: (none)
```

**Solutions:**

1. **Check VirtualBox Network Settings:**
   ```
   Settings → Network → Adapter 1
   ├── Attached to: NAT ✓
   ├── Cable Connected: ✓
   └── Adapter Type: Intel PRO/1000 MT Desktop
   ```

2. **Restart Network from Console:**
   ```
   Option 2: Set interface(s) IP address
   └── Select WAN interface (1)
       └── Configure IPv4 address via DHCP: Yes
       └── Configure IPv6 address via DHCP6: No
   ```

3. **Check DHCP Client:**
   ```
   Option 8: Shell
   # dhclient -r em0    # Release IP
   # dhclient em0       # Request new IP
   ```

4. **Verify NAT Network:**
   ```
   File → Preferences → Network
   └── Ensure NAT Network exists
   └── Check DHCP is enabled
   ```

---

### Issue: LAN Clients Can't Get DHCP Address

**Symptoms:**
- Client VM shows no IP or APIPA (169.254.x.x)
- Cannot reach 192.168.1.1

**Solutions:**

1. **Verify Internal Network Name:**
   ```
   pfSense VM:
   Settings → Network → Adapter 2
   └── Name: intnet ✓

   Client VM:
   Settings → Network → Adapter 1
   └── Name: intnet ✓  (must match!)
   ```

2. **Check DHCP Server Status:**
   ```
   Firewall → Services → DHCP Server
   ├── Enable: ✓
   ├── Range: 192.168.1.100 - 192.168.1.200
   └── Gateway: 192.168.1.1
   ```

3. **Restart DHCP Service:**
   ```
   Status → Services
   └── Find dhcpd
       └── Click restart icon
   ```

4. **Manual IP Test (Client VM):**
   ```bash
   # Linux
   sudo ip addr add 192.168.1.50/24 dev eth0
   sudo ip route add default via 192.168.1.1

   # Windows
   netsh interface ip set address "Ethernet" static 192.168.1.50 255.255.255.0 192.168.1.1
   ```

---

### Issue: Can Reach LAN Gateway But No Internet

**Symptoms:**
- Can ping 192.168.1.1 ✓
- Can't ping 8.8.8.8 ✗
- Can't resolve domain names

**Solutions:**

1. **Check NAT/Firewall Rules:**
   ```
   Firewall → Rules → LAN
   └── Ensure "Default allow LAN to any" rule exists
   ```

2. **Verify WAN Gateway:**
   ```
   System → Routing → Gateways
   └── WAN_DHCP should show online
   ```

3. **Test from pfSense:**
   ```
   Option 8: Shell
   # ping 8.8.8.8         # Test connectivity
   # host google.com      # Test DNS
   ```

4. **Check DNS Settings:**
   ```
   System → General Setup
   └── DNS Servers should be populated
       (from DHCP or manually configured)
   ```

5. **Restart pfSense:**
   ```
   Option 5: Reboot system
   ```

---

## Web Interface Issues

### Issue: Cannot Access Web Interface (https://192.168.1.1)

**Symptoms:**
- Connection timeout
- "Unable to connect" error
- Page doesn't load

**Solutions:**

1. **Verify Client Network Configuration:**
   ```bash
   # Check IP address
   ip addr show        # Linux
   ipconfig           # Windows

   # Should show 192.168.1.x address
   ```

2. **Test Connectivity:**
   ```bash
   ping 192.168.1.1
   
   # If ping fails, network issue
   # If ping works, web server issue
   ```

3. **Check from pfSense Console:**
   ```
   Option 11: Restart GUI
   
   # Or check web server status
   Option 8: Shell
   # ps aux | grep nginx
   ```

4. **Verify Firewall Rules:**
   ```
   Firewall → Rules → LAN
   └── Should have rule allowing access to pfSense (port 443)
   ```

5. **Try Alternative Access:**
   ```
   http://192.168.1.1    # Try HTTP instead of HTTPS
   ```

6. **Check pfSense LAN IP:**
   ```
   Console should show:
   LAN (lan) -> em1 -> v4: 192.168.1.1/24
   
   If different, use that IP instead
   ```

---

### Issue: SSL Certificate Warning

**Symptoms:**
- "Warning: Potential Security Risk Ahead"
- "NET::ERR_CERT_AUTHORITY_INVALID"
- Browser blocks access

**This is NORMAL behavior!**

**Why it happens:**
- pfSense uses self-signed certificate
- Not trusted by browsers
- Expected for lab environment

**Solution:**

**Firefox:**
```
1. Click "Advanced"
2. Click "Accept the Risk and Continue"
```

**Chrome:**
```
1. Click "Advanced"
2. Click "Proceed to 192.168.1.1 (unsafe)"
```

**Permanent Fix (Production):**
```
System → Cert Manager
└── Create or import trusted certificate
```

---

### Issue: Login Fails with Correct Password

**Symptoms:**
- Enter admin/pfsense
- "Wrong username or password" error

**Solutions:**

1. **Reset Password from Console:**
   ```
   Option 3: Reset admin account and password
   └── Follow prompts to reset
   ```

2. **Check Caps Lock:**
   - Password is case-sensitive
   - Verify keyboard layout

3. **Browser Cache:**
   - Clear browser cookies
   - Try incognito/private mode
   - Try different browser

---

## VirtualBox Issues

### Issue: VT-x/AMD-V Not Available

**Symptoms:**
- "VT-x is not available (VERR_VMX_NO_VMX)" error
- VM won't start

**Solutions:**

1. **Enable in BIOS/UEFI:**
   ```
   Reboot host computer
   Enter BIOS (F2, DEL, F10, or F12)
   
   Intel CPUs:
   └── Enable "Intel Virtualization Technology"
   └── Enable "VT-x"
   
   AMD CPUs:
   └── Enable "AMD-V"
   └── Enable "SVM Mode"
   ```

2. **Disable Hyper-V (Windows):**
   ```powershell
   # Run as Administrator
   bcdedit /set hypervisorlaunchtype off
   
   # Reboot required
   shutdown /r /t 0
   ```

3. **Disable Windows Features:**
   ```
   Control Panel → Programs → Windows Features
   └── Uncheck:
       ├── Hyper-V
       ├── Windows Hypervisor Platform
       ├── Virtual Machine Platform
       └── Windows Sandbox
   ```

---

### Issue: Network Adapter Not Working

**Symptoms:**
- Interface shows "cable disconnected"
- No network connectivity

**Solutions:**

1. **Check Cable Connected:**
   ```
   Settings → Network → Adapter 1/2
   └── Cable Connected: ✓ (must be checked!)
   ```

2. **Change Adapter Type:**
   ```
   Try different adapters:
   ├── Intel PRO/1000 MT Desktop (recommended)
   ├── Intel PRO/1000 T Server
   ├── PCnet-FAST III
   └── Paravirtualized Network (virtio-net)
   ```

3. **Restart Network in Guest:**
   ```
   VM must be running:
   Devices → Network → Network Settings
   └── Uncheck and recheck "Cable Connected"
   ```

---

### Issue: Slow Performance

**Symptoms:**
- Web interface loads slowly
- High CPU usage
- Lag in console

**Solutions:**

1. **Increase Resources:**
   ```
   Settings → System → Motherboard
   └── Base Memory: 4096 MB (from 2625 MB)
   
   Settings → System → Processor
   └── Processors: 4 CPUs (from 2)
   ```

2. **Enable Acceleration:**
   ```
   Settings → System → Acceleration
   ├── Paravirtualization: KVM
   ├── Nested Paging: ✓
   └── VT-x/AMD-V: ✓
   ```

3. **Use Host CPU:**
   ```
   Settings → System → Processor
   └── Enable PAE/NX: ✓
   ```

4. **Close Other VMs:**
   - Shut down unnecessary VMs
   - Free up host RAM

---

## Performance Issues

### Issue: High CPU Usage

**Check from Console:**
```
Option 9: pfTop

# Or from shell:
Option 8: Shell
# top
```

**Common Causes:**

1. **Traffic Shaping Enabled:**
   ```
   Firewall → Traffic Shaper
   └── Disable if not needed
   ```

2. **Too Many Packages:**
   ```
   System → Package Manager → Installed Packages
   └── Remove unused packages
   ```

3. **Logging Too Verbose:**
   ```
   Status → System Logs → Settings
   └── Reduce log verbosity
   ```

---

### Issue: High Memory Usage

**Check Memory:**
```
Option 8: Shell
# top
# Press 'M' to sort by memory
```

**Solutions:**

1. **Increase VM RAM:**
   - Minimum 2 GB
   - Recommended 4 GB
   - With packages: 8 GB

2. **Reduce Package Count:**
   - Uninstall unused packages
   - Disable unnecessary services

---

## Common Error Messages

### "Unable to check for updates"

**Cause:** No internet connectivity from pfSense

**Fix:**
1. Verify WAN has IP address
2. Test: `ping 8.8.8.8` from shell
3. Check DNS: `host pfsense.org`

---

### "The following input errors were detected"

**Usually indicates:**
- Missing required field
- Invalid format
- Validation error

**Fix:**
- Read error message carefully
- Check required fields
- Verify format (IP addresses, etc.)

---

### "There were error(s) loading the rules"

**Cause:** Firewall rule syntax error

**Fix:**
```
Firewall → Rules
└── Review recent changes
└── Check for:
    ├── Invalid IP addresses
    ├── Conflicting rules
    └── Missing aliases
```

---

## Diagnostic Tools

### Built-in Console Tools

```
0)  Logout
1)  Assign Interfaces
2)  Set interface(s) IP address
3)  Reset admin password        ← Password recovery
4)  Reset to factory defaults   ← Nuclear option!
5)  Reboot system              ← Try this first
6)  Halt system
7)  Ping host                  ← Test connectivity
8)  Shell                      ← Advanced diagnostics
9)  pfTop                      ← Resource monitor
10) Filter Logs                ← View firewall logs
11) Restart GUI                ← Fix web interface
12) PHP shell + pfSense tools
13) Update from console
14) Enable Secure Shell (sshd)
15) Restore recent configuration
16) Restart PHP-FPM
```

### Shell Commands

```bash
# Network diagnostics
ifconfig                    # Interface status
netstat -rn                # Routing table
arp -a                     # ARP cache
tcpdump -i em0             # Packet capture

# System diagnostics
top                        # CPU/Memory usage
df -h                      # Disk usage
ps aux                     # Running processes
dmesg                      # System messages

# pfSense specific
pfctl -sr                  # Show firewall rules
pfctl -ss                  # Show states
pfctl -si                  # Show statistics
```

### Web Interface Diagnostics

**Diagnostics → Ping:**
- Test connectivity to hosts
- Specify source interface

**Diagnostics → Traceroute:**
- Trace network path
- Identify routing issues

**Diagnostics → Packet Capture:**
- Capture live traffic
- Analyze with Wireshark

**Diagnostics → Command Prompt:**
- Run shell commands from web UI
- Execute PHP code

**Status → System Logs:**
- System events
- Firewall logs
- DHCP logs
- Gateway logs

---

## Getting Help

### Before Asking for Help

Collect this information:

1. **Version Information:**
   ```
   Status → Dashboard
   └── Version: pfSense 2.8.1-RELEASE
   ```

2. **Network Configuration:**
   ```
   Status → Interfaces
   └── Screenshot of WAN and LAN
   ```

3. **Error Messages:**
   - Full text of error
   - Screenshot if possible
   - When it occurs

4. **What You've Tried:**
   - List troubleshooting steps
   - Results of each attempt

### Community Resources

- **Official Forum:** https://forum.netgate.com/
- **Reddit:** r/PFSENSE
- **Documentation:** https://docs.netgate.com/
- **Netgate Blog:** https://www.netgate.com/blog/

### Professional Support

- **Netgate TAC:** https://www.netgate.com/support/
  - Requires commercial product or support subscription
  - 24/7 phone support
  - Direct access to developers

---

## Emergency Recovery

### Factory Reset

**⚠️ WARNING: This erases ALL configuration!**

```
Console Option 4: Reset to factory defaults

Are you sure? (y/n): y
```

**What gets reset:**
- All configuration settings
- Firewall rules
- User accounts (back to admin/pfsense)
- Installed packages
- Certificates

**What's preserved:**
- pfSense version
- Virtual hardware configuration

### Restore from Backup

```
Diagnostics → Backup & Restore
└── Restore Backup
    └── Browse → Select XML backup
    └── Click "Restore Configuration"
```

### Reinstall pfSense

Last resort:
1. Backup configuration XML
2. Delete VM
3. Create new VM
4. Reinstall pfSense from ISO
5. Restore configuration XML

---

**Last Updated:** February 13, 2026  
**Version:** 1.0  
**pfSense Version:** 2.8.1-RELEASE
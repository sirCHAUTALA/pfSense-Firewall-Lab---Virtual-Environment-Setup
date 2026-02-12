# pfSense Installation Guide

## Table of Contents
1. [Prerequisites](#prerequisites)
2. [Download pfSense](#download-pfsense)
3. [VirtualBox Setup](#virtualbox-setup)
4. [pfSense Installation](#pfsense-installation)
5. [Initial Boot](#initial-boot)
6. [Post-Installation](#post-installation)

---

## Prerequisites

### Hardware Requirements
- **Host CPU:** Multi-core processor with virtualization support (Intel VT-x or AMD-V)
- **Host RAM:** Minimum 8 GB (4 GB free for VMs)
- **Host Storage:** 30 GB free disk space
- **Network:** Internet connection for downloading ISO

### Software Requirements
- **Oracle VirtualBox:** 7.x or later
- **Operating System:** Windows 10/11, Linux, or macOS
- **ISO File:** pfSense 2.8.1-RELEASE AMD64

### Knowledge Requirements
- Basic understanding of networking concepts
- Familiarity with IP addressing and subnetting
- Experience with virtual machine management
- Understanding of firewall principles

---

## Download pfSense

### Step 1: Navigate to Netgate Website

1. Open web browser and go to: `https://www.pfsense.org/download/`
2. Alternatively, use the Netgate store: `https://shop.netgate.com/`

### Step 2: Select Installation Image

**Image Selection:**
- **Architecture:** AMD64 (64-bit)
- **Installer:** ISO Image
- **Type:** IPMI/Virtual Machines

![Netgate Installer Download](../screenshots/01-netgate-installer.png)

**Why this version?**
- AMD64: Compatible with modern 64-bit systems
- ISO format: Universal installation media
- IPMI/Virtual Machines: Optimized for virtualization

### Step 3: Review License Agreement

Read and accept the copyright and distribution notice:
- Copyright (c) 2004-2016: Electric Sheep Fencing, LLC
- Copyright (c) 2014-2024: Rubicon Communications, LLC d/b/a Netgate
- pfSense is a registered trademark of ESF

![Copyright Notice](../screenshots/02-copyright-notice.png)

### Step 4: Download ISO

1. Click download button
2. Save to easily accessible location
3. File size: Approximately 600-700 MB
4. Verify download integrity (optional but recommended):
   ```bash
   # Compare SHA256 checksum
   sha256sum pfSense-CE-2.8.1-RELEASE-amd64.iso
   ```

---

## VirtualBox Setup

### Step 1: Create New Virtual Machine

1. Open Oracle VirtualBox
2. Click **"New"** button
3. Configure VM settings:

**Basic Configuration:**
```
Name: PFSENSE FIREWALL
Type: BSD
Version: FreeBSD (64-bit)
```

### Step 2: Memory Allocation

**Recommended Settings:**
- **Minimum:** 2048 MB (2 GB)
- **Recommended:** 2625 MB (2.5 GB)
- **Optimal:** 4096 MB (4 GB) for packages/IDS

```
Memory Size: 2625 MB
```

### Step 3: CPU Configuration

1. Go to **Settings → System → Processor**
2. Configure:
   ```
   Processors: 2 CPUs
   Execution Cap: 100%
   Enable PAE/NX: ✓ (checked)
   ```

### Step 4: Create Virtual Hard Disk

1. Select **"Create a virtual hard disk now"**
2. Settings:
   ```
   File type: VDI (VirtualBox Disk Image)
   Storage: Dynamically allocated
   Size: 21.50 GB (minimum 20 GB)
   ```

### Step 5: Network Configuration

**This is critical for proper pfSense operation!**

#### Adapter 1 (WAN Interface)
```
Settings → Network → Adapter 1
├── Enable Network Adapter: ✓
├── Attached to: NAT
├── Adapter Type: Intel PRO/1000 MT Desktop
└── Cable Connected: ✓
```

#### Adapter 2 (LAN Interface)
```
Settings → Network → Adapter 2
├── Enable Network Adapter: ✓
├── Attached to: Internal Network
├── Name: intnet
├── Adapter Type: Intel PRO/1000 MT Desktop
└── Cable Connected: ✓
```

**Network Adapter Explanation:**
- **Adapter 1 (NAT):** Provides internet connectivity to pfSense WAN
- **Adapter 2 (Internal):** Creates isolated network for LAN clients
- **Intel PRO/1000:** Most compatible driver for pfSense

### Step 6: Additional Settings

#### Boot Order
```
Settings → System → Motherboard
└── Boot Order:
    1. Optical
    2. Hard Disk
    3. Floppy (disabled)
```

#### Acceleration
```
Settings → System → Acceleration
├── Paravirtualization Interface: Default
├── Nested Paging: ✓ (enabled)
└── VT-x/AMD-V: ✓ (enabled)
```

### Step 7: Mount ISO

```
Settings → Storage
└── Controller: IDE
    └── Empty CD icon
        └── Click disk icon → Choose disk file
            └── Select: pfSense-CE-2.8.1-RELEASE-amd64.iso
```

![VirtualBox Configuration](../screenshots/08-virtualbox-config.png)

---

## pfSense Installation

### Step 1: Start Virtual Machine

1. Select **PFSENSE FIREWALL** VM
2. Click **"Start"** button
3. VM will boot from ISO

### Step 2: Accept Copyright Notice

The installer will display copyright information:

```
pfSense Installer - 24.03-beta-2

Copyright and Distribution Notice
Copyright(c) 2004-2016. Electric Sheep Fencing, LLC ("ESF").
All Rights Reserved.

Copyright(c) 2014-2024. Rubicon Communications, LLC d/b/a Netgate
("Netgate").
All Rights Reserved.

pfSense is a registered trademark of ESF, exclusively licensed to
Netgate, and may not be used without the prior express written
permission of ESF and/or Netgate.
```

**Action:** Select **[Accept]** to continue

### Step 3: Installation Process

The installer will:
1. Load kernel modules
2. Detect hardware
3. Configure network interfaces
4. Install base system
5. Configure boot loader

**Duration:** Approximately 5-10 minutes depending on host system

**What happens during installation:**
- File system creation
- Base system extraction
- Initial configuration
- Boot loader installation
- Post-installation tasks

### Step 4: Installation Complete

When you see:
```
Starting CRON... done.
Bootup complete
```

Installation is successful!

---

## Initial Boot

### Step 1: Remove Installation Media

1. **Important:** Unmount the ISO to prevent boot loop
2. Go to: **Devices → Optical Drives → Remove disk from virtual drive**
3. Or: Settings → Storage → Remove ISO attachment

### Step 2: Reboot System

From console menu:
```
Enter an option: 5
```

Or restart the VM from VirtualBox.

### Step 3: Verify Boot

You should see the pfSense console menu:

```
pfSense 2.8.1-RELEASE amd64 20251215-1731
Bootup complete

FreeBSD/amd64 (pfSense.home.arpa) (ttyv0)

*** Welcome to pfSense 2.8.1-RELEASE (amd64) on pfSense ***

WAN (wan) -> em0 -> v4/DHCP4: 10.0.2.15/24
LAN (lan) -> em1 -> v4: 192.168.1.1/24

0) Logout / Disconnect SSH
1) Assign Interfaces
2) Set interface(s) IP address
3) Reset admin account and password
4) Reset to factory defaults
5) Reboot system
6) Halt system
7) Ping host
8) Shell
9) pfTop
10) Filter Logs
11) Restart GUI
12) PHP shell + pfSense tools
13) Update from console
14) Enable Secure Shell (sshd)
15) Restore recent configuration
16) Restart PHP-FPM

Enter an option:
```

![pfSense Console Menu](../screenshots/03-console-menu.png)

**Important Information Displayed:**
- **Hostname:** pfSense.home.arpa
- **WAN IP:** 10.0.2.15/24 (from VirtualBox NAT DHCP)
- **LAN IP:** 192.168.1.1/24 (default pfSense LAN)
- **VirtualBox Device ID:** 7e4d457b3dc9b5845e04

---

## Post-Installation

### Step 1: Verify Network Interfaces

Check that both interfaces are properly configured:

```
WAN (wan) -> em0 -> v4/DHCP4: 10.0.2.15/24 ✓
LAN (lan) -> em1 -> v4: 192.168.1.1/24 ✓
```

**If interfaces are not assigned:**
1. Select option **1** (Assign Interfaces)
2. Assign em0 to WAN
3. Assign em1 to LAN

### Step 2: Create Client VM

To access the web interface, create a client VM:

1. **Create Ubuntu/Windows VM** in VirtualBox
2. **Network Settings:**
   - Adapter 1: Internal Network
   - Name: intnet (same as pfSense LAN)
3. **Boot client VM**
4. **Verify DHCP:** Client should receive IP in 192.168.1.x range

### Step 3: Access Web Interface

From client VM:

1. Open web browser
2. Navigate to: `https://192.168.1.1`
3. **Security Warning:** Accept self-signed certificate risk

![Security Warning](../screenshots/04-security-warning.png)

**Why security warning?**
- pfSense uses self-signed SSL certificate by default
- This is expected and safe for lab environment
- For production: Install trusted certificate

### Step 4: Login to pfSense

**Default Credentials:**
```
Username: admin
Password: pfsense
```

**⚠️ CRITICAL SECURITY NOTICE:**
Change this password immediately after first login!

### Step 5: Complete Setup Wizard

The Setup Wizard will guide you through initial configuration:

![Setup Wizard](../screenshots/05-setup-wizard.png)

**Wizard Steps:**
1. Welcome screen
2. General Information (hostname, domain)
3. Time Server Information
4. WAN Configuration
5. LAN Configuration
6. Admin Password Change
7. Reload Configuration

See [Configuration Guide](configuration-guide.md) for detailed wizard walkthrough.

---

## Verification Checklist

After installation, verify:

- [ ] pfSense VM boots successfully
- [ ] Both network interfaces show up status
- [ ] WAN interface has IP address from DHCP
- [ ] LAN interface shows 192.168.1.1/24
- [ ] Console menu is accessible
- [ ] Client VM gets DHCP IP from pfSense
- [ ] Web interface accessible from client
- [ ] Can login with default credentials
- [ ] Setup wizard appears on first login

---

## Troubleshooting

### Issue: No IP on WAN Interface

**Symptoms:**
- WAN interface shows no IP address
- Cannot access internet from pfSense

**Solutions:**
1. Verify VirtualBox Adapter 1 is set to NAT
2. Check "Cable Connected" is enabled
3. From console, select option 2 → interface 1 → configure IPv4 via DHCP
4. Restart network: option 11 (Restart GUI)

### Issue: Cannot Access Web Interface

**Symptoms:**
- Browser cannot reach 192.168.1.1
- Connection timeout

**Solutions:**
1. Verify client VM is on Internal Network "intnet"
2. Check client VM has IP in 192.168.1.x range
3. Ping 192.168.1.1 from client
4. Try different browser
5. Clear browser cache and retry

### Issue: VirtualBox Virtualization Error

**Symptoms:**
- "VT-x is not available" error
- VM won't start

**Solutions:**
1. Enable virtualization in BIOS/UEFI
   - Intel: Enable VT-x
   - AMD: Enable AMD-V
2. Ensure Hyper-V is disabled (Windows):
   ```powershell
   bcdedit /set hypervisorlaunchtype off
   ```
3. Restart host computer

### Issue: Installation Hangs or Freezes

**Solutions:**
1. Increase RAM allocation (try 4096 MB)
2. Ensure sufficient disk space on host
3. Close other VMs and applications
4. Download fresh ISO (may be corrupted)
5. Try different virtualization software (VMware, KVM)

---

## Next Steps

✅ **Installation Complete!**

Continue to:
- [Configuration Guide](configuration-guide.md) - Complete setup wizard
- [Troubleshooting Guide](troubleshooting.md) - Solve common issues
- [Firewall Rules](../configs/firewall-rules.md) - Configure security policies

---

## Additional Resources

- [pfSense Official Documentation](https://docs.netgate.com/pfsense/)
- [VirtualBox Networking Guide](https://www.virtualbox.org/manual/ch06.html)
- [FreeBSD Handbook](https://docs.freebsd.org/en/books/handbook/)

---

**Last Updated:** February 13, 2026  
**Version:** 1.0  
**pfSense Version:** 2.8.1-RELEASE
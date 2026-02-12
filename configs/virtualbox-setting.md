# VirtualBox Configuration Settings

## VM Overview

**VM Name:** PFSENSE FIREWALL  
**Guest OS Type:** BSD  
**Guest OS Version:** FreeBSD (64-bit)  
**VirtualBox Version:** 7.x or later

---

## System Configuration

### Motherboard Settings

```yaml
Base Memory: 2625 MB (2.5 GB)
Boot Order:
  - Floppy: Disabled
  - Optical: Enabled (Priority 1)
  - Hard Disk: Enabled (Priority 2)
  - Network: Disabled

Chipset: PIIX3
Extended Features:
  - Enable I/O APIC: ✓
  - Hardware Clock in UTC Time: ✓
  - Enable EFI: ✗
```

**Recommendations:**
- Minimum RAM: 2048 MB
- Recommended RAM: 4096 MB (for packages/IDS)
- Production RAM: 8192 MB (with Suricata/Snort)

### Processor Settings

```yaml
Processor(s): 2 CPUs
Execution Cap: 100%
Extended Features:
  - Enable PAE/NX: ✓
  - Enable Nested VT-x/AMD-V: ✗
```

**CPU Allocation Guidelines:**
- Minimum: 1 CPU
- Basic Firewall: 2 CPUs
- With IDS/IPS: 4 CPUs
- Heavy Load: 6-8 CPUs

### Acceleration

```yaml
Paravirtualization Interface: Default
Hardware Virtualization:
  - Enable VT-x/AMD-V: ✓
  - Enable Nested Paging: ✓
```

---

## Display Settings

```yaml
Video Memory: 16 MB
Monitor Count: 1
Scale Factor: 100%
Graphics Controller: VMSVGA
Acceleration:
  - Enable 3D Acceleration: ✗
  - Enable 2D Video Acceleration: ✗
```

**Note:** pfSense is console-based; minimal video memory required.

---

## Storage Configuration

### Controller: IDE

```yaml
Type: PIIX4
Port Count: 2
Use Host I/O Cache: ✓

Attachments:
  Primary Device 0:
    Name: PFSENSE FIREWALL.vdi
    Type: Hard Disk
    Size: 21.50 GB
    Format: VDI (VirtualBox Disk Image)
    Details: Dynamically allocated
    
  Secondary Device 0:
    Name: pfSense-CE-2.8.1-RELEASE-amd64.iso
    Type: CD/DVD
    Live CD/DVD: ✓
    Host Drive: None
```

### Virtual Disk Specifications

```yaml
Filename: PFSENSE FIREWALL.vdi
Format: VDI (VirtualBox Disk Image)
Type: Dynamically allocated
Size: 21.50 GB (maximum)
Actual Size: ~2-3 GB (after installation)
Location: [VirtualBox VMs folder]
```

**Disk Size Recommendations:**
- Minimum: 8 GB
- Basic Install: 20 GB
- With Packages: 40 GB
- With Logging: 60+ GB

---

## Network Configuration

### Adapter 1 (WAN Interface)

```yaml
Enable Network Adapter: ✓
Attached to: NAT
Adapter Type: Intel PRO/1000 MT Desktop (82540EM)
Promiscuous Mode: Deny
MAC Address: 08:00:27:9B:52:77
Cable Connected: ✓

Advanced Settings:
  Port Forwarding: None (default)
  Generic Driver: None
```

**NAT Network Details:**
```yaml
Network: 10.0.2.0/24
Gateway: 10.0.2.2
DHCP Range: 10.0.2.15 - 10.0.2.254
DNS: Provided by host
```

**Purpose:** Provides internet connectivity to pfSense WAN interface

### Adapter 2 (LAN Interface)

```yaml
Enable Network Adapter: ✓
Attached to: Internal Network
Name: intnet
Adapter Type: Intel PRO/1000 MT Desktop (82540EM)
Promiscuous Mode: Allow All
MAC Address: 08:00:27:E9:5B:45
Cable Connected: ✓
```

**Internal Network Details:**
```yaml
Network Name: intnet
Type: Isolated (no host access)
Isolation: Complete separation from host
Connectivity: VMs on same internal network only
```

**Purpose:** Creates isolated LAN for client VMs

### Network Adapter Types

**Available Options:**
1. **Intel PRO/1000 MT Desktop (82540EM)** ← Recommended
   - Best compatibility with pfSense
   - Good performance
   - Stable driver support

2. **Intel PRO/1000 T Server (82543GC)**
   - Alternative if MT Desktop has issues
   - Similar performance

3. **Paravirtualized Network (virtio-net)**
   - Best performance
   - Requires virtio drivers in guest
   - May have compatibility issues

4. **PCnet-FAST III (Am79C973)**
   - Older, slower
   - Maximum compatibility
   - Use only if others fail

**Recommendation:** Stick with Intel PRO/1000 MT Desktop

---

## Audio Settings

```yaml
Enable Audio: ✗
Audio Controller: N/A
Audio Driver: N/A
```

**Note:** Audio not required for pfSense

---

## Serial Ports

```yaml
Port 1:
  Enable Serial Port: ✗

Port 2:
  Enable Serial Port: ✗
```

**Optional:** Enable for serial console access

---

## USB Configuration

```yaml
Enable USB Controller: ✓
USB Controller: OHCI + EHCI
USB Device Filters: 0 (0 active)
```

**USB Controllers Available:**
- OHCI (USB 1.1)
- EHCI (USB 2.0)
- xHCI (USB 3.0)

**Note:** USB not typically needed for pfSense VM

---

## Shared Folders

```yaml
Shared Folders: None
Auto-mount: N/A
Access: N/A
```

**Note:** Shared folders not supported/needed in pfSense

---

## User Interface Settings

```yaml
Mini Toolbar: Show in Full-screen/Seamless
Status Bar Icons: Show Icons
```

---

## Complete Configuration Script

### VBoxManage Commands

```bash
#!/bin/bash
# pfSense VM Creation Script

# Variables
VM_NAME="PFSENSE FIREWALL"
ISO_PATH="/path/to/pfSense-CE-2.8.1-RELEASE-amd64.iso"
DISK_SIZE=21504  # MB
RAM_SIZE=2625    # MB
CPUS=2

# Create VM
VBoxManage createvm --name "$VM_NAME" --ostype "FreeBSD_64" --register

# Configure System
VBoxManage modifyvm "$VM_NAME" \
  --memory $RAM_SIZE \
  --cpus $CPUS \
  --boot1 optical \
  --boot2 disk \
  --boot3 none \
  --boot4 none \
  --acpi on \
  --ioapic on \
  --pae on \
  --hwvirtex on \
  --nestedpaging on

# Configure Video
VBoxManage modifyvm "$VM_NAME" \
  --vram 16 \
  --graphicscontroller vmsvga

# Create and attach storage
VBoxManage createhd --filename "$HOME/VirtualBox VMs/$VM_NAME/$VM_NAME.vdi" \
  --size $DISK_SIZE --format VDI

VBoxManage storagectl "$VM_NAME" --name "IDE" --add ide --controller PIIX4

VBoxManage storageattach "$VM_NAME" --storagectl "IDE" \
  --port 0 --device 0 --type hdd \
  --medium "$HOME/VirtualBox VMs/$VM_NAME/$VM_NAME.vdi"

VBoxManage storageattach "$VM_NAME" --storagectl "IDE" \
  --port 1 --device 0 --type dvddrive \
  --medium "$ISO_PATH"

# Configure Network - Adapter 1 (WAN)
VBoxManage modifyvm "$VM_NAME" \
  --nic1 nat \
  --nictype1 82540EM \
  --cableconnected1 on

# Configure Network - Adapter 2 (LAN)
VBoxManage modifyvm "$VM_NAME" \
  --nic2 intnet \
  --intnet2 "intnet" \
  --nictype2 82540EM \
  --nicpromisc2 allow-all \
  --cableconnected2 on

# Disable audio
VBoxManage modifyvm "$VM_NAME" --audio none

echo "VM '$VM_NAME' created successfully!"
echo "Start the VM and proceed with pfSense installation."
```

### Usage

```bash
# Make script executable
chmod +x create-pfsense-vm.sh

# Edit paths in script
nano create-pfsense-vm.sh

# Run script
./create-pfsense-vm.sh

# Start VM
VBoxManage startvm "PFSENSE FIREWALL"
```

---

## Client VM Configuration

### Ubuntu Client VM

```yaml
Name: ubuntu-client
Type: Linux
Version: Ubuntu (64-bit)
Memory: 2048 MB
CPUs: 2
Disk: 20 GB

Network:
  Adapter 1:
    Attached to: Internal Network
    Name: intnet  # MUST match pfSense LAN adapter
    Adapter Type: Intel PRO/1000 MT Desktop
```

### Windows Client VM

```yaml
Name: windows-client
Type: Microsoft Windows
Version: Windows 10 (64-bit)
Memory: 4096 MB
CPUs: 2
Disk: 50 GB

Network:
  Adapter 1:
    Attached to: Internal Network
    Name: intnet  # MUST match pfSense LAN adapter
    Adapter Type: Intel PRO/1000 MT Desktop
```

---

## Network Topology Diagram

```
┌─────────────────────────────────────────────────┐
│            Host Computer                         │
│  ┌───────────────────────────────────────────┐  │
│  │        VirtualBox Hypervisor              │  │
│  │                                            │  │
│  │  ┌──────────────────────────────────┐    │  │
│  │  │    NAT Network (10.0.2.0/24)     │    │  │
│  │  │    Gateway: 10.0.2.2             │    │  │
│  │  └──────────┬───────────────────────┘    │  │
│  │             │                             │  │
│  │  ┌──────────▼──────────────────────┐     │  │
│  │  │  pfSense VM (PFSENSE FIREWALL)  │     │  │
│  │  │  ┌─────────────────────────┐    │     │  │
│  │  │  │ WAN: em0 (Adapter 1)    │    │     │  │
│  │  │  │ Type: NAT               │    │     │  │
│  │  │  │ IP: 10.0.2.15/24 (DHCP) │    │     │  │
│  │  │  └─────────────────────────┘    │     │  │
│  │  │                                  │     │  │
│  │  │  ┌─────────────────────────┐    │     │  │
│  │  │  │ LAN: em1 (Adapter 2)    │    │     │  │
│  │  │  │ Type: Internal Network  │    │     │  │
│  │  │  │ Name: intnet            │    │     │  │
│  │  │  │ IP: 192.168.1.1/24      │    │     │  │
│  │  │  └──────────┬──────────────┘    │     │  │
│  │  └─────────────┼───────────────────┘     │  │
│  │                │                          │  │
│  │  ┌─────────────▼──────────────────────┐  │  │
│  │  │  Internal Network: intnet          │  │  │
│  │  │  No host connectivity              │  │  │
│  │  │  DHCP: 192.168.1.100-200           │  │  │
│  │  └──┬──────────────┬─────────────┬────┘  │  │
│  │     │              │             │       │  │
│  │  ┌──▼───┐      ┌──▼───┐     ┌──▼───┐   │  │
│  │  │Ubuntu│      │Windows│     │Other │   │  │
│  │  │Client│      │Client │     │ VMs  │   │  │
│  │  └──────┘      └───────┘     └──────┘   │  │
│  └────────────────────────────────────────────┘  │
└──────────────────────────────────────────────────┘
```

---

## Performance Tuning

### For Better Performance

```bash
# Increase resources
VBoxManage modifyvm "PFSENSE FIREWALL" --memory 4096 --cpus 4

# Enable all virtualization features
VBoxManage modifyvm "PFSENSE FIREWALL" \
  --hwvirtex on \
  --nestedpaging on \
  --largepages on \
  --vtxvpid on

# Use paravirtualization
VBoxManage modifyvm "PFSENSE FIREWALL" --paravirtprovider kvm
```

### For Stability

```bash
# Conservative settings
VBoxManage modifyvm "PFSENSE FIREWALL" \
  --memory 2048 \
  --cpus 2 \
  --paravirtprovider default
```

---

## Backup and Export

### Export VM (OVA)

```bash
VBoxManage export "PFSENSE FIREWALL" \
  --output pfsense-firewall.ova \
  --options manifest,iso,nomacs
```

### Clone VM

```bash
VBoxManage clonevm "PFSENSE FIREWALL" \
  --name "PFSENSE FIREWALL BACKUP" \
  --register
```

---

**Configuration Version:** 1.0  
**Last Updated:** February 13, 2026  
**Tested With:** VirtualBox 7.0.x, pfSense 2.8.1-RELEASE
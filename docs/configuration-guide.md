# pfSense Configuration Guide

## Table of Contents
1. [Setup Wizard](#setup-wizard)
2. [General Information](#general-information)
3. [Network Configuration](#network-configuration)
4. [Administrator Password](#administrator-password)
5. [Basic Firewall Rules](#basic-firewall-rules)
6. [Additional Configuration](#additional-configuration)

---

## Setup Wizard

### Accessing the Setup Wizard

After first login, pfSense automatically launches the Setup Wizard.

**URL:** `https://192.168.1.1`

**Credentials:**
```
Username: admin
Password: pfsense (CHANGE THIS IMMEDIATELY!)
```

![Setup Wizard Welcome](../screenshots/05-setup-wizard.png)

### Wizard Overview

The Setup Wizard guides you through:
1. ✅ Welcome and overview
2. ✅ General Information (hostname, domain, DNS)
3. ✅ Time Server Configuration
4. ✅ WAN Interface Setup
5. ✅ LAN Interface Configuration
6. ✅ Administrator Password Change
7. ✅ Configuration Reload

**Important:** The wizard can be stopped at any time by clicking the pfSense logo.

---

## General Information

### Step 2 of 9: General Information

![General Information Setup](../screenshots/06-general-info.png)

### Hostname Configuration

**Field:** Hostname  
**Value:** `pfSense`  
**Description:** Name of the firewall host, without domain part

**Examples:**
- pfSense
- firewall
- edgefw
- gateway

**Best Practices:**
- Use lowercase letters
- No spaces or special characters
- Keep it descriptive but concise

### Domain Configuration

**Field:** Domain  
**Value:** `home.arpa`  
**Description:** Domain name for the firewall

**Recommended Options:**
- ✅ `home.arpa` (IETF recommended for home networks)
- ✅ `local.lan`
- ✅ `mylocal`
- ❌ `local` (conflicts with mDNS/Bonjour)

**⚠️ Important Note about .local domain:**

The Setup Wizard warns:
> "Do not use '.local' as the final part (TLD). The '.local' TLD is widely 
> used by mDNS (e.g., Avahi, Bonjour, Rendezvous, Airprint) and some Windows 
> systems and will not behave correctly if used in a network context."

**Why avoid .local?**
- Used by Apple's Bonjour/mDNS
- Causes DNS resolution conflicts
- May break network printer discovery
- Windows Active Directory compatibility issues

### DNS Configuration

**Primary DNS Server:**
```
Field: [Empty or custom]
Recommended: 8.8.8.8 (Google DNS)
Alternative: 1.1.1.1 (Cloudflare DNS)
```

**Secondary DNS Server:**
```
Field: [Empty or custom]
Recommended: 8.8.4.4 (Google DNS)
Alternative: 1.0.0.1 (Cloudflare DNS)
```

**Override DNS Checkbox:**
```
☑ Allow DNS server list to be overridden by DHCP/PPP on WAN
```

**What this means:**
- When enabled: pfSense uses DNS from WAN DHCP server
- When disabled: pfSense uses manually configured DNS servers
- Default: Enabled (recommended for most setups)

### DNS Resolver Behavior

**Important Information Displayed:**

> "The default behavior of the DNS Resolver will ignore manually configured 
> DNS servers above and query root DNS servers directly. To use the manually 
> configured DNS servers for resolving queries, the DNS Resolver must be 
> disabled under Services > DNS Resolver and DNS Query Forwarding enabled 
> under Services > DNS Forwarder."

**Configuration Options:**

1. **DNS Resolver (Unbound)** - Default
   - Queries root DNS servers directly
   - Better privacy
   - Slightly slower initial queries
   - Recommended for most users

2. **DNS Forwarder (dnsmasq)**
   - Uses configured DNS servers
   - Faster initial queries
   - Less privacy (queries go through ISP/Google/Cloudflare)

---

## Network Configuration

### WAN Interface Setup

**Step 4 of 9: Configure WAN Interface**

#### Configuration Type
```
Type: DHCP
```

**Why DHCP for WAN?**
- VirtualBox NAT provides automatic IP assignment
- Simplifies lab setup
- Mimics typical home/SOHO configuration

#### Alternative Configuration Types
- Static IP
- PPPoE (for DSL connections)
- PPTP
- PPP

### LAN Interface Setup

**Step 5 of 9: Configure LAN Interface**

#### Default LAN Configuration
```
IP Address: 192.168.1.1
Subnet Mask: 255.255.255.0 (/24)
```

**Network Details:**
- Network: 192.168.1.0/24
- Gateway: 192.168.1.1 (pfSense LAN interface)
- Usable IPs: 192.168.1.2 - 192.168.1.254
- Broadcast: 192.168.1.255

#### DHCP Server Settings

**Enable DHCP Server:** ☑ Yes (Recommended)

**DHCP Range:**
```
Start: 192.168.1.100
End:   192.168.1.200
```

This provides:
- 101 available DHCP addresses
- Static IP range: .2 - .99 for servers
- Static IP range: .201 - .254 for devices

**DHCP Options Provided:**
- Gateway: 192.168.1.1
- DNS Server: 192.168.1.1
- Domain: home.arpa
- Lease Time: 7200 seconds (2 hours)

### Network Topology Summary

```
┌─────────────────────────────────────────┐
│         Internet (External)             │
└──────────────┬──────────────────────────┘
               │
┌──────────────▼──────────────────────────┐
│   VirtualBox NAT Network (10.0.2.0/24)  │
└──────────────┬──────────────────────────┘
               │ DHCP: 10.0.2.15
┌──────────────▼──────────────────────────┐
│      pfSense WAN (em0)                  │
│                                          │
│         [FIREWALL RULES]                │
│                                          │
│      pfSense LAN (em1)                  │
└──────────────┬──────────────────────────┘
               │ Static: 192.168.1.1/24
┌──────────────▼──────────────────────────┐
│  Internal Network (intnet)              │
│  DHCP Range: 192.168.1.100-200          │
└─────┬─────────────┬──────────────┬──────┘
      │             │              │
   ┌──▼──┐      ┌──▼──┐       ┌──▼──┐
   │Ubuntu│      │Win10│       │Other│
   │Client│      │ VM  │       │ VMs │
   └─────┘      └─────┘       └─────┘
```

---

## Administrator Password

### Step 6 of 9: Set Admin Password

**⚠️ CRITICAL SECURITY STEP ⚠️**

**Current Default Password:** `pfsense`

**Security Warning Displayed:**
> "WARNING: The password for this account is insecure. Password is currently 
> set to the default value (pfsense). Change the password as soon as possible."

### Password Requirements

**Minimum Requirements:**
- At least 8 characters
- No maximum length
- Case-sensitive

**Recommended Best Practices:**
- Minimum 16 characters
- Mix of uppercase and lowercase
- Include numbers
- Include special characters (!@#$%^&*)
- Avoid dictionary words
- Don't reuse passwords from other services

**Example Strong Password Format:**
```
Pf$3ns3-F1r3w@ll-2026!
```

**Password Field:**
```
Admin Password: [Enter new password]
Admin Password (confirm): [Re-enter password]
```

**Important:** Write down and store securely!

---

## Basic Firewall Rules

### Default Firewall Rules

pfSense implements secure defaults:

#### WAN Interface Rules
```
┌─────────┬──────┬────────┬─────────┬──────┬─────────┐
│ Action  │ Proto│ Source │  Port   │ Dest │  Port   │
├─────────┼──────┼────────┼─────────┼──────┼─────────┤
│ Block   │ *    │ *      │    *    │  *   │    *    │
└─────────┴──────┴────────┴─────────┴──────┴─────────┘
```

**Policy:** Default Deny All Inbound

**Meaning:**
- Blocks all unsolicited inbound connections
- Protects internal network from external threats
- Allows outbound-initiated return traffic (stateful)

#### LAN Interface Rules
```
┌─────────┬──────┬────────┬─────────┬──────┬─────────┐
│ Action  │ Proto│ Source │  Port   │ Dest │  Port   │
├─────────┼──────┼────────┼─────────┼──────┼─────────┤
│ Allow   │ *    │ LAN net│    *    │  *   │    *    │
│ Allow   │ IPv4 │ *      │    *    │ This │   443   │
└─────────┴──────┴────────┴─────────┴──────┴─────────┘
```

**Policy:** Default Allow All Outbound

**Rules:**
1. Allow LAN to Any (full internet access)
2. Allow access to pfSense web interface (port 443)

### Accessing Firewall Rules

**Navigation:**
```
Firewall → Rules → WAN
Firewall → Rules → LAN
```

### Creating Custom Rules

**Example: Block Social Media**

1. Navigate to: Firewall → Rules → LAN
2. Click ✚ Add (bottom)
3. Configure:
   ```
   Action: Block
   Protocol: TCP/UDP
   Source: LAN net
   Destination: Address or Alias
   Destination Address: facebook.com
   Description: Block Facebook
   ```
4. Save and Apply Changes

---

## Additional Configuration

### Time Server Configuration

**Step 3 of 9: Time Server Information**

**Timezone:**
```
Select from dropdown: Your local timezone
Example: Asia/Kolkata (for Delhi, India)
```

**NTP Time Server:**
```
Primary:   0.pfsense.pool.ntp.org
Secondary: 1.pfsense.pool.ntp.org
```

**Why NTP is important:**
- Accurate logs and timestamps
- Certificate validation
- Time-based firewall rules
- VPN authentication

### Reload Configuration

**Step 7 of 9: Reload Configuration**

After completing the wizard:

1. Click "Reload" button
2. pfSense applies all settings
3. Services restart automatically
4. Wait for reload to complete (10-30 seconds)

**Configuration Applied:**
- ✅ Hostname and domain
- ✅ DNS servers
- ✅ Time zone and NTP
- ✅ WAN interface settings
- ✅ LAN interface settings
- ✅ Administrator password
- ✅ Basic firewall rules

### Completing the Wizard

**Success Message:**
> "The configuration has been successfully reloaded. pfSense is now ready 
> for use!"

**Click:** "Finish" to access the main dashboard

---

## Post-Configuration Tasks

### 1. Update pfSense

**Navigate:** System → Update

**Check for updates:**
```bash
# Current version: 2.8.1-RELEASE
# Check for: Latest stable release
```

**If updates available:**
- Review changelog
- Backup configuration first
- Apply update
- Reboot if required

### 2. Backup Configuration

**Navigate:** Diagnostics → Backup & Restore

**Create backup:**
1. Click "Download configuration as XML"
2. Save to secure location
3. Date the backup file
4. Store off-site (cloud storage)

### 3. Configure SSH Access (Optional)

**Navigate:** System → Advanced → Admin Access

**Enable Secure Shell:**
```
☑ Enable Secure Shell
SSH Port: 22 (or custom)
```

**Security Warning:** Only enable if needed!

### 4. Install Packages (Optional)

**Navigate:** System → Package Manager

**Recommended packages:**
- pfBlockerNG (Ad blocking, geo-blocking)
- Suricata or Snort (IDS/IPS)
- ntopng (Network monitoring)
- OpenVPN Client Export (VPN management)

### 5. Configure HTTPS Certificate

**Navigate:** System → Cert. Manager

**Options:**
1. Create internal CA
2. Generate new certificate
3. Import trusted certificate
4. Use Let's Encrypt (requires public IP)

---

## Configuration Verification

### Checklist

After completing configuration:

- [ ] Admin password changed from default
- [ ] Hostname and domain configured
- [ ] DNS servers configured and working
- [ ] Time zone set correctly
- [ ] WAN interface has internet connectivity
- [ ] LAN DHCP is working
- [ ] Can access web interface from LAN
- [ ] Firewall rules reviewed
- [ ] Configuration backed up
- [ ] System updated to latest version

### Testing Connectivity

**From pfSense console:**

```bash
# Enter option 8 (Shell)

# Test WAN connectivity
ping -c 4 8.8.8.8

# Test DNS resolution
host google.com

# Check interface status
ifconfig em0
ifconfig em1
```

**From LAN client:**

```bash
# Test gateway connectivity
ping 192.168.1.1

# Test internet access
ping 8.8.8.8

# Test DNS resolution
nslookup google.com
```

---

## Next Steps

✅ **Configuration Complete!**

Continue with:
- [Firewall Rules Configuration](../configs/firewall-rules.md)
- [VPN Setup Guide](vpn-setup-guide.md) *(future)*
- [Package Installation Guide](package-guide.md) *(future)*

---

## Troubleshooting

See [Troubleshooting Guide](troubleshooting.md) for common configuration issues.

---

**Last Updated:** February 13, 2026  
**Version:** 1.0  
**pfSense Version:** 2.8.1-RELEASE
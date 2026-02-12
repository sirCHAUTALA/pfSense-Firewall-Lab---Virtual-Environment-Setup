# pfSense Firewall Lab - Virtual Environment Setup

![pfSense Logo](https://img.shields.io/badge/pfSense-2.8.1-blue)
![VirtualBox](https://img.shields.io/badge/VirtualBox-7.x-orange)
![License](https://img.shields.io/badge/license-MIT-green)

## 📋 Project Overview

This repository documents the complete installation and configuration of a pfSense firewall in a VirtualBox virtual environment. This project was created as part of SOC (Security Operations Center) training to gain hands-on experience with enterprise-grade network security tools.

**Key Achievement:** Successfully deployed and configured a fully functional pfSense firewall with proper network segmentation, demonstrating practical skills in network security and infrastructure management.

## 🎯 Project Objectives

### Learning Goals
- Understand firewall architecture and deployment models
- Gain practical experience with enterprise firewall configuration
- Learn network segmentation and security zone concepts
- Develop troubleshooting skills for network connectivity issues

### Technical Goals
- ✅ Install pfSense 2.8.1-RELEASE in a virtual environment
- ✅ Configure WAN and LAN network interfaces
- ✅ Establish basic firewall rules and policies
- ✅ Set up web-based administrative access
- ✅ Document the entire process for knowledge sharing

## 🏗️ Architecture

### Network Topology
```
Internet (External)
        ↓
VirtualBox NAT Network (10.0.2.0/24)
        ↓
pfSense WAN Interface (em0: 10.0.2.15/24)
        ↓
    [Firewall]
        ↓
pfSense LAN Interface (em1: 192.168.1.1/24)
        ↓
VirtualBox Internal Network ('intnet')
        ↓
    ├── Ubuntu Client VM (192.168.1.x)
    ├── Windows Test VM (192.168.1.x)
    └── Additional Client VMs (192.168.1.x)
```

### System Specifications

| Component | Specification |
|-----------|---------------|
| **Firewall OS** | pfSense 2.8.1-RELEASE (AMD64) |
| **Hypervisor** | Oracle VirtualBox 7.x |
| **CPU** | 2 cores |
| **RAM** | 2625 MB (2.5 GB) |
| **Storage** | 21.50 GB virtual disk |
| **Network Adapters** | 2 (NAT + Internal Network) |

## 📁 Repository Structure

```
pfsense-firewall-lab/
├── README.md                          # This file
├── docs/
│   ├── installation-guide.md          # Step-by-step installation guide
│   ├── configuration-guide.md         # Configuration instructions
│   ├── troubleshooting.md             # Common issues and solutions
│   └── pfSense_Full_Documentation.docx # Complete professional report
├── screenshots/
│   ├── 01-netgate-installer.png       # Download page
│   ├── 02-copyright-notice.png        # License agreement
│   ├── 03-console-menu.png            # System boot console
│   ├── 04-security-warning.png        # SSL certificate warning
│   ├── 05-setup-wizard.png            # Initial setup wizard
│   ├── 06-general-info.png            # General configuration
│   ├── 07-multiple-vms.png            # Multiple clients connected
│   └── 08-virtualbox-config.png       # VM configuration
├── configs/
│   ├── virtualbox-settings.md         # VirtualBox VM configuration
│   ├── network-interfaces.md          # Network interface assignments
│   └── firewall-rules.md              # Basic firewall rules
├── diagrams/
│   ├── network-topology.png           # Network architecture diagram
│   └── data-flow.png                  # Traffic flow diagram
├── scripts/
│   └── vm-setup.sh                    # Automation script for VM creation
└── LICENSE                            # MIT License

```

## 🚀 Quick Start

### Prerequisites
- Oracle VirtualBox 7.x or later
- At least 4 GB free RAM
- 25 GB free disk space
- pfSense ISO image (AMD64 version)

### Installation Steps

1. **Download pfSense**
   ```bash
   # Download from official Netgate website
   # Navigate to: https://www.pfsense.org/download/
   # Select: AMD64 ISO IPMI/Virtual Machines
   ```

2. **Create Virtual Machine**
   - See [VirtualBox Configuration Guide](docs/virtualbox-settings.md)
   - Configure 2 network adapters (NAT + Internal Network)

3. **Install pfSense**
   - Follow the [Installation Guide](docs/installation-guide.md)
   - Accept license agreement
   - Complete installation wizard

4. **Initial Configuration**
   - Access web interface: https://192.168.1.1
   - Default credentials: admin / pfsense
   - Complete setup wizard
   - **IMPORTANT:** Change default password immediately!

## 📚 Documentation

### Main Documents
- **[Installation Guide](docs/installation-guide.md)** - Complete installation walkthrough
- **[Configuration Guide](docs/configuration-guide.md)** - Post-installation setup
- **[Troubleshooting Guide](docs/troubleshooting.md)** - Common issues and fixes
- **[Full Documentation](docs/pfSense_Full_Documentation.docx)** - Professional report (30+ pages)

### Configuration Files
- [VirtualBox Settings](configs/virtualbox-settings.md) - VM configuration details
- [Network Interfaces](configs/network-interfaces.md) - Interface assignments
- [Firewall Rules](configs/firewall-rules.md) - Security policies

## 🔐 Security Considerations

### Default Credentials
⚠️ **WARNING:** Change default password immediately!
- Default Username: `admin`
- Default Password: `pfsense`

### Self-Signed Certificate
- pfSense uses self-signed SSL certificate by default
- Browser security warnings are expected
- For production: Install trusted certificate

### Firewall Rules
- Default WAN: Deny all inbound traffic
- Default LAN: Allow all outbound traffic
- Customize rules based on security requirements

## 🧪 Testing & Verification

### Connectivity Tests Performed
- ✅ WAN interface DHCP assignment (10.0.2.15/24)
- ✅ LAN interface static IP (192.168.1.1/24)
- ✅ Web interface accessibility from client VMs
- ✅ Multiple VM connectivity through firewall
- ✅ DNS resolution functioning
- ✅ Internet access through pfSense gateway

### Test Environment
- pfSense VM: Fully operational
- Ubuntu Client VM: Successfully connected
- Windows Test VM: Successfully connected
- All VMs able to access web interface

## 📈 Skills Demonstrated

### Technical Skills
- Virtual machine configuration and management
- Network design and implementation
- Firewall installation and configuration
- IP addressing and subnetting
- Network troubleshooting
- Security best practices

### Professional Skills
- Technical documentation
- Project planning and execution
- Problem-solving and critical thinking
- Attention to security details

## 🎓 Learning Outcomes

### Concepts Mastered
1. **Firewall Architecture** - Understanding of stateful firewall operation
2. **Network Segmentation** - Implementation of security zones (WAN/LAN)
3. **Virtual Networking** - VirtualBox network adapter configurations
4. **Security Hardening** - Basic security configuration and best practices
5. **System Administration** - Console-based and web-based management

### Next Steps
- [ ] Configure advanced firewall rules
- [ ] Set up VPN (OpenVPN/WireGuard)
- [ ] Implement IDS/IPS (Suricata)
- [ ] Configure traffic shaping/QoS
- [ ] Deploy high-availability setup
- [ ] Integrate with SIEM solution

## 🛠️ Tools & Technologies

- **pfSense 2.8.1-RELEASE** - Open-source firewall/router
- **Oracle VirtualBox** - Type-2 hypervisor
- **FreeBSD** - Underlying operating system
- **Ubuntu 24.04** - Client testing VM
- **Windows 10** - Client testing VM

## 📖 Additional Resources

### Official Documentation
- [pfSense Documentation](https://docs.netgate.com/pfsense/)
- [pfSense Book](https://docs.netgate.com/pfsense/en/latest/book/)
- [Netgate Forum](https://forum.netgate.com/)

### Training Resources
- [Netgate Fundamentals Course](https://www.netgate.com/training)
- [Lawrence Systems YouTube](https://www.youtube.com/@LAWRENCESYSTEMS)
- [r/pfsense Community](https://www.reddit.com/r/PFSENSE/)

### Certifications
- CompTIA Security+ (SY0-701)
- CompTIA Network+ (N10-008)
- Netgate pfSense Certified Administrator (NPCA)

## 🤝 Contributing

This is a personal learning project, but suggestions and feedback are welcome! If you have recommendations for improvements or find any issues, please feel free to open an issue.

## 📝 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 👤 Author

**Your Name**
- Portfolio: [Your Portfolio URL]
- LinkedIn: [Your LinkedIn]
- GitHub: [@yourusername](https://github.com/yourusername)

## 🙏 Acknowledgments

- **Netgate** - For developing and maintaining pfSense
- **pfSense Community** - For excellent documentation and support
- **Lawrence Systems** - For comprehensive pfSense tutorials
- **r/homelab Community** - For inspiration and guidance

## 📊 Project Stats

- **Start Date:** February 5, 2026
- **Completion Date:** February 13, 2026
- **Duration:** 8 days
- **Documentation Pages:** 30+
- **Screenshots:** 8
- **Configuration Files:** 5+

---

⭐ If you found this project helpful, please consider giving it a star!

**Status:** ✅ Complete | 📚 Documented | 🔒 Secure
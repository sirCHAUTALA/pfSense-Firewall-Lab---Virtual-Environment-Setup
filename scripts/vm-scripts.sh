#!/bin/bash
#
# pfSense VirtualBox VM Creation Script
# This script automates the creation of a pfSense firewall VM in VirtualBox
#
# Usage: ./vm-setup.sh [ISO_PATH]
# Example: ./vm-setup.sh ~/Downloads/pfSense-CE-2.8.1-RELEASE-amd64.iso
#

set -e  # Exit on error

# ============================================================================
# CONFIGURATION VARIABLES
# ============================================================================

VM_NAME="PFSENSE FIREWALL"
VM_TYPE="FreeBSD_64"
RAM_SIZE=2625              # MB
CPU_COUNT=2                # Number of CPUs
DISK_SIZE=21504            # MB (21 GB)
VRAM_SIZE=16               # MB
INTERNAL_NETWORK="intnet"  # Name of internal network

# Network adapter types
NIC_TYPE="82540EM"  # Intel PRO/1000 MT Desktop

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# ============================================================================
# FUNCTIONS
# ============================================================================

# Print colored messages
print_info() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

print_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Check if VirtualBox is installed
check_virtualbox() {
    print_info "Checking for VirtualBox installation..."
    
    if ! command -v VBoxManage &> /dev/null; then
        print_error "VirtualBox is not installed or not in PATH"
        print_info "Please install VirtualBox from: https://www.virtualbox.org/"
        exit 1
    fi
    
    VBOX_VERSION=$(VBoxManage --version)
    print_success "VirtualBox found: Version $VBOX_VERSION"
}

# Check if VM already exists
check_existing_vm() {
    print_info "Checking for existing VM with name '$VM_NAME'..."
    
    if VBoxManage list vms | grep -q "\"$VM_NAME\""; then
        print_warning "VM '$VM_NAME' already exists!"
        read -p "Do you want to delete it and create a new one? (y/N): " -n 1 -r
        echo
        if [[ $REPLY =~ ^[Yy]$ ]]; then
            print_info "Deleting existing VM..."
            VBoxManage unregistervm "$VM_NAME" --delete
            print_success "Existing VM deleted"
        else
            print_info "Exiting without making changes"
            exit 0
        fi
    fi
}

# Validate ISO path
validate_iso() {
    local iso_path=$1
    
    if [ -z "$iso_path" ]; then
        print_error "No ISO path provided"
        echo "Usage: $0 <path-to-pfsense-iso>"
        echo "Example: $0 ~/Downloads/pfSense-CE-2.8.1-RELEASE-amd64.iso"
        exit 1
    fi
    
    if [ ! -f "$iso_path" ]; then
        print_error "ISO file not found: $iso_path"
        exit 1
    fi
    
    print_success "ISO file found: $iso_path"
}

# Create the VM
create_vm() {
    print_info "Creating VM '$VM_NAME'..."
    
    VBoxManage createvm \
        --name "$VM_NAME" \
        --ostype "$VM_TYPE" \
        --register
    
    print_success "VM created and registered"
}

# Configure system settings
configure_system() {
    print_info "Configuring system settings..."
    
    VBoxManage modifyvm "$VM_NAME" \
        --memory $RAM_SIZE \
        --cpus $CPU_COUNT \
        --boot1 optical \
        --boot2 disk \
        --boot3 none \
        --boot4 none \
        --acpi on \
        --ioapic on \
        --pae on \
        --hwvirtex on \
        --nestedpaging on \
        --vram $VRAM_SIZE \
        --graphicscontroller vmsvga \
        --audio none
    
    print_success "System settings configured"
}

# Create and attach storage
create_storage() {
    local iso_path=$1
    
    print_info "Creating virtual hard disk..."
    
    # Get VM folder
    VM_FOLDER=$(VBoxManage showvminfo "$VM_NAME" --machinereadable | grep "CfgFile" | cut -d'"' -f2)
    VM_DIR=$(dirname "$VM_FOLDER")
    VDI_PATH="$VM_DIR/$VM_NAME.vdi"
    
    # Create virtual disk
    VBoxManage createhd \
        --filename "$VDI_PATH" \
        --size $DISK_SIZE \
        --format VDI
    
    print_success "Virtual disk created: $VDI_PATH"
    
    print_info "Creating IDE storage controller..."
    
    VBoxManage storagectl "$VM_NAME" \
        --name "IDE" \
        --add ide \
        --controller PIIX4 \
        --hostiocache on
    
    print_success "IDE controller created"
    
    print_info "Attaching hard disk..."
    
    VBoxManage storageattach "$VM_NAME" \
        --storagectl "IDE" \
        --port 0 \
        --device 0 \
        --type hdd \
        --medium "$VDI_PATH"
    
    print_success "Hard disk attached"
    
    print_info "Attaching ISO image..."
    
    VBoxManage storageattach "$VM_NAME" \
        --storagectl "IDE" \
        --port 1 \
        --device 0 \
        --type dvddrive \
        --medium "$iso_path"
    
    print_success "ISO image attached"
}

# Configure network adapters
configure_network() {
    print_info "Configuring network adapters..."
    
    # Adapter 1: WAN (NAT)
    print_info "  - Configuring Adapter 1 (WAN - NAT)..."
    VBoxManage modifyvm "$VM_NAME" \
        --nic1 nat \
        --nictype1 $NIC_TYPE \
        --cableconnected1 on
    
    # Adapter 2: LAN (Internal Network)
    print_info "  - Configuring Adapter 2 (LAN - Internal Network)..."
    VBoxManage modifyvm "$VM_NAME" \
        --nic2 intnet \
        --intnet2 "$INTERNAL_NETWORK" \
        --nictype2 $NIC_TYPE \
        --nicpromisc2 allow-all \
        --cableconnected2 on
    
    print_success "Network adapters configured"
}

# Display VM configuration
show_configuration() {
    print_info "VM Configuration Summary:"
    echo ""
    echo "  VM Name:              $VM_NAME"
    echo "  OS Type:              $VM_TYPE"
    echo "  RAM:                  ${RAM_SIZE} MB"
    echo "  CPUs:                 $CPU_COUNT"
    echo "  Disk Size:            ${DISK_SIZE} MB (~$((DISK_SIZE/1024)) GB)"
    echo "  Video RAM:            ${VRAM_SIZE} MB"
    echo ""
    echo "  Network Adapter 1:    NAT (WAN)"
    echo "  Network Adapter 2:    Internal Network '$INTERNAL_NETWORK' (LAN)"
    echo ""
}

# Print next steps
print_next_steps() {
    echo ""
    print_success "VM '$VM_NAME' created successfully!"
    echo ""
    echo "═══════════════════════════════════════════════════════════════"
    echo "  NEXT STEPS"
    echo "═══════════════════════════════════════════════════════════════"
    echo ""
    echo "1. Start the VM:"
    echo "   ${GREEN}VBoxManage startvm \"$VM_NAME\"${NC}"
    echo ""
    echo "2. Or start with GUI:"
    echo "   Open VirtualBox Manager → Select '$VM_NAME' → Click 'Start'"
    echo ""
    echo "3. Follow pfSense installation wizard"
    echo "   - Accept license agreement"
    echo "   - Wait for installation to complete"
    echo "   - System will reboot"
    echo ""
    echo "4. After installation:"
    echo "   - Unmount ISO: Devices → Optical Drives → Remove disk"
    echo "   - Or use: ${GREEN}VBoxManage storageattach \"$VM_NAME\" --storagectl IDE --port 1 --device 0 --type dvddrive --medium emptydrive${NC}"
    echo ""
    echo "5. Create a client VM on the same internal network:"
    echo "   - Network: Internal Network '$INTERNAL_NETWORK'"
    echo "   - Should receive IP: 192.168.1.x via DHCP"
    echo ""
    echo "6. Access pfSense web interface:"
    echo "   - URL: ${GREEN}https://192.168.1.1${NC}"
    echo "   - Username: ${GREEN}admin${NC}"
    echo "   - Password: ${GREEN}pfsense${NC}"
    echo "   - ${YELLOW}IMPORTANT: Change password after first login!${NC}"
    echo ""
    echo "═══════════════════════════════════════════════════════════════"
    echo ""
    echo "For detailed documentation, see:"
    echo "  - docs/installation-guide.md"
    echo "  - docs/configuration-guide.md"
    echo ""
}

# ============================================================================
# MAIN SCRIPT
# ============================================================================

main() {
    local iso_path=$1
    
    echo ""
    echo "═══════════════════════════════════════════════════════════════"
    echo "  pfSense VirtualBox VM Creation Script"
    echo "═══════════════════════════════════════════════════════════════"
    echo ""
    
    # Check prerequisites
    check_virtualbox
    validate_iso "$iso_path"
    check_existing_vm
    
    echo ""
    print_info "Starting VM creation process..."
    echo ""
    
    # Create and configure VM
    create_vm
    configure_system
    create_storage "$iso_path"
    configure_network
    
    echo ""
    show_configuration
    print_next_steps
}

# Run main function with command line arguments
main "$@"
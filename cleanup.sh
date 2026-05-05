#!/bin/bash
###############################################################################
# Script Name: cleanup.sh
# Description: Cleanup script for Evil Twin Attack Lab
# Author: Preeti Deepak Soni
# Purpose: Restore system to normal state after lab exercise
# Usage: sudo ./cleanup.sh
###############################################################################

# Color codes
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

echo -e "${YELLOW}"
echo "============================================================"
echo "   Evil Twin Lab - Cleanup Script"
echo "============================================================"
echo -e "${NC}"

# Check if running as root
if [ "$EUID" -ne 0 ]; then
    echo -e "${RED}[!] This script must be run as root${NC}"
    exit 1
fi

# Stop airbase-ng
echo -e "${YELLOW}[*] Stopping airbase-ng...${NC}"
killall airbase-ng 2>/dev/null
echo -e "${GREEN}[+] airbase-ng stopped${NC}"

# Stop dnsmasq
echo -e "${YELLOW}[*] Stopping dnsmasq...${NC}"
killall dnsmasq 2>/dev/null
echo -e "${GREEN}[+] dnsmasq stopped${NC}"

# Stop tcpflow
echo -e "${YELLOW}[*] Stopping tcpflow...${NC}"
killall tcpflow 2>/dev/null
echo -e "${GREEN}[+] tcpflow stopped${NC}"

# Stop Apache2
echo -e "${YELLOW}[*] Stopping Apache2...${NC}"
service apache2 stop
echo -e "${GREEN}[+] Apache2 stopped${NC}"

# Disable monitor mode
echo -e "${YELLOW}[*] Disabling monitor mode...${NC}"
airmon-ng stop wlan0mon 2>/dev/null
echo -e "${GREEN}[+] Monitor mode disabled${NC}"

# Restart NetworkManager
echo -e "${YELLOW}[*] Restarting NetworkManager...${NC}"
service NetworkManager restart 2>/dev/null
echo -e "${GREEN}[+] NetworkManager restarted${NC}"

# Flush iptables rules
echo -e "${YELLOW}[*] Flushing iptables rules...${NC}"
iptables -F
iptables -t nat -F
iptables -t mangle -F
iptables -X
iptables -t nat -X
iptables -t mangle -X

# Set default policies back
iptables -P INPUT ACCEPT
iptables -P OUTPUT ACCEPT
iptables -P FORWARD ACCEPT

echo -e "${GREEN}[+] iptables rules flushed${NC}"

# Disable IP forwarding
echo -e "${YELLOW}[*] Disabling IP forwarding...${NC}"
echo 0 > /proc/sys/net/ipv4/ip_forward
echo -e "${GREEN}[+] IP forwarding disabled${NC}"

# Remove tap interface
echo -e "${YELLOW}[*] Removing tap interface...${NC}"
ifconfig at0 down 2>/dev/null
echo -e "${GREEN}[+] Tap interface removed${NC}"

# Cleanup temporary files
echo -e "${YELLOW}[*] Cleaning up temporary files...${NC}"
rm -f /tmp/dnsmasq.conf
rm -f /tmp/credentials.log
rm -f /tmp/http_capture.log
echo -e "${GREEN}[+] Temporary files removed${NC}"

# Final status
echo -e "${GREEN}"
echo "============================================================"
echo "   [+] Cleanup Complete!"
echo "============================================================"
echo "   - All services stopped"
echo "   - Network configuration restored"
echo "   - iptables rules cleared"
echo "   - Temporary files removed"
echo ""
echo "   System is back to normal state."
echo "============================================================"
echo -e "${NC}"

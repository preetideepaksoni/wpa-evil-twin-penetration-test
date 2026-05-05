#!/bin/bash
###############################################################################
# Script Name: iptables-rules.sh
# Description: Configure NAT and Forwarding for Evil Twin Lab
# Author: Preeti Deepak Soni
# Purpose: Educational - Lab Environment Only
# Usage: sudo ./iptables-rules.sh
###############################################################################

# Configuration
ROGUE_AP_INTERFACE="at0"
INTERNET_INTERFACE="eth0"
SUBNET="192.168.1.0/24"

echo "[*] Configuring iptables rules for Evil Twin Lab..."

# Flush existing rules
echo "[*] Flushing existing rules..."
iptables -F
iptables -X
iptables -t nat -F
iptables -t nat -X
iptables -t mangle -F
iptables -t mangle -X

# Set default policies
echo "[*] Setting default policies..."
iptables -P INPUT ACCEPT
iptables -P OUTPUT ACCEPT
iptables -P FORWARD ACCEPT

# Enable IP forwarding
echo "[*] Enabling IP forwarding..."
echo 1 > /proc/sys/net/ipv4/ip_forward

# Configure forwarding from rogue AP to internet
echo "[*] Configuring forwarding rules..."
iptables -A FORWARD -i $ROGUE_AP_INTERFACE -o $INTERNET_INTERFACE -j ACCEPT
iptables -A FORWARD -i $INTERNET_INTERFACE -o $ROGUE_AP_INTERFACE -m state --state ESTABLISHED,RELATED -j ACCEPT

# Configure NAT (MASQUERADE)
echo "[*] Configuring NAT (MASQUERADE)..."
iptables -t nat -A POSTROUTING -s $SUBNET -o $INTERNET_INTERFACE -j MASQUERADE

# Allow DHCP traffic
echo "[*] Allowing DHCP traffic..."
iptables -A INPUT -i $ROGUE_AP_INTERFACE -p udp --dport 67:68 -j ACCEPT

# Allow DNS traffic
echo "[*] Allowing DNS traffic..."
iptables -A INPUT -i $ROGUE_AP_INTERFACE -p udp --dport 53 -j ACCEPT
iptables -A INPUT -i $ROGUE_AP_INTERFACE -p tcp --dport 53 -j ACCEPT

# Allow HTTP/HTTPS traffic
echo "[*] Allowing HTTP/HTTPS traffic..."
iptables -A INPUT -i $ROGUE_AP_INTERFACE -p tcp --dport 80 -j ACCEPT
iptables -A INPUT -i $ROGUE_AP_INTERFACE -p tcp --dport 443 -j ACCEPT

# Display configured rules
echo ""
echo "============================================"
echo "   Configured iptables rules:"
echo "============================================"
iptables -L -v -n
echo ""
echo "============================================"
echo "   NAT rules:"
echo "============================================"
iptables -t nat -L -v -n
echo ""
echo "[+] iptables configuration complete!"

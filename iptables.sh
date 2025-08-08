#!/bin/bash
if [ -z "$1" ]; then
  echo "Usage: $0 <domain>"
  exit 1
fi

DOMAIN="$1"

# Resolve domain to IP (simple, works on most systems)
IP=$(getent ahosts "$DOMAIN" | awk '{print $1; exit}')

if [ -z "$IP" ]; then
  echo "Error: could not resolve domain: $DOMAIN"
  exit 1
fi

echo "Resolved $DOMAIN -> $IP"

# Add iptables rules to block outgoing and incoming to/from that IP
sudo iptables -I OUTPUT -d "$IP" -j DROP
sudo iptables -I INPUT -s "$IP" -j DROP

echo "Blocked traffic to/from $IP"

# show the rules we just added
echo "Current iptables rules containing the IP:"
sudo iptables -L -n --line-numbers | grep "$IP" || true

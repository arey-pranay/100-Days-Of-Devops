#!/bin/bash

# Day 13: Configure iptables on all application servers

LBR_IP="10.244.226.136"

# Application servers and their respective users
for entry in "stapp01 tony" "stapp02 steve" "stapp03 banner"; do

    set -- $entry
    server=$1
    user=$2

    echo "========== Configuring $server =========="

    ssh -t "$user@$server" "
        # Install iptables and service packages
        sudo yum install -y iptables iptables-services

        # Allow TCP port 8085 from Load Balancer
        if ! sudo iptables -C INPUT -p tcp -s $LBR_IP --dport 8085 -j ACCEPT 2>/dev/null; then
            sudo iptables -I INPUT 1 -p tcp -s $LBR_IP --dport 8085 -j ACCEPT
        fi

        # Drop TCP port 8085 traffic from everyone else
        if ! sudo iptables -C INPUT -p tcp --dport 8085 -j DROP 2>/dev/null; then
            sudo iptables -A INPUT -p tcp --dport 8085 -j DROP
        fi

        # Save active firewall rules
        sudo iptables-save | sudo tee /etc/sysconfig/iptables > /dev/null

        # Enable and start iptables service
        sudo systemctl enable --now iptables

        # Verify active rules
        sudo iptables -L INPUT -n -v --line-numbers

        # Verify saved rules
        sudo grep 8085 /etc/sysconfig/iptables

        # Verify service status
        sudo systemctl is-enabled iptables
        sudo systemctl is-active iptables
    "

done

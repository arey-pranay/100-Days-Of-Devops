
#!/bin/bash

# Day 14: Fix Apache service on all application servers
# Required Apache port: 5001

# Server details
for entry in "stapp01 tony" "stapp02 steve" "stapp03 banner"; do

    set -- $entry
    server=$1
    user=$2

    echo "========== Checking $server =========="

    ssh -t "$user@$server" '

        # Check Apache service status
        sudo systemctl status httpd --no-pager -l

        # Check Apache configuration syntax
        sudo httpd -t

        # Find Apache listening directives
        sudo grep -RniE "^[[:space:]]*Listen " \
            /etc/httpd/conf /etc/httpd/conf.d 2>/dev/null

        # Check which process is using port 5001
        sudo lsof -i :5001

        # Display listening TCP sockets
        sudo ss -lntp | grep 5001

    '

done

# stapp01-specific fix:
# Replace the IP below with the actual stapp01 network IP.

ssh -t tony@stapp01 '
    sudo vi /etc/httpd/conf/httpd.conf

    # Validate Apache configuration
    sudo httpd -t

    # Restart Apache
    sudo systemctl restart httpd

    # Enable Apache at boot
    sudo systemctl enable httpd

    # Verify service
    sudo systemctl status httpd --no-pager

    # Verify port
    sudo ss -lntp | grep 5001
'

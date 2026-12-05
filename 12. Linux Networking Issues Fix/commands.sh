
#!/bin/bash

# Day 12 - Fix Apache connectivity on port 8083
# Run commands in the appropriate server sessions.

# ==========================================
# 1. Initial connectivity checks
# Run on jump host (thor)
# ==========================================

hostname

curl -I --connect-timeout 5 http://stapp01:8083
curl -I --connect-timeout 5 http://stapp02:8083
curl -I --connect-timeout 5 http://stapp03:8083


# ==========================================
# 2. Troubleshoot stapp01
# ==========================================

ssh tony@stapp01

hostname
whoami

# Check Apache status
sudo systemctl status httpd --no-pager -l

# Check listening ports
sudo ss -lntp | grep -E ':8083|:80'

# Check Apache configuration
sudo grep -RniE '^[[:space:]]*Listen|8083' \
/etc/httpd/conf /etc/httpd/conf.d

# Check the process occupying port 8083
sudo ps -fp 34389

# Validate Apache configuration
sudo httpd -t

# Check server IP
ip -br addr

# ==========================================
# 3. Fix Apache port conflict on stapp01
# ==========================================

sudo vi /etc/httpd/conf/httpd.conf

# Change:
# Listen 8083
#
# To:
# Listen 10.244.13.4:8083

# Validate and restart Apache
sudo httpd -t
sudo systemctl restart httpd
sudo systemctl status httpd --no-pager

# Verify Apache and Sendmail listeners
sudo ss -lntp | grep 8083

# ==========================================
# 4. Fix firewall on stapp01
# ==========================================

# Inspect existing firewall rules
sudo iptables -L INPUT -n -v --line-numbers

# Allow only new TCP connections to Apache port 8083
# Insert before the existing REJECT rule
sudo iptables -I INPUT 5 -p tcp --dport 8083 \
-m state --state NEW -j ACCEPT

# Verify rule ordering
sudo iptables -L INPUT -n -v --line-numbers

# Return to jump host
exit


# ==========================================
# 5. Test stapp01 from jump host
# ==========================================

curl -I --connect-timeout 5 http://stapp01:8083


# ==========================================
# 6. Inspect stapp02
# ==========================================

ssh steve@stapp02

hostname
sudo systemctl status httpd --no-pager
sudo ss -lntp | grep 8083
sudo iptables -L INPUT -n -v --line-numbers

exit


# ==========================================
# 7. Inspect stapp03
# ==========================================

ssh banner@stapp03

hostname
sudo systemctl status httpd --no-pager
sudo ss -lntp | grep 8083
sudo iptables -L INPUT -n -v --line-numbers

exit


# ==========================================
# 8. Final verification from jump host
# ==========================================

curl -I --connect-timeout 5 http://stapp01:8083
curl -I --connect-timeout 5 http://stapp02:8083
curl -I --connect-timeout 5 http://stapp03:8083

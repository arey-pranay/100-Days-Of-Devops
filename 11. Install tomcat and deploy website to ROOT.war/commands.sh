
#!/bin/bash

# Day 11 - Install Tomcat and deploy ROOT.war
# Target: stapp03
# User: banner

# ==========================================
# 1. Connect to App Server 3
# ==========================================

ssh banner@stapp03

# Run the remaining commands on stapp03.

hostname
whoami
cat /etc/os-release
java -version

# ==========================================
# 2. Install Tomcat
# ==========================================

sudo dnf install -y tomcat

# Verify installation
rpm -qa | grep tomcat

# Locate configuration
rpm -ql tomcat | grep server.xml

# ==========================================
# 3. Configure Tomcat port 6400
# ==========================================

sudo vi /etc/tomcat/server.xml

# Find the HTTP Connector and change:
# port="8080"
# to:
# port="6400"

# Verify
sudo grep -n -A 3 'Connector port="6400"' /etc/tomcat/server.xml

# ==========================================
# 4. Transfer ROOT.war from jump host
# ==========================================

# IMPORTANT:
# Run these commands on the jump host,
# not inside the stapp03 SSH session.

ls -lh /tmp/ROOT.war

scp /tmp/ROOT.war banner@stapp03:/tmp/ROOT.war

# ==========================================
# 5. Deploy ROOT.war on stapp03
# ==========================================

# Return to stapp03 if you exited the SSH session.

# Check Tomcat deployment directory
sudo grep -n 'appBase' /etc/tomcat/server.xml
rpm -ql tomcat | grep '/webapps'

# Standard CentOS Tomcat deployment path:
WEBAPPS="/var/lib/tomcat/webapps"

# Copy WAR into Tomcat deployment directory
sudo cp /tmp/ROOT.war "$WEBAPPS/ROOT.war"

# Set ownership and permissions
sudo chown tomcat:tomcat "$WEBAPPS/ROOT.war"
sudo chmod 644 "$WEBAPPS/ROOT.war"

# Verify deployed WAR
ls -lh "$WEBAPPS/ROOT.war"

# ==========================================
# 6. Enable and restart Tomcat
# ==========================================

sudo systemctl enable --now tomcat

sudo systemctl restart tomcat

# Check service status
sudo systemctl status tomcat --no-pager

# ==========================================
# 7. Verify port and application
# ==========================================

# Check listening port (if ss is installed)
sudo ss -lntp | grep 6400

# Test required base URL
curl -i http://stapp03:6400

# ==========================================
# 8. Troubleshooting
# ==========================================

# View Tomcat logs if deployment fails
sudo journalctl -u tomcat -n 80 --no-pager

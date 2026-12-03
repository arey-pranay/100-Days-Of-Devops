#!/bin/bash
# Day 10 — Website archive script setup and verification
#
# Run the setup commands interactively in the indicated sessions.
# The archive script itself is created separately below.
# Do not run this entire file blindly from the jump host: SSH key setup
# and password prompts require interactive input.

# --------------------------------------------------------------------
# 1. From the jump host: connect to App Server 2
# --------------------------------------------------------------------
ssh steve@stapp02

# The following commands are run on stapp02 as steve.

# --------------------------------------------------------------------
# 2. Verify zip is installed
# --------------------------------------------------------------------
zip -v

# Only if zip is missing, install it manually (outside the archive script):
sudo yum install -y zip

# --------------------------------------------------------------------
# 3. Set up passwordless SSH from steve@stapp02 to natasha@ststor01
# --------------------------------------------------------------------
ls -la ~/.ssh

# Run only if a suitable SSH key does not already exist:
ssh-keygen -t ed25519 -C "steve@stapp02"

# Install the public key. This prompts for Natasha's password once:
ssh-copy-id natasha@ststor01

# Verify that the connection no longer asks for Natasha's password:
ssh natasha@ststor01 'hostname; whoami'

# --------------------------------------------------------------------
# 4. Create /scripts/news_archive.sh
# --------------------------------------------------------------------
cat > /scripts/news_archive.sh <<'SCRIPT'
#!/bin/bash

# Define archive paths
ARCHIVE_NAME="xfusioncorp_news.zip"
LOCAL_ARCHIVE="/archives/$ARCHIVE_NAME"
REMOTE_USER="natasha"
REMOTE_HOST="ststor01"
REMOTE_DIR="/archives"

# Create ZIP archive of website content
zip -r "$LOCAL_ARCHIVE" /var/www/html/news

# Copy archive to Storage Server
scp "$LOCAL_ARCHIVE" "$REMOTE_USER@$REMOTE_HOST:$REMOTE_DIR/"
SCRIPT

# Make the script executable:
chmod +x /scripts/news_archive.sh

# --------------------------------------------------------------------
# 5. Run the script as steve (no sudo inside the script)
# --------------------------------------------------------------------
/scripts/news_archive.sh

# --------------------------------------------------------------------
# 6. Verify the local archive on stapp02
# --------------------------------------------------------------------
ls -lh /archives/xfusioncorp_news.zip
unzip -l /archives/xfusioncorp_news.zip

# --------------------------------------------------------------------
# 7. Verify the remote archive on ststor01
# --------------------------------------------------------------------
ssh natasha@ststor01 'hostname; whoami; ls -lh /archives/xfusioncorp_news.zip'

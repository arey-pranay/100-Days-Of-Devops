
#!/bin/bash

# Day 15: Install Nginx and configure HTTPS on stapp03

# 1. Install Nginx
sudo yum install -y nginx

# 2. Create directories for SSL certificate and private key
sudo mkdir -p /etc/pki/tls/certs
sudo mkdir -p /etc/pki/tls/private

# 3. Move the provided certificate and private key
sudo mv /tmp/nautilus.crt /etc/pki/tls/certs/nautilus.crt
sudo mv /tmp/nautilus.key /etc/pki/tls/private/nautilus.key

# 4. Set ownership and secure permissions
sudo chown root:root /etc/pki/tls/certs/nautilus.crt
sudo chown root:root /etc/pki/tls/private/nautilus.key

sudo chmod 644 /etc/pki/tls/certs/nautilus.crt
sudo chmod 600 /etc/pki/tls/private/nautilus.key

# 5. Create the website's index page
echo "Welcome!" | sudo tee /usr/share/nginx/html/index.html

# 6. Configure Nginx HTTPS
sudo tee /etc/nginx/conf.d/nautilus.conf > /dev/null <<'EOF'
server {
    listen 443 ssl;
    server_name stapp03;

    ssl_certificate /etc/pki/tls/certs/nautilus.crt;
    ssl_certificate_key /etc/pki/tls/private/nautilus.key;

    root /usr/share/nginx/html;
    index index.html;
}
EOF

# 7. Validate Nginx configuration
sudo nginx -t

# 8. Enable and start Nginx
sudo systemctl enable --now nginx

# 9. Verify Nginx service and local HTTPS
sudo systemctl status nginx --no-pager
curl -Ik https://localhost/

# 10. From the jump host, verify remote HTTPS access:
# curl -Ik https://stapp03/

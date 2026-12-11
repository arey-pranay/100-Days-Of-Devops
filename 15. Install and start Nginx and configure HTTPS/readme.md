# Day 15 – Install Nginx and Configure HTTPS

## Objective

Install and configure Nginx on App Server 3 (`stapp03`), deploy the provided self-signed SSL certificate and private key, and serve a webpage containing `Welcome!` over HTTPS.

## Server Details

- **Server:** `stapp03`
- **User:** `banner`
- **Web server:** Nginx
- **HTTPS port:** `443`
- **Document root:** `/usr/share/nginx/html`

## 1. Install Nginx

```bash
sudo yum install -y nginx
nginx -v
```

Nginx was installed successfully. The installed version was `1.20.1`.

## 2. Move SSL Certificate and Private Key

The provided files were initially available in `/tmp`:

- `/tmp/nautilus.crt` – SSL certificate
- `/tmp/nautilus.key` – private key

Created appropriate directories and moved the files:

```bash
sudo mkdir -p /etc/pki/tls/certs
sudo mkdir -p /etc/pki/tls/private

sudo mv /tmp/nautilus.crt /etc/pki/tls/certs/nautilus.crt
sudo mv /tmp/nautilus.key /etc/pki/tls/private/nautilus.key
```

Set ownership and permissions:

```bash
sudo chown root:root /etc/pki/tls/certs/nautilus.crt
sudo chown root:root /etc/pki/tls/private/nautilus.key

sudo chmod 644 /etc/pki/tls/certs/nautilus.crt
sudo chmod 600 /etc/pki/tls/private/nautilus.key
```

**Why these permissions?**

- The certificate can be readable by other users.
- The private key is restricted to root because it must remain confidential.
- `600` means only the file owner can read and write the key.

## 3. Create the Webpage

Created the default Nginx webpage:

```bash
echo "Welcome!" | sudo tee /usr/share/nginx/html/index.html
```

Verified its contents:

```bash
cat /usr/share/nginx/html/index.html
```

Expected output:

```text
Welcome!
```

## 4. Configure HTTPS

Created `/etc/nginx/conf.d/nautilus.conf`:

```nginx
server {
    listen 443 ssl;
    server_name stapp03;

    ssl_certificate /etc/pki/tls/certs/nautilus.crt;
    ssl_certificate_key /etc/pki/tls/private/nautilus.key;

    root /usr/share/nginx/html;
    index index.html;
}
```

### Configuration explanation

- `listen 443 ssl`: Makes Nginx listen for HTTPS connections on port 443.
- `server_name`: Specifies the hostname handled by this server block.
- `ssl_certificate`: Points to the SSL certificate.
- `ssl_certificate_key`: Points to the matching private key.
- `root`: Specifies the directory containing website files.
- `index`: Specifies the default page served when a directory is requested.

Validated the configuration:

```bash
sudo nginx -t
```

Expected output:

```text
nginx: the configuration file /etc/nginx/nginx.conf syntax is ok
nginx: configuration file /etc/nginx/nginx.conf test is successful
```

## 5. Start and Enable Nginx

```bash
sudo systemctl enable --now nginx
sudo systemctl status nginx --no-pager
```

- `enable` configures Nginx to start automatically at boot.
- `--now` starts the service immediately.
- `status` checks whether the service is running.

## 6. Verify HTTPS

From `stapp03`:

```bash
curl -Ik https://localhost/
```

From the jump host:

```bash
curl -Ik https://stapp03/
```

### Understanding the curl flags

- `-I`: Fetches HTTP response headers without downloading the response body.
- `-k`: Skips certificate verification. This is necessary here because the supplied certificate is self-signed.

Expected response:

```text
HTTP/1.1 200 OK
Server: nginx/1.20.1
```

## Completion

Nginx was installed, the certificate and private key were moved into their appropriate locations, and the HTTPS configuration passed validation. The `index.html` page was created with the required content.

The `ss` utility was unavailable on the server, so socket-listener verification using `ss` was skipped. The requested jump-host HTTPS curl test was used for connectivity verification.

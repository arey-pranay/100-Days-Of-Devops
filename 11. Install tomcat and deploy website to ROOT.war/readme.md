# Day 11 — Install Tomcat and Deploy ROOT.war

## Objective

Install Tomcat on App Server 3 (`stapp03`), configure it to listen on port `6400`, and deploy `ROOT.war` from the jump host.

The application must be accessible directly at:

`http://stapp03:6400`

## Server Details

| Component | Value |
|---|---|
| App Server | stapp03 |
| SSH User | banner |
| OS | CentOS Stream 9 |
| Java | OpenJDK 11 |
| Tomcat Config | `/etc/tomcat/server.xml` |
| WAR Source | `/tmp/ROOT.war` on jump host |
| Required Port | 6400 |

## 1. Check Java and OS

```bash
cat /etc/os-release
java -version
```

Java 11 was already installed.

## 2. Install Tomcat

CentOS Stream 9 uses `dnf`:

```bash
sudo dnf install -y tomcat
```

Verify installation:

```bash
rpm -qa | grep tomcat
```

Tomcat was already installed. The main configuration file was located at:

`/etc/tomcat/server.xml`

## 3. Configure Tomcat Port

Edit the configuration:

```bash
sudo vi /etc/tomcat/server.xml
```

Find the HTTP Connector and change its port from `8080` to `6400`.

Example:

```xml
<Connector port="6400" protocol="HTTP/1.1"
           connectionTimeout="20000"
           redirectPort="8443" />
```

Verify:

```bash
sudo grep -n -A 3 'Connector port="6400"' /etc/tomcat/server.xml
```

### Important concepts

- **Connector:** Accepts incoming connections to Tomcat.
- **port:** TCP port on which the Connector listens.
- **6400:** Required HTTP port for this task.

## 4. Transfer ROOT.war

The WAR file is on the jump host, so execute this command from the jump host:

```bash
scp /tmp/ROOT.war banner@stapp03:/tmp/ROOT.war
```

This copies the application archive to App Server 3.

## 5. Deploy ROOT.war

First inspect Tomcat's deployment directory:

```bash
rpm -ql tomcat | grep webapps
sudo grep -n 'appBase' /etc/tomcat/server.xml
```

Use the actual configured `appBase`. For the common CentOS Tomcat package layout, it is:

`/var/lib/tomcat/webapps`

If confirmed, deploy:

```bash
sudo cp /tmp/ROOT.war /var/lib/tomcat/webapps/ROOT.war
sudo chown tomcat:tomcat /var/lib/tomcat/webapps/ROOT.war
sudo chmod 644 /var/lib/tomcat/webapps/ROOT.war
```

### Why ROOT.war?

Tomcat uses the WAR filename to determine the application context:

- `ROOT.war` → `/`
- `shop.war` → `/shop`

Therefore, `ROOT.war` makes the application accessible directly from the base URL.

## 6. Start and Restart Tomcat

```bash
sudo systemctl enable --now tomcat
sudo systemctl restart tomcat
sudo systemctl status tomcat --no-pager
```

- `enable`: Starts Tomcat automatically during boot.
- `--now`: Starts it immediately.
- `restart`: Restarts Tomcat to apply configuration changes and deploy the application.
- `status`: Checks service health.

## 7. Verify the Application

Test the required URL:

```bash
curl -i http://stapp03:6400
```

Expected: HTTP `200 OK` and the application's HTML response.

Optional port check:

```bash
sudo ss -lntp | grep 6400
```

Note: `ss` was unavailable on this server (`sudo: ss: command not found`). The `curl` test is the more important end-to-end check.

If deployment fails, inspect:

```bash
sudo systemctl status tomcat --no-pager
sudo journalctl -u tomcat -n 80 --no-pager
```

## Important Learnings

1. CentOS Stream 9 uses `dnf`.
2. Tomcat requires Java, which was already installed.
3. `/etc/tomcat/server.xml` controls Tomcat configuration.
4. The HTTP Connector's port determines where Tomcat listens.
5. A WAR file packages a Java web application.
6. `ROOT.war` deploys to the root context `/`.
7. `curl` against the required base URL verifies the application end to end.

## Completion Status

**Confirmed:**
- CentOS Stream 9 identified.
- Java 11 installed.
- Tomcat packages installed.
- Tomcat configuration file located.

**Pending confirmation:**
- Port changed to 6400.
- ROOT.war transferred and deployed.
- Tomcat restarted successfully.
- `curl http://stapp03:6400` returns the application.

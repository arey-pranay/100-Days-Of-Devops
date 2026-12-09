# Day 14 – Fix Apache Service on All Application Servers

## Objective

The monitoring system reported Apache service unavailability on one of the application servers in Stratos DC.

The task was to:

- Identify the faulty application server.
- Fix the Apache startup issue.
- Ensure Apache is running on all three application servers.
- Configure Apache to listen on port `5001`.

## Server Details

| Server | Username |
|---|---|
| stapp01 | tony |
| stapp02 | steve |
| stapp03 | banner |

## 1. Diagnose Apache Service

Check Apache status:

```bash
sudo systemctl status httpd --no-pager -l
```

Important output:

- `Loaded`: Whether the service configuration exists.
- `Active`: Current service state.
- `failed`: Apache failed to start.
- `Main PID`: Process ID of the main service process.

The faulty server was identified as `stapp01`.

## 2. Inspect Apache Logs

```bash
sudo journalctl -u httpd -n 30 --no-pager
```

The important error was:

```text
(98)Address already in use: AH00072:
make_sock: could not bind to address 0.0.0.0:5001
```

### Understanding the error

- `Address already in use`: Another process is already using the port.
- `bind`: Associate a process with a network address and port.
- `0.0.0.0:5001`: Listen on port 5001 on all IPv4 interfaces.

## 3. Identify the Process Using Port 5001

```bash
sudo lsof -i :5001
```

Output:

```text
sendmail 15094 root 4u IPv4 ... TCP localhost:commplex-link (LISTEN)
```

The Sendmail process was already listening on port 5001 on localhost.

Useful command:

```bash
getent services commplex-link
```

This looks up the service name and its associated port.

## 4. Understand Network Interfaces

Find the server IP:

```bash
hostname -I
```

Output:

```text
10.244.73.137
```

Apache was configured with:

```apache
Listen 5001
```

This makes Apache listen on all available interfaces, causing a conflict with Sendmail's localhost listener.

### Solution

Configure Apache to listen only on the server's network IP:

```apache
Listen 10.244.73.137:5001
```

This allows Apache to use port 5001 on the server's network interface while Sendmail continues using localhost.

## 5. Modify Apache Configuration

Configuration file:

```text
/etc/httpd/conf/httpd.conf
```

Edit it:

```bash
sudo vi /etc/httpd/conf/httpd.conf
```

Replace:

```apache
Listen 5001
```

With:

```apache
Listen 10.244.73.137:5001
```

Save and exit using `Esc`, `:wq`, and Enter.

## 6. Validate Apache Configuration

```bash
sudo httpd -t
```

Expected output:

```text
Syntax OK
```

The `-t` option checks Apache configuration syntax without starting the service.

A warning about `ServerName` may appear. It is separate from the port conflict.

## 7. Restart and Verify Apache

```bash
sudo systemctl restart httpd

sudo systemctl status httpd --no-pager

sudo ss -lntp | grep 5001
```

Expected:

- Apache service: `active (running)`.
- Apache listening on `10.244.73.137:5001`.

## Important Concepts Learned

| Concept | Meaning |
|---|---|
| `systemctl` | Manage systemd services. |
| `journalctl` | Inspect system logs. |
| `httpd` | Apache HTTP Server. |
| `lsof` | List open files and network sockets. |
| `bind` | Associate a process with an IP and port. |
| `Listen` | Apache directive specifying listening addresses and ports. |
| `0.0.0.0` | All IPv4 interfaces. |
| `127.0.0.1` | Localhost IPv4 address. |
| `hostname -I` | Display assigned IP addresses. |
| `httpd -t` | Test Apache configuration syntax. |
| `ss -lntp` | Inspect listening TCP sockets and their processes. |

## Key Learnings

1. A service can fail even when it is installed correctly.
2. Port conflicts occur when multiple processes try to bind to the same address and port.
3. A process can use the same port on a different network interface.
4. Always inspect logs before changing configuration.
5. Test configuration syntax before restarting a service.
6. `active (running)` confirms the service is currently running, while `enabled` determines whether it starts automatically at boot.

## Completion Status

- Faulty server identified: `stapp01`.
- Root cause identified: Sendmail occupying localhost port 5001.
- Apache configuration updated to bind to `10.244.73.137:5001`.
- Configuration syntax check returned `Syntax OK`.

**Final service restart, listening-port verification, and checks on stapp02 and stapp03 should be confirmed before marking the entire task complete.**

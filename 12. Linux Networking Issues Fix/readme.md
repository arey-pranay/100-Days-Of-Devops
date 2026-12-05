# Day 12 - Fix Apache Service Connectivity on Port 8083

## Objective

Troubleshoot and fix Apache connectivity issues across all three Nautilus application servers in Stratos Datacenter.

Requirements:
- Apache must listen on port `8083` on all three application servers.
- Apache must be reachable from the jump host.
- Keep the firewall enabled.
- Do not flush firewall rules.
- Allow only the required Apache port.
- Do not modify website content under `/var/www/html`.

## Server Details

| Server | SSH User |
|---|---|
| stapp01 | tony |
| stapp02 | steve |
| stapp03 | banner |
| Jump Host | thor |

## Concepts Learned

### 1. Apache (`httpd`)

Apache is a web server that handles HTTP requests.

Useful commands:

```bash
sudo systemctl status httpd
sudo systemctl start httpd
sudo systemctl restart httpd
sudo systemctl enable httpd
```

### 2. Port Listening and Conflicts

Check which processes are listening on port 8083:

```bash
sudo ss -lntp | grep 8083
```

On `stapp01`, Sendmail was already using:

```text
127.0.0.1:8083
```

Apache was configured to listen on all interfaces using:

```apache
Listen 8083
```

This caused an address conflict.

The server's network IP was:

```text
10.244.13.4
```

We changed Apache's configuration to:

```apache
Listen 10.244.13.4:8083
```

This allowed Apache to use the network interface while preserving Sendmail's loopback listener.

### 3. Firewall and iptables

Inspect incoming firewall rules:

```bash
sudo iptables -L INPUT -n -v --line-numbers
```

The existing firewall rules allowed:
- Established connections
- ICMP traffic
- Loopback traffic
- New SSH connections on port 22

A final REJECT rule blocked other incoming connections.

We inserted a specific rule before REJECT:

```bash
sudo iptables -I INPUT 5 -p tcp --dport 8083 -m state --state NEW -j ACCEPT
```

Command breakdown:

- `iptables`: manages firewall rules.
- `-I INPUT 5`: inserts a rule at position 5 in the INPUT chain.
- `-p tcp`: matches TCP traffic.
- `--dport 8083`: matches destination port 8083.
- `-m state --state NEW`: matches new connections.
- `-j ACCEPT`: allows matching traffic.

We did not disable the firewall or flush its rules.

### 4. Testing Connectivity

From the jump host:

```bash
curl -I --connect-timeout 5 http://stapp01:8083
curl -I --connect-timeout 5 http://stapp02:8083
curl -I --connect-timeout 5 http://stapp03:8083
```

`curl -I` sends an HTTP HEAD request and displays response headers.

A `403 Forbidden` response means:
- The server is reachable.
- Apache is responding.
- Apache is denying access to the requested resource.

It is different from a connection failure.

## Troubleshooting Summary

### stapp01

Identified two issues:

1. Sendmail occupied `127.0.0.1:8083`, preventing Apache from binding to port 8083.
2. The firewall rejected incoming connections because there was no ACCEPT rule for port 8083.

Fixes:
- Changed Apache's Listen directive to `10.244.13.4:8083`.
- Inserted an iptables ACCEPT rule for new TCP connections on port 8083.

### stapp02 and stapp03

The jump-host connectivity tests returned HTTP responses from Apache on port 8083.

No additional changes were confirmed necessary.

## Final Verification

| Server | URL | Observed response |
|---|---|---|
| stapp01 | `http://stapp01:8083` | 403 Forbidden |
| stapp02 | `http://stapp02:8083` | 403 Forbidden |
| stapp03 | `http://stapp03:8083` | 403 Forbidden |

All three servers responded to HTTP requests from the jump host.

## Important Learnings

- `systemctl status` helps identify whether a service is running.
- `ss -lntp` identifies listening ports and their processes.
- Two processes cannot bind to the same address and port combination in the normal case.
- A service listening on `127.0.0.1` is accessible only through loopback.
- Firewall rules are evaluated in order.
- A specific ACCEPT rule must appear before a catch-all REJECT rule.
- HTTP 403 indicates an application-level access denial, not a network connectivity failure.
- Never disable the firewall or flush all firewall rules to solve a single-port issue.

**Completion status:** Apache HTTP responses were verified from the jump host on all three application servers. Website content was not modified.

# Day 13 – Configure iptables to Allow Only Load Balancer on Port 8085

## Objective

Configure firewall rules on all three application servers (`stapp01`, `stapp02`, `stapp03`) so that:

- Incoming TCP traffic on port `8085` is allowed only from the Load Balancer (`stlb01`).
- Traffic from all other sources is dropped.
- Firewall rules persist across reboots.
- The `iptables` service is enabled and running.

## Server Details

| Server | Username |
|---|---|
| stapp01 | tony |
| stapp02 | steve |
| stapp03 | banner |
| Load Balancer | stlb01 |
| Load Balancer IP | `10.244.226.136` |

## Concepts Learned

### 1. iptables

`iptables` is a Linux command-line firewall tool used to manage rules controlling incoming, outgoing, and forwarded network traffic.

### 2. INPUT Chain

The `INPUT` chain handles packets arriving at the server and destined for that server.

### 3. ACCEPT and DROP

- `ACCEPT`: Allows matching network traffic.
- `DROP`: Silently discards matching network traffic.

### 4. Rule Order

iptables processes rules from top to bottom.

Therefore, the Load Balancer's ACCEPT rule must come before the general DROP rule.

### 5. Source IP and Destination Port

- `-s 10.244.226.136`: Matches traffic originating from the Load Balancer.
- `--dport 8085`: Matches traffic destined for port 8085.
- `-p tcp`: Applies the rule to TCP traffic.

### 6. Persistent Firewall Rules

Rules added using `iptables` are initially stored in the running kernel firewall configuration.

`iptables-save` exports the current rules to a file.

`iptables-services` provides the systemd service that restores saved rules when the service starts.

### 7. systemctl

- `enable`: Configures a service to start automatically at boot.
- `--now`: Also starts the service immediately.
- `restart`: Restarts the service and reloads its saved configuration.

## Commands Executed

### 1. Install packages

```bash
sudo yum install -y iptables iptables-services
```

On CentOS Stream 9, the installed backend package was `iptables-legacy`, which provided the `iptables` command. The `iptables-services` package provided service integration.

### 2. Verify installation

```bash
command -v iptables
iptables --version
rpm -q iptables-legacy iptables-services
```

### 3. Add firewall rules

Allow the Load Balancer:

```bash
sudo iptables -I INPUT 1 -p tcp -s 10.244.226.136 --dport 8085 -j ACCEPT
```

Block everyone else:

```bash
sudo iptables -A INPUT -p tcp --dport 8085 -j DROP
```

### 4. Save firewall rules

```bash
sudo iptables-save | sudo tee /etc/sysconfig/iptables > /dev/null
```

### 5. Enable and start the service

```bash
sudo systemctl enable --now iptables
```

### 6. Verify configuration

```bash
sudo iptables -L INPUT -n -v --line-numbers

sudo grep "8085" /etc/sysconfig/iptables

sudo systemctl is-enabled iptables
sudo systemctl is-active iptables
```

### 7. Reload saved rules on stapp03

After accidentally adding duplicate active rules, reload the saved configuration:

```bash
sudo systemctl restart iptables
sudo iptables -L INPUT -n -v --line-numbers
```

## Expected Firewall Configuration

```text
ACCEPT  tcp  --  10.244.226.136  0.0.0.0/0  tcp dpt:8085
DROP    tcp  --  0.0.0.0/0      0.0.0.0/0  tcp dpt:8085
```

## Important Learnings

- Firewall rules are evaluated sequentially.
- Specific ALLOW rules must precede general BLOCK rules.
- `iptables-save` persists the currently active firewall configuration.
- `iptables-services` restores saved rules through systemd.
- `systemctl enable --now` both enables and starts a service.
- Avoid adding duplicate firewall rules.
- Never flush all firewall rules just to fix one port.

## Completion Status

Configuration and verification succeeded on all three application servers. The final cleanup on `stapp03` reloads its saved rules to remove duplicate active entries.

No reboot was required.

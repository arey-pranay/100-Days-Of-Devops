# Day 6 – Install Cronie and Schedule a Root Cron Job

## Objective

Configure all three Nautilus application servers (`stapp01`, `stapp02`, `stapp03`) in Stratos DC:

1. Install the `cronie` package.
2. Start the `crond` service.
3. Add the following cron job for the `root` user:

```bash
*/5 * * * * echo hello > /tmp/cron_text
```

## 1. Understanding Cron

- **cron:** Linux job-scheduling system that runs commands automatically at specified times.
- **crond:** Background daemon responsible for checking and executing scheduled jobs.
- **crontab:** Table containing scheduled jobs for a particular user.
- **cronie:** Package providing the cron implementation and utilities.

## 2. Understanding the Cron Expression

```cron
*/5 * * * * echo hello > /tmp/cron_text
```

| Field | Value | Meaning |
|---|---|---|
| Minute | `*/5` | Every 5 minutes |
| Hour | `*` | Every hour |
| Day of month | `*` | Every day |
| Month | `*` | Every month |
| Day of week | `*` | Every day of the week |

`*/5` means every five-minute interval: minute 0, 5, 10, 15, and so on.

The command:

```bash
echo hello > /tmp/cron_text
```

- `echo hello`: prints the text `hello`.
- `>`: redirects output to a file, creating it if necessary and overwriting its previous contents.
- `/tmp/cron_text`: destination file.

## 3. Configure All Three Servers

Instead of manually connecting to each server, use an SSH loop from the jump host.

### Server credentials

| Server | SSH username |
|---|---|
| `stapp01` | `tony` |
| `stapp02` | `steve` |
| `stapp03` | `banner` |

### Initial attempt and issue

The first loop used:

```bash
ssh "$user@$server"
```

It connected successfully, but remote `sudo` failed with:

```text
sudo: a terminal is required to read the password
sudo: a password is required
```

**Reason:** SSH was running the remote commands without allocating a terminal. Since `sudo` needed to prompt for a password, it could not proceed.

### Corrected command

The `-t` option forces SSH to allocate a pseudo-terminal (PTY), allowing interactive password prompts.

Run this from the jump host:

```bash
for entry in "stapp01 tony" "stapp02 steve" "stapp03 banner"; do
  set -- $entry
  server=$1
  user=$2

  echo "===== Configuring $server ====="

  ssh -t "$user@$server" '
    sudo yum install -y cronie &&
    sudo systemctl enable --now crond &&
    (sudo crontab -l 2>/dev/null | grep -Fqx "*/5 * * * * echo hello > /tmp/cron_text" ||
     { sudo crontab -l 2>/dev/null; echo "*/5 * * * * echo hello > /tmp/cron_text"; }) | sudo crontab -
  '
done
```

### Command breakdown

| Command / Keyword | Explanation |
|---|---|
| `for entry in ...` | Iterates through the three server and username pairs. |
| `set -- $entry` | Splits the current pair into positional parameters. |
| `$1` | First value: server hostname. |
| `$2` | Second value: SSH username. |
| `ssh -t` | Connects remotely and allocates a pseudo-terminal. |
| `sudo` | Executes commands with administrator privileges. |
| `yum install -y cronie` | Installs the Cronie package and automatically confirms the prompt. |
| `&&` | Runs the next command only if the previous command succeeds. |
| `systemctl enable --now crond` | Enables crond at boot and starts it immediately. |
| `crontab -l` | Lists the current user's cron jobs. |
| `2>/dev/null` | Suppresses error output, such as when no crontab exists yet. |
| `grep -Fqx` | Checks whether the exact cron entry already exists. |
| `||` | Runs the following command if the preceding condition fails. |
| `echo` | Prints the cron entry to standard output. |
| `crontab -` | Reads cron entries from standard input and installs them. |

The existing root crontab is preserved, and the required entry is added only if it is missing.

**Why `sudo crontab`?** Cron jobs are associated with individual users. Using `sudo` ensures the job is installed in the root user's crontab, as required.

## 4. Verify All Servers

Run this from the jump host:

```bash
for entry in "stapp01 tony" "stapp02 steve" "stapp03 banner"; do
  set -- $entry
  echo "===== $1 ====="
  ssh -t "$2@$1" 'hostname; rpm -q cronie; systemctl is-active crond; sudo crontab -l'
done
```

Expected results:

- Correct hostname.
- `cronie` package installed.
- `active` returned by `systemctl is-active crond`.
- Required cron expression visible in root's crontab.

To check whether the job has actually executed, run:

```bash
cat /tmp/cron_text
```

Expected output after the next scheduled execution:

```text
hello
```

You do not need to wait for execution to verify that the cron entry has been installed.

## 5. Important Learnings

1. SSH can execute remote commands, but commands requiring interactive input may need a pseudo-terminal.
2. `ssh -t` allows remote `sudo` password prompts.
3. `systemctl start` starts a service now; `systemctl enable` configures it to start at boot. `enable --now` does both.
4. Every user's crontab is separate. `sudo crontab -e` edits root's schedule.
5. `crontab -` installs entries supplied through standard input.
6. Preserve existing cron jobs when adding new ones; avoid blindly replacing the entire crontab.

## Completion Status

The initial SSH loop connected to all three servers, but the remote commands failed because SSH did not allocate a terminal for `sudo`.

The corrected `ssh -t` loop was provided. **Execution and successful verification of the corrected loop still need to be confirmed.**

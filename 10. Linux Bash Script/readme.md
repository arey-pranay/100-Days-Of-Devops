# Day 10 — Archive Website Content with a Bash Script

## Objective

Create `/scripts/news_archive.sh` on App Server 2 (`stapp02`) to:

1. Create `/archives/xfusioncorp_news.zip` from `/var/www/html/news`.
2. Copy the ZIP archive to `/archives/` on the Nautilus Storage Server (`ststor01`).
3. Copy the file without prompting for a password.
4. Run the script as `steve`, without using `sudo` inside the script.

## Servers and users

| Server | User | Purpose |
|---|---|---|
| `stapp02` | `steve` | Creates the archive and runs the script |
| `ststor01` | `natasha` | Receives the archive |

## Concepts

### 1. ZIP archive

A ZIP archive combines files and directories into one compressed file.

```bash
zip -r /archives/xfusioncorp_news.zip /var/www/html/news
```

- `zip`: Creates a ZIP archive.
- `-r`: Recursively includes the directory and its contents.
- The first path is the archive to create.
- The second path is the directory to archive.

The archive may contain the full directory path (`var/www/html/news/...`). The task allows any internal path layout as long as the website files are included.

### 2. SCP

`scp` securely copies files between machines over SSH.

```bash
scp /archives/xfusioncorp_news.zip natasha@ststor01:/archives/
```

- First argument: source file on `stapp02`.
- `natasha@ststor01`: remote user and host.
- `:/archives/`: destination directory on the storage server.

### 3. SSH key authentication

SSH key authentication lets `steve` connect to `natasha@ststor01` without entering Natasha's account password each time.

- Private key: `/home/steve/.ssh/id_ed25519` — stays on `stapp02`.
- Public key: `/home/steve/.ssh/id_ed25519.pub` — installed for Natasha on `ststor01`.
- `ssh-copy-id` installs the public key in the remote user's `~/.ssh/authorized_keys`.

The private key must not be copied to the storage server or shared.

### 4. Permissions

The observed permissions allowed the script to run as `steve`:

| Path | Permissions | Why it was sufficient |
|---|---:|---|
| `/var/www/html/news` | `755` | `steve` can list and read the website files |
| `/archives` | `777` | `steve` can create the local archive |
| `/scripts` | `777` | `steve` can create the script |
| Website file `index.html` | `644` | `steve` can read the file |

The `zip` package was already installed. It was checked and confirmed with `zip -v`. No package installation was needed.

## Implementation

### 1. Connect to App Server 2

```bash
ssh steve@stapp02
hostname
whoami
```

Expected identity:

```text
stapp02
steve
```

### 2. Check the ZIP package

```bash
zip -v
```

If it is missing, install it manually outside the script:

```bash
sudo yum install -y zip
```

The lab explicitly requires the package to be installed before the script runs. The script itself must not use `sudo`.

### 3. Generate an SSH key for steve

Check for an existing key first:

```bash
ls -la ~/.ssh
```

If no suitable key exists, generate an Ed25519 key:

```bash
ssh-keygen -t ed25519 -C "steve@stapp02"
```

Accept the default path. For unattended copying, use an empty passphrase if permitted by the environment.

Install the public key for Natasha:

```bash
ssh-copy-id natasha@ststor01
```

This setup step prompts for Natasha's password once. It is not part of the archive script.

Test passwordless SSH:

```bash
ssh natasha@ststor01 'hostname; whoami'
```

Expected output:

```text
ststor01
natasha
```

The successful test should not ask for Natasha's password.

### 4. Create the script

Create `/scripts/news_archive.sh`:

```bash
vi /scripts/news_archive.sh
```

Script contents:

```bash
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
```

Make it executable:

```bash
chmod +x /scripts/news_archive.sh
```

### 5. Run the script

Run it as `steve`:

```bash
/scripts/news_archive.sh
```

No `sudo` is used inside the script. The `zip` command creates the local archive, then `scp` transfers it to the storage server.

## Verification

### Verify the local archive on stapp02

```bash
ls -lh /archives/xfusioncorp_news.zip
unzip -l /archives/xfusioncorp_news.zip
```

Observed local archive:

```text
-rw-r--r-- 1 steve steve 588 Dec 3 16:24 /archives/xfusioncorp_news.zip
```

The ZIP listing contained:

- `var/www/html/news/`
- `var/www/html/news/index.html`
- `var/www/html/news/.gitkeep`

This confirms the website content was included.

### Verify the remote archive on ststor01

Connect to the storage server:

```bash
ssh natasha@ststor01
ls -lh /archives/xfusioncorp_news.zip
```

Observed remote archive:

```text
-rw-r--r-- 1 natasha natasha 588 Dec 3 16:24 /archives/xfusioncorp_news.zip
```

The local and remote archives were both present and had the same size.

## Important learnings

- Generate and install the SSH key from the same account that will run the script: `steve`.
- Passwordless SSH is account-specific. A key configured for another user, such as `thor`, does not automatically work for `steve`.
- `ssh-copy-id` is a one-time key installation step; the script uses the installed key through `scp`.
- `chmod +x` makes the script executable.
- `zip -r` includes files inside nested directories.
- `scp` copies the resulting archive to another server securely.
- Do not put `sudo` in the script when the task requires it to run as an ordinary user.
- The `/archives` directories are temporary on the app server, so the remote copy provides a separate location for later validation.

## Result

**Completed and verified.** The script ran as `steve`, created `/archives/xfusioncorp_news.zip` on `stapp02`, and copied it to `/archives/xfusioncorp_news.zip` on `ststor01` as `natasha`. The SSH test succeeded without a password prompt.

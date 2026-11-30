# Day 7 – Configure Passwordless SSH Authentication

## Objective

Configure passwordless SSH access from the `thor` user on the jump host to all three Nautilus application servers using their respective sudo users.

| Server | Remote user |
|---|---|
| `stapp01` | `tony` |
| `stapp02` | `steve` |
| `stapp03` | `banner` |

## 1. Understanding SSH Key-Based Authentication

SSH normally authenticates users using passwords. Key-based authentication uses a pair of cryptographic keys:

- **Private key:** Stored on the jump host. Must remain secret.
- **Public key:** Copied to the remote server.
- **authorized_keys:** File on the remote server containing public keys allowed to authenticate.

When Thor connects, SSH uses the private key to prove ownership of the matching public key.

This eliminates the SSH login password prompt.

## 2. Combined Commands

Run the following commands from the jump host as `thor`.

### Step 1 – Check existing SSH keys

```bash
whoami
ls -la ~/.ssh
```

Look for `id_ed25519` and `id_ed25519.pub`.

### Step 2 – Generate a key pair (only if one does not already exist)

```bash
ssh-keygen -t ed25519 -C "thor@jump-host"
```

- `ssh-keygen`: Generates SSH keys.
- `-t ed25519`: Uses the Ed25519 algorithm.
- `-C`: Adds a descriptive comment.

Press Enter to accept the default file location. Press Enter twice to leave the passphrase empty for unattended authentication.

This generates:

```text
~/.ssh/id_ed25519       # Private key
~/.ssh/id_ed25519.pub   # Public key
```

**Never share or copy the private key to application servers.**

### Step 3 – Copy the public key to all servers

```bash
ssh-copy-id tony@stapp01
ssh-copy-id steve@stapp02
ssh-copy-id banner@stapp03
```

Enter the respective server passwords when prompted.

`ssh-copy-id` installs the public key in the remote user's `~/.ssh/authorized_keys` file.

### Step 4 – Test passwordless SSH

```bash
ssh tony@stapp01 'hostname; whoami'
ssh steve@stapp02 'hostname; whoami'
ssh banner@stapp03 'hostname; whoami'
```

Expected identities:

```text
stapp01
tony

stapp02
steve

stapp03
banner
```

No SSH account password should be requested.

## 3. Combined Command Reference

After confirming that the key already exists or generating it, the key-copying and verification commands can be run together:

```bash
ssh-copy-id tony@stapp01
ssh-copy-id steve@stapp02
ssh-copy-id banner@stapp03

ssh tony@stapp01 'hostname; whoami'
ssh steve@stapp02 'hostname; whoami'
ssh banner@stapp03 'hostname; whoami'
```

The initial `ssh-copy-id` commands require password authentication. The subsequent SSH tests should not.

## 4. Important Concepts

| Concept | Purpose |
|---|---|
| SSH | Secure remote login and command execution |
| Key pair | Public and private keys used for authentication |
| `ssh-keygen` | Generates SSH key pairs |
| `ssh-copy-id` | Installs a public key on a remote account |
| `authorized_keys` | Stores public keys permitted to log in |
| `ed25519` | Modern SSH key algorithm |
| `~/.ssh` | Directory containing SSH configuration and keys |

**Important:** Passwordless SSH does not mean passwordless `sudo`. These are separate authentication mechanisms.

## 5. Completion Checklist

- [ ] SSH key exists for `thor` on the jump host.
- [ ] Public key copied to `tony` on `stapp01`.
- [ ] Public key copied to `steve` on `stapp02`.
- [ ] Public key copied to `banner` on `stapp03`.
- [ ] Passwordless SSH verified on all three servers.

**Completion status:** Pending successful execution and verification.

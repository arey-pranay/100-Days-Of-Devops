# Day 8 – Install Ansible 4.10.0 on the Jump Host

## Objective

Install Ansible version `4.10.0` on the jump host using **pip3 only**.

The Ansible executable must be available globally, meaning all users on the jump host should be able to run Ansible commands.

## 1. Understanding Ansible

**Ansible** is an automation and configuration-management tool used to manage multiple servers from a central machine.

In this task:

- **Jump host:** Acts as the Ansible controller.
- **Managed nodes:** The application servers that Ansible will manage.
- **pip3:** Python 3 package installer used to install Ansible.
- **Global installation:** Makes the Ansible executable available to all system users.

Ansible generally connects to managed servers through SSH and does not require an agent on each server.

## 2. Check Python and pip3

Run these commands on the jump host:

```bash
whoami
hostname
python3 --version
pip3 --version
```

| Command | Purpose |
|---|---|
| `whoami` | Displays the current username. |
| `hostname` | Displays the machine's hostname. |
| `python3 --version` | Checks the installed Python 3 version. |
| `pip3 --version` | Checks whether pip3 is available. |

## 3. Install Ansible 4.10.0

```bash
sudo pip3 install ansible==4.10.0
```

### Command breakdown

| Keyword | Explanation |
|---|---|
| `sudo` | Executes the installation with administrator privileges. |
| `pip3` | Python 3 package installer. |
| `install` | Installs the requested Python package. |
| `ansible` | Package being installed. |
| `==4.10.0` | Installs exactly version 4.10.0. |

### Why use sudo?

Without `sudo`, pip may install the package only for the current user.

Using `sudo` installs Ansible into the system-wide Python environment, making it available to other users.

Do not use `--user`, because that installs packages only for the current user.

## 4. Verify the Installation

### Check Ansible version

```bash
ansible --version
```

The output should identify Ansible version `4.10.0`.

### Check installed package

```bash
pip3 show ansible
```

Expected details include:

```text
Name: ansible
Version: 4.10.0
```

### Check executable location

```bash
which ansible
```

A typical system-wide location is:

```text
/usr/local/bin/ansible
```

This directory is generally included in the system-wide `PATH`.

## 5. Combined Command Reference

```bash
# Check environment
whoami
hostname
python3 --version
pip3 --version

# Install exact Ansible version globally
sudo pip3 install ansible==4.10.0

# Verify installation
ansible --version
pip3 show ansible
which ansible
```

## 6. Important Learnings

1. Ansible uses a controller-and-managed-nodes architecture.
2. The jump host acts as the controller in this task.
3. `pip3` installs Python packages.
4. `==` specifies an exact package version.
5. `sudo` allows a system-wide installation.
6. The executable must be in a directory included in the system-wide `PATH` to be available to all users.

## Completion Checklist

- [ ] Python 3 and pip3 available on jump host.
- [ ] Ansible `4.10.0` installed using pip3.
- [ ] `ansible --version` confirms version `4.10.0`.
- [ ] `pip3 show ansible` confirms the installed package version.
- [ ] Ansible executable is in a globally accessible location.

**Completion status:** Pending successful execution and verification.

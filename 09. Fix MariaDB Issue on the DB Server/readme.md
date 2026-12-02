# Day 9 — Fix MariaDB Service on Database Server

## Objective

Restore the MariaDB service on the Nautilus database server (`stdb01`) after it failed to start.

## Server

- **Host:** `stdb01`
- **User:** `peter`
- **Service:** `mariadb`

## 1. Check the service status

```bash
sudo systemctl status mariadb -l --no-pager
```

The service was in a `failed` state. The status output showed that the MariaDB startup process exited with an error.

## 2. Inspect the MariaDB error log

```bash
sudo tail -50 /var/log/mariadb/mariadb.log
```

The important error was:

```text
Can't create/write to file '/run/mariadb/mariadb.pid'
(Errcode: 13 "Permission denied")
Can't start server: can't create PID file: Permission denied
```

### What this means

- **PID:** Process ID. MariaDB writes its process ID to a file so the service manager and other tools can identify the running process.
- **`/run`:** A temporary filesystem location for runtime data created while the system is running.
- **`/run/mariadb`:** Directory where MariaDB stores runtime files, including its PID file.
- **`Errcode: 13`:** Permission denied. MariaDB did not have the required access to create the PID file.
- **`mysql:mysql`:** The MariaDB service account and group. MariaDB needs appropriate access to its runtime directory.

The database files in `/var/lib/mysql` were owned by `mysql:mysql`. The log identified the problem as access to the runtime directory, not a reason to delete or reinitialize the database.

## 3. Correct the runtime directory ownership and permissions

```bash
sudo chown mysql:mysql /run/mariadb
sudo chmod 755 /run/mariadb
```

Command breakdown:

- `sudo`: Run the command with administrative privileges.
- `chown`: Change ownership.
- `mysql:mysql`: Set the directory owner to user `mysql` and group `mysql`.
- `chmod`: Change permission bits.
- `755`: Owner has read, write and execute permissions (`rwx`); group and others have read and execute (`r-x`).

For a directory, execute permission allows users to traverse/access entries inside it. The owner needs write permission to create the PID file.

## 4. Start and verify MariaDB

```bash
sudo systemctl start mariadb
sudo systemctl status mariadb
sudo systemctl is-active mariadb
```

The service started successfully. `systemctl is-active mariadb` should return:

```text
active
```

## Key learnings

- A service can fail even when its main data directory appears healthy; runtime files and directories matter too.
- Read the service's error log before changing permissions or configuration.
- A PID file records the process ID of a running service.
- `chown` changes ownership; `chmod` changes access permissions.
- Do not delete or reinitialize `/var/lib/mysql` to fix a PID-file permission error.
- `/run` is temporary and is recreated at boot. If the same issue returns after a reboot, inspect how `/run/mariadb` is created and configured so the ownership is corrected persistently.

## Completion

**Completed:** MariaDB started successfully after correcting ownership and permissions on `/run/mariadb`.

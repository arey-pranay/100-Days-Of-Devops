#!/usr/bin/env bash
# Day 9 — Restore MariaDB on stdb01 (spidy login)
# Run this script while logged in to stdb01 as a user with sudo privileges.

set -e

echo "Checking MariaDB service status..."
sudo systemctl status mariadb -l --no-pager || true

echo
echo "Inspecting the MariaDB error log..."
sudo tail -50 /var/log/mariadb/mariadb.log

echo
echo "Checking runtime directory..."
sudo ls -ld /run/mariadb

echo
echo "Correcting runtime directory ownership and permissions..."
sudo chown mysql:mysql /run/mariadb
sudo chmod 755 /run/mariadb

echo
echo "Starting MariaDB..."
sudo systemctl start mariadb

echo
echo "Verifying MariaDB..."
sudo systemctl status mariadb --no-pager
sudo systemctl is-active mariadb

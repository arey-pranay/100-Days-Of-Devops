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

# Generate key (only if needed)
ssh-keygen -t ed25519 -C "thor@jump-host"

# Copy public key to all servers
ssh-copy-id tony@stapp01
ssh-copy-id steve@stapp02
ssh-copy-id banner@stapp03

# Verify passwordless access
ssh tony@stapp01 'hostname; whoami'
ssh steve@stapp02 'hostname; whoami'
ssh banner@stapp03 'hostname; whoami'

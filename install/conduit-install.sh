#!/usr/bin/env bash

# Copyright (c) 2021-2026 community-scripts ORG
# Author: protronic
# License: MIT | https://github.com/community-scripts/DevScripts/raw/main/LICENSE
# Source: https://conduit.rs/

source /dev/stdin <<<"$FUNCTIONS_FILE_PATH"
color
verb_ip6
catch_errors
setting_up_container
network_check
update_os

var_server_name="$(prompt_input_required "Matrix server name, cannot be changed later (for example example.com)" "$(hostname)" 120 "var_server_name")"
var_server_name="${var_server_name,,}"
if [[ ! "$var_server_name" =~ ^[a-z0-9]([a-z0-9.-]*[a-z0-9])?(:[0-9]{1,5})?$ ]]; then
  msg_error "Invalid Matrix server name '${var_server_name}'. Set var_server_name to a DNS name such as example.com."
  exit 64
fi

CONDUIT_VERSION="$(get_latest_gitlab_release "famedly/conduit")"
fetch_and_deploy_from_url "https://gitlab.com/api/v4/projects/famedly%2Fconduit/jobs/artifacts/master/raw/$(arch_resolve "x86_64" "aarch64")-unknown-linux-musl?job=artifacts" /opt/conduit conduit
cat <<EOF >~/.conduit
${CONDUIT_VERSION}
EOF

msg_info "Configuring Conduit"
mkdir -p /opt/conduit_data/db
cat <<EOF >/opt/conduit_data/conduit.toml
[global]
server_name = "${var_server_name}"
database_backend = "rocksdb"
database_path = "/opt/conduit_data/db/"
address = "0.0.0.0"
port = 6167
max_request_size = 20_000_000
allow_registration = true
registration_token = "${var_registration_token:-$(random_password 32)}"
allow_federation = true
trusted_servers = ["matrix.org"]
EOF
chmod 700 /opt/conduit_data
chmod 600 /opt/conduit_data/conduit.toml
msg_ok "Configured Conduit"

msg_info "Creating Service"
cat <<EOF >/etc/systemd/system/conduit.service
[Unit]
Description=Conduit Matrix Server
After=network.target

[Service]
Type=simple
User=root
Environment=CONDUIT_CONFIG=/opt/conduit_data/conduit.toml
ExecStart=/opt/conduit/conduit
Restart=on-failure
RestartSec=5

[Install]
WantedBy=multi-user.target
EOF
systemctl enable -q --now conduit
msg_ok "Created Service"

motd_ssh
customize
cleanup_lxc

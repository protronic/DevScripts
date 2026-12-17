#!/usr/bin/env bash

# Copyright (c) 2021-2026 community-scripts ORG
# Author: protronic
# License: MIT | https://github.com/community-scripts/DevScripts/raw/main/LICENSE
# Source: https://tuwunel.chat/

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

msg_info "Configuring Tuwunel"
mkdir -p /etc/tuwunel
cat <<EOF >/etc/tuwunel/tuwunel.toml
[global]
server_name = "${var_server_name}"

[global.http.listen]
address = "0.0.0.0"
port = 8008

[global.registration]
enable = true
token = "${var_registration_token:-$(random_password 32)}"
EOF
chmod 640 /etc/tuwunel/tuwunel.toml
msg_ok "Configured Tuwunel"

# the package starts the service on install, so the config is written first and kept
DPKG_FORCE_CONFOLD=1 fetch_and_deploy_gh_release "tuwunel" "matrix-construct/tuwunel" "binary" "latest" "" "*-$(arch_resolve "x86_64-v1" "aarch64-v8")-linux-gnu-tuwunel.deb"

msg_info "Starting Tuwunel"
systemctl enable -q --now tuwunel
msg_ok "Started Tuwunel"

motd_ssh
customize
cleanup_lxc

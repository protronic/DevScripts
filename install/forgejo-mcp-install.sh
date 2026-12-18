#!/usr/bin/env bash

# Copyright (c) 2021-2026 community-scripts ORG
# Author: protronic
# License: MIT | https://github.com/community-scripts/DevScripts/raw/main/LICENSE
# Source: https://git.b4mad.industries/agentic-forges/forgejo-mcp

source /dev/stdin <<<"$FUNCTIONS_FILE_PATH"
color
verb_ip6
catch_errors
setting_up_container
network_check
update_os

if [[ -z "${var_forgejo_url:-}" ]]; then
  read -r -p "${TAB3}Forgejo URL (e.g. https://forgejo.example.org): " var_forgejo_url || true
fi
var_forgejo_url="${var_forgejo_url%/}"
if [[ ! "$var_forgejo_url" =~ ^https?://[^[:space:]/]+(/[^[:space:]]*)?$ ]]; then
  msg_error "No valid Forgejo URL provided ('${var_forgejo_url}'). Set var_forgejo_url to an address such as https://forgejo.example.org."
  exit 64
fi

FORGEJO_MCP_VERSION="${var_appversion:-$(get_latest_gh_tag "goern/forgejo-mcp")}"
fetch_and_deploy_from_url "https://git.b4mad.industries/agentic-forges/forgejo-mcp/releases/download/${FORGEJO_MCP_VERSION}/forgejo-mcp_${FORGEJO_MCP_VERSION#v}_linux_$(arch_resolve).tar.gz" /opt/forgejo-mcp
cat <<EOF >~/.forgejo-mcp
${FORGEJO_MCP_VERSION}
EOF

msg_info "Configuring Forgejo MCP"
cat <<EOF >/opt/forgejo-mcp/.env
FORGEJO_URL=${var_forgejo_url}
FORGEJO_MCP_HOST=0.0.0.0
FORGEJO_MCP_ALLOWED_HOSTS=${LOCAL_IP},$(hostname)${var_allowed_hosts:+,${var_allowed_hosts}}
EOF
msg_ok "Configured Forgejo MCP"

msg_info "Creating Forgejo MCP Service"
cat <<EOF >/etc/systemd/system/forgejo-mcp.service
[Unit]
Description=Forgejo MCP Server
Wants=network-online.target
After=network-online.target

[Service]
Type=simple
User=root
EnvironmentFile=/opt/forgejo-mcp/.env
ExecStart=/opt/forgejo-mcp/forgejo-mcp --transport http
Restart=on-failure
RestartSec=5

[Install]
WantedBy=multi-user.target
EOF
systemctl enable -q --now forgejo-mcp
msg_ok "Created Forgejo MCP Service"

motd_ssh
customize
cleanup_lxc

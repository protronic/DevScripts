#!/usr/bin/env bash
_CS_DEFAULT_URL="https://raw.githubusercontent.com/community-scripts/DevScripts/main"
_cs_boot="${COMMUNITY_SCRIPTS_CORE_DIR:-$(dirname "${BASH_SOURCE[0]}")/../../core}/core/build.func"
source "$_cs_boot" 2>/dev/null || source <(curl -fsSL "${COMMUNITY_SCRIPTS_CORE_URL:-https://raw.githubusercontent.com/community-scripts/core/main}/core/build.func")

# Copyright (c) 2021-2026 community-scripts ORG
# Author: protronic
# License: MIT | https://github.com/community-scripts/DevScripts/raw/main/LICENSE
# Source: https://git.b4mad.industries/agentic-forges/forgejo-mcp

APP="Forgejo-MCP"
var_tags="${var_tags:-mcp;ai;git}"
var_cpu="${var_cpu:-1}"
var_ram="${var_ram:-512}"
var_disk="${var_disk:-2}"
var_os="${var_os:-debian}"
var_version="${var_version:-13}"
#var_arm64="${var_arm64:-no}" # unset = ask the user; set yes/no only when verified
var_unprivileged="${var_unprivileged:-1}"

export var_forgejo_url="${var_forgejo_url:-}"
export var_allowed_hosts="${var_allowed_hosts:-}"

header_info "$APP"
variables
color
catch_errors

function update_script() {
  header_info
  check_container_storage
  check_container_resources

  if [[ ! -x /opt/forgejo-mcp/forgejo-mcp ]]; then
    msg_error "No ${APP} Installation Found!"
    exit
  fi

  if check_for_gh_tag "forgejo-mcp" "goern/forgejo-mcp"; then
    msg_info "Stopping Forgejo MCP"
    systemctl stop forgejo-mcp
    msg_ok "Stopped Forgejo MCP"

    CLEAN_INSTALL=1 CLEAN_INSTALL_KEEP=".env" fetch_and_deploy_from_url "https://git.b4mad.industries/agentic-forges/forgejo-mcp/releases/download/${CHECK_UPDATE_RELEASE}/forgejo-mcp_${CHECK_UPDATE_RELEASE#v}_linux_$(arch_resolve).tar.gz" /opt/forgejo-mcp
    cat <<EOF >~/.forgejo-mcp
${CHECK_UPDATE_RELEASE}
EOF

    msg_info "Starting Forgejo MCP"
    systemctl start forgejo-mcp
    msg_ok "Started Forgejo MCP"
    msg_ok "Updated successfully!"
  fi
  exit
}

if [[ -n "${mode:-}" ]]; then
  if [[ -z "${var_forgejo_url:-}" ]]; then
    msg_error "var_forgejo_url is required for unattended installs."
    exit 64
  fi
fi

start
build_container
description

msg_ok "Completed Successfully!\n"
echo -e "${CREATING}${GN}${APP} setup has been successfully initialized!${CL}"
echo -e "${INFO}${YW}Access it using the following URL:${CL}"
echo -e "${GATEWAY}${BGN}http://${IP}:8080/mcp${CL}"

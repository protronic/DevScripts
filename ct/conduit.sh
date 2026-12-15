#!/usr/bin/env bash
_CS_DEFAULT_URL="https://raw.githubusercontent.com/community-scripts/DevScripts/main"
_cs_boot="${COMMUNITY_SCRIPTS_CORE_DIR:-$(dirname "${BASH_SOURCE[0]}")/../../core}/core/build.func"
source "$_cs_boot" 2>/dev/null || source <(curl -fsSL "${COMMUNITY_SCRIPTS_CORE_URL:-https://raw.githubusercontent.com/community-scripts/core/main}/core/build.func")

# Copyright (c) 2021-2026 community-scripts ORG
# Author: protronic
# License: MIT | https://github.com/community-scripts/DevScripts/raw/main/LICENSE
# Source: https://conduit.rs/

APP="Conduit"
var_tags="${var_tags:-matrix;chat;communication}"
var_cpu="${var_cpu:-1}"
var_ram="${var_ram:-1024}"
var_disk="${var_disk:-8}"
var_os="${var_os:-debian}"
var_version="${var_version:-13}"
#var_arm64="${var_arm64:-no}" # unset = ask the user; set yes/no only when verified
var_unprivileged="${var_unprivileged:-1}"

export var_server_name="${var_server_name:-}"
export var_registration_token="${var_registration_token:-}"

header_info "$APP"
variables
color
catch_errors

function update_script() {
  header_info
  check_container_storage
  check_container_resources

  if [[ ! -x /opt/conduit/conduit ]]; then
    msg_error "No ${APP} Installation Found!"
    exit
  fi

  if check_for_gl_release "conduit" "famedly/conduit"; then
    msg_info "Stopping Conduit"
    systemctl stop conduit
    msg_ok "Stopped Conduit"

    fetch_and_deploy_from_url "https://gitlab.com/api/v4/projects/famedly%2Fconduit/jobs/artifacts/master/raw/$(arch_resolve "x86_64" "aarch64")-unknown-linux-musl?job=artifacts" /opt/conduit conduit
    cat <<EOF >~/.conduit
${CHECK_UPDATE_RELEASE#v}
EOF

    msg_info "Starting Conduit"
    systemctl start conduit
    msg_ok "Started Conduit"
    msg_ok "Updated successfully!"
  fi
  exit
}

start
build_container
description

msg_ok "Completed Successfully!\n"
echo -e "${CREATING}${GN}${APP} setup has been successfully initialized!${CL}"
echo -e "${INFO}${YW}Access it using the following URL:${CL}"
echo -e "${GATEWAY}${BGN}http://${IP}:6167${CL}"
echo -e "${INFO}${YW}Registration token: registration_token in /opt/conduit_data/conduit.toml (inside the container)${CL}"

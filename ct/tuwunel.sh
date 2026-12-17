#!/usr/bin/env bash
_CS_DEFAULT_URL="https://raw.githubusercontent.com/community-scripts/DevScripts/main"
_cs_boot="${COMMUNITY_SCRIPTS_CORE_DIR:-$(dirname "${BASH_SOURCE[0]}")/../../core}/core/build.func"
source "$_cs_boot" 2>/dev/null || source <(curl -fsSL "${COMMUNITY_SCRIPTS_CORE_URL:-https://raw.githubusercontent.com/community-scripts/core/main}/core/build.func")

# Copyright (c) 2021-2026 community-scripts ORG
# Author: protronic
# License: MIT | https://github.com/community-scripts/DevScripts/raw/main/LICENSE
# Source: https://tuwunel.chat/

APP="Tuwunel"
var_tags="${var_tags:-matrix;chat;communication}"
var_cpu="${var_cpu:-2}"
var_ram="${var_ram:-2048}"
var_disk="${var_disk:-10}"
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

  if [[ ! -x /usr/sbin/tuwunel ]]; then
    msg_error "No ${APP} Installation Found!"
    exit
  fi

  if check_for_gh_release "tuwunel" "matrix-construct/tuwunel"; then
    msg_info "Stopping Tuwunel"
    systemctl stop tuwunel
    msg_ok "Stopped Tuwunel"

    DPKG_FORCE_CONFOLD=1 fetch_and_deploy_gh_release "tuwunel" "matrix-construct/tuwunel" "binary" "latest" "" "*-$(arch_resolve "x86_64-v1" "aarch64-v8")-linux-gnu-tuwunel.deb"

    msg_info "Starting Tuwunel"
    systemctl start tuwunel
    msg_ok "Started Tuwunel"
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
echo -e "${GATEWAY}${BGN}http://${IP}:8008${CL}"
echo -e "${INFO}${YW}Registration token: token in /etc/tuwunel/tuwunel.toml (inside the container)${CL}"

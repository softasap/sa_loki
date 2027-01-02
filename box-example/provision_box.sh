#!/bin/bash

# Env-driven provisioner. Set REMOTE_HOST (and optionally BOX_DEPLOY_USER /
# BOX_DEPLOY_PASS) before invoking, e.g.:
#   REMOTE_HOST=1.2.3.4 BOX_DEPLOY_USER=ubuntu ./provision_box.sh

WORKSPACE=$(
  cd $(dirname "$0")
  pwd
)

BOX_PLAYBOOK=$WORKSPACE/box.yml
BOX_ADDRESS=$REMOTE_HOST
BOX_USER=${BOX_DEPLOY_USER:-ubuntu}
BOX_PWD=$BOX_DEPLOY_PASS
ENVIRONMENT=${ENVIRONMENT:-default}
BOX_TARGET=${BOX_TARGET:-$(grep "hosts:" $BOX_PLAYBOOK | head -1 | awk {'print $3'})}

# Write safe shell scripts
set -euf -o pipefail
# Keep environment clean
export LC_ALL="C"
readonly TMP_INVENTORY="/tmp/$$.inventory"

# Cleanup on exit
trap 'rm -f ${TMP_INVENTORY}' EXIT SIGHUP SIGINT SIGQUIT SIGPIPE SIGTERM

if [[ -z "$BOX_ADDRESS" ]]; then
    echo "REMOTE_HOST is not set — point it at your target host." >&2
    exit 1
fi

if [[ -d $BOX_ADDRESS || -f $BOX_ADDRESS ]]; then
    echo "$BOX_ADDRESS used as inventory"
    BOX_INVENTORY=$BOX_ADDRESS
else
    echo "$BOX_ADDRESS used as direct address of the host, generating temporary inventory"
    BOX_INVENTORY=$TMP_INVENTORY
    echo "[${BOX_TARGET}]" > $TMP_INVENTORY
    echo "${BOX_ADDRESS} ansible_user=${BOX_USER} ansible_password=${BOX_PWD}" >> $TMP_INVENTORY
    cat $TMP_INVENTORY
fi

ansible-playbook $BOX_PLAYBOOK \
-v \
-i $BOX_INVENTORY \
-e box_address="${BOX_ADDRESS}" \
-e env=$ENVIRONMENT

#!/bin/bash
SCRIPT_PATH="$(dirname "$(readlink -f "$0")")"
ROOT_PATH="$(dirname "$SCRIPT_PATH")"

cd ${ROOT_PATH}
${ROOT_PATH}/bin/gateway
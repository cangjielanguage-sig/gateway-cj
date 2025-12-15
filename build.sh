#!/bin/bash
SCRIPT_PATH="$(dirname "$(readlink -f "$0")")"
cd ${SCRIPT_PATH}

VERSION=1.0.1

cjpm clean
cjpm build -o gateway

cd target
mkdir -p gateway/bin gateway/resources
cp release/bin/gateway gateway/bin
cp -r ../resources/* gateway/resources/
cp -r ../sbin/* gateway/bin/
chmod +x gateway/bin/*

tar -zcvf gateway-${VERSION}-$(arch).tar.gz gateway

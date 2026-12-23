#!/bin/sh
set -e

mkdir -p /data/camkeep/config /media/camkeep/records

# 把 HA 管理的持久化目录映射到 CamKeep 期望的 /app/config 与 /app/records
rm -rf /app/config /app/records
ln -s /data/camkeep/config /app/config
ln -s /media/camkeep/records /app/records

# 从 Supervisor 的 options.json 读取初始管理员密码
if [ -f /data/options.json ]; then
  PASSWORD=$(sed -n 's/.*"auth_password"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p' /data/options.json | head -n 1)
  [ -n "$PASSWORD" ] && export CAMKEEP_AUTH_PASSWORD="$PASSWORD"
fi

export TZ="${TZ:-Asia/Shanghai}"
cd /app
exec ./camkeep

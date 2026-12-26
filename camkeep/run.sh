#!/bin/sh
set -e

mkdir -p /data/camkeep/config /media/camkeep/records

# 把 HA 管理的持久化目录映射到 CamKeep 期望的 /app/config 与 /app/records
rm -rf /app/config /app/records
ln -s /data/camkeep/config /app/config
ln -s /media/camkeep/records /app/records

# 适配 Home Assistant Ingress（侧边栏）：让前端识别 /api/hassio_ingress/<token> 前缀
if [ -f /app/template/index.html ] && grep -q "startsWith('/app/camkeep')" /app/template/index.html; then
  sed -i "s#var prefix = path.startsWith('/app/camkeep') ? '/app/camkeep' : '';#var m = path.match(/^\\\\/api\\\\/hassio_ingress\\\\/[^\\\\/]+/); var prefix = m ? m[0] : (path.startsWith('/app/camkeep') ? '/app/camkeep' : '');#" /app/template/index.html
fi

# 隐藏云台面板（hide_ptz option，默认开；非云台摄像头用不到）
HIDE_PTZ="true"
if [ -f /data/options.json ]; then
  P=$(sed -n 's/.*"hide_ptz"[[:space:]]*:[[:space:]]*\([a-z]*\).*/\1/p' /data/options.json | head -n 1)
  [ -n "$P" ] && HIDE_PTZ="$P"
fi
if [ "$HIDE_PTZ" = "true" ] && [ -f /app/template/index.html ] && ! grep -q "camkeep-hide-ptz" /app/template/index.html; then
  sed -i 's|</head>|<style id="camkeep-hide-ptz">#ptz-panel,#mobilePtzDock{display:none!important}</style></head>|' /app/template/index.html
fi

# 手机全屏自动横屏（页面末尾追加 tweaks：横屏兜底 CSS + orientation.lock 脚本）
if [ -f /app/camkeep-tweaks.html ] && [ -f /app/template/index.html ] && ! grep -q "camkeep-mobile-tweaks" /app/template/index.html; then
  cat /app/camkeep-tweaks.html >> /app/template/index.html
fi

# 单摄像头时自动选中（录像页不再提示「请先选择实时节点」）
CN=/app/static/js/camera-nodes.js
if [ -f "$CN" ] && ! grep -q "camkeep-autoselect" "$CN"; then
  LN=$(grep -n -F "cameras.length === 0 && !currentSelectedCam" "$CN" | head -n 1 | cut -d: -f1)
  if [ -n "$LN" ]; then
    INSERT='        if (cameras.length === 1 && !currentSelectedCam) { /* camkeep-autoselect */ try { selectCamera(cameras[0][0]); } catch (e) {} }'
    { head -n "$LN" "$CN"; echo "$INSERT"; tail -n +$((LN + 1)) "$CN"; } > /tmp/camera-nodes.js
    cat /tmp/camera-nodes.js > "$CN"
    echo "[camkeep] autoselect single camera patch applied at line $LN"
  fi
fi

# 主题写死「原始」：不加载拟态样式表
if [ -f /app/template/index.html ] && grep -q 'id="neuStyle"' /app/template/index.html; then
  sed -i '/id="neuStyle"/d' /app/template/index.html
fi

# 从 Supervisor 的 options.json 读取管理员密码；留空表示免登录（家里人打开即看）
PASSWORD=""
if [ -f /data/options.json ]; then
  PASSWORD=$(sed -n 's/.*"auth_password"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p' /data/options.json | head -n 1)
fi

if [ -n "$PASSWORD" ]; then
  export CAMKEEP_AUTH_PASSWORD="$PASSWORD"
else
  # 免登录模式：清掉旧版本可能留下的用户文件，否则仍会弹登录页
  rm -f /app/config/users.json
fi

export TZ="${TZ:-Asia/Shanghai}"
cd /app
exec ./camkeep

# CamKeep 中文 NVR

基于 [CamKeep](https://github.com/r0n9/camkeep)（MIT）打包的 Home Assistant OS 加载项。

- 全中文界面，支持手机端
- ONVIF 摄像头事件触发录像（也支持本地帧差自动回退）
- 录像保存在 `/media/camkeep/records`（不进 HA 备份）
- 配置保存在 `/data/camkeep/config`

## 安装

设置 → 加载项 → 加载项商店 → ⋮ → 仓库，添加：

```
https://github.com/Letsgodancing/ha-camkeep-addons
```

安装并启动 CamKeep，打开 Web UI：`http://HA_IP:9110`，账号 `admin`，密码为加载项配置里的 `auth_password`（默认 `admin`）。

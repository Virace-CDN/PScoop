```pwsh
scoop bucket add pscoop https://github.com/Virace-CDN/PScoop
scoop install pscoop/<manifestname>
```

清单位于 `bucket/`，共享安装与卸载方法位于 `scripts/Utils.psm1`。
检查版本使用 `./bin/checkver.ps1 <manifestname>`；`./bin/test.ps1` 运行 Scoop 测试，需要脚本声明的 Pester 和 BuildHelpers 模块。

## 当前维护的清单

安装时将上方的 `<manifestname>` 替换为表中的清单名，例如 `scoop install pscoop/chrome`。

| 类别 | 清单名 |
| --- | --- |
| 浏览器 | `chrome`、`chrome-beta`、`chrome-canary`、`firefox-cn` |
| 浏览器工具 | `chromeplus`、`browser-tamer` |
| 即时通信 | `qq-nt`、`weixin` |
| 视频与直播 | `concat`、`douyin`、`douyu`、`openreel` |
| 音乐 | `neteasemusic`、`sodamusic` |
| 开发与实用工具 | `uv`、`fast-hasher` |
| 字体 | `LXGW-Bright-Code`、`LXGW-Bright-Code-GB`、`LXGW-Bright-Code-TC` |

## 视频编辑器的便携配置

两个清单都直接解包 Windows x64 安装程序，不迁移原有的 AppData 数据。更新时请用 `scoop update concat` 或 `scoop update openreel`。

- **Concat** 识别程序旁的 `portable` 目录。设置、最近项目列表和下载的模型保存在 `persist\concat\portable`。新建项目默认保存在桌面的 `Concat` 目录。
- **OpenReel** 通过 `openreel` 命令或 Scoop 快捷方式启动时，用户数据保存在 `persist\openreel\User Data`。直接双击 `OpenReel.exe` 会使用默认配置目录。
  安装时将 `%USERPROFILE%\.openreel` 中已有的文件迁入 `persist\openreel\.openreel`，并在原位置创建目录联接。MCP 客户端仍可按默认路径读取连接文件。普通卸载会移除联接，保留持久化数据。

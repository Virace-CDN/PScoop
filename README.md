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
| 视频与直播 | `douyin`、`douyu` |
| 音乐 | `neteasemusic`、`sodamusic` |
| 开发与实用工具 | `uv`、`fast-hasher` |
| 字体 | `LXGW-Bright-Code`、`LXGW-Bright-Code-GB`、`LXGW-Bright-Code-TC` |

# 生产力工具箱

[打开工具箱](https://orbitseed.github.io/productivity-tools/) · [反馈问题](https://github.com/orbitseed/productivity-tools/issues)

收集日常工作中用得上的小工具。每个工具的源文件独立存放在 tools 下，分享页和下载包位于 docs。

## 桌面倒计时 · Windows

[下载 ZIP](https://orbitseed.github.io/productivity-tools/DesktopCountdown.zip) · [查看源码](tools/desktop-countdown/Countdown.cmd)

解压后双击 Countdown.cmd，输入名称、开始和截止时间，点击「保存并开始」。时间格式为 YYYY-MM-DD HH:mm。支持置顶、拖动、进度条及右侧多行文字。点击 × 退出。

使用 Windows PowerShell 和 WPF。配置保存在本机 %LOCALAPPDATA%\OrbitDayWidget-v1.xml。

更新源码后，在仓库根目录运行以下 PowerShell 命令同步下载包。

    Compress-Archive -Path tools/desktop-countdown/Countdown.cmd -DestinationPath docs/DesktopCountdown.zip -Force

# 音转 · YinZhuan

把 Mac 上可读取的音频批量保存为 MP3。全程本地运行，无需安装 Python、剪映或 FFmpeg。
🎵 音转｜轻量级 macOS 本地音频格式转换工具，支持批量转换 MP3、MP3.TMP、WAV、M4A，离线运行，保护隐私。
## 下载与使用

在本仓库 Releases 中下载 YinZhuan-1.0.0-macOS.zip，解压后把「音转」移到应用程序。支持 macOS 12 或更高版本，包含 Apple 芯片与 Intel 两种架构。应用仅有本地签名，未经 Apple 公证。若系统阻止打开，请先核实来源和 SHA-256，再在「系统设置 → 隐私与安全性」中查看是否可单独允许打开，或自行编译。

1. 点击「选择文件」，按住 Command 多选，也可以拖入窗口。
2. 等待处理完成。输出在各自原文件旁，重名时自动编号。
3. 点击「在访达中显示」定位最后一份成功输出。

| 输入 | 处理方式 |
| --- | --- |
| 完整 MP3，包括扩展名为 .mp3.tmp 的 MP3 | 按原字节复制 |
| 系统能读取的 WAV、AIFF、M4A 等 | 通过 afconvert 和 LAME 转成 44.1 kHz、双声道、256 kbps MP3 |
| 加密 NCM | 跳过，不提供解密功能 |
| 损坏或下载中的文件 | 可能失败或只输出可读部分，无法恢复缺失内容 |

请仅处理有权使用的音频。转码可能丢失封面和标签。源文件夹需可写，并预留临时 WAV 所需空间。转换期间请勿退出应用。

## 从源码构建

安装 Xcode Command Line Tools 后，在仓库根目录运行 `bash build.sh`。输出位于 dist/音转.app。使用 Swift 5.10 和 macOS 14 SDK 构建过。删除 cache 后可重新构建编码器。

## 第三方组件

应用通过独立进程调用 [LAME 3.100](https://lame.sourceforge.io/)，版权归 LAME 项目贡献者所有。原始源码来自 [Debian 源码包](https://deb.debian.org/debian/pool/main/l/lame/lame_3.100.orig.tar.gz)，未修改。源码及许可见 vendor/lame.tar.gz 和 vendor/COPYING，发布版内也在 Contents/Resources 中提供。encoder.sh 包含构建步骤。应用自身代码的许可由作者保留，第三方组件遵循各自许可。

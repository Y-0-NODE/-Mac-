# 音转 v1.0.0 · Mac 本地批量转 MP3

下载 YinZhuan-1.0.0-macOS.zip，解压后把「音转」放进应用程序。支持 macOS 12+，内含 Apple Silicon 和 Intel 二进制文件。已在 Apple Silicon 上测试转换逻辑，Intel 版尚未实机验证。

- 支持拖入文件或多选，结果与原件保存在同一文件夹。
- 真正的 MP3 直接复制，其他系统可读音频转为 256 kbps MP3。
- 不覆盖原件，不上传音频。无法解密 NCM，也无法补齐未下载的数据。

应用尚未经过 Apple 公证。请核实来源，使用终端运行 `shasum -a 256 YinZhuan-1.0.0-macOS.zip` 并核对下方校验值。如被系统阻止，可在「隐私与安全性」查看单独允许选项，或从源码构建。

    ff564cf032327326017af8286a76acd639e34ef259c6c4ff9a031d0ce94f632e  YinZhuan-1.0.0-macOS.zip

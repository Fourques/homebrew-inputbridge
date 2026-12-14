# InputBridge for Homebrew

[Website](https://fourques.github.io/InputBridge/) · [Source and build guide](https://github.com/Fourques/InputBridge) · [安装与配对](https://github.com/Fourques/InputBridge/blob/main/docs/Installation.md)

Project-maintained tap for Apple Silicon Macs. **File and image clipboard sharing only.** For keyboard, mouse and native drag, build the [desktop package](https://github.com/Fourques/InputBridge/blob/main/docs/Quickstart.md).

适用于 Apple Silicon Mac。此配方仅提供文件和图片剪贴板共享，使用独立配置，不添加开机自启。请先退出其他 InputBridge 实例。需要键鼠和拖放时请[构建桌面版](https://github.com/Fourques/InputBridge/blob/main/docs/Packaging.md)。

```sh
brew tap fourques/inputbridge
brew install fourques/inputbridge/inputbridge
inputbridge
```

Pair only on a trusted LAN. Copied files and images can reach all directly paired peers before paste. 复制敏感内容前请暂停共享。

```sh
brew test fourques/inputbridge/inputbridge
brew uninstall fourques/inputbridge/inputbridge
brew untap fourques/inputbridge
```

Uninstall keeps user data in `~/Library/Application Support/InputBridge Files`. Formula and application source are licensed under GPL-3.0-or-later.

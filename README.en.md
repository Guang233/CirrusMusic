<p align="center"><img src="ui/app/icons/cirrus-256.png" width="128" alt="Cirrus"></p>

<p align="center">
  <a href="https://github.com/Guang233/CirrusMusic/stargazers"><img alt="Stars" src="https://img.shields.io/github/stars/Guang233/CirrusMusic?style=flat-square&logo=github" /></a>
  <a href="https://github.com/Guang233/CirrusMusic/releases"><img alt="Release" src="https://img.shields.io/github/v/release/Guang233/CirrusMusic?style=flat-square" /></a>
  <a href="https://github.com/Guang233/CirrusMusic/releases"><img alt="Downloads" src="https://img.shields.io/github/downloads/Guang233/CirrusMusic/total?style=flat-square" /></a>
  <a href="https://www.qt.io/"><img alt="Qt" src="https://img.shields.io/badge/Qt-6.10%2B-41CD52?style=flat-square&logo=qt&logoColor=white" /></a>
</p>

<p align="center"><a href="README.md">简体中文</a> | <b>English</b></p>

# Cirrus

Cirrus is an unofficial desktop client for NetEase Cloud Music, built with C++ and Qt Quick, made for Linux first. The interface follows Material 3 Expressive and works fully from the keyboard.

> [!NOTE]
> The app itself is only available in Chinese. This page gives menu and setting names in English, with the Chinese label where you need to find it.

![Home page](packaging/screenshots/home-dark.png)

| Side player | Player page (Material style) |
| --- | --- |
| ![Side player](packaging/screenshots/side-player.png) | ![Player page (Material style)](packaging/screenshots/player-material.png) |

| Player page (light) | Player page (dark) |
| --- | --- |
| ![Player page (light)](packaging/screenshots/player-light.png) | ![Player page (dark)](packaging/screenshots/player-dark.png) |

## Features

- **Discover and search**: recommended playlists, playlist categories, charts, artists, new albums, daily recommendations and Personal FM; search for songs, artists, albums, playlists, podcasts and podcast episodes.
- **Library**: playlists you created or saved, liked songs, saved albums and artists, recently played, listening rankings; like songs, save playlists, follow, create playlists.
- **Cloud drive**: play and find the songs in your cloud drive and see the space used; upload local music (drag it in; files the server already has are added instantly), delete, correct or remove a song match.
- **Playback**: its own audio engine that plays while downloading and seeks precisely, with a song cache whose size you can limit; choice of audio quality, volume normalization; gapless playback, or smart mixing that moves between songs by beat and key.
- **Podcasts**: play podcast programs and episodes; your listening history syncs to NetEase.
- **Player page**: two styles: a flowing light background that changes with the cover, or a Material style colored entirely from the cover; word-by-word lyrics, translations and romanization, and a play queue you can reorder by dragging.
- **Side player**: the floating player bar can dock to the right of the window, with the cover, the controls, and the lyrics or the songs up next; you choose which buttons the bar has.
- **Listen together**: listen to the same playlist with a friend (on the NetEase Cloud Music app or Cirrus); changing songs, pausing and seeking stay in sync.
- **Listening history**: syncs to NetEase's recently played, listening rankings and listening footprint; there is also a local dashboard of listening statistics.
- **Sharing**: copy links to playlists, albums, artists, podcasts, users or songs, with text you can customize.
- **Desktop integration**:
  - media keys and system media controls (MPRIS), tray icon, single instance;
  - "Open in client" on NetEase's web pages opens Cirrus (by default on Linux, optional when installing on Windows);
  - can provide the playback state and timed lyrics to desktop lyrics, status bars and other programs (Linux, off by default, see [below](#reading-the-playback-state-from-other-programs));
  - can keep the screen from locking or turning off on its own while playing (off by default);
  - colors from the cover or a theme color of your choice, light and dark;
  - tells you about new versions (asks GitHub; can be turned off).
- **Sign-in**: QR code, phone number (verification code or password) or email; the sign-in is kept in the system keyring.

## Installation

Download from [Releases](https://github.com/Guang233/CirrusMusic/releases):

| System | File | How to install |
| --- | --- | --- |
| Ubuntu 22.04 / Debian 12 or later | `cirrus_<version>_amd64.deb` | `sudo apt install ./cirrus_<version>_amd64.deb` |
| Other Linux (x86_64, glibc ≥ 2.35) | `Cirrus-<version>-x86_64.AppImage` | `chmod +x Cirrus-*.AppImage`, then run it |
| Windows 10 / 11 | `Cirrus-<version>-windows-x64-setup.exe` | Run the installer; or unpack the portable `Cirrus-<version>-windows-x64.zip` and run it from there |
| macOS 15 or later (Apple Silicon, preview) | `Cirrus-<version>-macos-arm64.dmg` | Open the dmg and drag Cirrus into Applications |

- The deb and the AppImage bundle Qt and FFmpeg and don't depend on the system's versions.
- The sign-in is kept in the system keyring (GNOME Keyring, KWallet, etc.). Cirrus also works without a keyring service, but you then have to sign in at every start.
- The Windows installer is not signed, so SmartScreen may stop it the first time: click "More info → Run anyway".
- The macOS version is a preview that has not been fully tested on real machines, and supports Apple Silicon only. It is not notarized by Apple, so macOS blocks it the first time: click "Open Anyway" in System Settings › Privacy & Security, or run `xattr -dr com.apple.quarantine /Applications/Cirrus.app` in a terminal.
- Arch Linux: not on the AUR yet. You can build and install a package with the [PKGBUILD](packaging/aur/PKGBUILD) in this repository (compiles from source against the system's Qt):

  ```bash
  git clone https://github.com/Guang233/CirrusMusic.git
  cd CirrusMusic/packaging/aur && makepkg -si
  ```

## Building from source

You need:

- CMake 3.24+, Ninja and a compiler with C++20 support (GCC 12 or later, or a recent Clang)
- Qt 6.10+: Core, Gui, Qml, Quick, Multimedia, Network, Sql, DBus and ShaderTools, plus the Wayland and Image Formats modules
- OpenSSL 3, zlib, zstd, FFmpeg (libavcodec, libavformat, libswresample) and [QtKeychain](https://github.com/frankosterfeld/qtkeychain) (for Qt 6)

On Arch Linux:

```bash
sudo pacman -S --needed cmake ninja qt6-base qt6-declarative qt6-multimedia qt6-wayland \
    qt6-imageformats qt6-shadertools qtkeychain-qt6 ffmpeg openssl zlib zstd
```

Build and run:

```bash
cmake --preset linux-release
cmake --build --preset linux-release --target appCirrusMusic
./build/linux-release/appCirrusMusic
```

With Qt from the official installer: copy `CMakeUserPresets.json.example` to `CMakeUserPresets.json`, fill in the path to Qt, and use the `linux-release-local` preset instead. For development, tests and code structure see [CONTRIBUTING.md](CONTRIBUTING.md); for packaging see [packaging/README.md](packaging/README.md) (both in Chinese).

## Where data is stored

These are the locations on Linux; on Windows and macOS the data is in the system's user data directories.

| Content | Location |
| --- | --- |
| Settings | `~/.config/Cirrus/` |
| Play queue, local listening history | `~/.local/share/Cirrus/` |
| Cover and song cache | `~/.cache/Cirrus/` (can be cleared in Settings › Storage & privacy, 设置 › 存储与隐私) |
| Logs | `~/.local/state/Cirrus/logs/` |
| Sign-in | The system keyring, as `com.guang233.Cirrus` |

## Reading the playback state from other programs

On Linux, turn on Settings › Window & system › Provide the playback state to other programs (设置 › 窗口与系统 › 向其他程序提供播放状态). Other programs of the same user can then read, through a local Unix socket:

- the current song (title, artists, album), the position and the playback state;
- the lyrics: original, translation and romanization, each by line and by word, and the line and word being sung.

The interface is read-only: it can't control playback (use MPRIS for that), and it causes no extra network requests. It suits desktop lyrics, waybar/polybar modules, OBS overlays and the like. The protocol and an example client that uses only the Python standard library are in [tools/now-playing](tools/now-playing/README.md):

```bash
python3 tools/now-playing/cirrus_now_playing.py          # a title line per song, a line per lyric
python3 tools/now-playing/cirrus_now_playing.py --once   # print one snapshot (JSON)
```

## Reporting problems

Please report problems in [Issues](https://github.com/Guang233/CirrusMusic/issues). If songs fail to play or something doesn't load, attach a diagnostic package made in **Settings › Diagnostics (设置 › 诊断)**: it contains logs and system information, but no account credentials.

## Disclaimer

- Cirrus is a third-party client developed by an individual. It is not affiliated with, authorized by or endorsed by NetEase Cloud Music or NetEase, Inc. "网易云音乐" (NetEase Cloud Music) is a trademark of NetEase.
- The copyright of the music, lyrics, covers and other content belongs to NetEase Cloud Music and the respective rights holders. Cirrus does not provide, store or distribute this content; it only plays songs your account can already play.
- This project is for learning and personal use only. Do not use it commercially.

## Acknowledgements

- [end-4/dots-hyprland](https://github.com/end-4/dots-hyprland) (illogical-impulse): many of the interface's controls draw on its design.
- [NeteaseCloudMusicApiEnhanced/api-enhanced](https://github.com/NeteaseCloudMusicApiEnhanced/api-enhanced): the source of most of the API endpoints this project uses.

## License

[MIT](LICENSE). The third-party software bundled with the packages (Qt, FFmpeg, QtKeychain, the MiSans font, Material Symbols, etc.) and its licenses are listed in [packaging/THIRD-PARTY-NOTICES.md](packaging/THIRD-PARTY-NOTICES.md).

## Star History

<p align="center">
  <a href="https://star-history.com/#Guang233/CirrusMusic&Date">
    <img alt="Star History Chart" src="https://api.star-history.com/svg?repos=Guang233/CirrusMusic&type=Date" />
  </a>
</p>

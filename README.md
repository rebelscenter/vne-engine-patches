# VNE engine sources

**VNE 1.3.29+2078** · Android, macOS and Windows · [release snapshot](https://github.com/rebelscenter/vne-engine-patches/tree/v1.3.29%2B2078)

The network engine is built from [sing-box v1.14.9](https://github.com/SagerNet/sing-box/tree/45705f2fd5aaece9b64ee55802b5ec04e658c6a0)
by nekohasekai, with seven VNE patches and Go 1.27.5. This is an independent
modification. The upstream project does not sponsor or endorse VNE.

Use the tag matching the version and build number of the installed application.
A platform carried forward from an earlier release retains its own build number.
The [previous published set](https://github.com/rebelscenter/vne-engine-patches/tree/02a7a80cc5ccf618fe3d912f8d7f64bc861c19dc)
used sing-box 1.14.0. The first versioned VNE snapshot here is 1.3.29+2078.

## Reconstruct the source

Use a clean checkout with Git, Bash, Go with toolchain support, and network access
to GitHub and the Go module proxy. Run the commands from the repository root.

```sh
git clone --branch 'v1.3.29+2078' --depth 1 https://github.com/rebelscenter/vne-engine-patches.git
cd vne-engine-patches
bash scripts/singbox-src.sh
```

The script checks the upstream tag against `upstream.commit`, checks the complete
patch list and file digests against `patches/SHA256SUMS`, applies patches in filename
order, sets the Go toolchain and runs engine tests. The resulting source tree is
`out/sing-box`. Each build resets this disposable directory. Run builds one at a time.
Leave `VNE_SINGBOX_PATCHES` unset to build the modified engine.

| Patch | Change |
|---|---|
| 0002 | Optional libbox build marker |
| 0003 | Test the heap profile record layout on the selected Go runtime |
| 0004 | Client implementation and tests of the XHTTP transport |
| 0005 | Dependency updates |
| 0006 | Chrome 155 TLS fingerprint |
| 0007 | Omit connections, configuration, logs and heap dumps from diagnostic reports |
| 0009 | Keep the selected URLTest exit through a single failed dial |

## Build the engine

| Platform | Command | Output |
|---|---|---|
| Android | `bash scripts/build-libbox-android.sh` | `out/android/libbox.aar` |
| macOS arm64 | `bash scripts/build-desktop.sh macos-arm64` | `out/sing-box-darwin-arm64` |
| Windows x64 | `bash scripts/build-desktop.sh windows-x64` | `out/sing-box.exe` |

For Android, install Make, JDK 17, Android SDK and NDK, and set `ANDROID_HOME` and
`JAVA_HOME`. The script uses the upstream gomobile build. The VNE packaging pipeline
sets a per-build `VNE_LIBBOX_MARKER`. Leave it empty or set your own value.
Rebuilding does not reproduce release-specific identifiers or signed installers.
The desktop commands build the engine executable. Packaging, application UI,
privileged helpers and signing keys are outside this repository.

The optional `bash scripts/build-libbox-apple.sh` target requires macOS and Xcode.
There was no iOS release in this snapshot.

## License

See [LICENSE](LICENSE) and [NOTICE](NOTICE) for GNU GPL version 3 or later,
the upstream notice and its additional term regarding the project name.

## По-русски

Для ВНЕ 1.3.29+2078 на Android, macOS и Windows используется sing-box 1.14.9 с
семью патчами. Выберите тег своей версии и запустите `bash scripts/singbox-src.sh`.
Сценарий проверит исходный коммит и контрольные суммы патчей, применит их и
запустит тесты. Исходный код появится в `out/sing-box`. Команды сборки для каждой
платформы приведены выше. Каталог пересоздаётся при сборке.

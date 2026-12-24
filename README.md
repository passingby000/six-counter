# 六格计数 · Six-Counter

一个极简、离线的 Android 六格计数器。六个大按钮分成 **2 组 × 3 档**；界面不使用类别汉字，而是用 ♂ / ♀、由亮到暗的颜色和 3 / 2 / 1 个圆点来区分。支持加减、撤销、长按清零、全部清零、统计、导出与自动保存。

- 无广告、无埋点、无网络权限（只申请了震动权限）
- 数据只保存在本机；卸载 App 会清除
- 下载：[Releases](../../releases)

![主界面](docs/portrait.png)

![设置界面](docs/settings.png)

![统计界面](docs/stats.png)

## 使用说明

- **竖屏**：左列 ♂（青绿 → 蓝 → 靛蓝，自上而下），右列 ♀（杏橙 → 玫红 → 梅紫，自上而下）。
- **横屏**：上排 ♂，下排 ♀；三档从左到右由亮到暗排列。
- 每个按钮左下角：性别符号表示组，圆点数量表示档位 —— ●●● 好看、●●○ 中间（打扮后好看）、●○○ 不好看。
- 点大按钮 +1；点右下角小「−」−1；长按「−」把该格清零（可在设置里撤销）。
- 设置 →「统计」：按性别分别计算三档占比（好看 / 中间 / 不好看），显示各性别内部的「好看占比」和不好看占比，并比较男女哪一组的标准更严格（好看占比越低，标准越严）。数据为零时显示提示，不会除以零。
- 设置 →「导出计数」：生成带时间、六项计数、男女小计和总计的文本。Android APK 优先调用系统分享；网页版依次尝试 Web Share 与下载 `.txt`（桌面浏览器会直接下载文件）。
- 屏幕上的类别名称只出现在隐藏的无障碍标签和导出的记录里；界面本身不显示。导出文件因此可以直接看出含义。

## 项目结构

- `android/`：Android WebView 壳与离线 HTML 资源，手动脚本构建（无需 Gradle）
- `web/counter6.html`：同一套界面的单文件离线网页版，直接用浏览器打开；导出走浏览器分享 / 下载
- `docs/`：界面截图

## 构建 APK

需要 JDK 17+、Python 3、curl、Android SDK（platform 23 与带 aapt2 / zipalign / apksigner 的 build-tools）。首次构建会下载 R8（D8 dexer），否则请设置 `R8_JAR` 指向本地的 `r8.jar`。

```bash
cd android
./build.sh
# 输出：build/counter6-unsigned.apk

# 可选：使用自己的密钥签名
KEYSTORE=/path/to/your.keystore KEYSTORE_PASS=你的密码 KEY_ALIAS=counter6 ./build.sh
```

脚本默认按 Debian 的 Android SDK 布局查找工具；可以用 `ANDROID_SDK`、`BUILD_TOOLS`、`ANDROID_JAR`、`JAVA`、`JAVAC`、`R8_JAR` 覆盖。本项目在 Ubuntu 24.04 arm64、JDK 17、R8 9.6.3 与 Debian 的 android-sdk 工具（aapt2 / apksigner）下构建和测试。

发布版 APK 的签名密钥不在仓库中。重新发布时请使用自己的密钥；如果要覆盖安装官方发布版，需要使用与发布版相同的签名密钥。

## 许可

MIT，见 [LICENSE](LICENSE)。

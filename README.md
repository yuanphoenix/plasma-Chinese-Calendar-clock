<p align="center"><img src="assets/logo-256.png" width="132" alt="农历时钟"></p>

<h1 align="center">农历时钟 · Chinese Calendar Clock</h1>

[![License: GPL-2.0-or-later](https://img.shields.io/badge/license-GPL--2.0--or--later-blue.svg)](LICENSE)
[![Plasma 6](https://img.shields.io/badge/KDE%20Plasma-6-1d99f3.svg)](https://kde.org/plasma-desktop/)
[![更新节假日数据](https://github.com/yuanphoenix/plasma-Chinese-Calendar-clock/actions/workflows/update-holidays.yml/badge.svg)](https://github.com/yuanphoenix/plasma-Chinese-Calendar-clock/actions/workflows/update-holidays.yml)

一个 KDE Plasma 6 桌面部件：**面板上就是个数字时钟，悬停显示农历，点开是带节假日与调休的中式月历。**

补的是 Plasma 6 的一个空缺——KDE 5 的时钟日历有「备用日历 / 中国农历」，Plasma 6

> **English:** a KDE Plasma 6 panel clock with the Chinese lunisolar calendar: lunar day/month, 24 solar terms, traditional festivals, and the State Council statutory holidays and make-up workdays (调休). Panel shows time only, hover for the lunar date, click to open a month grid.

| 面板（紧凑） | 点击展开 |
| --- | --- |
| ![panel](preview/panel.png) | ![full](preview/full.png) |

春节假期（休 / 班 角标）：

![holiday](preview/holiday.png)

## 功能

- **面板只显示时间**：`HH:mm`，日期可放在第二行，或放在时间右侧（单行、字明显更大）；农历带月份（**冬月初二**、**腊月初一**），不会只看到孤零零一个「初二」
- **字号跟着面板高度走**：面板调厚字就变大；两行模式的行高按面板厚度分配（28px 时约 55/45，48px 时约 64/36），永远不被面板裁掉
- **点击展开 / 再点收起**：面板部件自己处理点击（Plasma 6 不会代劳）
- **弹窗可拖拽改大小**：拖动弹窗边缘放大时，表头与月历格子、字号一起等比放大，铺满整个弹窗
- **悬停提示**：农历几月几日 + 干支 + 生肖 + 节气 + 今日放假/调休
- **月历**：
  - 每格公历日 + 农历日；初一显示月名（十月），闰月标「闰」
  - 二十四节气（天文算法实时计算，非查表）
  - 传统节日：春节、元宵、龙抬头、端午、七夕、中元、中秋、重阳、腊八、除夕
  - **国务院法定节假日与调休**：放假标「休」、调休上班标「班」，连休首日显示节日名
  - 今天高亮、周末红色、前后月淡显、悬停显示当日详情、点前后月的日期可跳月
- 配色全部取自 Plasma 主题（跟随深浅色与主色调），不硬编码颜色

## 安装

### 从 KDE Store（推荐给普通用户）

系统设置 → 面板 → 添加部件 → 获取新部件 → 搜索「Chinese Calendar Clock」。

https://store.kde.org/p/2381369
### 从源码

```sh
git clone https://github.com/yuanphoenix/plasma-Chinese-Calendar-clock.git
cd plasma-Chinese-Calendar-clock
./scripts/install.sh
```

然后：右键面板 → **添加部件** → 搜索「农历时钟」→ 拖到面板上。

已经放着旧版本时，装完执行 `systemctl --user restart plasma-plasmashell` 重新加载。

### 用打包文件

```sh
./scripts/build-package.sh
kpackagetool6 --type Plasma/Applet --install dist/io.github.yuanphoenix.lunarclock-*.plasmoid
```

## 配置

右键部件 → 配置农历时钟：

| 选项 | 默认 | 说明 |
| --- | --- | --- |
| 显示秒 | 关 | 面板时间是否带秒 |
| 面板日期 | 不显示 | 放第二行（农历月日如「冬月初二」/ 公历日期），或放时间右侧（同样高度里字更大） |
| 面板字号 | 标准 | 小 / 标准 / 大 —— 单行时间用掉面板高度的多少（两行模式占满高度，此项隐藏） |
| 显示传统节日 | 开 | 月历里是否标春节、中秋等 |
| 显示二十四节气 | 开 | 月历里是否标立春、冬至等 |
| 显示放假/调休角标 | 开 | 是否显示「休」「班」 |
| 显示干支纪年 | 开 | 悬停与展开视图里的「丙午年 · 属马」 |

## 尺寸与缩放

面板部件的高度**不是它能申请的**，而是面板给的固定预算：44 厚面板只给 28px，64 厚给 48px。
所以面板里的字号由这个预算反算（`ClockCompact.qml`）：

```
行高（px） = 预算 × 档位占用比例 × 行占比
字号（px） = 行高 ÷ 该字体的行高系数（用 FontMetrics 现量，换字体也不会错）
```

面板里各档实际效果（左：44 厚面板的三种日期方案；右：64 厚面板）：

![panel sizes](preview/panel-sizes.png)

由此带来两个结果：

- 面板调厚，字号自动变大，不用再改配置；
- 两行模式会像系统数字时钟那样**借用面板上下留白**：44 厚面板里部件框只有 28px，但两行内容
  可以画到约 37px（`min(budget × 1.35, budget + 12)`），面板不裁剪，所以时间 15px + 日期 12px，
  观感和上游数字时钟一致；64 厚面板则是 28px + 16px。
- 单行模式只按档位占用部件框（44 厚面板：小 13 / 标准 14 / 大 15px），不再顶满。
- 农历月名：十一月、十二月用通行俗名「冬月」「腊月」，闰月加「闰」前缀。
- **数字等宽排版**：面板宽度由内容决定，而 `1` 比 `8` 窄，秒数每跳一次宽度就变一次、面板跟着左右抖。
  这里用 `FontMetrics.advanceWidth()` 把每个数字都按「最宽的那个数字」量宽度并固定 `Layout.preferredWidth`，
  宽度与秒数无关（实测六个不同时刻都是 74px）。

展开视图（`PopupView.qml`）反过来按**弹窗实际尺寸**缩放：Plasma 的 `AppletPopup`
本来就可拖拽改大小（拖动边缘），缩放系数取宽高两个比例的几何平均值（限制在 0.75–2.4 倍），
表头、格子、字号一起变，所以放大后不会只剩一块空白。

## 数据来源与精度

| 内容 | 实现 | 精度 |
| --- | --- | --- |
| 农历换算 | `contents/js/lunar.js`，内置 1900–2099 年农历表 + 逐月推算 | 1950–2099 逐日对拍 54,787 天，仅 1954 / 1978 / 2057 / 2060 四个有争议年与部分库不一致；1979–2049 随机 400 天与 Debian `lunar` 程序 0 差异 |
| 二十四节气 | Meeus 太阳视黄经算法（含光行差与章动修正）实时求解 | 2000–2049 共 1200 个日期对拍权威程序，596/600 个「节」完全一致，4 个交节时刻距午夜不足 10 分钟的年份差一天 |
| 节假日与调休 | `contents/js/holidays.js`，由脚本从 [liriansu-opus/chinese-calendar](https://github.com/liriansu-opus/chinese-calendar) 生成 | 覆盖 2004–2027（随上游更新） |

### 更新节假日数据

国务院每年 11 月前后公布次年安排，上游 `chinese-calendar` 随之发版。之后：

```sh
python3 scripts/gen-holidays.py     # 重新生成 contents/js/holidays.js
./scripts/install.sh
systemctl --user restart plasma-plasmashell
```

仓库里配了 GitHub Action（`.github/workflows/update-holidays.yml`）：每周一自动检查一次，数据有变化就开 PR；数据没覆盖到次年时 CI 变红提醒。**别手改 `holidays.js`**，它每次都会被覆盖。

## 目录结构

```
metadata.json                 部件清单（Id: io.github.yuanphoenix.lunarclock）
contents/
  config/main.xml             配置项定义
  js/lunar.js                 农历 / 节气 / 干支 / 节日（纯函数，可 node 单测）
  js/holidays.js              节假日与调休（脚本生成，勿手改）
  ui/main.qml                 部件入口：紧凑 = 时钟，展开 = 时钟 + 月历
  ui/ClockCompact.qml         面板里的时钟（字号由面板给的高度反算）
  ui/ClockHeader.qml          展开视图顶部（时间 + 日期 + 农历）
  ui/CalendarView.qml         月历网格（可独立渲染；fluid 模式铺满给定区域）
  ui/PopupView.qml            展开视图整体（按弹窗尺寸缩放）
  ui/configGeneral.qml        配置界面
scripts/
  gen-holidays.py             生成 holidays.js（--require-year 供 CI 用）
  install.sh                  安装 / 更新到 ~/.local/share
  build-package.sh            打包 .plasmoid
  render-preview.sh           生成 preview/ 截图（offscreen 渲染，无需 Plasma 会话）
  preview-clip.qml            在面板真实高度（28 / 48px）里检查两行是否被裁，打印实际字号
  preview-popup-scale.qml     三种弹窗尺寸下检查是否铺满、是否等比放大
  preview-*.qml               渲染用的临时窗口
.github/workflows/
  update-holidays.yml         节假日数据自动更新
assets/                      logo（svg + 多尺寸 png）与 GitHub 封面图
preview/                     README 截图
docs/                         投稿用文案
```

## 开发

`lunar.js` / `holidays.js` 都是纯函数，可以直接用 node 测：

```sh
sed '1d' contents/js/lunar.js > /tmp/lunar.js
node -e 'const L=require("/tmp/lunar.js"); console.log(L.solarToLunar(2026,11,7))'
```

改界面后生成预览图（需要 `apt install qml-qt6`）：

```sh
./scripts/render-preview.sh
```

几个容易踩的坑，记在这里：

1. 面板部件的宽度必须绑到内容（`implicitWidth` / `Layout.minimumWidth`），否则面板按 0 宽布局、内容溢出被裁；
2. 面板给的高度是**固定预算**（44 厚 → 28px，64 厚 → 48px），写死字号一定出问题：调大档位没用、两行会被裁。字号必须由预算反算（`ClockCompact.qml`），并且 `implicitHeight` 要用常量——否则「字号 ← 高度 ← 内容高度 ← 字号」会形成绑定环。用 `pointSize` 反算行高还常常差 1–2px（pointSize 会按 DPI 取整成像素），所以这里用 `pixelSize`；
3. 点击展开要自己用 `MouseArea` 翻转 `expanded`，Plasma 6 不再替部件处理点击；
4. 展开的弹窗是可拖拽改大小的（`AppletPopup` 会把尺寸存进配置的 `popupWidth`/`popupHeight`）。内容如果按固定尺寸排版，用户放大后只会看到一大块空白，所以 `PopupView` 按窗口实际尺寸算缩放；
5. 配置页必须在 `contents/config/config.qml` 里用 `ConfigModel` 声明（`source` 相对 `contents/ui/`）。**光有 `configGeneral.qml` 不会被加载**——配置对话框只会显示「关于」和「快捷键」两个内置页，看起来就像没有任何选项。

## 许可

本仓库代码以 **GPL-2.0-or-later** 发布，见 `LICENSE`。

`contents/js/holidays.js` 由 [chinese-calendar](https://github.com/liriansu-opus/chinese-calendar)（MIT）的数据生成，该数据的著作权归其作者所有；本仓库仅做格式转换并保留此声明。

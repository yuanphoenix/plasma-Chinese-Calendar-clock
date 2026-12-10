import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as QQC2
import org.kde.plasma.plasmoid
import org.kde.kirigami as Kirigami
import "../js/lunar.js" as Lunar
import "../js/holidays.js" as Holidays

/*
 * 农历时钟 —— 放在面板上显示时间，悬停看农历，点击展开月历。
 *
 * 数据来源：
 *   农历换算 / 二十四节气：contents/js/lunar.js（内置 1900–2099 表 + 天文算法）
 *   法定节假日与调休：contents/js/holidays.js（由 scripts/gen-holidays.py 生成）
 *
 * 尺寸约定：
 *   面板里的字号不写死，由面板实际给的高度反算（见 ClockCompact）；
 *   展开的弹窗可以被拖拽改大小，内容按弹窗尺寸等比放大（见 uiScale）。
 */
PlasmoidItem {
    id: root

    // 每秒刷新，保证走时准
    property var now: new Date()

    readonly property var today: Lunar.todayInfo()
    readonly property var todayHoliday: Holidays.lookup(now.getFullYear(),
                                                       now.getMonth() + 1,
                                                       now.getDate())

    readonly property bool withSeconds: Plasmoid.configuration.showSeconds

    // 面板字号：小 / 标准 / 大 —— 单行模式下用掉面板可用高度的多少
    // （两行模式占满整块高度，档位不参与，见 ClockCompact.qml）
    readonly property real panelOccupy: {
        switch (Plasmoid.configuration.panelTimeScale) {
        case "small":
            return 0.66
        case "large":
            return 0.76
        default:
            return 0.71
        }
    }

    function pad2(n) {
        return n < 10 ? "0" + n : "" + n
    }

    function timeText(d, secs) {
        var s = pad2(d.getHours()) + ":" + pad2(d.getMinutes())
        if (secs) {
            s += ":" + pad2(d.getSeconds())
        }
        return s
    }

    function weekdayName(d) {
        return ["周日", "周一", "周二", "周三", "周四", "周五", "周六"][d.getDay()]
    }

    // 休 / 班
    readonly property string holidayBadge: {
        if (todayHoliday.status === "holiday") {
            return todayHoliday.name !== "" ? "休 · " + todayHoliday.name : "休"
        }
        if (todayHoliday.status === "workday") {
            return todayHoliday.name !== "" ? "班 · " + todayHoliday.name : "班"
        }
        return ""
    }

    // 公历日期（面板用）
    readonly property string solarDateText: (now.getMonth() + 1) + "月" + now.getDate() + "日"

    preferredRepresentation: compactRepresentation

    Timer {
        interval: 1000
        running: true
        repeat: true
        onTriggered: root.now = new Date()
    }

    // ===== 悬停提示：农历 =====
    toolTipMainText: "农历 " + today.chinese
    toolTipSubText: now.getFullYear() + "年" + (now.getMonth() + 1) + "月" + now.getDate() + "日 "
                    + weekdayName(now)
                    + (Plasmoid.configuration.showGanzhi ? "　" + today.ganzhi + "年 · 属" + today.zodiac : "")
                    + (today.termToday !== "" ? "　" + today.termToday : "")
                    + (holidayBadge !== "" ? "　" + holidayBadge : "")

    // ===== 面板：时间（可带日期，字号随面板高度自适应） =====
    // 说明：compactRepresentation 的根必须是 MouseArea——
    //   Plasma 6 不会替 applet 处理点击，数字时钟组件自己就是这么做的；
    //   同时要把 Layout.minimumWidth/preferredWidth 绑到内容宽度，
    //   否则面板按 0 宽布局，内容会溢出到屏幕边缘被裁掉。
    //   高度反过来由面板给（Layout.fillHeight），所以 implicitHeight 必须是常量，
    //   否则「字号 ← 高度 ← 内容高度 ← 字号」会形成绑定环。
    compactRepresentation: MouseArea {
        id: compactMouse
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        Layout.fillHeight: true
        implicitWidth: compactClock.implicitWidth + Kirigami.Units.smallSpacing
        implicitHeight: Kirigami.Units.gridUnit * 1.55
        Layout.minimumWidth: implicitWidth
        Layout.preferredWidth: Layout.minimumWidth
        Layout.maximumWidth: Layout.minimumWidth

        property bool wasExpanded: false

        onPressed: wasExpanded = root.expanded
        onClicked: root.expanded = !wasExpanded

        ClockCompact {
            id: compactClock
            anchors.centerIn: parent
            availableHeight: compactMouse.height
            occupy: root.panelOccupy
            timeText: root.timeText(root.now, root.withSeconds)
            subLineMode: Plasmoid.configuration.panelSubLine
            inlineText: Plasmoid.configuration.panelSubLine === "solarInline" ? root.solarDateText : ""
            subText: {
                if (Plasmoid.configuration.panelSubLine === "lunar") {
                    // 带上月份，免得只看到「初二」分不清是冬月还是腊月
                    return root.today.chinese
                }
                if (Plasmoid.configuration.panelSubLine === "solar") {
                    return root.solarDateText
                }
                return ""
            }
        }
    }

    // ===== 点击展开：时间 + 月历 =====
    // 弹窗本身可拖拽改大小（Plasma 的 AppletPopup 支持），内容放在 PopupView 里，
    // 按弹窗实际尺寸等比缩放，放大后铺满、字号一起变大。
    fullRepresentation: PopupView {
        timeText: root.timeText(root.now, root.withSeconds)
        dateText: root.now.getFullYear() + "年" + (root.now.getMonth() + 1)
                  + "月" + root.now.getDate() + "日 " + root.weekdayName(root.now)
        lunarText: root.today.chinese
                   + (Plasmoid.configuration.showGanzhi
                      ? "　" + root.today.ganzhi + "年" : "")
        extraText: {
            var parts = []
            if (root.today.termToday !== "") {
                parts.push(root.today.termToday)
            }
            if (root.holidayBadge !== "") {
                parts.push(root.holidayBadge)
            }
            return parts.join("　")
        }
        extraIsWarning: root.todayHoliday.status === "workday"
        showFestivals: Plasmoid.configuration.showFestivals
        showTerms: Plasmoid.configuration.showTerms
        showGanzhi: Plasmoid.configuration.showGanzhi
        showHolidayMarks: Plasmoid.configuration.showHolidayMarks
    }
}

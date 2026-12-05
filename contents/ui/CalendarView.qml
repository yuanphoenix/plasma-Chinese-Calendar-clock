import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as QQC2
import org.kde.kirigami as Kirigami
import "../js/lunar.js" as Lunar
import "../js/holidays.js" as Holidays

// 纯视觉组件（不依赖 plasmoid），可单独渲染测试。
//
// 两种用法：
//   fluid: false  按内容算大小（预览、嵌入其它布局时用）
//   fluid: true   铺满父级给的区域：格子按可用宽高等分，字体跟 uiScale 一起放大
//                 （展开的弹窗可被用户拖拽改变大小，就靠这个贴合）
Item {
    id: view
    objectName: "calendarView"

    property bool showTodayCard: true
    property bool showFestivals: true
    property bool showTerms: true
    property bool showGanzhi: true
    property bool showHolidayMarks: true
    property int contentMargins: Kirigami.Units.largeSpacing

    property bool fluid: false
    property real uiScale: 1.0

    // 缩放系数收敛在一个区间里，极端尺寸下排版也不至于崩
    readonly property real s: Math.max(0.62, Math.min(3.0, uiScale))

    readonly property var today: Lunar.todayInfo()
    property int viewYear: today.solarYear
    property int viewMonth: today.solarMonth

    property var termMap: ({})

    function rebuildTermMap() {
        var m = {}
        for (var y = viewYear - 1; y <= viewYear + 1; y++) {
            m[y] = Lunar.solarTermsOfYear(y)
        }
        termMap = m
    }

    function goMonth(delta) {
        var y = viewYear, mo = viewMonth + delta
        if (mo < 1) { mo = 12; y -= 1 }
        if (mo > 12) { mo = 1; y += 1 }
        viewYear = y
        viewMonth = mo
        rebuildTermMap()
    }

    function goToday() {
        viewYear = today.solarYear
        viewMonth = today.solarMonth
        rebuildTermMap()
    }

    Component.onCompleted: rebuildTermMap()

    readonly property var cells: Lunar.monthGrid(viewYear, viewMonth, termMap)
    readonly property int rows: Math.max(1, Math.ceil(cells.length / 7))

    readonly property real baseCellW: Kirigami.Units.gridUnit * 3.0
    readonly property real baseCellH: Kirigami.Units.gridUnit * (showTodayCard ? 2.7 : 3.1)

    // 单元格尺寸：流体模式按可用区域等分（只读布局给的大小，不会被字体反推）
    readonly property real cellH: fluid
        ? Math.max(Kirigami.Units.gridUnit * 1.3, gridHost.height / rows)
        : baseCellH * s
    readonly property real cellW: fluid
        ? Math.max(0, gridHost.width) / 7
        : baseCellW * s

    // 格子里的字跟着格子大小走：字号只需装得下两行字，所以 cellH 还有余量
    // （0.55 是「两行字约占格高多少」的实测系数），这样弹窗拖宽/拖高时格内的字也会变大。
    readonly property real cellScale: Math.max(0.62,
        Math.min(2.2, Math.min(s, cellH / (baseCellH * 0.55))))

    implicitWidth: Kirigami.Units.gridUnit * 23 * s
    implicitHeight: fluid ? 0 : mainColumn.implicitHeight + view.contentMargins * 2

    ColumnLayout {
        id: mainColumn
        anchors {
            left: parent.left
            right: parent.right
            top: parent.top
            bottom: view.fluid ? parent.bottom : undefined
            margins: view.contentMargins
        }
        spacing: Kirigami.Units.smallSpacing * view.s

        // ===== 今天 / 农历 / 干支 卡片 =====
        Rectangle {
            Layout.fillWidth: true
            visible: view.showTodayCard
            implicitHeight: todayCol.implicitHeight + Kirigami.Units.largeSpacing * 1.6 * view.s
            radius: Kirigami.Units.largeSpacing * view.s
            color: Qt.rgba(Kirigami.Theme.highlightColor.r, Kirigami.Theme.highlightColor.g,
                           Kirigami.Theme.highlightColor.b, 0.13)

            ColumnLayout {
                id: todayCol
                anchors.centerIn: parent
                spacing: 0

                RowLayout {
                    Layout.alignment: Qt.AlignHCenter
                    spacing: Kirigami.Units.largeSpacing * view.s

                    QQC2.Label {
                        text: view.today.solarDay
                        font.pointSize: Kirigami.Theme.defaultFont.pointSize * 2.4 * view.s
                        font.bold: true
                        color: Kirigami.Theme.highlightColor
                    }
                    ColumnLayout {
                        spacing: 0
                        QQC2.Label {
                            text: view.today.solarYear + "年" + view.today.solarMonth
                                  + "月" + view.today.solarDay + "日 "
                                  + ["周日", "周一", "周二", "周三", "周四", "周五", "周六"][view.today.weekday]
                            font.pointSize: Kirigami.Theme.defaultFont.pointSize * 0.72 * view.s
                            color: Kirigami.Theme.disabledTextColor
                        }
                        QQC2.Label {
                            text: view.today.chinese
                            font.pointSize: Kirigami.Theme.defaultFont.pointSize * 1.1 * view.s
                            font.bold: true
                            color: Kirigami.Theme.textColor
                        }
                        QQC2.Label {
                            visible: view.showGanzhi
                            text: view.today.ganzhi + "年 · 属" + view.today.zodiac
                                 + (view.today.termToday !== "" ? " · " + view.today.termToday : "")
                            font.pointSize: Kirigami.Theme.defaultFont.pointSize * 0.78 * view.s
                            color: Kirigami.Theme.disabledTextColor
                        }
                    }
                }
            }
        }

        // ===== 月份导航 =====
        RowLayout {
            Layout.fillWidth: true
            spacing: 0

            QQC2.ToolButton {
                text: "‹"
                font.pointSize: Kirigami.Theme.defaultFont.pointSize * 1.3 * view.s
                onClicked: view.goMonth(-1)
            }
            QQC2.Label {
                Layout.fillWidth: true
                horizontalAlignment: Text.AlignHCenter
                text: view.viewYear + "年 " + view.viewMonth + "月"
                font.pointSize: Kirigami.Theme.defaultFont.pointSize * 1.05 * view.s
                font.bold: true
                color: Kirigami.Theme.textColor
            }
            QQC2.ToolButton {
                text: "今"
                font.pointSize: Kirigami.Theme.defaultFont.pointSize * 0.8 * view.s
                visible: !(view.viewYear === view.today.solarYear
                           && view.viewMonth === view.today.solarMonth)
                onClicked: view.goToday()
            }
            QQC2.ToolButton {
                text: "›"
                font.pointSize: Kirigami.Theme.defaultFont.pointSize * 1.3 * view.s
                onClicked: view.goMonth(1)
            }
        }

        // ===== 星期行（与网格同宽同列，居中）=====
        Item {
            Layout.fillWidth: true
            implicitHeight: weekRow.implicitHeight

            Row {
                id: weekRow
                anchors.horizontalCenter: parent.horizontalCenter
                Repeater {
                    model: ["一", "二", "三", "四", "五", "六", "日"]
                    QQC2.Label {
                        required property int index
                        required property string modelData
                        width: view.cellW
                        horizontalAlignment: Text.AlignHCenter
                        text: modelData
                        font.pointSize: Kirigami.Theme.defaultFont.pointSize * 0.78 * view.s
                        font.bold: true
                        color: (index >= 5) ? Kirigami.Theme.negativeTextColor
                                            : Kirigami.Theme.disabledTextColor
                    }
                }
            }
        }

        // ===== 日期网格 =====
        Item {
            id: gridHost
            Layout.fillWidth: true
            Layout.fillHeight: view.fluid
            implicitHeight: view.fluid ? 0 : view.cellH * view.rows

            Grid {
                objectName: "calendarGrid"
                anchors.horizontalCenter: parent.horizontalCenter
                width: view.cellW * 7
                height: view.fluid ? parent.height : view.cellH * view.rows
                columns: 7
                spacing: 0

                Repeater {
                    model: view.cells

                    Item {
                        id: cellItem
                        required property var modelData

                        // 国务院放假安排
                        readonly property var hol: Holidays.lookup(modelData.y, modelData.m, modelData.d)
                        readonly property var prevHol: {
                            var p = Lunar.prevDate(modelData.y, modelData.m, modelData.d)
                            return Holidays.lookup(p.y, p.m, p.d)
                        }
                        readonly property bool isHoliday: view.showHolidayMarks && hol.status === "holiday"
                        readonly property bool isMakeupWork: view.showHolidayMarks && hol.status === "workday"
                        // 节日名只在连休第一天显示，其余日子仍显示农历日
                        readonly property bool showHolidayName: isHoliday && hol.name !== ""
                                                               && !(prevHol.status === "holiday"
                                                                    && prevHol.name === hol.name)
                        readonly property string label: showHolidayName ? hol.name : modelData.main

                        width: view.cellW
                        height: view.cellH

                        Rectangle {
                            anchors.fill: parent
                            anchors.margins: Kirigami.Units.smallSpacing * view.cellScale / 2
                            radius: Kirigami.Units.smallSpacing * view.cellScale
                            color: cellItem.modelData.isToday
                                   ? Kirigami.Theme.highlightColor
                                   : (mouse.containsMouse ? Qt.rgba(Kirigami.Theme.textColor.r,
                                                              Kirigami.Theme.textColor.g,
                                                              Kirigami.Theme.textColor.b, 0.08)
                                                          : "transparent")

                            // 休 / 班 角标
                            QQC2.Label {
                                anchors {
                                    top: parent.top
                                    right: parent.right
                                    topMargin: 2 * view.cellScale
                                    rightMargin: 3 * view.cellScale
                                }
                                visible: cellItem.isHoliday || cellItem.isMakeupWork
                                text: cellItem.isMakeupWork ? "班" : "休"
                                font.pointSize: Kirigami.Theme.defaultFont.pointSize * 0.55 * view.cellScale
                                font.bold: true
                                color: cellItem.modelData.isToday
                                       ? Kirigami.Theme.highlightedTextColor
                                       : (cellItem.isMakeupWork ? Kirigami.Theme.negativeTextColor
                                                                : Kirigami.Theme.positiveTextColor)
                                opacity: cellItem.modelData.inMonth ? 1.0 : 0.4
                            }

                            ColumnLayout {
                                anchors.centerIn: parent
                                spacing: -Kirigami.Units.smallSpacing * view.cellScale / 2

                                QQC2.Label {
                                    Layout.alignment: Qt.AlignHCenter
                                    text: cellItem.modelData.d
                                    font.pointSize: Kirigami.Theme.defaultFont.pointSize * 1.05 * view.cellScale
                                    font.bold: cellItem.modelData.isToday
                                               || cellItem.modelData.lunarDay === 1
                                    color: cellItem.modelData.isToday
                                           ? Kirigami.Theme.highlightedTextColor
                                           : (cellItem.modelData.weekday >= 5
                                              ? Kirigami.Theme.negativeTextColor
                                              : Kirigami.Theme.textColor)
                                    opacity: cellItem.modelData.inMonth ? 1.0 : 0.4
                                }
                                QQC2.Label {
                                    Layout.alignment: Qt.AlignHCenter
                                    Layout.maximumWidth: cellItem.width - Kirigami.Units.smallSpacing * view.cellScale
                                    text: cellItem.label
                                    elide: Text.ElideRight
                                    horizontalAlignment: Text.AlignHCenter
                                    font.pointSize: Kirigami.Theme.defaultFont.pointSize * 0.72 * view.cellScale
                                    font.bold: cellItem.showHolidayName
                                               || cellItem.modelData.festival !== ""
                                               || cellItem.modelData.term !== ""
                                               || cellItem.modelData.lunarDay === 1
                                    color: cellItem.modelData.isToday
                                           ? Kirigami.Theme.highlightedTextColor
                                           : ((cellItem.showHolidayName
                                               || cellItem.modelData.festival !== ""
                                               || cellItem.modelData.term !== "")
                                              ? Kirigami.Theme.highlightColor
                                              : Qt.rgba(Kirigami.Theme.textColor.r,
                                                        Kirigami.Theme.textColor.g,
                                                        Kirigami.Theme.textColor.b, 0.62))
                                    opacity: cellItem.modelData.inMonth ? 1.0 : 0.4
                                }
                            }
                        }

                        MouseArea {
                            id: mouse
                            anchors.fill: parent
                            hoverEnabled: true
                            acceptedButtons: Qt.LeftButton
                            onClicked: {
                                view.viewYear = cellItem.modelData.y
                                view.viewMonth = cellItem.modelData.m
                                view.rebuildTermMap()
                            }
                        }

                        QQC2.ToolTip.visible: mouse.containsMouse
                        QQC2.ToolTip.delay: 400
                        QQC2.ToolTip.text: {
                            var c = cellItem.modelData
                            var s = c.y + "年" + c.m + "月" + c.d + "日 · 农历" + c.chinese
                            if (cellItem.hol.status === "holiday") {
                                s += " · 放假" + (cellItem.hol.name !== "" ? "（" + cellItem.hol.name + "）" : "")
                            } else if (cellItem.hol.status === "workday") {
                                s += " · 调休上班" + (cellItem.hol.name !== "" ? "（" + cellItem.hol.name + "）" : "")
                            }
                            if (c.term !== "") s += " · " + c.term
                            if (c.festival !== "") s += " · " + c.festival
                            return s
                        }
                    }
                }
            }
        }
    }
}

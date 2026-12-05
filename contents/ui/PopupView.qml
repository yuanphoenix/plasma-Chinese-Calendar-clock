import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami

// 点击展开后的内容：顶部时间/日期/农历，下面是月历。
// 弹窗可被用户拖拽改大小：uiScale 按弹窗实际尺寸算，表头和月历一起等比放大，
// 这样放大后内容铺满整个弹窗，而不是留一大块空白。
Item {
    id: view

    property string timeText: ""
    property string dateText: ""
    property string lunarText: ""
    property string extraText: ""
    property bool extraIsWarning: false

    property bool showFestivals: true
    property bool showTerms: true
    property bool showGanzhi: true
    property bool showHolidayMarks: true

    readonly property real baseW: Kirigami.Units.gridUnit * 23
    readonly property real baseH: Kirigami.Units.gridUnit * 25

    // 两个方向比例的几何平均值：只往一个方向拖也能看到字变大，
    // 又不会因为某个方向特别窄而把另一个方向撑爆。
    readonly property real uiScale: {
        var w = (width > 0 ? width : baseW) / baseW
        var h = (height > 0 ? height : baseH) / baseH
        return Math.max(0.75, Math.min(2.4, Math.sqrt(w * h)))
    }

    Layout.minimumWidth: baseW * 0.75
    Layout.minimumHeight: baseH * 0.75
    Layout.preferredWidth: baseW
    Layout.preferredHeight: baseH

    implicitWidth: baseW
    implicitHeight: baseH

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: Kirigami.Units.largeSpacing * view.uiScale
        spacing: Kirigami.Units.smallSpacing * view.uiScale

        ClockHeader {
            Layout.fillWidth: true
            uiScale: view.uiScale
            timeText: view.timeText
            dateText: view.dateText
            lunarText: view.lunarText
            extraText: view.extraText
            extraIsWarning: view.extraIsWarning
        }

        CalendarView {
            Layout.fillWidth: true
            Layout.fillHeight: true
            fluid: true
            uiScale: view.uiScale
            showTodayCard: false
            contentMargins: 0
            showFestivals: view.showFestivals
            showTerms: view.showTerms
            showGanzhi: view.showGanzhi
            showHolidayMarks: view.showHolidayMarks
        }
    }
}

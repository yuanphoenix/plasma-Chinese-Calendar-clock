import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kirigami as Kirigami

Kirigami.FormLayout {
    id: page

    property alias cfg_showSeconds: secondsCheck.checked
    property alias cfg_panelSubLine: subLineCombo.currentValue
    property alias cfg_panelTimeScale: timeScaleCombo.currentValue
    property alias cfg_showFestivals: festivalsCheck.checked
    property alias cfg_showTerms: termsCheck.checked
    property alias cfg_showGanzhi: ganzhiCheck.checked
    property alias cfg_showHolidayMarks: holidayCheck.checked

    QQC2.CheckBox {
        id: secondsCheck
        Kirigami.FormData.label: "时间："
        text: "显示秒"
    }

    QQC2.ComboBox {
        id: subLineCombo
        Kirigami.FormData.label: "面板日期："
        textRole: "text"
        valueRole: "value"
        model: [
            { text: "不显示", value: "none" },
            { text: "公历日期（第二行）", value: "solar" },
            { text: "农历日（第二行，带月份）", value: "lunar" },
            { text: "公历日期（时间右侧，字更大）", value: "solarInline" }
        ]
    }

    QQC2.ComboBox {
        id: timeScaleCombo
        // 两行模式会占满面板高度，这个档位就没有意义了，隐藏掉免得以为「设置没反应」
        visible: subLineCombo.currentValue !== "solar" && subLineCombo.currentValue !== "lunar"
        Kirigami.FormData.label: "面板字号："
        textRole: "text"
        valueRole: "value"
        model: [
            { text: "小", value: "small" },
            { text: "标准", value: "normal" },
            { text: "大（占满面板高度）", value: "large" }
        ]
    }

    QQC2.Label {
        visible: !timeScaleCombo.visible
        Kirigami.FormData.label: "面板字号："
        text: "两行会占满面板高度，字号自动算；想让日期更大可改「时间右侧」，或把面板调厚"
        font.pointSize: Kirigami.Theme.smallFont.pointSize
        color: Kirigami.Theme.disabledTextColor
        wrapMode: Text.WordWrap
        Layout.maximumWidth: Kirigami.Units.gridUnit * 22
    }

    QQC2.Label {
        Kirigami.FormData.label: " "
        text: "字号按面板高度自动计算：把面板调厚，字就跟着变大。"
        font.pointSize: Kirigami.Theme.smallFont.pointSize
        color: Kirigami.Theme.disabledTextColor
        wrapMode: Text.WordWrap
        Layout.maximumWidth: Kirigami.Units.gridUnit * 22
    }

    Item {
        Kirigami.FormData.isSection: true
    }

    QQC2.CheckBox {
        id: festivalsCheck
        Kirigami.FormData.label: "月历："
        text: "显示传统节日（春节、中秋…）"
    }
    QQC2.CheckBox {
        id: termsCheck
        text: "显示二十四节气"
    }
    QQC2.CheckBox {
        id: holidayCheck
        text: "显示放假 / 调休角标（休 · 班）"
    }
    QQC2.CheckBox {
        id: ganzhiCheck
        text: "显示干支纪年（丙午年 · 属马）"
    }
}

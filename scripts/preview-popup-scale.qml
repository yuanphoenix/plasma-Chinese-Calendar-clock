import QtQuick
import QtQuick.Window
import org.kde.kirigami as Kirigami
import "../contents/ui"

// 展开弹窗的尺寸自适应自检：同一个 PopupView 放进三种弹窗尺寸里，
// 看内容是否铺满、字号是否跟着放大（模拟用户拖拽弹窗边缘改大小）。
// 输出 preview/popup-scale.png。
Window {
    id: win
    visible: true
    width: 1770
    height: 800
    color: "#dfe4e8"

    Text {
        x: 20; y: 8
        text: "414×450（默认）　　　　　　　　　　560×450（只拖宽）　　　　　　　　　　　700×760（拖大）"
        font.pointSize: 11
        color: "#333"
    }

    Row {
        x: 20; y: 34
        spacing: 16

        Repeater {
            model: [
                { w: 414, h: 450 },
                { w: 560, h: 450 },
                { w: 700, h: 760 }
            ]

            Rectangle {
                required property var modelData
                width: modelData.w
                height: modelData.h
                color: Kirigami.Theme.backgroundColor
                border.width: 1
                border.color: "#9aa3ab"

                PopupView {
                    anchors.fill: parent
                    timeText: "14:32"
                    dateText: "2026年12月5日 周六"
                    lunarText: "十月十七　乙巳年"
                    extraText: "大雪"
                    Component.onCompleted: console.log("弹窗", modelData.w + "x" + modelData.h,
                                                        "→ uiScale", uiScale.toFixed(2))
                }
            }
        }
    }

    Timer {
        interval: 1500
        running: true
        onTriggered: {
            win.contentItem.grabToImage(function (r) {
                r.saveToFile(Qt.resolvedUrl("../preview/popup-scale.png").toString().replace(/^file:\/\//, ""))
                Qt.quit()
            })
        }
    }
}

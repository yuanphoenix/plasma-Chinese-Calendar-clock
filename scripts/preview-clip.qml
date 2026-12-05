import QtQuick
import QtQuick.Window
import org.kde.kirigami as Kirigami
import "../contents/ui"

// 面板紧凑视图自检：把 ClockCompact 放进面板真实可用的高度里
// （44 厚面板 → 28px；64 厚面板 → 48px），打印实际字号并输出对照图 preview/_clip.png。
// 检查点：内容高度必须 ≤ 预算（不然会被面板裁掉），且上下留白不能太夸张。
Window {
    id: win
    visible: true
    width: 620
    height: 330
    color: "#eef1f3"

    function probe(name, obj, budget) {
        var h = Math.ceil(obj.implicitHeight)
        console.log(name,
                    "| 预算", budget,
                    "| 时间", obj.timePx + "px",
                    "| 小字", obj.subPx + "px",
                    "| 内容", Math.ceil(obj.implicitWidth) + "x" + h,
                    h <= budget ? "→ 不裁" : "→ 溢出!")
    }

    Column {
        x: 12; y: 10
        spacing: 6

        Repeater {
            model: [
                { title: "44 面板 · 单行 · 标准", mode: "none", occupy: 0.97, time: "14:32", budget: 28 },
                { title: "44 面板 · 两行 · 标准", mode: "solar", occupy: 0.97, time: "14:32", budget: 28 },
                { title: "44 面板 · 两行 · 大", mode: "solar", occupy: 1.0, time: "14:32", budget: 28 },
                { title: "44 面板 · 右侧日期 · 大", mode: "solarInline", occupy: 1.0, time: "14:32", budget: 28 },
                { title: "64 面板 · 两行 · 标准", mode: "solar", occupy: 0.97, time: "14:32", budget: 48 },
                { title: "64 面板 · 两行 · 大", mode: "solar", occupy: 1.0, time: "14:32", budget: 48 }
            ]

            Item {
                id: row
                required property var modelData
                width: 596
                height: row.modelData.budget + 6

                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    width: 170
                    text: row.modelData.title
                    font.pointSize: 8
                    color: "#333"
                }

                Rectangle {
                    x: 175
                    anchors.verticalCenter: parent.verticalCenter
                    width: bar.implicitWidth + 20
                    height: row.modelData.budget
                    radius: 3
                    color: "#f7f8fa"
                    border.width: 1
                    border.color: "#c9ced4"
                    clip: true

                    ClockCompact {
                        id: bar
                        anchors.centerIn: parent
                        timeText: row.modelData.time
                        subLineMode: row.modelData.mode
                        inlineText: "11月7日"
                        subText: "11月7日"
                        occupy: row.modelData.occupy
                        availableHeight: row.modelData.budget
                        Component.onCompleted: win.probe(row.modelData.title, bar, row.modelData.budget)
                    }
                }
            }
        }
    }

    Timer {
        interval: 1200
        running: true
        onTriggered: {
            win.contentItem.grabToImage(function (r) {
                r.saveToFile(Qt.resolvedUrl("../preview/_clip.png").toString().replace(/^file:\/\//, ""))
                Qt.quit()
            })
        }
    }
}

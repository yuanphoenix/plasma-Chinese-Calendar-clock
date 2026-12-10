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
    height: 380
    color: "#eef1f3"

    function probe(name, obj, budget) {
        var h = Math.ceil(obj.implicitHeight)
        var panelH = budget + 16          // 面板厚度 = 部件框 + 上下各 8px 留白
        console.log(name,
                    "| 部件框", budget, "| 面板", panelH,
                    "| 时间", obj.timePx + "px",
                    "| 小字", obj.subPx + "px",
                    "| 内容", Math.ceil(obj.implicitWidth) + "x" + h,
                    h <= budget ? "→ 框内" : (h <= panelH ? "→ 溢出到留白（可见）" : "→ 超出面板!"))
    }

    Column {
        x: 12; y: 10
        spacing: 6

        Repeater {
            model: [
                { title: "44 面板 · 单行 · 小", mode: "none", occupy: 0.66, time: "14:32", budget: 28 },
                { title: "44 面板 · 单行 · 标准", mode: "none", occupy: 0.71, time: "14:32", budget: 28 },
                { title: "44 面板 · 单行 · 大", mode: "none", occupy: 0.76, time: "14:32", budget: 28 },
                { title: "44 面板 · 两行日期", mode: "solar", occupy: 0.71, time: "14:32", budget: 28 },
                { title: "44 面板 · 日期在时间右侧", mode: "solarInline", occupy: 0.76, time: "14:32", budget: 28 },
                { title: "64 面板 · 两行日期", mode: "solar", occupy: 0.71, time: "14:32", budget: 48 }
            ]

            Item {
                id: row
                required property var modelData
                width: 596
                height: row.modelData.budget + 22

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
                    width: bar.implicitWidth + 24
                    height: row.modelData.budget + 16   // 面板真实厚度
                    radius: 3
                    color: "#f7f8fa"
                    border.width: 1
                    border.color: "#c9ced4"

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

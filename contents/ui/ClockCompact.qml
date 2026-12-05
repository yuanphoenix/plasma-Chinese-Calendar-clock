import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami

/*
 * 面板里的样子：时间在上，可选的第二行小字在下（农历日 / 公历日期），
 * 也可以把日期放在时间右侧（单行，日期能用满面板高度，字明显更大）。
 *
 * 字号不写死：面板给多高，字就多大。
 *   budget  = 面板实际给这个部件的高度（DIP；44 厚面板通常只有 28）
 *   occupy  = 用户选的字号档位：用掉 budget 的多少
 * 行高按 66% / 34% 分给时间和日期，再按行高反算字号，
 * 所以两行加起来永远 ≤ 预算，不会被面板裁掉一截。
 * 想两行都更大只能把面板调厚（预算变大，字号自动跟着涨）。
 */
ColumnLayout {
    id: compact

    property string timeText: ""
    property string inlineText: ""                    // 时间右侧的日期
    property string subText: ""                       // 第二行
    property string subLineMode: "none"               // lunar | solar | solarInline | none
    property real occupy: 0.96                        // 字号档位 → 占用比例
    property real availableHeight: 0                  // 面板给的高度预算，0 = 未知（预览用默认值）

    readonly property real budget: availableHeight > 0 ? availableHeight
                                                       : Kirigami.Units.gridUnit * 1.55
    readonly property real textHeight: budget * Math.max(0.5, Math.min(1.0, occupy))
    readonly property bool hasSubLine: (subLineMode === "lunar" || subLineMode === "solar")
                                       && subText !== ""
    readonly property bool hasInlineText: subLineMode === "solarInline" && inlineText !== ""

    spacing: 0

    // 字体本身的行高系数（行高 ÷ 字号）。用 pixelSize 而不是 pointSize：
    // pointSize 会按 DPI 四舍五入成像素，反算出来的行高常常多 1–2px，
    // 两行加起来就超出面板高度被裁。pixelSize 与部件几何是同一套单位，可控。
    FontMetrics {
        id: fmTime
        font.family: Kirigami.Theme.defaultFont.family
        font.weight: Font.DemiBold
        font.pixelSize: 100
    }
    FontMetrics {
        id: fmSub
        font.family: Kirigami.Theme.defaultFont.family
        font.pixelSize: 100
    }
    readonly property real lineRatioTime: Math.max(1, fmTime.height / 100)
    readonly property real lineRatioSub: Math.max(1, fmSub.height / 100)

    // 两行模式：时间占 66%，其余给第二行；行高取整，保证两行之和 ≤ 预算
    readonly property real timeLineH: Math.floor(hasSubLine ? textHeight * 0.66 : textHeight)
    readonly property real subLineH: Math.max(0, Math.floor(textHeight) - timeLineH)

    readonly property int timePx: Math.max(6, Math.floor(timeLineH / lineRatioTime))
    readonly property int subPx: Math.max(6, Math.floor(subLineH / lineRatioSub))

    RowLayout {
        id: timeRow
        Layout.alignment: Qt.AlignHCenter
        Layout.preferredHeight: compact.timeLineH
        spacing: Math.max(2, Math.round(compact.timePx * 0.18))

        Text {
            text: compact.timeText
            font.pixelSize: compact.timePx
            font.weight: Font.DemiBold
            color: Kirigami.Theme.textColor
            verticalAlignment: Text.AlignVCenter
        }

        Text {
            visible: compact.hasInlineText
            text: compact.inlineText
            font.pixelSize: Math.max(6, Math.round(compact.timePx * 0.52))
            color: Qt.rgba(Kirigami.Theme.textColor.r, Kirigami.Theme.textColor.g,
                           Kirigami.Theme.textColor.b, 0.72)
            verticalAlignment: Text.AlignVCenter
        }
    }

    Text {
        Layout.alignment: Qt.AlignHCenter
        Layout.preferredHeight: compact.hasSubLine ? compact.subLineH : 0
        visible: compact.hasSubLine
        text: compact.subText
        font.pixelSize: compact.subPx
        color: Qt.rgba(Kirigami.Theme.textColor.r, Kirigami.Theme.textColor.g,
                       Kirigami.Theme.textColor.b, 0.72)
        verticalAlignment: Text.AlignVCenter
    }
}

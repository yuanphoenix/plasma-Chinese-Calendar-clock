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
 * 两行时行高按「面板越薄、第二行占比越高」分（28px 时约 55/45，48px 时约 64/36），再按行高反算字号，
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
    // 面板给部件的框（44 厚面板 → 28px）上下还有各 8px 留白，系统数字时钟就是
    // 把两行整体放大、居中溢出到留白里画，所以看着更大。两行模式照做（最多多要 12px），
    // 单行模式仍按档位占用，用户已按自己喜好调过。
    readonly property real twoLineHeight: Math.min(budget * 1.35, budget + 12)
    readonly property real textHeight: hasSubLine ? twoLineHeight
                                                  : budget * Math.max(0.5, Math.min(1.0, occupy))
    readonly property bool hasSubLine: (subLineMode === "lunar" || subLineMode === "solar")
                                       && subText !== ""
    readonly property bool hasInlineText: subLineMode === "solarInline" && inlineText !== ""

    spacing: 0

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

    // 两行模式的行占比：面板越薄，第二行越难读，就多分一点给它
    // （28px → 第二行 45%，48px → 36%，中间线性过渡）
    readonly property real subShare: Math.max(0.36, Math.min(0.45, 0.45 - (budget - 28) * 0.0045))

    // 两行：按 textHeight（含面板留白）分给时间和日期；
    // 日期放右侧是一行，也占满高度——这个档位存在的意义就是「日期要大」。
    readonly property real timeLineH: hasSubLine ? Math.floor(textHeight * (1 - subShare))
                                 : hasInlineText ? Math.floor(budget)
                                 : Math.floor(textHeight)
    readonly property real subLineH: hasSubLine ? Math.max(0, Math.floor(textHeight) - timeLineH) : 0

    // 字体本身的行高系数（行高 ÷ 字号），用 FontMetrics 现量，换主题字体也不会算错
    readonly property real lineRatioTime: Math.max(1, fmTime.height / 100)
    readonly property real lineRatioSub: Math.max(1, fmSub.height / 100)

    readonly property int timePx: Math.max(6, Math.floor(timeLineH / lineRatioTime))
    readonly property int subPx: Math.max(6, Math.floor(subLineH / lineRatioSub))
    readonly property int inlinePx: Math.max(6, Math.round(timePx * 0.52))

    // 等宽排版：数字逐个按「最宽的那个数字」量宽度。
    // 否则 1 比 8 窄，秒数每跳一次标签就宽一点，面板跟着左右抖。
    FontMetrics {
        id: tmTime
        font.family: Kirigami.Theme.defaultFont.family
        font.weight: Font.DemiBold
        font.pixelSize: compact.timePx
    }
    FontMetrics {
        id: tmSub
        font.family: Kirigami.Theme.defaultFont.family
        font.pixelSize: compact.subPx
    }
    FontMetrics {
        id: tmInline
        font.family: Kirigami.Theme.defaultFont.family
        font.pixelSize: compact.inlinePx
    }
    function stableWidth(text, metrics) {
        if (!text) {
            return 0
        }
        var widestDigit = 0
        for (var d = 0; d < 10; d++) {
            widestDigit = Math.max(widestDigit, metrics.advanceWidth("" + d))
        }
        var w = 0
        for (var i = 0; i < text.length; i++) {
            var ch = text.charAt(i)
            w += (ch >= "0" && ch <= "9") ? widestDigit : metrics.advanceWidth(ch)
        }
        return Math.ceil(w)
    }
    readonly property real timeWidth: stableWidth(timeText, tmTime)
    readonly property real subWidth: stableWidth(subText, tmSub)
    readonly property real inlineWidth: stableWidth(inlineText, tmInline)

    RowLayout {
        id: timeRow
        Layout.alignment: Qt.AlignHCenter
        Layout.preferredHeight: compact.timeLineH
        spacing: Math.max(2, Math.round(compact.timePx * 0.18))

        Text {
            text: compact.timeText
            Layout.preferredWidth: compact.timeWidth
            horizontalAlignment: Text.AlignHCenter
            font.pixelSize: compact.timePx
            font.weight: Font.DemiBold
            color: Kirigami.Theme.textColor
            verticalAlignment: Text.AlignVCenter
        }

        Text {
            visible: compact.hasInlineText
            text: compact.inlineText
            Layout.preferredWidth: compact.inlineWidth
            horizontalAlignment: Text.AlignHCenter
            font.pixelSize: compact.inlinePx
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
        Layout.preferredWidth: compact.subWidth
        horizontalAlignment: Text.AlignHCenter
        font.pixelSize: compact.subPx
        color: Qt.rgba(Kirigami.Theme.textColor.r, Kirigami.Theme.textColor.g,
                       Kirigami.Theme.textColor.b, 0.72)
        verticalAlignment: Text.AlignVCenter
    }
}

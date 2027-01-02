pragma ComponentBehavior: Bound
import QtQuick
import Cirrus.Theme
import Cirrus.Presentation

// What the lyrics show besides the original lines, plus the floating desktop lyrics overlay.
SettingsGroup {
    title: qsTr("歌词")
    glyph: Symbols.lyrics
    hue: "pink"

    SwitchSetting {
        text: qsTr("显示翻译")
        supportingText: qsTr("在原文下方显示翻译")
        value: App.settings.showTranslation
        onSwitched: value => App.settings.showTranslation = value
    }
    SwitchSetting {
        text: qsTr("显示音译")
        supportingText: qsTr("在原文下方显示罗马音")
        value: App.settings.showRomanization
        onSwitched: value => App.settings.showRomanization = value
    }
    SwitchSetting {
        text: qsTr("桌面歌词")
        supportingText: qsTr("在屏幕置顶显示悬浮桌面歌词，支持逐字动效与专辑取色")
        value: App.settings.desktopLyrics
        onSwitched: value => App.settings.desktopLyrics = value
    }
    SwitchSetting {
        visible: App.settings.desktopLyrics
        text: qsTr("锁定桌面歌词")
        supportingText: qsTr("锁定后鼠标穿透，悬停在歌词上方时显示解锁按钮")
        value: App.settings.desktopLyricsLocked
        onSwitched: value => App.settings.desktopLyricsLocked = value
    }
    ChoiceSetting {
        visible: App.settings.desktopLyrics
        text: qsTr("显示模式")
        options: [{
                value: 0,
                text: qsTr("单行 + 翻译")
            }, {
                value: 1,
                text: qsTr("双行预览")
            }]
        value: App.settings.desktopLyricsDisplayMode
        onChosen: value => App.settings.desktopLyricsDisplayMode = value
    }
    SwitchSetting {
        visible: App.settings.desktopLyrics
        text: qsTr("自动水平居中")
        supportingText: qsTr("保持在屏幕水平中央；拖动至中线附近自动吸附")
        value: App.settings.desktopLyricsAutoCenter
        onSwitched: value => App.settings.desktopLyricsAutoCenter = value
    }
    SwitchSetting {
        visible: App.settings.desktopLyrics
        text: qsTr("跟随专辑封面取色")
        supportingText: qsTr("自动提取当前封面主色作为已唱高亮色，黑白封面回退到预设色")
        value: App.settings.desktopLyricsFollowCover
        onSwitched: value => App.settings.desktopLyricsFollowCover = value
    }
    SettingRow {
        visible: App.settings.desktopLyrics
        text: qsTr("高亮预设色")
        supportingText: App.settings.desktopLyricsFollowCover
                        ? qsTr("黑白封面或无封面时使用的回退颜色")
                        : qsTr("已唱歌词的高亮颜色")
        focusPolicy: Qt.NoFocus
        hoverEnabled: false
        trailing: Component {
            Row {
                spacing: 8
                Repeater {
                    model: ["#FF5A5F", "#FF8A5B", "#FFD166", "#5EEAD4",
                            "#60A5FA", "#A78BFA", "#F472B6", "#F8FAFC"]
                    delegate: Item {
                        id: swatchItem
                        required property string modelData
                        readonly property color swatchColor: modelData
                        readonly property bool selected: Qt.colorEqual(
                            App.settings.desktopLyricsHighlightColor, swatchColor)
                        width: 28
                        height: 28

                        Rectangle {
                            anchors.fill: parent
                            radius: 14
                            color: "transparent"
                            border.width: 2
                            border.color: ColorScope.scheme.onSurface
                            visible: swatchItem.selected
                        }
                        Rectangle {
                            anchors.centerIn: parent
                            width: swatchItem.selected ? 20 : 24
                            height: width
                            radius: width / 2
                            color: swatchItem.swatchColor
                            border.width: 1
                            border.color: ColorScope.scheme.outlineVariant
                        }
                        HoverHandler {
                            cursorShape: Qt.PointingHandCursor
                        }
                        TapHandler {
                            onTapped: App.settings.desktopLyricsHighlightColor = swatchItem.swatchColor
                        }
                    }
                }
            }
        }
    }
    SliderSetting {
        visible: App.settings.desktopLyrics
        text: qsTr("桌面歌词字号")
        from: 22
        to: 56
        stepSize: 2
        value: App.settings.desktopLyricsFontSize
        format: value => Math.round(value) + " px"
        onMoved: value => App.settings.desktopLyricsFontSize = Math.round(value)
    }
    SliderSetting {
        visible: App.settings.desktopLyrics
        text: qsTr("翻译 / 副行字号")
        from: 12
        to: 36
        stepSize: 1
        value: App.settings.desktopLyricsSubFontSize
        format: value => Math.round(value) + " px"
        onMoved: value => App.settings.desktopLyricsSubFontSize = Math.round(value)
    }
    ActionSetting {
        visible: App.settings.desktopLyrics
        text: qsTr("主歌词字体")
        supportingText: App.settings.desktopLyricsFontFamily !== ""
                        ? App.settings.desktopLyricsFontFamily : qsTr("跟随界面字体")
        actionText: qsTr("选择…")
        onTriggered: desktopFontPicker.open()
    }
    ActionSetting {
        visible: App.settings.desktopLyrics
        text: qsTr("翻译 / 副行字体")
        supportingText: App.settings.desktopLyricsSubFontFamily !== ""
                        ? App.settings.desktopLyricsSubFontFamily : qsTr("跟随主歌词字体")
        actionText: qsTr("选择…")
        onTriggered: desktopSubFontPicker.open()
    }
    SwitchSetting {
        visible: App.settings.desktopLyrics
        text: qsTr("翻译跟随高亮色")
        supportingText: qsTr("单行翻译模式下让译文跟随当前专辑／高亮色")
        value: App.settings.desktopLyricsSubFollowHighlight
        onSwitched: value => App.settings.desktopLyricsSubFollowHighlight = value
    }
    SettingRow {
        visible: App.settings.desktopLyrics && !App.settings.desktopLyricsSubFollowHighlight
        text: qsTr("翻译 / 副行颜色")
        supportingText: qsTr("译文、音译或双行预览中下一行的文字颜色")
        focusPolicy: Qt.NoFocus
        hoverEnabled: false
        trailing: Component {
            Row {
                spacing: 8
                Repeater {
                    model: ["#FFFFFF", "#E2E8F0", "#FFE58F", "#99F6E4",
                            "#93C5FD", "#C4B5FD", "#F9A8D4", "#FCA5A5"]
                    delegate: Item {
                        id: subSwatch
                        required property string modelData
                        readonly property color swatchColor: modelData
                        readonly property bool selected: Qt.colorEqual(
                            App.settings.desktopLyricsSubColor, swatchColor)
                        width: 28
                        height: 28

                        Rectangle {
                            anchors.fill: parent
                            radius: 14
                            color: "transparent"
                            border.width: 2
                            border.color: ColorScope.scheme.onSurface
                            visible: subSwatch.selected
                        }
                        Rectangle {
                            anchors.centerIn: parent
                            width: subSwatch.selected ? 20 : 24
                            height: width
                            radius: width / 2
                            color: subSwatch.swatchColor
                            border.width: 1
                            border.color: ColorScope.scheme.outlineVariant
                        }
                        HoverHandler {
                            cursorShape: Qt.PointingHandCursor
                        }
                        TapHandler {
                            onTapped: App.settings.desktopLyricsSubColor = subSwatch.swatchColor
                        }
                    }
                }
            }
        }
    }
    MenuSetting {
        visible: App.settings.desktopLyrics
        text: qsTr("描边风格")
        options: [{
                value: 0,
                text: qsTr("经典深色"),
                description: qsTr("高对比深色单层描边，浅色背景也清晰")
            }, {
                value: 1,
                text: qsTr("跟随高亮深色"),
                description: qsTr("使用高亮色压暗后的描边")
            }, {
                value: 2,
                text: qsTr("柔和阴影"),
                description: qsTr("无硬描边，改用高斯阴影衬托")
            }, {
                value: 3,
                text: qsTr("无描边"),
                description: qsTr("纯文字显示")
            }]
        value: App.settings.desktopLyricsStrokeMode
        onChosen: value => App.settings.desktopLyricsStrokeMode = value
    }
    SliderSetting {
        visible: App.settings.desktopLyrics
                 && (App.settings.desktopLyricsStrokeMode === 0
                     || App.settings.desktopLyricsStrokeMode === 1)
        text: qsTr("描边粗细")
        from: 0
        to: 4
        stepSize: 0.5
        value: App.settings.desktopLyricsStrokeWidth
        format: value => value.toFixed(1)
        onMoved: value => App.settings.desktopLyricsStrokeWidth = value
    }
    MenuSetting {
        visible: App.settings.desktopLyrics
        text: qsTr("切句动效")
        options: [{
                value: 0,
                text: qsTr("弹簧"),
                description: qsTr("柔和上浮并轻微回弹")
            }, {
                value: 1,
                text: qsTr("上滑"),
                description: qsTr("自下而上平滑切入")
            }, {
                value: 2,
                text: qsTr("弹出"),
                description: qsTr("轻微缩放弹出")
            }, {
                value: 3,
                text: qsTr("无"),
                description: qsTr("直接切换")
            }]
        value: App.settings.desktopLyricsTransition
        onChosen: value => App.settings.desktopLyricsTransition = value
    }
    SwitchSetting {
        visible: App.settings.desktopLyrics
        text: qsTr("逐字浮起")
        supportingText: qsTr("逐字歌词演唱时单个字微微浮起并放大")
        value: App.settings.desktopLyricsWordFloat
        onSwitched: value => App.settings.desktopLyricsWordFloat = value
    }
    SwitchSetting {
        visible: App.settings.desktopLyrics
        text: qsTr("羽化扫光")
        supportingText: qsTr("卡拉 OK 进度边缘柔和过渡")
        value: App.settings.desktopLyricsSweepGlow
        onSwitched: value => App.settings.desktopLyricsSweepGlow = value
    }
    SwitchSetting {
        visible: App.settings.desktopLyrics
        text: qsTr("长音呼吸光晕")
        supportingText: qsTr("演唱长音字时伴随柔和发光脉冲")
        value: App.settings.desktopLyricsWordGlow
        onSwitched: value => App.settings.desktopLyricsWordGlow = value
    }
    SwitchSetting {
        visible: App.settings.desktopLyrics
        text: qsTr("焦点模糊入场")
        supportingText: qsTr("切句时短暂由模糊聚焦至清晰")
        value: App.settings.desktopLyricsBlurIn
        onSwitched: value => App.settings.desktopLyricsBlurIn = value
    }
    SwitchSetting {
        visible: App.settings.desktopLyrics
        text: qsTr("外发光")
        supportingText: qsTr("为整行歌词添加高亮色柔和光晕")
        value: App.settings.desktopLyricsGlow
        onSwitched: value => App.settings.desktopLyricsGlow = value
    }
    ActionSetting {
        visible: App.settings.desktopLyrics
        text: qsTr("重置桌面歌词位置")
        supportingText: qsTr("回到屏幕底部水平居中")
        actionText: qsTr("重置")
        onTriggered: {
            App.settings.desktopLyricsAutoCenter = true;
            App.settings.desktopLyricsX = -1;
            App.settings.desktopLyricsY = -1;
        }
    }

    FontPickerDialog {
        id: desktopFontPicker
        current: App.settings.desktopLyricsFontFamily
        onPicked: family => App.settings.desktopLyricsFontFamily = family
    }
    FontPickerDialog {
        id: desktopSubFontPicker
        current: App.settings.desktopLyricsSubFontFamily
        onPicked: family => App.settings.desktopLyricsSubFontFamily = family
    }
}

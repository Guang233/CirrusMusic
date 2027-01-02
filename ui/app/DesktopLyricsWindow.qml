pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Effects
import Cirrus.Theme
import Cirrus.Controls
import Cirrus.Components
import Cirrus.Presentation

// Floating always-on-top desktop lyrics overlay.
// Driven directly by App.lyrics, App.player, Theme.coverPalette and App.settings.
Window {
    id: root

    signal settingsRequested

    readonly property bool locked: App.settings.desktopLyricsLocked
    readonly property bool playing: App.player.status === Playback.Playing
                                    || App.player.status === Playback.Loading
    readonly property bool hasSong: App.player.current.key !== ""
    readonly property real lyricTimeMs: clock.positionMs - App.lyrics.shiftMs
    readonly property int currentIndex: App.lyrics.current
    readonly property int linesCount: App.lyrics.lines.count
    readonly property int lyricsStatus: App.lyrics.status
    readonly property var currentLine: (lyricsStatus === Lyrics.Ready && linesCount > 0
                                        && currentIndex >= 0 && currentIndex < linesCount)
                                       ? App.lyrics.lines.lineAt(currentIndex) : ({})
    readonly property var nextLine: (lyricsStatus === Lyrics.Ready && currentIndex >= 0
                                     && currentIndex + 1 < linesCount)
                                    ? App.lyrics.lines.lineAt(currentIndex + 1) : ({})

    readonly property string mainText: {
        if (!hasSong)
            return qsTr("Cirrus 桌面歌词");
        const text = (currentLine.text ?? "").trim();
        if (text !== "")
            return text;
        const song = App.player.current;
        return song.artistText !== "" ? song.title + " - " + song.artistText : song.title;
    }

    readonly property string subText: {
        if (!hasSong)
            return "";
        if (App.settings.desktopLyricsDisplayMode === 1)
            return (nextLine.text ?? "").trim();
        if (App.settings.showTranslation && (currentLine.translation ?? "").trim() !== "")
            return (currentLine.translation ?? "").trim();
        if (App.settings.showRomanization && (currentLine.romanization ?? "").trim() !== "")
            return (currentLine.romanization ?? "").trim();
        return "";
    }

    readonly property var currentWords: currentLine.words ?? []
    readonly property real lineStartMs: currentLine.startMs ?? 0
    readonly property real lineEndMs: currentLine.endMs ?? 0

    readonly property real lineProgress: {
        if (!hasSong || currentIndex < 0)
            return 1.0;
        const start = lineStartMs;
        const end = lineEndMs;
        if (end <= start)
            return 1.0;
        return Math.max(0, Math.min(1, (lyricTimeMs - start) / (end - start)));
    }

    // Vivid cover color when following cover (with monochrome fallback to user's preset).
    readonly property color highlightColor: {
        if (App.settings.desktopLyricsFollowCover
                && Theme.coverPalette.valid
                && !Theme.coverPalette.monochrome) {
            const hct = Theme.hctOf(Theme.coverPalette.seed);
            const tone = Math.max(68, Math.min(82, hct.tone));
            const chroma = Math.max(72, hct.chroma);
            return Theme.hct(hct.hue, chroma, tone);
        }
        return App.settings.desktopLyricsHighlightColor;
    }

    readonly property int strokeMode: App.settings.desktopLyricsStrokeMode
    readonly property color activeStrokeColor: {
        if (strokeMode === 1)
            return Qt.rgba(highlightColor.r * 0.28, highlightColor.g * 0.28,
                           highlightColor.b * 0.28, 0.92);
        return Qt.rgba(16 / 255, 16 / 255, 20 / 255, 235 / 255);
    }
    readonly property real activeStrokeWidth: (strokeMode === 0 || strokeMode === 1)
                                              ? App.settings.desktopLyricsStrokeWidth : 0.0

    property bool lockedHover: false
    property real blurValue: 0.0

    function centeredX(): int {
        return Math.round(Screen.virtualX + (Screen.desktopAvailableWidth - width) / 2);
    }

    function defaultY(): int {
        return Math.round(Screen.virtualY + Screen.desktopAvailableHeight - height - 20);
    }

    function applySavedPosition(): void {
        if (App.settings.desktopLyricsAutoCenter || App.settings.desktopLyricsX < 0)
            x = centeredX();
        else
            x = App.settings.desktopLyricsX;

        if (App.settings.desktopLyricsY < 0)
            y = defaultY();
        else
            y = App.settings.desktopLyricsY;
    }

    function centerHorizontally(): void {
        App.settings.desktopLyricsAutoCenter = true;
        x = centeredX();
        App.settings.desktopLyricsX = x;
    }

    function resetPosition(): void {
        App.settings.desktopLyricsAutoCenter = true;
        x = centeredX();
        y = defaultY();
        App.settings.desktopLyricsX = x;
        App.settings.desktopLyricsY = y;
    }

    function triggerLineTransition(): void {
        const style = App.settings.desktopLyricsTransition;
        if (style === 0) {
            lineYSpring.snapTo(14);
            lineYSpring.target = 0;
            lineScaleSpring.snapTo(0.95);
            lineScaleSpring.target = 1.0;
        } else if (style === 1) {
            lineYSpring.snapTo(20);
            lineYSpring.target = 0;
            lineScaleSpring.snapTo(1.0);
        } else if (style === 2) {
            lineYSpring.snapTo(0);
            lineScaleSpring.snapTo(0.88);
            lineScaleSpring.target = 1.0;
        } else {
            lineYSpring.snapTo(0);
            lineScaleSpring.snapTo(1.0);
        }

        if (App.settings.desktopLyricsBlurIn && !Theme.motion.reduced) {
            blurAnim.stop();
            blurValue = 6.0;
            blurAnim.start();
        } else {
            blurValue = 0.0;
        }
    }

    width: Math.max(420, Math.min(Screen.desktopAvailableWidth - 32,
                                  App.settings.desktopLyricsWidth))
    height: Math.max(132, Math.ceil(lyricColumn.implicitHeight) + 52)
    minimumWidth: 420
    maximumWidth: Math.max(420, Screen.desktopAvailableWidth - 32)
    color: "transparent"
    flags: Qt.FramelessWindowHint | Qt.WindowStaysOnTopHint | Qt.Tool
    transientParent: null
    visible: App.settings.desktopLyrics && !Desktop.quitting

    Component.onCompleted: {
        applySavedPosition();
        helper.applyClickThrough(root, root.locked);
    }

    onVisibleChanged: {
        if (visible) {
            applySavedPosition();
            helper.applyClickThrough(root, root.locked);
            App.lyrics.positionMs = clock.positionMs;
        } else {
            lockedHover = false;
        }
    }

    onWidthChanged: {
        if (visible && App.settings.desktopLyricsAutoCenter && !leftResize.pressed && !rightResize.pressed)
            x = centeredX();
    }

    onLockedChanged: {
        helper.applyClickThrough(root, locked);
        if (!locked)
            lockedHover = false;
    }

    onMainTextChanged: {
        if (visible)
            triggerLineTransition();
    }

    Connections {
        target: App.settings
        function onDesktopLyricsAutoCenterChanged() {
            if (App.settings.desktopLyricsAutoCenter)
                root.x = root.centeredX();
        }
        function onDesktopLyricsXChanged() {
            if (App.settings.desktopLyricsX < 0)
                root.x = root.centeredX();
        }
        function onDesktopLyricsYChanged() {
            if (App.settings.desktopLyricsY < 0)
                root.y = root.defaultY();
        }
    }

    DesktopLyricsHelper {
        id: helper
    }

    PlaybackClock {
        id: clock
        active: root.visible
        onPositionMsChanged: {
            if (root.visible)
                App.lyrics.positionMs = positionMs;
        }
    }

    Spring {
        id: lineYSpring
        target: 0
        spec: Theme.motion.defaultSpatial
        Component.onCompleted: snapTo(0)
    }

    Spring {
        id: lineScaleSpring
        target: 1.0
        spec: Theme.motion.defaultSpatial
        Component.onCompleted: snapTo(1.0)
    }

    NumberAnimation {
        id: blurAnim
        target: root
        property: "blurValue"
        from: 6.0
        to: 0.0
        duration: 260
        easing.type: Easing.OutCubic
    }

    // Lightweight 20 Hz hover check ONLY while locked and visible, to show the tiny unlock handle.
    Timer {
        interval: 50
        repeat: true
        running: root.visible && root.locked
        onTriggered: root.lockedHover = helper.cursorInside(root, 8)
    }

    // Separate tiny unlock window so the main lyrics window stays 100% click-through.
    Window {
        id: unlockWindow
        width: 34
        height: 34
        x: Math.round(root.x + (root.width - width) / 2)
        y: Math.round(root.y + 4)
        color: "transparent"
        flags: Qt.FramelessWindowHint | Qt.WindowStaysOnTopHint | Qt.Tool
        transientParent: null
        visible: root.visible && root.locked && (root.lockedHover || unlockHover.hovered)

        Rectangle {
            anchors.fill: parent
            radius: 17
            color: unlockHover.hovered ? Qt.rgba(30 / 255, 30 / 255, 38 / 255, 0.9)
                                       : Qt.rgba(20 / 255, 20 / 255, 26 / 255, 0.72)
            border.width: 1
            border.color: Qt.rgba(1, 1, 1, 0.22)

            Icon {
                anchors.centerIn: parent
                glyph: Symbols.lock
                size: 18
                color: Qt.rgba(1, 1, 1, 0.95)
            }

            HoverHandler {
                id: unlockHover
                cursorShape: Qt.PointingHandCursor
            }

            TapHandler {
                onTapped: App.settings.desktopLyricsLocked = false
            }
        }
    }

    // Main interactive surface (unlocked).
    Item {
        id: surface
        anchors.fill: parent

        HoverHandler {
            id: surfaceHover
            enabled: !root.locked
        }

        // Subtle translucent backdrop when unlocked & hovered so drag area is obvious.
        Rectangle {
            anchors.fill: parent
            radius: 14
            color: Qt.rgba(16 / 255, 16 / 255, 22 / 255, 0.42)
            border.width: 1
            border.color: Qt.rgba(1, 1, 1, 0.12)
            opacity: !root.locked && (surfaceHover.hovered || toolbarHover.hovered || dragArea.pressed) ? 1 : 0
            Behavior on opacity {
                NumberAnimation { duration: 150 }
            }
        }

        // Drag anywhere on the surface to reposition.
        MouseArea {
            id: dragArea
            anchors.fill: parent
            enabled: !root.locked
            cursorShape: pressed ? Qt.ClosedHandCursor : Qt.OpenHandCursor
            property point pressGlobal: Qt.point(0, 0)
            property point startWin: Qt.point(0, 0)

            onPressed: mouse => {
                pressGlobal = mapToGlobal(mouse.x, mouse.y);
                startWin = Qt.point(root.x, root.y);
            }
            onPositionChanged: mouse => {
                if (!pressed)
                    return;
                const cur = mapToGlobal(mouse.x, mouse.y);
                root.x = Math.round(startWin.x + (cur.x - pressGlobal.x));
                root.y = Math.round(startWin.y + (cur.y - pressGlobal.y));
            }
            onReleased: {
                const center = root.centeredX();
                if (Math.abs(root.x - center) <= 60) {
                    root.x = center;
                    App.settings.desktopLyricsAutoCenter = true;
                } else {
                    App.settings.desktopLyricsAutoCenter = false;
                }
                App.settings.desktopLyricsX = root.x;
                App.settings.desktopLyricsY = root.y;
            }
        }

        // Left edge horizontal resize handle (unlocked).
        MouseArea {
            id: leftResize
            anchors.left: parent.left
            anchors.top: parent.top
            anchors.bottom: parent.bottom
            width: 10
            z: 2
            enabled: !root.locked
            cursorShape: Qt.SizeHorCursor
            property real pressGlobalX: 0
            property int startX: 0
            property int startWidth: 860

            onPressed: mouse => {
                pressGlobalX = mapToGlobal(mouse.x, mouse.y).x;
                startX = root.x;
                startWidth = root.width;
            }
            onPositionChanged: mouse => {
                if (!pressed)
                    return;
                const dx = Math.round(mapToGlobal(mouse.x, mouse.y).x - pressGlobalX);
                const maxW = Math.max(420, Screen.desktopAvailableWidth - 32);
                const newW = Math.max(420, Math.min(maxW, startWidth - dx));
                const appliedDx = startWidth - newW;
                root.x = startX + appliedDx;
                App.settings.desktopLyricsWidth = newW;
            }
            onReleased: {
                if (App.settings.desktopLyricsAutoCenter)
                    root.x = root.centeredX();
                App.settings.desktopLyricsX = root.x;
            }
        }

        // Right edge horizontal resize handle (unlocked).
        MouseArea {
            id: rightResize
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.bottom: parent.bottom
            width: 10
            z: 2
            enabled: !root.locked
            cursorShape: Qt.SizeHorCursor
            property real pressGlobalX: 0
            property int startWidth: 860

            onPressed: mouse => {
                pressGlobalX = mapToGlobal(mouse.x, mouse.y).x;
                startWidth = root.width;
            }
            onPositionChanged: mouse => {
                if (!pressed)
                    return;
                const dx = Math.round(mapToGlobal(mouse.x, mouse.y).x - pressGlobalX);
                const maxW = Math.max(420, Screen.desktopAvailableWidth - 32);
                App.settings.desktopLyricsWidth = Math.max(420, Math.min(maxW, startWidth + dx));
            }
            onReleased: {
                if (App.settings.desktopLyricsAutoCenter)
                    root.x = root.centeredX();
                App.settings.desktopLyricsX = root.x;
            }
        }

        // Unlocked hover toolbar.
        Rectangle {
            id: toolbar
            anchors.top: parent.top
            anchors.topMargin: 6
            anchors.horizontalCenter: parent.horizontalCenter
            height: 32
            width: toolbarRow.implicitWidth + 20
            radius: 16
            color: Qt.rgba(20 / 255, 20 / 255, 26 / 255, 0.82)
            border.width: 1
            border.color: Qt.rgba(1, 1, 1, 0.16)
            opacity: !root.locked && (surfaceHover.hovered || toolbarHover.hovered) ? 1 : 0
            visible: opacity > 0.01
            Behavior on opacity {
                NumberAnimation { duration: 150 }
            }

            HoverHandler {
                id: toolbarHover
                enabled: !root.locked
            }

            Row {
                id: toolbarRow
                anchors.centerIn: parent
                spacing: 4

                // -0.5s offset
                ToolPillButton {
                    label: "-0.5s"
                    tooltip: qsTr("歌词提前 0.5 秒")
                    onClicked: App.lyrics.setOffset(App.lyrics.offsetMs - 500)
                }
                // +0.5s offset
                ToolPillButton {
                    label: "+0.5s"
                    tooltip: qsTr("歌词延后 0.5 秒")
                    onClicked: App.lyrics.setOffset(App.lyrics.offsetMs + 500)
                }
                ToolIconButton {
                    glyph: Symbols.skip_previous
                    tooltip: qsTr("上一首")
                    onClicked: App.player.previous()
                }
                ToolIconButton {
                    glyph: root.playing ? Symbols.pause : Symbols.play_arrow
                    tooltip: root.playing ? qsTr("暂停") : qsTr("播放")
                    onClicked: App.player.playPause()
                }
                ToolIconButton {
                    glyph: Symbols.skip_next
                    tooltip: qsTr("下一首")
                    onClicked: App.player.next()
                }
                ToolIconButton {
                    glyph: Symbols.lock
                    tooltip: qsTr("锁定桌面歌词（鼠标穿透）")
                    onClicked: App.settings.desktopLyricsLocked = true
                }
                ToolIconButton {
                    glyph: Symbols.settings
                    tooltip: qsTr("桌面歌词设置")
                    onClicked: root.settingsRequested()
                }
                ToolIconButton {
                    glyph: Symbols.close
                    tooltip: qsTr("关闭桌面歌词")
                    onClicked: App.settings.desktopLyrics = false
                }
            }
        }

        // Lyric blur host (temporary blur-in on line change, disabled when settled).
        Item {
            id: lyricBlurHost
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: toolbar.bottom
            anchors.topMargin: 2
            anchors.bottom: parent.bottom
            layer.enabled: root.blurValue > 0.05
            layer.smooth: true
            layer.effect: MultiEffect {
                blurEnabled: true
                blur: Math.min(1.0, root.blurValue / 8.0)
                blurMax: 16
            }

            // Lyric content with spring/slide/pop transition.
            Column {
                id: lyricColumn
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.verticalCenter: parent.verticalCenter
                width: root.width - 24
                spacing: 2
                transform: [
                    Translate { y: lineYSpring.value },
                    Scale {
                        xScale: lineScaleSpring.value
                        yScale: lineScaleSpring.value
                        origin.x: lyricColumn.width / 2
                        origin.y: lyricColumn.height / 2
                    }
                ]

                OutlinedLyricItem {
                    id: mainLyric
                    width: parent.width
                    height: implicitHeight
                    maxWidth: root.width - 48
                    text: root.mainText
                    words: root.currentWords
                    lineStartMs: root.lineStartMs
                    lineEndMs: root.lineEndMs
                    timeMs: root.lyricTimeMs
                    progress: root.lineProgress
                    lyricFont: Fonts.fontOf(App.settings.desktopLyricsFontFamily, 700,
                                            App.settings.desktopLyricsFontSize)
                    fontSize: App.settings.desktopLyricsFontSize
                    textColor: "#FFFFFF"
                    highlightColor: root.highlightColor
                    strokeColor: root.activeStrokeColor
                    strokeWidth: root.activeStrokeWidth
                    sweepGlow: App.settings.desktopLyricsSweepGlow
                    wordFloat: App.settings.desktopLyricsWordFloat
                    wordGlow: App.settings.desktopLyricsWordGlow
                    layer.enabled: root.strokeMode === 2 || App.settings.desktopLyricsGlow
                    layer.smooth: true
                    layer.effect: MultiEffect {
                        shadowEnabled: true
                        shadowColor: root.strokeMode === 2
                                     ? Qt.rgba(0, 0, 0, 0.85)
                                     : Qt.rgba(root.highlightColor.r, root.highlightColor.g,
                                               root.highlightColor.b, 0.65)
                        shadowBlur: root.strokeMode === 2 ? 0.55 : 0.85
                        shadowVerticalOffset: root.strokeMode === 2 ? 1.5 : 0
                        shadowHorizontalOffset: 0
                    }
                }

                OutlinedLyricItem {
                    id: subLyric
                    visible: root.subText !== ""
                    width: parent.width
                    height: visible ? implicitHeight : 0
                    maxWidth: root.width - 64
                    text: root.subText
                    words: []
                    progress: 0.0
                    lyricFont: Fonts.fontOf(
                        App.settings.desktopLyricsSubFontFamily !== ""
                            ? App.settings.desktopLyricsSubFontFamily
                            : App.settings.desktopLyricsFontFamily,
                        600, App.settings.desktopLyricsSubFontSize)
                    fontSize: App.settings.desktopLyricsSubFontSize
                    textColor: {
                        const base = (App.settings.desktopLyricsDisplayMode === 0
                                      && App.settings.desktopLyricsSubFollowHighlight)
                                     ? root.highlightColor
                                     : App.settings.desktopLyricsSubColor;
                        return Qt.rgba(base.r, base.g, base.b,
                                       App.settings.desktopLyricsDisplayMode === 1 ? 0.78 : 0.94);
                    }
                    highlightColor: root.highlightColor
                    strokeColor: root.activeStrokeColor
                    strokeWidth: root.activeStrokeWidth > 0
                                 ? root.activeStrokeWidth * 0.7 : 0.0
                    sweepGlow: false
                    wordFloat: false
                    wordGlow: false
                    // Soft dark shadow only in soft-shadow mode, or when translation is near-white
                    // with zero stroke (colored translation stays crisp without a muddy halo).
                    readonly property bool subIsColored: App.settings.desktopLyricsDisplayMode === 0
                                                         && App.settings.desktopLyricsSubFollowHighlight
                    layer.enabled: root.strokeMode === 2
                                   || (!subIsColored && root.strokeMode !== 3
                                       && root.activeStrokeWidth <= 0.1)
                    layer.smooth: true
                    layer.effect: MultiEffect {
                        shadowEnabled: true
                        shadowColor: Qt.rgba(0, 0, 0, 0.72)
                        shadowBlur: 0.45
                        shadowVerticalOffset: 1.0
                        shadowHorizontalOffset: 0
                    }
                }
            }
        }
    }

    component ToolIconButton: Item {
        id: iconBtn
        property string glyph: ""
        property string tooltip: ""
        signal clicked

        width: 28
        height: 26

        Rectangle {
            anchors.fill: parent
            radius: 13
            color: iconHover.hovered ? Qt.rgba(1, 1, 1, 0.16) : "transparent"
        }
        Icon {
            anchors.centerIn: parent
            glyph: iconBtn.glyph
            size: 16
            fill: 1
            color: Qt.rgba(1, 1, 1, 0.92)
        }
        HoverHandler {
            id: iconHover
            cursorShape: Qt.PointingHandCursor
        }
        TapHandler {
            onTapped: iconBtn.clicked()
        }
    }

    component ToolPillButton: Item {
        id: pillBtn
        property string label: ""
        property string tooltip: ""
        signal clicked

        width: pillText.implicitWidth + 12
        height: 24

        Rectangle {
            anchors.fill: parent
            radius: 12
            color: pillHover.hovered ? Qt.rgba(1, 1, 1, 0.16) : "transparent"
        }
        Text {
            id: pillText
            anchors.centerIn: parent
            text: pillBtn.label
            color: Qt.rgba(1, 1, 1, 0.88)
            font.pixelSize: 11
            font.weight: Font.Medium
        }
        HoverHandler {
            id: pillHover
            cursorShape: Qt.PointingHandCursor
        }
        TapHandler {
            onTapped: pillBtn.clicked()
        }
    }
}

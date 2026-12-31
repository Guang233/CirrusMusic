pragma ComponentBehavior: Bound
import QtQuick
import Cirrus.Theme
import Cirrus.Presentation

// Fits the space between the cover and title without moving either. Keep the delegates
// across samples: only their heights follow the output, on the theme's short spring.
Item {
    id: root

    required property color tint
    readonly property real step: width / Math.max(1, bars.count)

    anchors.horizontalCenter: parent.horizontalCenter
    anchors.top: parent.bottom
    width: Math.min(216, parent.width * 0.8)
    height: 18
    visible: App.player.spectrumEnabled && App.player.status === Playback.Playing
    Accessible.ignored: true

    Repeater {
        id: bars
        model: root.visible ? App.player.spectrum.length : 0

        Rectangle {
            id: bar
            required property int index
            anchors.bottom: parent.bottom
            x: (index + 0.5) * root.step - width / 2
            width: root.step * 0.6
            height: root.height * level.value
            radius: width / 2
            color: root.tint
            opacity: 0.45 + 0.45 * level.value

            Spring {
                id: level
                target: bar.index < App.player.spectrum.length ? App.player.spectrum[bar.index] : 0
                spec: Theme.motion.fastEffects
            }
        }
    }
}

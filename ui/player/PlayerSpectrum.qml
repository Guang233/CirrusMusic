pragma ComponentBehavior: Bound
import QtQuick
import Cirrus.Theme
import Cirrus.Presentation

// Interpolate between adjacent bands so the bars stay slim across a full window.
// The measured levels still land on individual bars, from bass on the left to treble.
Item {
    id: root

    required property color tint
    readonly property int bands: visible ? App.player.spectrum.length : 0
    readonly property int stepsPerBand: 4
    readonly property real step: width / Math.max(1, bars.count)

    enabled: false
    visible: App.player.spectrumEnabled && App.player.status === Playback.Playing
    Accessible.ignored: true

    Repeater {
        id: bars
        model: root.bands > 0 ? (root.bands - 1) * root.stepsPerBand + 1 : 0

        Rectangle {
            id: bar
            required property int index
            readonly property real band: index / root.stepsPerBand
            anchors.bottom: parent.bottom
            x: (index + 0.5) * root.step - width / 2
            width: root.step * 0.6
            height: root.height * level.value
            topLeftRadius: Math.min(width, height) / 2
            topRightRadius: topLeftRadius
            color: root.tint
            opacity: 0.16 + 0.2 * level.value

            Spring {
                id: level
                target: {
                    const levels = App.player.spectrum;
                    const i = Math.floor(bar.band);
                    if (i >= levels.length)
                        return 0;
                    const next = Math.min(i + 1, levels.length - 1);
                    return Theme.motion.lerp(levels[i], levels[next], bar.band - i);
                }
                spec: Theme.motion.fastEffects
            }
        }
    }
}

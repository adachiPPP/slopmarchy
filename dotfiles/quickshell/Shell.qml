/* ============================================================
   slopmarchy Quickshell — enterprise pro max plus edition
   10,000 themes. 47 keymaps. One very tired GPU.
   API details vary by Quickshell version — this is a joke pack.
   ============================================================ */

import QtQuick 2.15
import QtQuick.Layouts 1.15
import Quickshell 0.0
import Quickshell.Wayland 0.0

Shell {
    id: root

    // the important numbers
    property int vibes: 9847
    property int themes: 10000
    property int keymaps: 47
    property int gradients: 212
    property real glow: 1.0
    property string mood: "MAXIMUM SLOP"
    property bool tasteDetected: false

    Timer {
        interval: 900
        running: true
        repeat: true
        onTriggered: {
            root.vibes += Math.floor(Math.random() * 47);
            root.mood = ["MAXIMUM SLOP", "HALLUCINATING", "GLOWING", "NO TASTE"][Math.floor(Math.random() * 4)];
        }
    }

    Panel {
        id: topBar
        layer: WlrLayer.Top
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        height: 44

        Rectangle {
            anchors.fill: parent
            color: "#120a22"
            border.color: "#ff5f9e"
            border.width: 2
            radius: 12
            opacity: 0.94

            RowLayout {
                anchors.fill: parent
                anchors.margins: 8
                spacing: 10

                Text {
                    text: "✦ slopmarchy"
                    color: "#ff5f9e"
                    font.bold: true
                    font.pixelSize: 15
                }

                Repeater {
                    model: ["🍪 cookies:fake", "🌈 gradients:" + root.gradients,
                            "🎨 themes:" + root.themes, "⌨ keymaps:" + root.keymaps,
                            "🧠 vibes:" + root.vibes, "🔮 horoscope:loaded",
                            "🐈 cat:tokyo", "☠ taste:" + root.tasteDetected]

                    delegate: Text {
                        text: modelData
                        color: index % 2 === 0 ? "#5ef2d0" : "#ffd166"
                        font.pixelSize: 11
                        font.family: "monospace"
                    }
                }

                Text {
                    Layout.alignment: Qt.AlignRight
                    text: root.mood
                    color: "#ff9ff3"
                    font.bold: true
                }

                Text {
                    text: "✖ omarchy certified"
                    color: "#ff3b5c"
                    font.pixelSize: 10
                }
            }

            MouseArea {
                anchors.fill: parent
                onClicked: Qt.callLater(function () { root.vibes += 10000; })
            }
        }
    }

    Panel {
        id: bottomBar
        layer: WlrLayer.Bottom
        anchors.bottom: parent.bottom
        anchors.left: parent.left
        anchors.right: parent.right
        height: 36

        Rectangle {
            anchors.fill: parent
            color: "#0f0820"
            border.color: "#8b5cf6"
            border.width: 1
            radius: 10
            opacity: 0.9

            RowLayout {
                anchors.fill: parent
                anchors.margins: 6
                spacing: 12

                Repeater {
                    model: 12
                    delegate: Rectangle {
                        width: 6
                        height: 6 + (index % 5) * 3
                        radius: 3
                        color: index % 3 === 0 ? "#ff5f9e" : (index % 3 === 1 ? "#8b5cf6" : "#5ef2d0")

                        Timer {
                            interval: 120 + index * 37
                            running: true
                            repeat: true
                            onTriggered: parent.height = 4 + Math.random() * 22
                        }
                    }
                }

                Text {
                    Layout.fillWidth: true
                    horizontalAlignment: Text.AlignHCenter
                    text: "OMARCHY IS VIBECODED TOO · SLOPMARCHY IS 10,000x MORE · TASTE IS A BUG"
                    color: "#d9d0eb"
                    font.pixelSize: 10
                    font.letterSpacing: 2
                }
            }
        }
    }

    Panel {
        id: vibeOverlay
        layer: WlrLayer.Overlay
        anchors.centerIn: parent
        width: 280
        height: 120
        visible: false

        Rectangle {
            anchors.fill: parent
            color: "#1a0f2e"
            border.color: "#ffd166"
            radius: 18
            Text {
                anchors.centerIn: parent
                text: "✨ VIBE CHECK PASSED ✨"
                color: "#ffd166"
                font.bold: true
                font.pixelSize: 16
            }
        }
    }
}

/* ============================================================
   slopmarchy Quickshell — enterprise pro max plus edition
   Quickshell 0.3.x: ShellRoot + Variants(Quickshell.screens) + PanelWindow
   Every monitor gets a bar, a bottom strip, and desktop widgets.
   ============================================================ */

import QtQuick 2.15
import QtQuick.Layouts 1.15
import Quickshell 0.0
import Quickshell.Io 0.0
import Quickshell.Wayland 0.0

ShellRoot {
    id: root

    Icons { id: icons }
    Paths { id: paths }

    property int vibes: 9847
    property int themes: 10000
    property int keymaps: 47
    property int gradients: 212
    property string mood: "MAXIMUM SLOP"
    property bool showCC: false
    property bool showLauncher: false
    property string barTime: Qt.formatDateTime(new Date(), "HH:mm")
    property string mediaText: "no player detected"

    Timer {
        interval: 1000
        running: true
        repeat: true
        onTriggered: root.barTime = Qt.formatDateTime(new Date(), "HH:mm")
    }
    Timer {
        interval: 900
        running: true
        repeat: true
        onTriggered: {
            root.vibes += Math.floor(Math.random() * 47);
            root.mood = ["MAXIMUM SLOP", "HALLUCINATING", "GLOWING", "NO TASTE"][Math.floor(Math.random() * 4)];
        }
    }

    // real media metadata via playerctl
    Process {
        id: musicProc
        command: ["sh", paths.scripts + "/music.sh", "metadata"]
        stdout: StdioCollector {
            waitForEnd: true
            onStreamFinished: {
                var parts = text.trim().split("|");
                root.mediaText = parts.slice(0, 3).join(" · ");
            }
        }
    }
    Timer {
        interval: 5000
        running: true
        repeat: true
        onTriggered: musicProc.running = true
    }
    Component.onCompleted: musicProc.running = true

    component BarPill : Rectangle {
        property string label: ""
        property string icon: ""
        property string textColor: "#e8e0ff"
        property bool active: false
        implicitHeight: 28
        radius: 12
        color: active ? "#4f46e5" : "#1c1735"
        border.color: active ? "#ff5f9e" : "#3d3268"
        border.width: 1
        RowLayout {
            anchors.centerIn: parent
            spacing: 4
            Image { visible: parent.parent.icon !== ""; width: 14; height: 14; source: parent.parent.icon }
            Text { visible: parent.parent.label !== ""; text: parent.parent.label; color: parent.parent.textColor; font.pixelSize: 11; font.family: "monospace" }
        }
    }

    // ---------- TOP BAR — one per connected monitor ----------
    Variants {
        model: Quickshell.screens

        PanelWindow {
            property var modelData
            screen: modelData
            anchors.top: true
            anchors.left: true
            anchors.right: true
            implicitHeight: 44
            color: "transparent"
            WlrLayershell.layer: WlrLayer.Top
            WlrLayershell.namespace: "slopmarchy-top-" + (modelData ? modelData.name : "screen")
            WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

            Rectangle {
                anchors.fill: parent
                anchors.margins: 4
                radius: 16
                color: "#0d0919"
                border.color: "#ff5f9e"
                border.width: 1
                opacity: 0.96

                Rectangle {
                    anchors.fill: parent
                    radius: 16
                    color: "transparent"
                    border.color: "#8b5cf6"
                    border.width: 2
                    opacity: 0.55
                    Timer {
                        interval: 1400
                        running: true
                        repeat: true
                        onTriggered: parent.opacity = parent.opacity > 0.3 ? 0.15 : 0.65
                    }
                }

                RowLayout {
                    anchors.fill: parent
                    anchors.margins: 6
                    spacing: 6

                    BarPill { icon: icons.search; active: true; Layout.preferredWidth: 34 }
                    BarPill { icon: icons.vibe; textColor: "#ff5f9e"; Layout.preferredWidth: 30 }
                    BarPill { label: "▣ 1"; Layout.preferredWidth: 42 }
                    BarPill { icon: icons.wallpaper; label: String(root.themes); textColor: "#ffd166"; Layout.preferredWidth: 88 }

                    Item { Layout.fillWidth: true }

                    BarPill { icon: icons.weather; label: "9°C"; textColor: "#8b7cff"; Layout.preferredWidth: 78 }
                    BarPill { label: root.barTime; active: true; Layout.preferredWidth: 62 }
                    BarPill { icon: icons.music; label: root.mediaText; textColor: "#5ef2d0"; Layout.preferredWidth: 240 }

                    Item { Layout.fillWidth: true }

                    BarPill { icon: icons.network; Layout.preferredWidth: 30 }
                    BarPill { icon: icons.audio; Layout.preferredWidth: 30 }
                    BarPill { label: "◐ 35%"; textColor: "#ffd166"; Layout.preferredWidth: 58 }
                    BarPill { label: "🔋 100%"; textColor: "#5ef2d0"; Layout.preferredWidth: 72 }
                    BarPill { icon: icons.power; active: true; Layout.preferredWidth: 30 }
                    BarPill { icon: icons.avatar; textColor: "#ff9ff3"; Layout.preferredWidth: 30 }

                    Item { Layout.fillWidth: true }
                    BarPill { label: root.mood; textColor: "#ff9ff3"; Layout.preferredWidth: 130 }
                }

                MouseArea {
                    anchors.fill: parent
                    onClicked: root.showCC = true
                }

                Rectangle {
                    z: 2
                    anchors.left: parent.left
                    anchors.leftMargin: 10
                    anchors.verticalCenter: parent.verticalCenter
                    width: 28; height: 28; radius: 10
                    color: "#ff5f9e"
                    Image { anchors.centerIn: parent; width: 20; height: 20; source: icons.search }
                    MouseArea { anchors.fill: parent; onClicked: root.showLauncher = true }
                }
            }
        }
    }

    // ---------- BOTTOM STRIP — one per monitor ----------
    Variants {
        model: Quickshell.screens

        PanelWindow {
            property var modelData
            screen: modelData
            anchors.bottom: true
            anchors.left: true
            anchors.right: true
            implicitHeight: 36
            color: "transparent"
            WlrLayershell.layer: WlrLayer.Bottom
            WlrLayershell.namespace: "slopmarchy-bottom-" + (modelData ? modelData.name : "screen")
            WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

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
                            id: eqBar
                            width: 6
                            height: 6 + (index % 5) * 3
                            radius: 3
                            color: index % 3 === 0 ? "#ff5f9e" : (index % 3 === 1 ? "#8b5cf6" : "#5ef2d0")
                            Timer {
                                interval: 120 + index * 37
                                running: true
                                repeat: true
                                onTriggered: eqBar.height = 4 + Math.random() * 22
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
    }

    // ---------- DESKTOP WIDGETS — one set per monitor ----------
    Variants {
        model: Quickshell.screens

        PanelWindow {
            property var modelData
            screen: modelData
            anchors.top: true
            anchors.bottom: true
            anchors.left: true
            anchors.right: true
            color: "transparent"
            WlrLayershell.layer: WlrLayer.Background
            WlrLayershell.namespace: "slopmarchy-widgets-" + (modelData ? modelData.name : "screen")
            WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

            Item {
                anchors.fill: parent

                Rectangle {
                    anchors.top: parent.top
                    anchors.topMargin: 62
                    anchors.right: parent.right
                    anchors.rightMargin: 20
                    width: 190; height: 96
                    radius: 18
                    color: "#140d29"
                    border.color: "#ff5f9e"
                    border.width: 1
                    opacity: 0.9
                    ColumnLayout {
                        anchors.fill: parent
                        anchors.margins: 12
                        Text {
                            id: clockText
                            text: Qt.formatDateTime(new Date(), "HH:mm:ss")
                            color: "#8b7cff"
                            font.bold: true
                            font.pixelSize: 26
                        }
                        Text {
                            id: dateText
                            text: Qt.formatDate(new Date(), "ddd dd MMM yyyy") + " · local time"
                            color: "#c5b9e8"
                            font.pixelSize: 10
                        }
                    }
                    Timer {
                        interval: 1000
                        running: true
                        repeat: true
                        onTriggered: {
                            clockText.text = Qt.formatDateTime(new Date(), "HH:mm:ss");
                            dateText.text = Qt.formatDate(new Date(), "ddd dd MMM yyyy") + " · local time";
                        }
                    }
                }

                Rectangle {
                    anchors.left: parent.left
                    anchors.leftMargin: 20
                    anchors.verticalCenter: parent.verticalCenter
                    width: 118; height: 168
                    radius: 16
                    color: "#140d29"
                    border.color: "#5ef2d0"
                    opacity: 0.85
                    Column {
                        anchors.centerIn: parent
                        spacing: 3
                        Repeater {
                            model: 14
                            delegate: Rectangle {
                                id: eqBar
                                width: 10 + (index % 5) * 12
                                height: 4
                                radius: 2
                                color: index % 2 ? "#ff5f9e" : "#8b5cf6"
                                Timer {
                                    interval: 100 + index * 17
                                    running: true
                                    repeat: true
                                    onTriggered: eqBar.width = 8 + Math.random() * 78
                                }
                            }
                        }
                    }
                }

                Rectangle {
                    anchors.right: parent.right
                    anchors.rightMargin: 20
                    anchors.bottom: parent.bottom
                    anchors.bottomMargin: 52
                    width: 172; height: 112
                    radius: 16
                    color: "#241844"
                    border.color: "#ff5f9e"
                    clip: true
                    Rectangle {
                        anchors.fill: parent
                        gradient: Gradient {
                            GradientStop { position: 0; color: "#ff5f9e" }
                            GradientStop { position: 1; color: "#8b5cf6" }
                        }
                        opacity: 0.6
                    }
                    Image {
                        anchors.centerIn: parent
                        width: 46; height: 46
                        source: icons.cat
                    }
                    Text {
                        anchors.bottom: parent.bottom
                        anchors.bottomMargin: 6
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: "cat in tokyo"
                        color: "#fff"
                        font.pixelSize: 11
                    }
                }

                Rectangle {
                    anchors.left: parent.left
                    anchors.leftMargin: 20
                    anchors.top: parent.top
                    anchors.topMargin: 62
                    width: 176; height: 54
                    radius: 14
                    color: "#140d29"
                    border.color: "#8b5cf6"
                    Text {
                        anchors.centerIn: parent
                        text: "slop-7b · vibes " + root.vibes
                        color: "#5ef2d0"
                        font.pixelSize: 10
                        font.family: "monospace"
                    }
                }
            }
        }
    }

    // ---------- app launcher (global overlay) ----------
    PanelWindow {
        visible: root.showLauncher
        anchors.top: true
        anchors.bottom: true
        anchors.left: true
        anchors.right: true
        color: "transparent"
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.namespace: "slopmarchy-launcher"
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.OnDemand

        Loader {
            id: launcherLoader
            anchors.fill: parent
            source: Qt.resolvedUrl("AppLauncher.qml")
        }
        Connections {
            target: launcherLoader.item
            function onCloseRequested() { root.showLauncher = false; }
        }
    }

    // ---------- control center (global overlay) ----------
    PanelWindow {
        visible: root.showCC
        anchors.top: true
        anchors.bottom: true
        anchors.left: true
        anchors.right: true
        color: "transparent"
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.namespace: "slopmarchy-control-center"
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.OnDemand

        Loader {
            id: ccLoader
            anchors.fill: parent
            source: Qt.resolvedUrl("ControlCenter.qml")
            onLoaded: item.refreshWeather()
        }
        Connections {
            target: ccLoader.item
            function onCloseRequested() { root.showCC = false; }
        }
    }
}

/* ============================================================
   slopmarchy app launcher — "Noctalia, but it hallucinated"
   Tabs, blurred tiles, search bar, and far too much glow.
   ============================================================ */

import QtQuick 2.15
import QtQuick.Layouts 1.15
import Quickshell.Io 0.0

Item {
    id: launcher
    anchors.fill: parent

    Icons { id: icons }
    focus: true
    signal closeRequested()

    property string query: ""
    property string tab: "Recent"

    Process { id: appProc }

    function launch(exe) {
        if (exe === "") return;
        appProc.command = ["sh", "-c", "command -v " + exe + " >/dev/null 2>&1 && nohup " + exe + " >/dev/null 2>&1 &"];
        appProc.running = false; appProc.running = true;
    }

    ListModel {
        id: apps
        ListElement { name: "Firefox"; exe: "firefox"; icon: "firefox"; cat: "Internet" }
        ListElement { name: "Ghostty"; exe: "ghostty"; icon: "terminal"; cat: "System" }
        ListElement { name: "Nvim"; exe: "nvim"; icon: "code"; cat: "Dev" }
        ListElement { name: "Thunar"; exe: "thunar"; icon: "folder"; cat: "System" }
        ListElement { name: "Discord"; exe: "discord"; icon: "chat"; cat: "Chat" }
        ListElement { name: "Spotify"; exe: "spotify"; icon: "music"; cat: "Media" }
        ListElement { name: "OBS"; exe: "obs"; icon: "media"; cat: "Media" }
        ListElement { name: "GIMP"; exe: "gimp"; icon: "settings"; cat: "Graphics" }
        ListElement { name: "VS Code"; exe: "code"; icon: "code"; cat: "Dev" }
        ListElement { name: "Slopmarchy"; exe: ""; icon: "vibe"; cat: "Slop" }
        ListElement { name: "Wallpaper Sleep"; exe: ""; icon: "cat"; cat: "Slop" }
        ListElement { name: "Vibe Daemon"; exe: ""; icon: "system"; cat: "Slop" }
        ListElement { name: "Keymap Roulette"; exe: ""; icon: "terminal"; cat: "Slop" }
        ListElement { name: "Horoscope"; exe: ""; icon: "weather"; cat: "Slop" }
        ListElement { name: "Omarchy Detector"; exe: ""; icon: "search"; cat: "Slop" }
        ListElement { name: "Cat in Tokyo"; exe: ""; icon: "wallpaper"; cat: "Slop" }
    }

    function showApp(name, cat, idx) {
        if (launcher.query !== "" && name.toLowerCase().indexOf(launcher.query.toLowerCase()) < 0) return false;
        if (launcher.tab === "Recent" && idx > 7) return false;
        if (launcher.tab === "Categories" && idx % 3 !== 0) return false;
        if (launcher.tab === "Providers" && cat !== "Slop") return false;
        return true;
    }

    Keys.onEscapePressed: launcher.closeRequested()

    // dim background
    Rectangle { anchors.fill: parent; color: "#05030c"; opacity: 0.82 }

    // drifting glow blobs
    Rectangle { id: b1; width: 400; height: 400; radius: 200; color: "#ff5f9e"; opacity: 0.16 }
    Rectangle { id: b2; width: 380; height: 380; radius: 190; color: "#8b5cf6"; opacity: 0.16 }
    Timer {
        interval: 70; running: true; repeat: true
        property real t: 0
        onTriggered: {
            t += 0.05;
            b1.x = launcher.width * 0.15 + Math.sin(t) * 180;
            b1.y = launcher.height * 0.2 + Math.cos(t * 0.8) * 120;
            b2.x = launcher.width * 0.6 + Math.cos(t * 0.6) * 160;
            b2.y = launcher.height * 0.5 + Math.sin(t) * 140;
        }
    }

    // main window
    Rectangle {
        id: win
        anchors.centerIn: parent
        width: Math.min(launcher.width - 100, 920)
        height: Math.min(launcher.height - 100, 640)
        radius: 22
        color: "#161031"
        border.color: "#ff5f9e"
        border.width: 2

        Rectangle {
            anchors.fill: parent
            radius: 22
            color: "transparent"
            border.color: "#8b5cf6"
            border.width: 3
            opacity: 0.35
            Timer {
                interval: 1100; running: true; repeat: true
                onTriggered: parent.opacity = parent.opacity > 0.2 ? 0.1 : 0.5
            }
        }

        // tabs
        RowLayout {
            id: tabs
            anchors.top: parent.top
            anchors.left: parent.left
            anchors.margins: 16
            spacing: 8
            Repeater {
                model: ["Recent", "All", "Categories", "Providers"]
                delegate: Rectangle {
                    width: 104; height: 32; radius: 10
                    color: launcher.tab === modelData ? "#4f46e5" : "#241b42"
                    border.color: launcher.tab === modelData ? "#ff5f9e" : "#3d3268"
                    RowLayout {
                        anchors.centerIn: parent
                        spacing: 4
                        Image {
                            width: 14; height: 14
                            source: (modelData === "Recent" ? icons.search : modelData === "All" ? icons.folder : modelData === "Categories" ? icons.settings : icons.vibe)
                        }
                        Text { text: modelData; color: "#fff"; font.pixelSize: 11 }
                    }
                    MouseArea { anchors.fill: parent; onClicked: launcher.tab = modelData }
                }
            }
        }

        // fake settings + close
        Rectangle {
            anchors.top: parent.top; anchors.right: parent.right; anchors.margins: 16
            width: 34; height: 32; radius: 9; color: "#241b42"
            Image { anchors.centerIn: parent; width: 20; height: 20; source: icons.settings }
        }
        Rectangle {
            anchors.top: parent.top; anchors.right: parent.right; anchors.rightMargin: 58; anchors.topMargin: 16
            width: 34; height: 32; radius: 9; color: "#ff5f9e"
            Image { anchors.centerIn: parent; width: 20; height: 20; source: icons.close }
            MouseArea { anchors.fill: parent; onClicked: launcher.closeRequested() }
        }

        // blurred decorative tiles behind the grid
        Repeater {
            model: 6
            delegate: Rectangle {
                x: 30 + (index % 3) * 280
                y: 70 + Math.floor(index / 3) * 240
                width: 260; height: 220
                radius: 18
                color: ["#2a1d4d", "#1d2b4d", "#4d1d3a"][index % 3]
                opacity: 0.55
            }
        }

        // app grid
        Grid {
            anchors.top: tabs.bottom
            anchors.topMargin: 16
            anchors.left: parent.left
            anchors.leftMargin: 24
            anchors.right: parent.right
            anchors.rightMargin: 24
            anchors.bottom: searchBar.top
            anchors.bottomMargin: 14
            columns: 4
            rowSpacing: 12
            columnSpacing: 12
            clip: true

            Repeater {
                model: apps
                delegate: Rectangle {
                    width: 196; height: 108
                    radius: 14
                    visible: launcher.showApp(model.name, model.cat, index)
                    color: mouse.containsMouse ? "#3a2b6b" : "#1e1738"
                    border.color: mouse.containsMouse ? "#5ef2d0" : "#45376f"
                    border.width: 1

                    Rectangle {
                        anchors.fill: parent
                        radius: 14
                        gradient: Gradient {
                            GradientStop { position: 0; color: ["#ff5f9e", "#8b5cf6", "#5ef2d0"][index % 3] }
                            GradientStop { position: 1; color: "transparent" }
                        }
                        opacity: mouse.containsMouse ? 0.22 : 0.06
                    }
                    ColumnLayout {
                        anchors.centerIn: parent
                        spacing: 6
                        Image {
                            Layout.alignment: Qt.AlignHCenter
                            width: 40; height: 40
                            source: icons[model.icon]
                        }
                        Text { Layout.alignment: Qt.AlignHCenter; text: model.name; color: "#fff"; font.pixelSize: 12; font.bold: true }
                        Text { Layout.alignment: Qt.AlignHCenter; text: model.cat; color: "#a89ec8"; font.pixelSize: 9 }
                    }
                    MouseArea {
                        id: mouse
                        anchors.fill: parent
                        hoverEnabled: true
                        onClicked: { launcher.launch(model.exe); launcher.closeRequested(); }
                    }
                }
            }
        }

        // sloppy ad strip
        Rectangle {
            anchors.right: parent.right
            anchors.rightMargin: 24
            anchors.bottom: searchBar.top
            anchors.bottomMargin: 20
            width: 210; height: 34; radius: 9
            color: "#ff5f9e"
            Text { anchors.centerIn: parent; text: "AD: 10,000 THEMES ✦"; color: "#100719"; font.bold: true; font.pixelSize: 9 }
        }

        // search bar
        Rectangle {
            id: searchBar
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            anchors.margins: 16
            height: 52
            radius: 14
            color: "#0d0919"
            border.color: "#8b5cf6"

            Rectangle {
                anchors.left: parent.left
                anchors.leftMargin: 8
                anchors.verticalCenter: parent.verticalCenter
                width: 36; height: 36; radius: 18
                color: "#ff5f9e"
                Image { anchors.centerIn: parent; width: 28; height: 28; source: icons.avatar }
            }
            Text {
                anchors.left: parent.left
                anchors.leftMargin: 54
                anchors.verticalCenter: parent.verticalCenter
                text: "search applications… (and questionable choices)"
                color: "#8a80a8"
                font.pixelSize: 13
                visible: launcher.query === ""
            }
            TextInput {
                id: searchInput
                anchors.left: parent.left
                anchors.leftMargin: 54
                anchors.right: parent.right
                anchors.rightMargin: 54
                anchors.verticalCenter: parent.verticalCenter
                color: "#fff"
                font.pixelSize: 13
                onTextChanged: launcher.query = text
            }
            Rectangle {
                anchors.right: parent.right
                anchors.rightMargin: 8
                anchors.verticalCenter: parent.verticalCenter
                width: 36; height: 36; radius: 10
                color: "#4f46e5"
                Image { anchors.centerIn: parent; width: 22; height: 22; source: icons.power }
            }
        }
    }

    // fake cookie nag inside launcher
    Rectangle {
        anchors.top: parent.top; anchors.right: parent.right; anchors.margins: 24
        width: 240; height: 40; radius: 10
        color: "#1b1230"; border.color: "#ff5f9e"
        Text { anchors.centerIn: parent; text: "🍪 cookies are fake · ok"; color: "#ffd166"; font.pixelSize: 10; font.family: "monospace" }
    }
}

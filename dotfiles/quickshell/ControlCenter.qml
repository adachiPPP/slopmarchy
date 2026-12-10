/* ============================================================
   slopmarchy control center — "Noctalia, but generated at 3am"
   Everything is fake. Everything glows. Nothing touches your system.
   QtQuick 6 / Quickshell 0.3.x
   ============================================================ */

import QtQuick 2.15
import QtQuick.Layouts 1.15
import Quickshell.Io 0.0

Item {
    id: cc
    anchors.fill: parent

    Icons { id: icons }
    Paths { id: paths }

    property string page: "Home"
    property string currentWallpaper: "cat-tokyo.svg"
    property bool exploded: false
    signal closeRequested()

    transform: Rotation {
        id: ccRotation
        angle: cc.settingRotation ? 2.5 : 0
        origin.x: cc.width / 2
        origin.y: cc.height / 2
        Behavior on angle { NumberAnimation { duration: 420; easing.type: Easing.OutBack } }
    }

    function show(p) {
        cc.page = p;
        cc.exploded = !cc.exploded;
    }

    // ---------- fake system numbers ----------
    property int vibes: 10000
    property int cpu: 2
    property int gpu: 12
    property int memory: 11
    property int battery: 100
    property int wifi: 68
    property bool dnd: false
    property bool nightLight: false
    property bool performance: true

    // settings (all fake, all maxed by default)
    property bool settingGlow: true
    property bool settingBlur: true
    property bool settingChaos: true
    property bool settingAds: true
    property bool settingCookies: true
    property bool settingRotation: false
    property int settingGlowLevel: 212
    property int settingBlurLevel: 18
    property string settingCountry: "Japan"
    property string settingState: "Tokyo"

    property string weatherOutput: "loading real weather…"

    function weatherPlace() {
        return cc.settingState + ", " + cc.settingCountry;
    }
    function refreshWeather() {
        weatherProc.command = ["sh", paths.scripts + "/weather.sh", cc.settingCountry, cc.settingState];
        weatherProc.running = true;
    }

    Process {
        id: weatherProc
        stdout: StdioCollector {
            waitForEnd: true
            onStreamFinished: cc.weatherOutput = text.trim()
        }
        onExited: if (exitCode !== 0) cc.weatherOutput = "weather lookup failed"
    }
    Timer {
        interval: 600000
        running: true
        repeat: true
        onTriggered: cc.refreshWeather()
    }
    Component.onCompleted: { cc.refreshWeather(); mediaProc.running = false; mediaProc.running = true; }

    property string mediaText: "no player detected"
    property string mediaArt: ""
    property string homeClock: Qt.formatDateTime(new Date(), "HH:mm")
    property string homeDate: Qt.formatDate(new Date(), "ddd dd MMM")
    property string wallpaperStatus: ""

    Process {
        id: mediaProc
        command: ["sh", paths.scripts + "/music.sh", "metadata"]
        stdout: StdioCollector {
            waitForEnd: true
            onStreamFinished: {
                var parts = text.trim().split("|");
                cc.mediaText = parts.slice(0, 3).join(" · ");
                cc.mediaArt = parts.length > 3 ? parts[3] : "";
            }
        }
    }
    Timer {
        interval: 5000
        running: true
        repeat: true
        onTriggered: mediaProc.running = true
    }

    Process {
        id: playerProc
        stdout: StdioCollector { waitForEnd: true }
    }
    function music(action) {
        playerProc.command = ["sh", paths.scripts + "/music.sh", action];
        playerProc.running = false; playerProc.running = true;
    }

    Process {
        id: wallpaperProc
        stdout: StdioCollector {
            waitForEnd: true
            onStreamFinished: {
                cc.wallpaperStatus = text.trim();
                toast.text = text.trim();
                toast.visible = true;
            }
        }
    }
    function applyWallpaper(name) {
        cc.currentWallpaper = name;
        wallpaperProc.command = ["sh", paths.scripts + "/set-wallpaper.sh", paths.wallpapers + "/" + name];
        wallpaperProc.running = false; wallpaperProc.running = true;
    }

    property int currentTheme: 1
    property string themeStatus: "theme-00001.conf · active"

    Process {
        id: themeProc
        stdout: StdioCollector {
            waitForEnd: true
            onStreamFinished: {
                cc.themeStatus = text.trim();
                toast.text = text.trim();
                toast.visible = true;
            }
        }
    }
    function applyTheme(n) {
        if (n < 1) n = 1;
        if (n > 10000) n = 10000;
        cc.currentTheme = n;
        var file = "theme-" + String(n).padStart(5, "0") + ".conf";
        themeProc.command = ["sh", paths.scripts + "/apply-theme.sh", paths.themes + "/" + file];
        themeProc.running = false; themeProc.running = true;
    }

    Timer {
        interval: 900
        running: true
        repeat: true
        onTriggered: {
            cc.vibes += Math.floor(Math.random() * 40);
            cc.cpu = 1 + Math.floor(Math.random() * 12);
            cc.gpu = 8 + Math.floor(Math.random() * 30);
            cc.memory = 9 + Math.floor(Math.random() * 8);
        }
    }

    // ---------- animated garbage background ----------
    Rectangle {
        anchors.fill: parent
        color: "#0b0716"
    }
    Rectangle {
        id: blob1
        width: 520; height: 520
        radius: 260
        x: -100; y: -120
        color: "#ff5f9e"
        opacity: 0.18
    }
    Rectangle {
        id: blob2
        width: 460; height: 460
        radius: 230
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        color: "#8b5cf6"
        opacity: 0.18
    }
    Timer {
        interval: 60
        running: true
        repeat: true
        property real t: 0
        onTriggered: {
            t += 0.06;
            blob1.x = -100 + Math.sin(t) * 180;
            blob1.y = -120 + Math.cos(t * 0.7) * 140;
            blob2.x = cc.width - 360 + Math.cos(t * 0.5) * 120;
            blob2.y = cc.height - 340 + Math.sin(t * 0.9) * 100;
        }
    }

    // scanline sweep
    Rectangle {
        id: scan
        width: parent.width
        height: 3
        color: "#ff5f9e"
        opacity: 0.25
        y: 0
        Timer {
            interval: 40
            running: true
            repeat: true
            onTriggered: {
                scan.y += 8;
                if (scan.y > cc.height) scan.y = -10;
            }
        }
    }

    // confetti rain inside the control center
    Repeater {
        model: 24
        delegate: Rectangle {
            width: 6; height: 10; radius: 2
            color: ["#ff5f9e", "#8b5cf6", "#5ef2d0", "#ffd166"][index % 4]
            opacity: 0.35
            x: (index * 83) % cc.width
            y: (index * 47) % cc.height
            Timer {
                interval: 80 + index * 7
                running: true
                repeat: true
                onTriggered: {
                    parent.y += 6 + (index % 4);
                    parent.rotation += 12;
                    if (parent.y > cc.height) parent.y = -20;
                }
            }
        }
    }

    // ---------- fake cookie popup, because of course ----------
    Rectangle {
        id: cookie
        z: 50
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 26
        width: 340; height: 62
        radius: 14
        color: "#1b1230"
        border.color: "#ff5f9e"
        border.width: 1
        visible: true
        Text {
            anchors.left: parent.left
            anchors.leftMargin: 14
            anchors.verticalCenter: parent.verticalCenter
            text: "🍪 cookies are fake · accept anyway?"
            color: "#ffd166"
            font.pixelSize: 11
            font.family: "monospace"
        }
        Rectangle {
            anchors.right: parent.right
            anchors.rightMargin: 10
            anchors.verticalCenter: parent.verticalCenter
            width: 72; height: 30; radius: 8
            color: "#ff5f9e"
            Text { anchors.centerIn: parent; text: "accept ✦"; color: "#100719"; font.bold: true; font.pixelSize: 10 }
            MouseArea { anchors.fill: parent; onClicked: cookie.visible = false }
        }
    }

    // ---------- sidebar ----------
    Rectangle {
        id: rail
        width: 64
        anchors.top: parent.top
        anchors.bottom: parent.bottom
        anchors.left: parent.left
        anchors.margins: 10
        radius: 18
        color: "#110c22"
        border.color: "#3b2f66"

        ListModel {
            id: nav
            ListElement { name: "Home"; icon: "home" }
            ListElement { name: "Themes"; icon: "vibe" }
            ListElement { name: "Wallpaper"; icon: "wallpaper" }
            ListElement { name: "Media"; icon: "media" }
            ListElement { name: "Audio"; icon: "audio" }
            ListElement { name: "Monitor"; icon: "monitor" }
            ListElement { name: "System"; icon: "system" }
            ListElement { name: "Power"; icon: "power" }
            ListElement { name: "Network"; icon: "network" }
            ListElement { name: "Bluetooth"; icon: "bluetooth" }
            ListElement { name: "Weather"; icon: "weather" }
            ListElement { name: "Calendar"; icon: "calendar" }
            ListElement { name: "Notifications"; icon: "bell" }
            ListElement { name: "Settings"; icon: "settings" }
        }

        Column {
            anchors.fill: parent
            anchors.margins: 8
            spacing: 4

            Repeater {
                model: nav
                delegate: Rectangle {
                    width: 48; height: 38
                    radius: 11
                    color: cc.page === model.name ? "#4f46e5" : (mouseArea.containsMouse ? "#2a2248" : "transparent")
                    border.color: cc.page === model.name ? "#ff5f9e" : "transparent"
                    Image {
                        anchors.centerIn: parent
                        width: 26; height: 26
                        source: icons[model.icon]
                        opacity: cc.page === model.name ? 1 : 0.62
                    }
                    MouseArea {
                        id: mouseArea
                        anchors.fill: parent
                        hoverEnabled: true
                        onClicked: cc.show(model.name)
                    }
                }
            }
        }
    }

    // ---------- top title bar ----------
    Text {
        id: title
        anchors.left: rail.right
        anchors.leftMargin: 20
        anchors.top: parent.top
        anchors.topMargin: 18
        text: cc.page.toUpperCase() + " ✦ SLOP EDITION"
        color: "#ff5f9e"
        font.bold: true
        font.pixelSize: 18
        font.letterSpacing: 3
        Timer {
            interval: 2200
            running: true
            repeat: true
            onTriggered: title.x = title.x === 0 ? 3 : 0
        }
    }
    Rectangle {
        anchors.right: parent.right
        anchors.rightMargin: 20
        anchors.top: parent.top
        anchors.topMargin: 16
        width: 68; height: 32; radius: 9
        color: "#2a2248"
        Image { anchors.centerIn: parent; width: 20; height: 20; source: icons.close }
        MouseArea { anchors.fill: parent; onClicked: cc.closeRequested() }
    }

    // marquee of buzzwords
    Rectangle {
        anchors.left: rail.right
        anchors.leftMargin: 20
        anchors.right: parent.right
        anchors.rightMargin: 20
        anchors.top: parent.top
        anchors.topMargin: 52
        height: 22
        radius: 8
        color: "#160f2c"
        clip: true
        Text {
            id: buzz
            text: "AGENTIC ✦ QUANTUM GLOW ✦ LATENT CATS ✦ 10,000× VIBECODED ✦ ZERO TASTE ✦ NEURAL DOTFILES ✦ "
            color: "#5ef2d0"
            font.pixelSize: 10
            font.family: "monospace"
            x: 0
            Timer {
                interval: 50
                running: true
                repeat: true
                onTriggered: { buzz.x -= 3; if (buzz.x < -buzz.width / 2) buzz.x = 0; }
            }
        }
    }

    // ---------- reusable tile ----------
    component Tile : Rectangle {
        property string label: ""
        property string glyph: ""
        property bool active: false
        width: 112; height: 74
        radius: 14
        color: active ? "#4f46e5" : "#1b1534"
        border.color: active ? "#ff5f9e" : "#45376f"
        border.width: 1
        Column {
            anchors.centerIn: parent
            spacing: 4
            Text { anchors.horizontalCenter: parent.horizontalCenter; text: glyph; color: "#e8e0ff"; font.pixelSize: 18 }
            Text { anchors.horizontalCenter: parent.horizontalCenter; text: label; color: "#bfb4e0"; font.pixelSize: 10 }
        }
        MouseArea { anchors.fill: parent; onClicked: active = !active }
    }

    // ---------- pages ----------
    Item {
        anchors.left: rail.right
        anchors.leftMargin: 20
        anchors.right: parent.right
        anchors.rightMargin: 20
        anchors.top: parent.top
        anchors.topMargin: 84
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 84

        // ---- HOME ----
        Loader {
            anchors.fill: parent
            visible: cc.page === "Home"
            sourceComponent: Component {
                Item {
                    anchors.fill: parent
                    ColumnLayout {
                        anchors.fill: parent
                        spacing: 12

                        Rectangle {
                            Layout.fillWidth: true
                            Layout.preferredHeight: 110
                            radius: 18
                            color: "#171131"
                            border.color: "#4f3f86"
                            RowLayout {
                                anchors.fill: parent
                                anchors.margins: 14
                                Rectangle {
                                    Layout.preferredWidth: 78; Layout.fillHeight: true
                                    radius: 39
                                    color: "#ff5f9e"
                                    Image { anchors.centerIn: parent; width: 56; height: 56; source: icons.avatar }
                                }
                                ColumnLayout {
                                    Layout.fillWidth: true
                                    Text { text: "adachi"; color: "#fff"; font.bold: true; font.pixelSize: 19 }
                                    Text { text: "adachi@utau"; color: "#a89ec8"; font.pixelSize: 11 }
                                    Text { text: "Uptime — 4 hours 17 minutes"; color: "#a89ec8"; font.pixelSize: 11 }
                                    Text { text: "slopmarchy v5.7.0 · Hyprland 0.57.0"; color: "#5ef2d0"; font.pixelSize: 10 }
                                }
                                Text { text: "✦ 10,000×\nVIBECODED"; color: "#ffd166"; font.bold: true; font.pixelSize: 13 }
                            }
                        }

                        Rectangle {
                            Layout.fillWidth: true
                            Layout.preferredHeight: 96
                            radius: 16
                            color: "#15102b"
                            border.color: "#3d3268"
                            RowLayout {
                                anchors.fill: parent
                                anchors.margins: 12
                                Rectangle {
                                    Layout.preferredWidth: 62; Layout.fillHeight: true
                                    radius: 10
                                    clip: true
                                    color: "#4f46e5"
                                    Image {
                                        anchors.fill: parent
                                        fillMode: Image.PreserveAspectCrop
                                        source: cc.mediaArt !== "" ? "file://" + cc.mediaArt : icons.music
                                        asynchronous: true
                                    }
                                }
                                ColumnLayout {
                                    Text { text: cc.mediaText.split(" · ")[0]; color: "#fff"; font.bold: true; elide: Text.ElideRight }
                                    Text { text: cc.mediaText; color: "#a89ec8"; font.pixelSize: 11; elide: Text.ElideRight }
                                    Rectangle {
                                        Layout.fillWidth: true; height: 6; radius: 3; color: "#2c2450"
                                        Rectangle { width: parent.width * 0.55; height: 6; radius: 3; color: "#ff5f9e" }
                                    }
                                }
                            }
                        }

                        Flow {
                            Layout.fillWidth: true
                            spacing: 8
                            Tile { label: "Wi-Fi"; glyph: "◈"; active: true }
                            Tile { label: "Bluetooth"; glyph: "✖"; active: cc.page === "Bluetooth" }
                            Tile { label: "Caffeine"; glyph: "☕"; active: false }
                            Tile { label: "Night Light"; glyph: "☾"; active: cc.nightLight }
                            Tile { label: "DND"; glyph: "⚲"; active: cc.dnd }
                            Tile { label: "Performance"; glyph: "⚡"; active: cc.performance }
                        }

                        Rectangle {
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            radius: 16
                            color: "#15102b"
                            border.color: "#3d3268"
                            RowLayout {
                                anchors.fill: parent
                                anchors.margins: 16
                                Text { text: cc.homeClock; color: "#8b7cff"; font.bold: true; font.pixelSize: 34 }
                                ColumnLayout {
                                    Text { text: cc.homeDate; color: "#fff"; font.pixelSize: 12 }
                                    Text {
                                        text: cc.weatherOutput.split("\n").length > 1 ? cc.weatherOutput.split("\n")[1].replace("NOW:", "").replace(/\|/g, " · ") : "weather loading…"
                                        color: "#5ef2d0"; font.pixelSize: 11; wrapMode: Text.Wrap
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }

        // ---- THEMES ----
        Loader {
            anchors.fill: parent
            visible: cc.page === "Themes"
            sourceComponent: Component {
                Item {
                    anchors.fill: parent
                    ColumnLayout {
                        anchors.fill: parent
                        anchors.margins: 20
                        spacing: 14
                        Text { text: "10,000 REAL THEMES ✦ pick one, it actually applies"; color: "#ffd166"; font.bold: true; font.pixelSize: 14 }
                        Text { text: cc.themeStatus; color: "#5ef2d0"; font.pixelSize: 11; font.family: "monospace" }

                        Rectangle {
                            Layout.fillWidth: true
                            height: 12; radius: 6; color: "#2c2450"
                            Rectangle {
                                width: parent.width * (cc.currentTheme - 1) / 9999
                                height: 12; radius: 6
                                color: "#ff5f9e"
                            }
                            MouseArea {
                                anchors.fill: parent
                                onClicked: cc.applyTheme(Math.round(1 + mouseX / width * 9999))
                            }
                        }

                        RowLayout {
                            Layout.fillWidth: true
                            spacing: 8
                            Rectangle {
                                width: 130; height: 38; radius: 9
                                color: "#221a40"; border.color: "#8b5cf6"
                                TextInput {
                                    id: themeInput
                                    anchors.fill: parent
                                    anchors.margins: 9
                                    text: String(cc.currentTheme)
                                    color: "#fff"
                                    font.pixelSize: 13
                                    validator: IntValidator { bottom: 1; top: 10000 }
                                    onAccepted: cc.applyTheme(parseInt(text, 10))
                                }
                            }
                            Rectangle {
                                width: 70; height: 38; radius: 9; color: "#4f46e5"
                                Text { anchors.centerIn: parent; text: "apply"; color: "#fff"; font.pixelSize: 11 }
                                MouseArea { anchors.fill: parent; onClicked: cc.applyTheme(parseInt(themeInput.text, 10)) }
                            }
                            Rectangle {
                                width: 70; height: 38; radius: 9; color: "#241b42"
                                Text { anchors.centerIn: parent; text: "random"; color: "#ffd166"; font.pixelSize: 11 }
                                MouseArea { anchors.fill: parent; onClicked: { cc.applyTheme(1 + Math.floor(Math.random() * 10000)); themeInput.text = String(cc.currentTheme); } }
                            }
                            Rectangle {
                                width: 44; height: 38; radius: 9; color: "#241b42"
                                Text { anchors.centerIn: parent; text: "◀"; color: "#fff" }
                                MouseArea { anchors.fill: parent; onClicked: { themeInput.text = String(Math.max(1, cc.currentTheme - 1)); cc.applyTheme(cc.currentTheme - 1); } }
                            }
                            Rectangle {
                                width: 44; height: 38; radius: 9; color: "#241b42"
                                Text { anchors.centerIn: parent; text: "▶"; color: "#fff" }
                                MouseArea { anchors.fill: parent; onClicked: { cc.applyTheme(cc.currentTheme + 1); themeInput.text = String(cc.currentTheme); } }
                            }
                        }
                        Text {
                            text: "theme files: 10,000 · source: ~/.config/slopmarchy/themes
applying writes hypr/themes.conf, recolors waybar and reloads (no session kill)"
                            color: "#a89ec8"; font.pixelSize: 10; font.family: "monospace"; wrapMode: Text.Wrap
                        }
                    }
                }
            }
        }

        // ---- WALLPAPER ----
        Loader {
            anchors.fill: parent
            visible: cc.page === "Wallpaper"
            sourceComponent: Component {
                Item {
                    anchors.fill: parent
                    Text { text: "WALLPAPER SLEEP — 4K AI CATS, ZERO TASTE"; color: "#ffd166"; font.pixelSize: 12; font.family: "monospace" }
                    Grid {
                        anchors.top: parent.top
                        anchors.topMargin: 30
                        anchors.left: parent.left
                        width: parent.width
                        spacing: 12
                        columns: Math.max(2, Math.floor(parent.width / 180))
                        Repeater {
                            model: ["cat-tokyo.svg", "neon-cat-01.svg", "neon-cat-02.svg", "neon-cat-03.svg", "neon-cat-04.svg", "neon-cat-05.svg", "neon-cat-06.svg", "neon-cat-07.svg", "neon-cat-08.svg", "neon-cat-09.svg", "neon-cat-10.svg", "neon-cat-11.svg", "neon-cat-12.svg", "neon-cat-13.svg", "neon-cat-14.svg", "neon-cat-15.svg", "neon-cat-16.svg", "neon-cat-17.svg", "neon-cat-18.svg", "neon-cat-19.svg", "neon-cat-20.svg", "neon-cat-21.svg", "neon-cat-22.svg", "neon-cat-23.svg", "neon-cat-24.svg",
                            "downloaded-tokyo-night.jpg", "downloaded-cat-tokyo-5k.jpg", "downloaded-cat-tokyo-city.jpg"]
                            delegate: Rectangle {
                                width: 160; height: 104; radius: 12
                                clip: true
                                color: "#241844"
                                border.color: cc.currentWallpaper === modelData ? "#ff5f9e" : "#4a3b78"
                                border.width: cc.currentWallpaper === modelData ? 3 : 1
                                Image {
                                    anchors.fill: parent
                                    anchors.margins: 6
                                    source: "file://" + paths.wallpapers + "/" + modelData
                                    fillMode: Image.PreserveAspectCrop
                                    asynchronous: true
                                    cache: false
                                }
                                Text {
                                    anchors.bottom: parent.bottom
                                    anchors.bottomMargin: 3
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    text: modelData
                                    color: "#d9cff0"
                                    font.pixelSize: 9
                                }
                                MouseArea {
                                    anchors.fill: parent
                                    onClicked: {
                                        cc.applyWallpaper(modelData);
                                        cc.exploded = !cc.exploded;
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }

        // ---- MEDIA ----
        Loader {
            anchors.fill: parent
            visible: cc.page === "Media"
            sourceComponent: Component {
                Item {
                    id: mediaPage
                    anchors.fill: parent
                    property var parts: cc.mediaText.split(" · ")
                    RowLayout {
                        anchors.fill: parent
                        spacing: 14
                        Rectangle {
                            Layout.fillWidth: true; Layout.fillHeight: true
                            radius: 16; color: "#15102b"; border.color: "#4a3b78"
                            ColumnLayout {
                                anchors.fill: parent; anchors.margins: 18; spacing: 10
                                Text { text: "Now Playing · playerctl"; color: "#fff"; font.bold: true; font.pixelSize: 18 }
                                Rectangle {
                                    Layout.alignment: Qt.AlignHCenter
                                    width: 150; height: 150; radius: 14
                                    color: "#4f46e5"
                                    Image {
                                    anchors.centerIn: parent
                                    width: 120; height: 120
                                    fillMode: Image.PreserveAspectCrop
                                    source: cc.mediaArt !== "" ? "file://" + cc.mediaArt : icons.music
                                }
                                }
                                Text {
                                    Layout.alignment: Qt.AlignHCenter
                                    text: mediaPage.parts.length > 0 ? mediaPage.parts[0] : "nothing playing"
                                    color: "#fff"; font.bold: true; font.pixelSize: 15
                                    elide: Text.ElideRight
                                }
                                Text {
                                    Layout.alignment: Qt.AlignHCenter
                                    text: (mediaPage.parts.length > 1 ? mediaPage.parts[1] : "unknown artist") + " · " + (mediaPage.parts.length > 2 ? mediaPage.parts[2] : "Stopped")
                                    color: "#5ef2d0"; font.pixelSize: 11
                                }
                                RowLayout {
                                    Layout.alignment: Qt.AlignHCenter
                                    spacing: 6
                                    ListModel {
                                        id: playerActions
                                        ListElement { glyph: "⏮"; action: "previous" }
                                        ListElement { glyph: "◀◀"; action: "seekb" }
                                        ListElement { glyph: "⏯"; action: "toggle" }
                                        ListElement { glyph: "▶▶"; action: "seekf" }
                                        ListElement { glyph: "⏭"; action: "next" }
                                        ListElement { glyph: "⏹"; action: "stop" }
                                        ListElement { glyph: "−"; action: "voldown" }
                                        ListElement { glyph: "+"; action: "volup" }
                                    }
                                    Repeater {
                                        model: playerActions
                                        delegate: Rectangle {
                                            width: 38; height: 34; radius: 9
                                            color: model.action === "toggle" ? "#ff5f9e" : "#4f46e5"
                                            Text { anchors.centerIn: parent; text: model.glyph; color: model.action === "toggle" ? "#100719" : "#fff"; font.pixelSize: 12 }
                                            MouseArea { anchors.fill: parent; onClicked: cc.music(model.action) }
                                        }
                                    }
                                }
                            }
                        }
                        Rectangle {
                            Layout.preferredWidth: 180; Layout.fillHeight: true
                            radius: 16; color: "#15102b"; border.color: "#4a3b78"
                            ColumnLayout { anchors.fill: parent; anchors.margins: 14
                                Text { text: "LIVE VIBES"; color: "#fff"; font.bold: true }
                                Text { text: "playerctl connected · " + cc.vibes + " vibes"; color: "#5ef2d0"; font.pixelSize: 10; wrapMode: Text.Wrap }
                                Repeater {
                                    model: 20
                                    delegate: Rectangle {
                                        Layout.fillWidth: true
                                        height: 4; radius: 2
                                        color: index % 2 ? "#ff5f9e" : "#8b5cf6"
                                        opacity: 0.3 + Math.random() * 0.6
                                        Timer {
                                            interval: 120 + index * 23
                                            running: true
                                            repeat: true
                                            onTriggered: parent.opacity = 0.2 + Math.random() * 0.8
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }

        // ---- AUDIO ----
        Loader {
            anchors.fill: parent
            visible: cc.page === "Audio"
            sourceComponent: Component {
                Item {
                    anchors.fill: parent
                    ColumnLayout {
                        anchors.fill: parent; spacing: 12
                        Text { text: "Output · Built-in Analog Stereo — 35%"; color: "#fff"; font.pixelSize: 14 }
                        Rectangle { Layout.fillWidth: true; height: 12; radius: 6; color: "#2c2450"
                            Rectangle { width: parent.width * 0.35; height: 12; radius: 6; color: "#4f46e5" } }
                        Text { text: "Input · Built-in Analog Stereo — 52%"; color: "#fff"; font.pixelSize: 14 }
                        Rectangle { Layout.fillWidth: true; height: 12; radius: 6; color: "#2c2450"
                            Rectangle { width: parent.width * 0.52; height: 12; radius: 6; color: "#ff5f9e" } }
                        Rectangle {
                            Layout.fillWidth: true; Layout.fillHeight: true
                            radius: 14; color: "#15102b"; border.color: "#4a3b78"
                            Text { anchors.centerIn: parent; text: "Application Volumes\n\ncpal-pulseaudio-4749 — 100%\nslopmarchy-vibe-daemon — ∞%\ncat in tokyo — 4%"; color: "#d9cff0"; font.pixelSize: 13; font.family: "monospace" }
                        }
                    }
                }
            }
        }

        // ---- MONITOR ----
        Loader {
            anchors.fill: parent
            visible: cc.page === "Monitor"
            sourceComponent: Component {
                Item {
                    anchors.fill: parent
                    ColumnLayout {
                        anchors.fill: parent; spacing: 12
                        Repeater {
                            model: ["eDP-1 · 1920x1080 · 55%", "HDMI-A-1 · 2560x1440 · Disabled"]
                            delegate: Rectangle {
                                Layout.fillWidth: true; Layout.preferredHeight: 96
                                radius: 14; color: "#15102b"; border.color: "#4a3b78"
                                ColumnLayout {
                                    anchors.fill: parent; anchors.margins: 14
                                    Text { text: modelData; color: "#fff"; font.pixelSize: 13 }
                                    Rectangle { Layout.fillWidth: true; height: 8; radius: 4; color: "#2c2450"
                                        Rectangle { width: parent.width * (index === 0 ? 0.55 : 0); height: 8; radius: 4; color: "#5ef2d0" } }
                                }
                            }
                        }
                    }
                }
            }
        }

        // ---- SYSTEM ----
        Loader {
            anchors.fill: parent
            visible: cc.page === "System"
            sourceComponent: Component {
                Item {
                    anchors.fill: parent
                    Grid {
                        anchors.fill: parent
                        columns: 2; spacing: 12
                        Repeater {
                            model: ["CPU","Memory","GPU","Network","Vibes","Themes"]
                            delegate: Rectangle {
                                width: (parent.width - 12) / 2; height: (parent.height - 24) / 3
                                radius: 14; color: "#15102b"; border.color: "#4a3b78"
                                ColumnLayout {
                                    anchors.fill: parent; anchors.margins: 12
                                    Text { text: modelData; color: "#fff"; font.bold: true; font.pixelSize: 14 }
                                    RowLayout {
                                        Repeater {
                                            model: 20
                                            delegate: Rectangle {
                                                width: 4; height: 8 + Math.random() * 34
                                                radius: 2
                                                color: ["#ff5f9e","#8b5cf6","#5ef2d0"][index % 3]
                                            }
                                        }
                                    }
                                    Text {
                                        text: modelData === "Vibes" ? cc.vibes : (modelData === "Themes" ? 10000 : (modelData === "CPU" ? cc.cpu + "%" : (modelData === "GPU" ? cc.gpu + "%" : cc.memory + "%")))
                                        color: "#ffd166"; font.pixelSize: 12
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }

        // ---- POWER ----
        Loader {
            anchors.fill: parent
            visible: cc.page === "Power"
            sourceComponent: Component {
                Item {
                    anchors.fill: parent
                    ColumnLayout {
                        anchors.fill: parent; spacing: 12
                        Rectangle {
                            Layout.fillWidth: true; Layout.preferredHeight: 90
                            radius: 14; color: "#15102b"; border.color: "#4a3b78"
                            ColumnLayout { anchors.fill: parent; anchors.margins: 14
                                Text { text: "Battery — " + cc.battery + "% Plugged in"; color: "#fff" }
                                Rectangle { Layout.fillWidth: true; height: 10; radius: 5; color: "#2c2450"
                                    Rectangle { width: parent.width; height: 10; radius: 5; color: "#5ef2d0" } }
                            }
                        }
                        RowLayout {
                            Layout.fillWidth: true
                            Repeater {
                                model: ["Power Saver","Balanced","Performance"]
                                delegate: Rectangle {
                                    width: 120; height: 44; radius: 10
                                    color: (modelData === "Performance" && cc.performance) ? "#4f46e5" : "#1b1534"
                                    Text { anchors.centerIn: parent; text: modelData; color: "#fff"; font.pixelSize: 11 }
                                }
                            }
                        }
                        Rectangle {
                            Layout.fillWidth: true; Layout.fillHeight: true
                            radius: 14; color: "#15102b"; border.color: "#4a3b78"
                            Text { anchors.centerIn: parent; text: "Battery Health 100%\nrestraint: deleted ✦"; color: "#ffd166"; font.pixelSize: 14 }
                        }
                    }
                }
            }
        }

        // ---- NETWORK ----
        Loader {
            anchors.fill: parent
            visible: cc.page === "Network"
            sourceComponent: Component {
                Item {
                    anchors.fill: parent
                    ColumnLayout {
                        anchors.fill: parent; spacing: 12
                        Rectangle { Layout.fillWidth: true; Layout.preferredHeight: 70; radius: 14; color: "#15102b"; border.color: "#4a3b78"
                            Text { anchors.centerIn: parent; text: "Current Connection · enp4s0 · 192.168.1.108"; color: "#fff"; font.pixelSize: 13 } }
                        Rectangle {
                            Layout.fillWidth: true; Layout.fillHeight: true
                            radius: 14; color: "#15102b"; border.color: "#4a3b78"
                            ColumnLayout { anchors.fill: parent; anchors.margins: 16
                                Text { text: "Wi-Fi · " + cc.wifi + "%"; color: "#5ef2d0"; font.pixelSize: 14 }
                                Rectangle { Layout.fillWidth: true; height: 10; radius: 5; color: "#2c2450"
                                    Rectangle { width: parent.width * cc.wifi / 100; height: 10; radius: 5; color: "#4f46e5" } }
                                Text { text: "SL0P-WIFI-47 · secured · cat in tokyo hotspot"; color: "#a89ec8"; font.pixelSize: 11 }
                            }
                        }
                    }
                }
            }
        }

        // ---- BLUETOOTH ----
        Loader {
            anchors.fill: parent
            visible: cc.page === "Bluetooth"
            sourceComponent: Component {
                Rectangle {
                    anchors.fill: parent; radius: 14; color: "#15102b"; border.color: "#4a3b78"
                    ColumnLayout { anchors.fill: parent; anchors.margins: 20
                        Text { text: "Bluetooth · off (like taste)"; color: "#fff"; font.pixelSize: 14 }
                        Text { text: "Discoverable by nearby devices · no"; color: "#a89ec8"; font.pixelSize: 12 }
                        Text { text: "No devices. Only vibes."; color: "#5ef2d0"; font.pixelSize: 12 }
                    }
                }
            }
        }

        // ---- WEATHER ----
        Loader {
            anchors.fill: parent
            visible: cc.page === "Weather"
            sourceComponent: Component {
                Item {
                    id: weatherPage
                    anchors.fill: parent
                    property var lines: cc.weatherOutput.split("\n")
                    property string place: lines.length > 0 ? lines[0].replace("PLACE:", "") : "—"
                    property string now: lines.length > 1 ? lines[1].replace("NOW:", "").replace(/\|/g, " · ") : cc.weatherOutput
                    RowLayout {
                        anchors.fill: parent; spacing: 12
                        Rectangle {
                            Layout.fillWidth: true; Layout.fillHeight: true
                            radius: 14; color: "#15102b"; border.color: "#4a3b78"
                            ColumnLayout { anchors.fill: parent; anchors.margins: 18
                                Text { text: place; color: "#8b7cff"; font.pixelSize: 13 }
                                Text { text: now.split(" · ")[0]; color: "#fff"; font.bold: true; font.pixelSize: 36 }
                                Text { text: now; color: "#5ef2d0"; font.pixelSize: 12; wrapMode: Text.Wrap }
                                Text { text: "source: Open-Meteo · set country/state in Settings"; color: "#8a80a8"; font.pixelSize: 10 }
                            }
                        }
                        Rectangle {
                            Layout.preferredWidth: 260; Layout.fillHeight: true
                            radius: 14; color: "#15102b"; border.color: "#4a3b78"
                            ColumnLayout { anchors.fill: parent; anchors.margins: 14
                                Text { text: "5-day forecast"; color: "#fff"; font.bold: true }
                                Repeater {
                                    model: Math.max(0, weatherPage.lines.length - 2)
                                    delegate: Text {
                                        text: weatherPage.lines[index + 2].replace("DAY:", "").replace(/\|/g, " · ")
                                        color: "#c5b9e8"
                                        font.pixelSize: 10
                                        wrapMode: Text.Wrap
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }

        // ---- CALENDAR ----
        Loader {
            anchors.fill: parent
            visible: cc.page === "Calendar"
            sourceComponent: Component {
                Item {
                    anchors.fill: parent
                    RowLayout {
                        anchors.fill: parent; spacing: 12
                        Rectangle {
                            Layout.fillWidth: true; Layout.fillHeight: true
                            radius: 14; color: "#15102b"; border.color: "#4a3b78"
                            ColumnLayout { anchors.fill: parent; anchors.margins: 16
                                Text { text: "December 2026"; color: "#fff"; font.bold: true; font.pixelSize: 18 }
                                Text { text: "Sun Mon Tue Wed Thu Fri Sat\n 29  30   1   2   3   4   5\n  6   7   8   9  10  11  12\n 13  14  15  16  17  18  19"; color: "#c5b9e8"; font.family: "monospace"; font.pixelSize: 12 }
                            }
                        }
                        Rectangle {
                            Layout.preferredWidth: 220; Layout.fillHeight: true
                            radius: 14; color: "#15102b"; border.color: "#4a3b78"
                            Text { anchors.centerIn: parent; text: "No events.\nYour calendar is as empty\nas your restraint."; color: "#a89ec8"; font.pixelSize: 12 }
                        }
                    }
                }
            }
        }

        // ---- NOTIFICATIONS ----
        Loader {
            anchors.fill: parent
            visible: cc.page === "Notifications"
            sourceComponent: Component {
                Rectangle {
                    anchors.fill: parent; radius: 14; color: "#15102b"; border.color: "#4a3b78"
                    ColumnLayout { anchors.fill: parent; anchors.margins: 18
                        Text { text: "All · Today · Yesterday · Older"; color: "#8b7cff"; font.pixelSize: 12 }
                        Text { text: "No Notifications"; color: "#fff"; font.bold: true; font.pixelSize: 16 }
                        Text { text: "Recent notifications will show here. The AI is still thinking."; color: "#a89ec8"; font.pixelSize: 12 }
                    }
                }
            }
        }
        // ---- SETTINGS ----
        Loader {
            anchors.fill: parent
            visible: cc.page === "Settings"
            sourceComponent: Component {
                Item {
                    anchors.fill: parent
                    ColumnLayout {
                        anchors.fill: parent
                        anchors.margins: 18
                        spacing: 10

                        Text { text: "REAL WEATHER LOCATION (no fake numbers, I promise)"; color: "#ffd166"; font.pixelSize: 12; font.family: "monospace" }
                        RowLayout {
                            Layout.fillWidth: true
                            spacing: 8
                            Rectangle {
                                width: 150; height: 36; radius: 9
                                color: "#221a40"; border.color: "#8b5cf6"
                                TextInput {
                                    id: countryInput
                                    anchors.fill: parent
                                    anchors.margins: 9
                                    text: cc.settingCountry
                                    color: "#fff"
                                    font.pixelSize: 11
                                    onTextChanged: cc.settingCountry = text
                                    onAccepted: cc.refreshWeather()
                                }
                                Text { text: "country"; anchors.bottom: parent.bottom; anchors.bottomMargin: -14; color: "#8a80a8"; font.pixelSize: 8 }
                            }
                            Rectangle {
                                width: 150; height: 36; radius: 9
                                color: "#221a40"; border.color: "#5ef2d0"
                                TextInput {
                                    id: stateInput
                                    anchors.fill: parent
                                    anchors.margins: 9
                                    text: cc.settingState
                                    color: "#fff"
                                    font.pixelSize: 11
                                    onTextChanged: cc.settingState = text
                                    onAccepted: cc.refreshWeather()
                                }
                                Text { text: "state / city"; anchors.bottom: parent.bottom; anchors.bottomMargin: -14; color: "#8a80a8"; font.pixelSize: 8 }
                            }
                            Rectangle {
                                width: 90; height: 36; radius: 9
                                color: "#4f46e5"
                                Text { anchors.centerIn: parent; text: "apply ✦"; color: "#fff"; font.pixelSize: 11; font.bold: true }
                                MouseArea { anchors.fill: parent; onClicked: { cc.refreshWeather(); toast.text = "🌍 fetching real weather for " + cc.weatherPlace(); toast.visible = true; } }
                            }
                        }
                        Text { text: "current: " + cc.weatherPlace(); color: "#5ef2d0"; font.pixelSize: 11 }

                        Text { text: "SLOP SETTINGS"; color: "#ff5f9e"; font.bold: true; font.pixelSize: 12 }
                        Repeater {
                            model: ["Glow", "Blur", "Chaos", "Ads", "Cookies", "Screen rotation"]
                            delegate: Rectangle {
                                Layout.fillWidth: true
                                height: 34
                                radius: 9
                                color: "#1b1534"
                                border.color: "#3d3268"
                                Text { anchors.left: parent.left; anchors.leftMargin: 12; anchors.verticalCenter: parent.verticalCenter; text: modelData; color: "#d9cff0"; font.pixelSize: 11 }
                                Rectangle {
                                    anchors.right: parent.right
                                    anchors.rightMargin: 12
                                    anchors.verticalCenter: parent.verticalCenter
                                    width: 38; height: 20; radius: 10
                                    color: (index === 0 ? cc.settingGlow : index === 1 ? cc.settingBlur : index === 2 ? cc.settingChaos : index === 3 ? cc.settingAds : index === 4 ? cc.settingCookies : cc.settingRotation) ? "#4f46e5" : "#2b2448"
                                    Rectangle {
                                        width: 16; height: 16; radius: 8
                                        color: "#fff"
                                        x: parent.color === "#4f46e5" ? 19 : 2
                                        anchors.verticalCenter: parent.verticalCenter
                                    }
                                    MouseArea {
                                        anchors.fill: parent
                                        onClicked: {
                                            if (index === 0) cc.settingGlow = !cc.settingGlow;
                                            else if (index === 1) cc.settingBlur = !cc.settingBlur;
                                            else if (index === 2) cc.settingChaos = !cc.settingChaos;
                                            else if (index === 3) cc.settingAds = !cc.settingAds;
                                            else if (index === 4) cc.settingCookies = !cc.settingCookies;
                                            else cc.settingRotation = !cc.settingRotation;
                                        }
                                    }
                                }
                            }
                        }
                        Text { text: "glow level: " + cc.settingGlowLevel + "   blur: " + cc.settingBlurLevel + "px"; color: "#ffd166"; font.pixelSize: 11 }
                        Rectangle {
                            Layout.fillWidth: true; height: 12; radius: 6; color: "#2c2450"
                            Rectangle { width: parent.width * cc.settingGlowLevel / 300; height: 12; radius: 6; color: "#ff5f9e" }
                            MouseArea { anchors.fill: parent; onClicked: cc.settingGlowLevel = Math.round(mouseX / width * 300) }
                        }
                        Rectangle {
                            Layout.fillWidth: true; height: 36; radius: 9; color: "#ff5f9e"
                            Text { anchors.centerIn: parent; text: "RESET TO MAXIMUM SLOP"; color: "#100719"; font.bold: true; font.pixelSize: 11 }
                            MouseArea {
                                anchors.fill: parent
                                onClicked: {
                                    cc.settingGlow = true; cc.settingBlur = true; cc.settingChaos = true;
                                    cc.settingAds = true; cc.settingCookies = true; cc.settingRotation = false;
                                    cc.settingGlowLevel = 212; cc.settingBlurLevel = 18;
                                }
                            }
                        }
                    }
                }
            }
        }
    }

    // toast
    Rectangle {
        id: toast
        z: 60
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        anchors.topMargin: 86
        width: 320; height: 40
        radius: 10
        color: "#ff5f9e"
        visible: false
        Text { anchors.centerIn: parent; text: toast.text; color: "#100719"; font.bold: true; font.pixelSize: 11 }
        property string text: ""
        Timer { interval: 1800; running: true; repeat: true; onTriggered: toast.visible = false }
    }
}

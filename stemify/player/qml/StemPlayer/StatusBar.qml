import QtQuick

// Ready / Calculating on the left; Average, Count, Sum; view buttons; the zoom slider is the volume.
Rectangle {
    id: sb
    property var win: Window.window
    height: 24
    color: X.green

    T {
        id: state
        x: 10
        height: parent.height
        color: "#FFFFFF"
        text: library.status !== "" ? library.status + (library.progress >= 0 ? ": " + Math.round(library.progress * 100) + "%" : "")
            : player.status === "loading" ? "Calculating..."
            : player.status === "buffering" ? "Buffering..."
            : player.status === "playing" ? "Playing" + (player.presetLabel && player.presetLabel !== "Full Mix" ? " · " + player.presetLabel : "")
            : "Ready"
    }
    Item {  // the playing song's place in the queue
        visible: sb.win.placeText !== ""
        x: library.progress >= 0 ? 326 : state.x + state.implicitWidth + 12
        width: pl.implicitWidth + 16
        height: parent.height
        Rectangle { anchors.fill: parent; color: plm.pressed ? X.greenDark : plm.containsMouse ? X.greenHover : "transparent" }
        T { id: pl; anchors.centerIn: parent; color: "#FFFFFF"; text: "Song " + sb.win.placeText }
        MouseArea { id: plm; anchors.fill: parent; hoverEnabled: true; onClicked: sb.win.goToPlaying() }
        Tip { target: plm; text: "Go to the playing song in the queue (Ctrl+G)" }
    }
    Rectangle {  // progress for Calculating, like Excel's
        visible: library.progress >= 0
        x: 190
        anchors.verticalCenter: parent.verticalCenter
        width: 120
        height: 8
        color: X.greenDark
        Rectangle { width: parent.width * Math.max(0, Math.min(1, library.progress)); height: parent.height; color: "#FFFFFF" }
    }

    Row {
        anchors.right: parent.right
        anchors.rightMargin: 10
        height: parent.height
        spacing: 18

        Row {
            height: parent.height
            spacing: 18
            visible: !!sb.win.selStats.count
            T { color: "#FFFFFF"; height: parent.height; visible: !!sb.win.selStats.average; text: "Average: " + (sb.win.selStats.average || "") }
            T { color: "#FFFFFF"; height: parent.height; text: "Count: " + (sb.win.selStats.count || "") }
            T { color: "#FFFFFF"; height: parent.height; visible: !!sb.win.selStats.sum; text: "Sum: " + (sb.win.selStats.sum || "") }
        }
        Row {
            height: parent.height
            spacing: 2
            Repeater {
                model: ["normal_view", "page_view", "break_view"]
                delegate: Item {
                    required property int index
                    required property string modelData
                    width: 24
                    height: sb.height
                    Rectangle { anchors.fill: parent; anchors.margins: 2; color: index === 0 ? X.greenDark : "transparent" }
                    Ico { anchors.centerIn: parent; name: parent.modelData; ink: "#FFFFFF"; size: 16 }
                }
            }
        }
        // the zoom slider, wired to the master volume
        Row {
            height: parent.height
            spacing: 6
            T { color: "#FFFFFF"; height: parent.height; text: "−"; font.pixelSize: 16
                MouseArea { anchors.fill: parent; anchors.margins: -4; onClicked: engine.volume = Math.max(0, engine.volume - 0.05) } }
            Item {
                id: track
                width: 110
                height: parent.height
                Rectangle { anchors.verticalCenter: parent.verticalCenter; width: parent.width; height: 2; color: "#FFFFFF"; opacity: 0.8 }
                Rectangle { x: parent.width / 2 - 1; anchors.verticalCenter: parent.verticalCenter; width: 2; height: 8; color: "#FFFFFF"; opacity: 0.8 }
                Rectangle {
                    x: engine.volume * (track.width - width)
                    anchors.verticalCenter: parent.verticalCenter
                    width: 6
                    height: 13
                    color: vm.pressed ? "#E0E0E0" : "#FFFFFF"
                }
                MouseArea {
                    id: vm
                    anchors.fill: parent
                    anchors.margins: -3
                    hoverEnabled: true
                    function set(m) { engine.volume = Math.max(0, Math.min(1, (m.x - 3) / (track.width))) }
                    onPressed: (m) => set(m)
                    onPositionChanged: (m) => { if (pressed) set(m) }
                    onWheel: (w) => engine.volume = Math.max(0, Math.min(1, engine.volume + (w.angleDelta.y > 0 ? 0.03 : -0.03)))
                }
                Tip { target: vm; text: "Volume" }
            }
            T { color: "#FFFFFF"; height: parent.height; text: "+"; font.pixelSize: 15
                MouseArea { anchors.fill: parent; anchors.margins: -4; onClicked: engine.volume = Math.min(1, engine.volume + 0.05) } }
            T { color: "#FFFFFF"; height: parent.height; width: 40; horizontalAlignment: Text.AlignRight; text: Math.round(engine.volume * 100) + "%" }
        }
    }
}

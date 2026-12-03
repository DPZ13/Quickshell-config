import Quickshell
import QtQuick
import Quickshell.Wayland
import qs.config
import qs.modules

Rectangle {

    CpuModule {id: cpuModule}

    Icons { id: icon }
    implicitWidth: 250
    implicitHeight: 50

    radius: 8
    border.width: 1

    color: col.bg
    border.color: col.border

    Text {
        anchors.left: parent.left
        text: "text"
    }

    Rectangle {
        implicitWidth: 60
        implicitHeight: 60

        anchors.centerIn: parent

        color: col.iconBg
        border.color: col.border

        border.width: 1

        Text {
            text: cpuModule.currentCpu[1]
            color: col.text
            anchors.left: parent.left
            anchors.leftMargin: 4
            anchors.verticalCenter: parent.verticalCenter
            font.pixelSize: 30
            font.weight: 800
        }
            
        Image {
            source: Qt.resolvedUrl(icon.cpu)
            width: 30
            height:30
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            anchors.rightMargin: 4
        }
    }
}
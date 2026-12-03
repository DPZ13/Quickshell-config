// этот модуль отвечает за датчики процессора, отдаёт значение загрузки процессора, температуры и номера ядра

import QtQuick
import Quickshell.Io
import Qt.labs.folderlistmodel

Item {
	id: root

	property var load: []
	property real temp: 0
	property var coreNum: [] // для использовании в дальнейшем при нумерации потоков процессора

    Item {
        id: cpuPaths

        FolderListModel {
            id: hwmonCpuPath

            folder: "/sys/class/hwmon"
            showDirs: true
            showFiles: false
        }

        Repeater {
            model: hwmonCpuPath

            
        }
    }
}
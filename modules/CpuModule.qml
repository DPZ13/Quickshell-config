// этот модуль отвечает за датчики процессора, отдаёт значение загрузки процессора, температуры и номера ядра
// this module handles CPU sensors and exposes CPU load, temperature, and core numbers

import QtQuick
import Quickshell.Io
import Qt.labs.folderlistmodel

Item {
	id: root

	property var load: []
	property real temp: 0
	property var coreNum: []

	// поиск нужной директории hwmon и отдача температуры процессора в переменную temp
	// find the target hwmon directory and expose CPU temperature in the temp property
	Item {
		id: cpuTemperature

		property string hwmonPath: ""
		FolderListModel {
			id: hwmonFolders

			folder: "file:///sys/class/hwmon"
			showDirs: true
			showFiles: false
		}

		// поиск директории датчика температуры
		// find the temperature sensor directory
		Repeater {
			model: hwmonFolders

			delegate: Item {
				id: hwmonEntry

				required property string fileName
				required property string filePath

				FileView {
					path: /^hwmon\d+$/.test(hwmonEntry.fileName)
						? hwmonEntry.filePath + "/name"
						: ""
					onLoaded: {
						if (text().trim() === "k10temp") {
							cpuTemperature.hwmonPath = hwmonEntry.filePath
						}
					}
				}
			}
		}

		// получение и перевод значения температуры на понятное человеку значение
		// read and convert the temperature value to a human-readable format
		FileView {
			id: tempFile

			path: cpuTemperature.hwmonPath === ""
				? ""
				: cpuTemperature.hwmonPath + "/temp1_input"

			onLoaded: {
				root.temp = Number(text().trim()) / 1000
			}
		}

		Timer {
			interval: 1000
			running: cpuTemperature.hwmonPath !== ""
			repeat: true

			onTriggered: tempFile.reload()
		}
	}

	// вычисление загрузки и получение массива потоков процессора, передача данных в load [] и cpuNum[]
	// calculate load and collect CPU thread IDs, passing data to load [] and cpuNum[]
	Item {
		id: cpuLoad

		property var totalOld: []
		property var idleOld: []

		FileView {
			id: cpuFile
			path: "/proc/stat"
			onLoaded: {
				const cores = text().split("\n")
					.filter(line => /^cpu\d+\s/.test(line))
					.map(line => {
						const match = line.match(/^cpu(\d+)\s+(.+)/)
						const v = match[2].trim().split(/\s+/).slice(0, 8).map(Number)

						return {
							id: Number(match[1]),
							total: v.reduce((a, b) => a + b, 0),
							idle: v[3] + v[4]
						}
					})

				root.coreNum = cores.map(c => c.id)

				if (cpuLoad.totalOld.length !== cores.length) {
					cpuLoad.totalOld = cores.map(c => c.total)
					cpuLoad.idleOld = cores.map(c => c.idle)
					return
				}

				root.load = cores.map((c, i) => {
					const total = c.total - cpuLoad.totalOld[i]
					const idle = c.idle - cpuLoad.idleOld[i]

					return total > 0 ? (total - idle) / total * 100 : 0
				})

				cpuLoad.totalOld = cores.map(c => c.total)
				cpuLoad.idleOld = cores.map(c => c.idle)
			}
		}
		Timer {
			interval: 1000
			running: true
			repeat: true
			onTriggered: cpuFile.reload()
		}
	}
}
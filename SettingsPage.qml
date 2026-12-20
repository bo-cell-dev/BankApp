import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Flickable {
    id: setFlick
    contentWidth: width
    contentHeight: setCol.implicitHeight + 32
    boundsBehavior: Flickable.DragOverBounds

    required property var appWindow
    required property StackView stack

    property int totalPercent: {
        var sum = 0
        for (var i = 0; i < setFlick.appWindow.envelopes.count; i++) {
            if (setFlick.appWindow.envelopes.get(i).is_system === 0)
                sum += setFlick.appWindow.envelopes.get(i).percent
        }
        return sum
    }
    property int remainingPercent: 100 - totalPercent
    property int editingIndex: -1

    ColumnLayout {
        id: setCol
        width: setFlick.width - 32
        x: 16
        y: 16
        spacing: 16

        RowLayout {
            Layout.fillWidth: true
            Layout.topMargin: 8

            Button {
                text: "← Назад"
                font.pixelSize: 14
                background: Rectangle {
                    color: "#e2e8f0"
                    radius: 10
                }
                onClicked: setFlick.stack.pop()
            }

            Text {
                text: "Настройки"
                font.pixelSize: 22
                font.bold: true
                color: "#1e272e"
                Layout.leftMargin: 8
            }
        }

        Rectangle {
            Layout.fillWidth: true
            implicitHeight: currLayout.implicitHeight + 28
            color: "#ffffff"
            radius: 16
            border.color: "#e2e8f0"

            RowLayout {
                id: currLayout
                anchors.fill: parent
                anchors.margins: 14

                ColumnLayout {
                    spacing: 2
                    Text {
                        text: "Валюта"
                        font.pixelSize: 16
                        font.bold: true
                        color: "#1e272e"
                    }
                    Text {
                        text: "Максимум 3 символа"
                        font.pixelSize: 12
                        color: "#95a5a6"
                    }
                }

                Item { Layout.fillWidth: true }

                TextField {
                    Layout.preferredWidth: 80
                    text: budget.currency
                    placeholderText: budget.currency
                    maximumLength: 3
                    horizontalAlignment: Text.AlignHCenter
                    font.bold: true
                    font.pixelSize: 16
                    background: Rectangle {
                        color: "#f4f6f9"
                        radius: 10
                        border.color: "#cbd5e1"
                    }
                    onTextEdited: {
                        text = text.toUpperCase()
                        if (text.trim().length > 0)
                            budget.currency = text.trim()
                    }
                }
            }
        }

        Rectangle {
            Layout.fillWidth: true
            implicitHeight: remLayout.implicitHeight + 24
            radius: 16
            color: setFlick.remainingPercent === 0 ? "#e8f8f5" : (setFlick.remainingPercent > 0 ? "#fef9e7" : "#fdedec")
            border.color: setFlick.remainingPercent === 0 ? "#16a085" : (setFlick.remainingPercent > 0 ? "#f1c40f" : "#eb4d4b")

            RowLayout {
                id: remLayout
                anchors.fill: parent
                anchors.margins: 12

                Text {
                    Layout.fillWidth: true
                    text: "Осталось распределить процентов:"
                    font.pixelSize: 14
                    font.weight: Font.Medium
                    color: "#2d3436"
                }

                Text {
                    text: setFlick.remainingPercent + "%"
                    font.pixelSize: 18
                    font.bold: true
                    color: setFlick.remainingPercent === 0 ? "#16a085" : (setFlick.remainingPercent > 0 ? "#d68910" : "#eb4d4b")
                }
            }
        }

        ColumnLayout {
            spacing: 2
            Text {
                text: "Конверты (папки)"
                font.pixelSize: 16
                font.bold: true
                color: "#1e272e"
            }
            Text {
                text: "Нажмите на конверт, чтобы вывести его на главный экран"
                font.pixelSize: 12
                color: "#7f8c8d"
            }
        }

        GridLayout {
            Layout.fillWidth: true
            columns: 2
            columnSpacing: 12
            rowSpacing: 12

            Repeater {
                model: setFlick.appWindow.envelopes

                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 104
                    radius: 16
                    color: setFlick.appWindow.activeEnvelopeIndex === index ? "#e8f8f5" : "#ffffff"
                    border.color: setFlick.appWindow.activeEnvelopeIndex === index ? "#16a085" : "#e2e8f0"
                    border.width: setFlick.appWindow.activeEnvelopeIndex === index ? 2 : 1

                    MouseArea {
                        anchors.fill: parent
                        onClicked: budget.activeEnvelopeId = model.id

                    }

                    ColumnLayout {
                        anchors.fill: parent
                        anchors.margins: 12
                        spacing: 4

                        RowLayout {
                            Layout.fillWidth: true

                            Text {
                                Layout.fillWidth: true
                                text: model.title
                                font.pixelSize: 15
                                font.bold: true
                                color: "#1e272e"
                                elide: Text.ElideRight
                            }

                            Rectangle {
                                width: 42
                                height: 22
                                radius: 8
                                color: setFlick.appWindow.activeEnvelopeIndex === index ? "#16a085" : "#f1f5f9"

                                Text {
                                    anchors.centerIn: parent
                                    text: model.percent + "%"
                                    font.pixelSize: 11
                                    font.bold: true
                                    color: setFlick.appWindow.activeEnvelopeIndex === index ? "#ffffff" : "#475569"
                                }
                            }
                        }

                        Item { Layout.fillHeight: true }

                        RowLayout {
                            Layout.fillWidth: true

                            Text {
                                Layout.fillWidth: true
                                text: setFlick.appWindow.activeEnvelopeIndex === index ? "✓ На главном" : "Выбрать"
                                font.pixelSize: 12
                                color: setFlick.appWindow.activeEnvelopeIndex === index ? "#16a085" : "#95a5a6"
                                font.bold: setFlick.appWindow.activeEnvelopeIndex === index
                            }

                            ToolButton {
                                implicitWidth: 28
                                implicitHeight: 28
                                text: "⋮"
                                visible: model.is_system === 0
                                font.pixelSize: 16
                                onClicked: envMenu.open()

                                Menu {
                                    id: envMenu
                                    MenuItem {
                                        text: "Редактировать"
                                        onTriggered: {
                                            setFlick.editingIndex = index
                                            envNameField.text = model.title
                                            envPercentField.text = model.percent.toString()
                                            envelopePopup.open()
                                        }
                                    }
                                    MenuItem {
                                        text: "Удалить"
                                        onTriggered: budget.deleteEnvelope(model.id)
                                    }

                                }
                            }
                        }
                    }
                }
            }

            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 104
                radius: 16
                color: "#ffffff"
                border.color: "#cbd5e1"
                border.width: 1

                ColumnLayout {
                    anchors.centerIn: parent
                    spacing: 4

                    Text {
                        Layout.alignment: Qt.AlignHCenter
                        text: "+"
                        font.pixelSize: 28
                        color: "#16a085"
                    }

                    Text {
                        Layout.alignment: Qt.AlignHCenter
                        text: "Добавить"
                        font.pixelSize: 12
                        color: "#7f8c8d"
                    }
                }

                MouseArea {
                    anchors.fill: parent
                    onClicked: {
                        setFlick.editingIndex = -1
                        envNameField.text = ""
                        envPercentField.text = ""
                        envelopePopup.open()
                    }
                }
            }
        }
    }

    Popup {
        id: envelopePopup
        anchors.centerIn: parent
        width: parent.width - 48
        modal: true
        focus: true

        background: Rectangle {
            color: "#ffffff"
            radius: 18
            border.color: "#e2e8f0"
        }

        contentItem: ColumnLayout {
            spacing: 12

            Text {
                text: setFlick.editingIndex === -1 ? "Новый конверт" : "Редактировать конверт"
                font.pixelSize: 18
                font.bold: true
                color: "#1e272e"
            }

            TextField {
                id: envNameField
                Layout.fillWidth: true
                placeholderText: "Название (до 10 символов)"
                maximumLength: 10
                background: Rectangle {
                    color: "#f4f6f9"
                    radius: 10
                }
            }

            TextField {
                id: envPercentField
                Layout.fillWidth: true
                placeholderText: "Процент (доступно: " + (setFlick.editingIndex === -1 ? setFlick.remainingPercent : setFlick.remainingPercent + setFlick.appWindow.envelopes.get(setFlick.editingIndex).percent) + "%)"
                inputMethodHints: Qt.ImhDigitsOnly
                validator: IntValidator { bottom: 1; top: 100 }
                background: Rectangle {
                    color: "#f4f6f9"
                    radius: 10
                }
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 10

                Button {
                    Layout.fillWidth: true
                    text: "Отмена"
                    flat: true
                    onClicked: envelopePopup.close()
                }

                Button {
                    id: saveEnvBtn
                    Layout.fillWidth: true
                    text: "Сохранить"
                    enabled: envNameField.text.trim().length > 0 &&
                             envPercentField.text.trim().length > 0 &&
                             parseInt(envPercentField.text) <= (setFlick.editingIndex === -1
                                 ? setFlick.remainingPercent
                                 : setFlick.remainingPercent + setFlick.appWindow.envelopes.get(setFlick.editingIndex).percent)


                    background: Rectangle {
                        color: saveEnvBtn.enabled ? "#16a085" : "#dfe6e9"
                        radius: 10
                    }
                    contentItem: Text {
                        text: "Сохранить"
                        color: saveEnvBtn.enabled ? "white" : "#95a5a6"
                        font.bold: true
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                    }

                    onClicked: {
                        var newTitle = envNameField.text.trim()
                        var newPercent = parseInt(envPercentField.text)
                        if (setFlick.editingIndex === -1) {
                            budget.addEnvelope(newTitle, newPercent)
                        } else {
                            var envId = setFlick.appWindow.envelopes.get(setFlick.editingIndex).id
                            budget.editEnvelope(envId, newTitle, newPercent)
                        }
                        envelopePopup.close()
                    }
                }
            }
        }
    }
}

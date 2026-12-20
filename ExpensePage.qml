
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Flickable {
    id: expFlick
    contentWidth: width
    contentHeight: expCol.implicitHeight + 32
    boundsBehavior: Flickable.DragOverBounds

    required property var appWindow
    required property StackView stack
    property bool expandJournal: false

    ListModel {
        id: expenseJournal
    }

    function reloadExpenses() {
        expenseJournal.clear()
        let list = budget.getTransactions("expense")
        for (let i = 0; i < list.length; i++) {
            expenseJournal.append(list[i])
        }
    }

    Component.onCompleted: reloadExpenses()
    Connections {
        target: budget
        function onTransactionsChanged() { reloadExpenses() }
    }


    ColumnLayout {
        id: expCol
        width: expFlick.width - 32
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
                onClicked: expFlick.stack.pop()
            }

            Text {
                text: "Траты"
                font.pixelSize: 22
                font.bold: true
                color: "#1e272e"
                Layout.leftMargin: 8
            }
        }

        Rectangle {
            Layout.fillWidth: true
            implicitHeight: formLayout.implicitHeight + 28
            color: "#ffffff"
            radius: 16
            border.color: "#e2e8f0"

            ColumnLayout {
                id: formLayout
                anchors.fill: parent
                anchors.margins: 14
                spacing: 12

                RowLayout {
                    Layout.fillWidth: true

                    Text {
                        text: "Новый расход"
                        font.pixelSize: 16
                        font.bold: true
                        color: "#1e272e"
                    }

                    Item { Layout.fillWidth: true }

                    Button {
                        id: addBtn
                        Layout.preferredWidth: 42
                        Layout.preferredHeight: 42
                        enabled: dateField.text.trim().length > 0 &&
                                 catBox.currentText.length > 0 &&
                                 amountField.text.trim().length > 0

                        background: Rectangle {
                            color: addBtn.enabled ? "#eb4d4b" : "#dfe6e9"
                            radius: 12
                        }

                        contentItem: Text {
                            text: "+"
                            color: addBtn.enabled ? "white" : "#95a5a6"
                            font.pixelSize: 22
                            font.bold: true
                            horizontalAlignment: Text.AlignHCenter
                            verticalAlignment: Text.AlignVCenter
                        }

                        onClicked: {
                            let val = parseFloat(amountField.text.trim().replace(",", "."))
                            if (!isNaN(val) && val > 0) {
                                budget.addTransaction("expense", catBox.currentText, val, noteField.text.trim())
                                amountField.text = ""
                                noteField.text = ""
                            }
                        }

                    }
                }

                TextField {
                    id: dateField
                    Layout.fillWidth: true
                    text: Qt.formatDate(new Date(), "dd.MM.yyyy")
                    placeholderText: "Дата (ДД.ММ.ГГГГ)"
                    background: Rectangle {
                        color: "#f4f6f9"
                        radius: 10
                    }
                }

                ComboBox {
                    id: catBox
                    Layout.fillWidth: true
                    textRole: "title"
                    model: budget.getCategories("expense")
                    background: Rectangle {
                        color: "#f4f6f9"
                        radius: 10
                    }
                }

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 8

                    TextField {
                        id: amountField
                        Layout.fillWidth: true
                        placeholderText: "Сумма"
                        inputMethodHints: Qt.ImhFormattedNumbersOnly
                        background: Rectangle {
                            color: "#f4f6f9"
                            radius: 10
                        }
                    }

                    Rectangle {
                        Layout.preferredWidth: 64
                        Layout.preferredHeight: amountField.implicitHeight
                        color: "#fdedec"
                        radius: 10

                        Text {
                            anchors.centerIn: parent
                            text: budget.currency
                            color: "#eb4d4b"
                            font.bold: true
                            font.pixelSize: 14
                        }
                    }
                }

                TextField {
                    id: noteField
                    Layout.fillWidth: true
                    placeholderText: "Описание (необязательно)"
                    background: Rectangle {
                        color: "#f4f6f9"
                        radius: 10
                    }
                }
            }
        }

        Rectangle {
            Layout.fillWidth: true
            implicitHeight: journalLayout.implicitHeight + 28
            color: "#ffffff"
            radius: 16
            border.color: "#e2e8f0"

            ColumnLayout {
                id: journalLayout
                anchors.fill: parent
                anchors.margins: 14
                spacing: 10

                Text {
                    text: "Журнал трат"
                    font.pixelSize: 16
                    font.bold: true
                    color: "#1e272e"
                }

                Repeater {
                    model: expFlick.expandJournal ? expenseJournal.count : Math.min(4, expenseJournal.count)

                    Rectangle {
                        Layout.fillWidth: true
                        implicitHeight: rowItem.implicitHeight + 16
                        color: "#f8fafc"
                        radius: 10

                        RowLayout {
                            id: rowItem
                            anchors.fill: parent
                            anchors.margins: 8

                            ColumnLayout {
                                spacing: 2

                                Text {
                                    text: expenseJournal.get(index).category
                                    font.pixelSize: 14
                                    font.bold: true
                                    color: "#2d3436"
                                }

                                Text {
                                    text: expenseJournal.get(index).note.length > 0
                                          ? expenseJournal.get(index).date + " • " + expenseJournal.get(index).note
                                          : expenseJournal.get(index).date
                                    font.pixelSize: 12
                                    color: "#95a5a6"
                                }
                            }

                            Item { Layout.fillWidth: true }

                            Text {
                                text: "-" + expenseJournal.get(index).amount + " " + budget.currency
                                font.pixelSize: 14
                                font.bold: true
                                color: "#eb4d4b"
                            }
                        }
                    }
                }

                Button {
                    visible: expenseJournal.count > 4
                    Layout.fillWidth: true
                    text: expFlick.expandJournal ? "Свернуть" : "Развернуть (" + expenseJournal.count + ")"
                    flat: true
                    onClicked: expFlick.expandJournal = !expFlick.expandJournal
                }
            }
        }
    }
}

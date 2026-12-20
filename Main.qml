
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Window {
    id: root
    width: 390
    height: 844
    visible: true
    title: "BankApp"
    color: "#f4f6f9"

    property int activeEnvelopeIndex: 0
    property alias envelopes: envelopesModel
    property bool expandExpenses: false
    property bool expandIncomes: false

    ListModel {
        id: envelopesModel
    }

    ListModel {
        id: expenseModel
    }

    ListModel {
        id: incomeModel
    }

    function reloadCategories() {
        expenseModel.clear()
        let expList = budget.getCategories("expense")
        for (let i = 0; i < expList.length; i++) {
            expenseModel.append(expList[i])
        }

        incomeModel.clear()
        let incList = budget.getCategories("income")
        for (let i = 0; i < incList.length; i++) {
            incomeModel.append(incList[i])
        }
    }

    function reloadEnvelopes() {
        envelopesModel.clear()
        let list = budget.getEnvelopes()
        for (let i = 0; i < list.length; i++) {
            envelopesModel.append(list[i])
            if (list[i].id === budget.activeEnvelopeId) {
                root.activeEnvelopeIndex = i
            }
        }
    }


    Component.onCompleted: {
        reloadEnvelopes()
        reloadCategories()
    }

    Connections {
        target: budget
        function onEnvelopesChanged() { reloadEnvelopes() }
        function onActiveEnvelopeIdChanged() { reloadEnvelopes() }
        function onCategoriesChanged() { reloadCategories() }
    }


    StackView {
        id: stackView
        anchors.fill: parent
        initialItem: mainScreen
    }

    Component {
        id: mainScreen

        Flickable {
            id: flick
            contentWidth: width
            contentHeight: col.implicitHeight + 32
            boundsBehavior: Flickable.DragOverBounds

            ColumnLayout {
                id: col
                width: flick.width - 32
                x: 16
                y: 16
                spacing: 14

                RowLayout {
                    Layout.fillWidth: true
                    Layout.topMargin: 8

                    Text {
                        text: "Мой кошелек"
                        font.pixelSize: 22
                        font.bold: true
                        color: "#1e272e"
                    }

                    Item { Layout.fillWidth: true }

                    Button {
                        text: "⚙ Настройки"
                        font.pixelSize: 12
                        background: Rectangle {
                            color: "#e2e8f0"
                            radius: 10
                        }
                        onClicked: stackView.push("SettingsPage.qml", { appWindow: root, stack: stackView })
                    }
                }

                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 135
                    radius: 18

                    gradient: Gradient {
                        orientation: Gradient.Horizontal
                        GradientStop { position: 0.0; color: "#16a085" }
                        GradientStop { position: 1.0; color: "#0e6655" }
                    }

                    RowLayout {
                        anchors.fill: parent
                        anchors.margins: 20

                        ColumnLayout {
                            spacing: 6

                            Text {
                                text: envelopesModel.count > 0
                                      ? envelopesModel.get(root.activeEnvelopeIndex).title + " (" + envelopesModel.get(root.activeEnvelopeIndex).percent + "%)"
                                      : "Загрузка..."
                                color: "#d1f2eb"
                                font.pixelSize: 14
                            }

                            Text {
                                text: envelopesModel.count > 0
                                      ? envelopesModel.get(root.activeEnvelopeIndex).balance.toFixed(1).replace(".", ",") + " " + budget.currency
                                      : "0,0 " + budget.currency
                                color: "#ffffff"
                                font.pixelSize: 32
                                font.bold: true
                            }
                        }

                        Item { Layout.fillWidth: true }

                        Rectangle {
                            Layout.alignment: Qt.AlignTop
                            Layout.preferredWidth: 56
                            Layout.preferredHeight: 30
                            color: "#25ffffff"
                            radius: 10

                            Text {
                                anchors.centerIn: parent
                                text: budget.currency
                                color: "white"
                                font.bold: true
                                font.pixelSize: 13
                            }
                        }
                    }
                }

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 12

                    Repeater {
                        model: [
                            { name: "ЗП", icon: "↓", color: "#16a085", page: "IncomePage.qml" },
                            { name: "Траты", icon: "↑", color: "#eb4d4b", page: "ExpensePage.qml" }
                        ]

                        Button {
                            id: actionBtn
                            Layout.fillWidth: true
                            Layout.preferredHeight: 76
                            onClicked: stackView.push(modelData.page, { appWindow: root, stack: stackView })

                            background: Rectangle {
                                color: actionBtn.down ? "#e8ecef" : "#ffffff"
                                radius: 16
                                border.color: "#e2e8f0"
                                border.width: 1
                            }

                            contentItem: RowLayout {
                                spacing: 10

                                Item { Layout.fillWidth: true }

                                Rectangle {
                                    width: 34
                                    height: 34
                                    radius: 17
                                    color: Qt.lighter(modelData.color, 1.85)

                                    Text {
                                        anchors.centerIn: parent
                                        text: modelData.icon
                                        color: modelData.color
                                        font.pixelSize: 16
                                        font.bold: true
                                    }
                                }

                                Text {
                                    text: modelData.name
                                    color: "#2d3436"
                                    font.pixelSize: 15
                                    font.bold: true
                                }

                                Item { Layout.fillWidth: true }
                            }
                        }
                    }
                }

                Rectangle {
                    Layout.fillWidth: true
                    implicitHeight: incLayout.implicitHeight + 28
                    color: "#ffffff"
                    radius: 16
                    border.color: "#e2e8f0"

                    ColumnLayout {
                        id: incLayout
                        anchors.fill: parent
                        anchors.margins: 14
                        spacing: 10

                        Text {
                            text: "Источники дохода"
                            font.pixelSize: 16
                            font.bold: true
                            color: "#1e272e"
                        }

                        RowLayout {
                            Layout.fillWidth: true
                            spacing: 8

                            TextField {
                                id: incInput
                                Layout.fillWidth: true
                                placeholderText: "Откуда деньги..."
                                background: Rectangle {
                                    color: "#f4f6f9"
                                    radius: 10
                                }
                            }

                            Button {
                                id: addIncBtn
                                Layout.preferredWidth: 40
                                Layout.preferredHeight: 40
                                enabled: incInput.text.trim().length > 0

                                background: Rectangle {
                                    color: addIncBtn.enabled ? "#16a085" : "#dfe6e9"
                                    radius: 10
                                }

                                contentItem: Text {
                                    text: "+"
                                    color: addIncBtn.enabled ? "white" : "#95a5a6"
                                    font.pixelSize: 20
                                    font.bold: true
                                    horizontalAlignment: Text.AlignHCenter
                                    verticalAlignment: Text.AlignVCenter
                                }

                                onClicked: {
                                    budget.addCategory(incInput.text.trim(), "income")
                                    incInput.text = ""
                                }
                            }
                        }

                        Repeater {
                            model: root.expandIncomes ? incomeModel.count : Math.min(3, incomeModel.count)

                            RowLayout {
                                Layout.fillWidth: true

                                Text {
                                    Layout.fillWidth: true
                                    text: incomeModel.get(index).title
                                    font.pixelSize: 14
                                    color: "#2d3436"
                                }

                                ToolButton {
                                    text: "⋮"
                                    visible: incomeModel.get(index).is_system ===  0
                                    font.pixelSize: 18
                                    onClicked: incMenu.open()

                                    Menu {
                                        id: incMenu
                                        MenuItem { text: "Редактировать" }
                                        MenuItem {
                                            text: "Удалить"
                                            onTriggered: budget.deleteCategory(incomeModel.get(index).id)
                                        }
                                    }
                                }
                            }
                        }

                        Button {
                            visible: incomeModel.count > 3
                            Layout.fillWidth: true
                            text: root.expandIncomes ? "Свернуть" : "Развернуть (" + incomeModel.count + ")"
                            flat: true
                            onClicked: root.expandIncomes = !root.expandIncomes
                        }
                    }
                }
                Rectangle {
                    Layout.fillWidth: true
                    implicitHeight: expLayout.implicitHeight + 28
                    color: "#ffffff"
                    radius: 16
                    border.color: "#e2e8f0"

                    ColumnLayout {
                        id: expLayout
                        anchors.fill: parent
                        anchors.margins: 14
                        spacing: 10

                        Text {
                            text: "Категории трат"
                            font.pixelSize: 16
                            font.bold: true
                            color: "#1e272e"
                        }

                        RowLayout {
                            Layout.fillWidth: true
                            spacing: 8

                            TextField {
                                id: expInput
                                Layout.fillWidth: true
                                placeholderText: "Новая категория..."
                                background: Rectangle {
                                    color: "#f4f6f9"
                                    radius: 10
                                }
                            }

                            Button {
                                id: addExpBtn
                                Layout.preferredWidth: 40
                                Layout.preferredHeight: 40
                                enabled: expInput.text.trim().length > 0

                                background: Rectangle {
                                    color: addExpBtn.enabled ? "#16a085" : "#dfe6e9"
                                    radius: 10
                                }

                                contentItem: Text {
                                    text: "+"
                                    color: addExpBtn.enabled ? "white" : "#95a5a6"
                                    font.pixelSize: 20
                                    font.bold: true
                                    horizontalAlignment: Text.AlignHCenter
                                    verticalAlignment: Text.AlignVCenter
                                }

                                onClicked: {
                                    budget.addCategory(expInput.text.trim(), "expense")
                                    expInput.text = ""
                                }
                            }
                        }

                        Repeater {
                            model: root.expandExpenses ? expenseModel.count : Math.min(3, expenseModel.count)

                            RowLayout {
                                Layout.fillWidth: true

                                Text {
                                    Layout.fillWidth: true
                                    text: expenseModel.get(index).title
                                    font.pixelSize: 14
                                    color: "#2d3436"
                                }

                                ToolButton {
                                    text: "⋮"
                                    visible: expenseModel.get(index).is_system === 0
                                    font.pixelSize: 18
                                    onClicked: itemMenu.open()

                                    Menu {
                                        id: itemMenu
                                        MenuItem { text: "Редактировать" }
                                        MenuItem {
                                            text: "Удалить"
                                            onTriggered: budget.deleteCategory(expenseModel.get(index).id)
                                        }
                                    }
                                }
                            }
                        }

                        Button {
                            visible: expenseModel.count > 3
                            Layout.fillWidth: true
                            text: root.expandExpenses ? "Свернуть" : "Развернуть (" + expenseModel.count + ")"
                            flat: true
                            onClicked: root.expandExpenses = !root.expandExpenses
                        }
                    }
                }
            }
        }
    }
}

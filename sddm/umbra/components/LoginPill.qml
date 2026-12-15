import QtQuick
import QtQuick.Effects
import ".."

// Pílula de login: avatar, nome, campo de senha e botão de entrar.
FocusScope {
    id: pill

    property real s: 1
    property string displayName: ""
    property string avatar: ""          // caminho da imagem; vazio = inicial
    property bool canCycleUser: false
    property bool error: false
    property bool locked: false
    property alias password: field.text
    property alias field: field

    signal submitted()
    signal userCycleRequested()

    implicitWidth: Theme.pillWidth * s
    implicitHeight: Theme.pillHeight * s + messageArea.height

    function showError() { error = true; shake.restart() }
    function clearError() { error = false }
    function clear() { field.text = "" }
    function focusField() { field.forceActiveFocus() }

    // O SDDM devolve o rosto genérico (/usr/share/sddm/faces/...) para quem
    // não tem avatar; nesse caso mostramos a inicial.
    readonly property bool customAvatar: avatar.length > 0 && avatar.indexOf("/usr/share/sddm/faces/") < 0
    readonly property bool hasAvatar: customAvatar && avatarImage.status === Image.Ready

    Rectangle {
        id: body
        width: Theme.pillWidth * pill.s
        height: Theme.pillHeight * pill.s
        radius: Theme.pillRadius * pill.s
        color: Theme.glass
        border.width: (pill.error || field.activeFocus) ? Theme.ringWidth * pill.s : 0
        border.color: pill.error ? Theme.error : Theme.accent
        Behavior on border.color { ColorAnimation { duration: Theme.hoverDuration } }

        transform: Translate { id: shakeShift }

        // ---------- avatar ----------
        Rectangle {
            id: avatarCircle
            x: Theme.pillInset * pill.s
            anchors.verticalCenter: parent.verticalCenter
            width: Theme.avatarSize * pill.s
            height: width
            radius: width / 2
            color: Theme.accent

            Text {
                anchors.centerIn: parent
                visible: !pill.hasAvatar
                text: pill.displayName.length > 0 ? pill.displayName.charAt(0).toUpperCase() : "?"
                color: Theme.accentInk
                font.family: Theme.displayFamily
                font.weight: Theme.displayWeight
                font.pixelSize: Theme.avatarInitialSize * pill.s
            }

            Image {
                id: avatarImage
                anchors.fill: parent
                visible: false
                source: pill.customAvatar ? (pill.avatar.indexOf("://") > 0 ? pill.avatar : "file://" + pill.avatar) : ""
                sourceSize.width: width * 2
                sourceSize.height: height * 2
                fillMode: Image.PreserveAspectCrop
                smooth: true
            }
            Rectangle {
                id: avatarMask
                anchors.fill: parent
                radius: width / 2
                visible: false
                layer.enabled: true
            }
            MultiEffect {
                anchors.fill: parent
                visible: pill.hasAvatar
                source: avatarImage
                maskEnabled: true
                maskSource: avatarMask
                maskThresholdMin: 0.5
                maskSpreadAtMin: 1.0
            }
        }

        // ---------- nome ----------
        Text {
            id: nameLabel
            anchors.left: avatarCircle.right
            anchors.leftMargin: 14 * pill.s
            anchors.verticalCenter: parent.verticalCenter
            width: Math.min(implicitWidth, 150 * pill.s)
            elide: Text.ElideRight
            text: pill.displayName
            color: Theme.text
            font.family: Theme.textFamily
            font.weight: Theme.textWeight
            font.pixelSize: Theme.nameSize * pill.s

            MouseArea {
                anchors.fill: parent
                enabled: pill.canCycleUser && !pill.locked
                cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
                onClicked: pill.userCycleRequested()
            }
        }

        Rectangle {
            id: divider
            anchors.left: nameLabel.right
            anchors.leftMargin: 16 * pill.s
            anchors.verticalCenter: parent.verticalCenter
            width: Math.max(1, pill.s)
            height: 26 * pill.s
            color: Theme.divider
        }

        // ---------- senha ----------
        TextInput {
            id: field
            anchors.left: divider.right
            anchors.leftMargin: 16 * pill.s
            anchors.right: submitButton.left
            anchors.rightMargin: 12 * pill.s
            anchors.verticalCenter: parent.verticalCenter
            focus: true
            activeFocusOnTab: true
            readOnly: pill.locked
            echoMode: TextInput.Password
            passwordCharacter: "•"
            passwordMaskDelay: 0
            clip: true
            color: Theme.text
            selectionColor: Theme.selection
            selectedTextColor: Theme.text
            font.family: Theme.textFamily
            font.weight: Theme.textWeight
            font.pixelSize: Theme.fieldSize * pill.s
            font.letterSpacing: 1.5 * pill.s
            cursorDelegate: Rectangle {
                width: Math.max(2, 2 * pill.s)
                color: Theme.accent
                visible: field.activeFocus && !pill.locked
            }
            onTextEdited: if (pill.error) pill.clearError()
            Keys.onReturnPressed: pill.submitted()
            Keys.onEnterPressed: pill.submitted()

            Accessible.role: Accessible.EditableText
            Accessible.name: "Senha"
            Accessible.passwordEdit: true

            Text {
                anchors.verticalCenter: parent.verticalCenter
                visible: field.text.length === 0
                text: "Senha"
                color: Theme.placeholder
                font.family: Theme.textFamily
                font.weight: Theme.textWeight
                font.pixelSize: Theme.fieldSize * pill.s
            }
        }

        // ---------- entrar ----------
        Rectangle {
            id: submitButton
            anchors.right: parent.right
            anchors.rightMargin: Theme.pillInset * pill.s
            anchors.verticalCenter: parent.verticalCenter
            width: Theme.buttonSize * pill.s
            height: width
            radius: width / 2
            color: Theme.accent
            opacity: field.text.length > 0 ? 1 : Theme.emptyButtonOpacity
            scale: submitMouse.pressed ? 0.94 : 1
            Behavior on opacity { NumberAnimation { duration: Theme.hoverDuration } }
            Behavior on scale { NumberAnimation { duration: 90 } }

            Image {
                anchors.centerIn: parent
                width: 22 * pill.s
                height: width
                sourceSize.width: width * 2
                sourceSize.height: height * 2
                source: "../icons/arrow-right.svg"
            }
            MouseArea {
                id: submitMouse
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: pill.submitted()
            }
            Accessible.role: Accessible.Button
            Accessible.name: "Entrar"
        }
    }

    // ---------- mensagem de erro ----------
    Item {
        id: messageArea
        anchors.top: body.bottom
        width: body.width
        height: 44 * pill.s

        Text {
            x: 24 * pill.s
            y: 14 * pill.s
            text: "Senha incorreta. Confira o Caps Lock e tente de novo."
            color: Theme.errorText
            font.family: Theme.textFamily
            font.weight: Theme.textWeight
            font.pixelSize: Theme.messageSize * pill.s
            opacity: pill.error ? 1 : 0
            Behavior on opacity { NumberAnimation { duration: 180 } }
        }
    }

    // Tremida amortecida (450 ms).
    SequentialAnimation {
        id: shake
        readonly property real a: 14 * pill.s
        NumberAnimation { target: shakeShift; property: "x"; to: -shake.a;        duration: 55; easing.type: Easing.OutSine }
        NumberAnimation { target: shakeShift; property: "x"; to:  shake.a * 0.8;  duration: 75; easing.type: Easing.InOutSine }
        NumberAnimation { target: shakeShift; property: "x"; to: -shake.a * 0.55; duration: 75; easing.type: Easing.InOutSine }
        NumberAnimation { target: shakeShift; property: "x"; to:  shake.a * 0.33; duration: 75; easing.type: Easing.InOutSine }
        NumberAnimation { target: shakeShift; property: "x"; to: -shake.a * 0.15; duration: 75; easing.type: Easing.InOutSine }
        NumberAnimation { target: shakeShift; property: "x"; to: 0;               duration: 95; easing.type: Easing.OutSine }
    }
}

import QtQuick 2.15
import QtQuick.Controls 2.15

import ComputerManager 1.0

Item {
    function onSearchingComputer() {
        launchView.stageText = "Conectando ao servidor em São Paulo…"
        launchView.progress = 0.35
    }

    function onPairing(pcName, pin) {
        launchView.stageText = "Autorizando este PC no servidor… Código " + pin
        launchView.progress = 0.72
    }

    function onFailed(message) {
        launchView.animating = false
        errorDialog.text = message
        errorDialog.open()
    }

    function onSuccess(appName) {
        launchView.progress = 1.0
        launchView.animating = false
        pairCompleteDialog.open()
    }

    Keys.onEscapePressed: Qt.quit()
    Keys.onBackPressed: Qt.quit()
    Keys.onCancelPressed: Qt.quit()

    StackView.onActivated: {
        if (!launcher.isExecuted()) {
            toolBar.visible = false

            launcher.searchingComputer.connect(onSearchingComputer)
            launcher.pairing.connect(onPairing)
            launcher.failed.connect(onFailed)
            launcher.success.connect(onSuccess)
            launcher.execute(ComputerManager)
        }
    }

    JnLaunchScreen {
        id: launchView
        anchors.fill: parent
        appName: "Joga Nuvem"
        eyebrowText: "AUTORIZAÇÃO SEGURA"
        stageText: "Preparando certificado seguro deste PC…"
        showSteps: false
        progress: 0.25
        onCancelRequested: Qt.quit()
    }

    ErrorMessageDialog {
        id: errorDialog

        onClosed: {
            Qt.quit();
        }
    }

    NavigableMessageDialog {
        id: pairCompleteDialog
        closePolicy: Popup.CloseOnEscape

        text: qsTr("PC autorizado com sucesso!")
        standardButtons: Dialog.Ok
        onClosed: {
            Qt.quit()
        }
    }
}

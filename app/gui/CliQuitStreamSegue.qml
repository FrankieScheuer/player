import QtQuick 2.15
import QtQuick.Controls 2.15

import ComputerManager 1.0
import Session 1.0

Item {
    function onSearchingComputer() {
        launchView.stageText = "Conectando ao servidor em São Paulo…"
        launchView.progress = 0.45
    }

    function onQuittingApp() {
        launchView.stageText = "Salvando seu progresso e encerrando o jogo…"
        launchView.progress = 0.85
    }

    function onFailure(message) {
        launchView.animating = false
        errorDialog.text = message
        errorDialog.open()
    }

    StackView.onActivated: {
        if (!launcher.isExecuted()) {
            toolBar.visible = false
            launcher.searchingComputer.connect(onSearchingComputer)
            launcher.quittingApp.connect(onQuittingApp)
            launcher.failed.connect(onFailure)
            launcher.execute(ComputerManager)
        }
    }

    JnLaunchScreen {
        id: launchView
        anchors.fill: parent
        appName: "GTA VI"
        eyebrowText: "ENCERRANDO SESSÃO"
        stageText: "Salvando seu progresso…"
        currentStep: 3
        progress: 0.40
        showCancel: false
    }

    ErrorMessageDialog {
        id: errorDialog

        onClosed: {
            Qt.quit()
        }
    }
}

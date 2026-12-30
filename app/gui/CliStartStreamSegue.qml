import QtQuick 2.15
import QtQuick.Controls 2.15

import ComputerManager 1.0

Item {
    function onSearchingComputer() {
        launchView.stageText = "Conectando ao servidor em São Paulo…"
        launchView.currentStep = 0
        launchView.progress = 0.24
    }

    function onSearchingApp() {
        launchView.stageText = "Localizando sua sessão dedicada…"
        launchView.currentStep = 1
        launchView.progress = 0.38
    }

    function onSessionCreated(appName, session) {
        var component = Qt.createComponent("StreamSegue.qml")
        stackView.push(component, {
            "appName": appName,
            "session": session,
            "quitAfter": true
        })
    }

    function onLaunchFailed(message) {
        launchView.animating = false
        errorDialog.text = message
        errorDialog.open()
        console.error(message)
    }

    function onAppQuitRequired(appName) {
        quitAppDialog.appName = appName
        quitAppDialog.open()
    }

    Keys.onEscapePressed: Qt.quit()
    Keys.onBackPressed: Qt.quit()

    StackView.onActivated: {
        toolBar.visible = false

        if (!launcher.isExecuted()) {
            launcher.searchingComputer.connect(onSearchingComputer)
            launcher.searchingApp.connect(onSearchingApp)
            launcher.sessionCreated.connect(onSessionCreated)
            launcher.failed.connect(onLaunchFailed)
            launcher.appQuitRequired.connect(onAppQuitRequired)
            launcher.execute(ComputerManager)
        }
    }

    JnLaunchScreen {
        id: launchView
        anchors.fill: parent
        appName: "GTA VI"
        eyebrowText: "CONECTANDO À NUVEM"
        stageText: "Conectando ao servidor em São Paulo…"
        currentStep: 0
        progress: 0.16
        onCancelRequested: Qt.quit()
    }

    ErrorMessageDialog {
        id: errorDialog

        onClosed: {
            Qt.quit();
        }
    }

    NavigableMessageDialog {
        id: quitAppDialog
        text: qsTr("Are you sure you want to quit %1? Any unsaved progress will be lost.").arg(appName)
        standardButtons: Dialog.Yes | Dialog.No
        property string appName : ""

        function quitApp() {
            launchView.eyebrowText = "ENCERRANDO SESSÃO"
            launchView.stageText = "Encerrando " + appName + "…"
            launchView.currentStep = 3
            launchView.progress = 0.88
            launcher.quitRunningApp()
        }

        onAccepted: quitApp()
        onRejected: Qt.quit()
    }
}

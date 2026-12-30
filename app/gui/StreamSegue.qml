import QtQuick 2.15
import QtQuick.Controls 2.15
import QtQuick.Window 2.15

import SdlGamepadKeyNavigation 1.0
import Session 1.0
import SystemProperties 1.0

Item {
    property Session session
    property string appName: "GTA VI"
    property string stageText : isResume ? ("Retomando " + appName + " na GPU dedicada…") :
                                           ("Preparando " + appName + " na GPU dedicada…")
    property bool isResume : false
    property bool quitAfter : false
    property bool launchAnimActive : false

    function stageStarting(stage)
    {
        launchView.applyRawStage(stage)
    }

    function stageFailed(stage, errorCode, failingPorts)
    {
        launchAnimActive = false
        streamSegueErrorDialog.text = qsTr("Falha ao iniciar (%1): erro %2").arg(stage).arg(errorCode)

        if (failingPorts) {
            streamSegueErrorDialog.text += "\n\n" + qsTr("Verifique firewall ou VPN para as portas: %1").arg(failingPorts)
        }
    }

    function connectionStarted()
    {
        // Para animacoes imediatamente e oculta a tela de abertura antes de entregar o video fullscreen.
        launchAnimActive = false
        launchView.visible = false
        window.visible = false
    }

    function displayLaunchError(text)
    {
        launchAnimActive = false
        streamSegueErrorDialog.text = text
        console.error(text)
    }

    function quitStarting()
    {
        launchView.eyebrowText = "ENCERRANDO SESSÃO"
        launchView.stageText = "Salvando progresso e encerrando " + appName + "…"
        launchView.currentStep = 3
        launchView.progress = 0.92
        launchView.showCancel = false
        launchView.visible = true
        launchAnimActive = true

        window.visible = true
    }

    function sessionFinished(portTestResult)
    {
        launchAnimActive = false

        if (portTestResult !== 0 && portTestResult !== -1 && streamSegueErrorDialog.text) {
            streamSegueErrorDialog.text += "\n\n" + qsTr("A internet deste PC esta bloqueando o Joga Nuvem. Tente outra rede ou desative VPN e firewall.")
        }

        // Re-enable GUI gamepad usage now
        SdlGamepadKeyNavigation.enable()

        // Pop the StreamSegue off the stack if this is a GUI-based app launch
        if (!quitAfter) {
            stackView.pop()
        }

        if (quitAfter && !streamSegueErrorDialog.text) {
            Qt.quit()
        }
        else {
            window.visible = true

            if (streamSegueErrorDialog.text) {
                streamSegueErrorDialog.quitAfter = quitAfter
                streamSegueErrorDialog.open()
            }
        }
    }

    Keys.onEscapePressed: {
        if (launchView.visible && launchView.showCancel) {
            Qt.quit()
        }
    }

    StackView.onDeactivating: {
        toolBar.visible = isGuiLaunch
        SdlGamepadKeyNavigation.enable()

        if (session) {
            session.stageStarting.disconnect(stageStarting)
            session.stageFailed.disconnect(stageFailed)
            session.connectionStarted.disconnect(connectionStarted)
            session.displayLaunchError.disconnect(displayLaunchError)
            session.quitStarting.disconnect(quitStarting)
            session.sessionFinished.disconnect(sessionFinished)
        }
    }

    StackView.onActivated: {
        toolBar.visible = false

        session.stageStarting.connect(stageStarting)
        session.stageFailed.connect(stageFailed)
        session.connectionStarted.connect(connectionStarted)
        session.displayLaunchError.connect(displayLaunchError)
        session.quitStarting.connect(quitStarting)
        session.sessionFinished.connect(sessionFinished)

        SystemProperties.waitForAsyncLoad()

        streamLoader.active = true
    }

    Timer {
        id: startSessionTimer
        onTriggered: {
            gc()
            session.start()
        }
    }

    Loader {
        id: streamLoader
        active: false
        asynchronous: true

        onLoaded: {
            var hasPad = SdlGamepadKeyNavigation.getConnectedGamepads() > 0
            launchView.hintText = hasPad
                ? "Controle detectado · Use Start+Select+L1+R1 para sair do vídeo a qualquer momento."
                : "Dica: pressione Ctrl+Alt+Shift+Q para sair do vídeo (ou conecte um controle USB/Bluetooth)."

            SdlGamepadKeyNavigation.disable()

            if (!session.initialize(window)) {
                sessionFinished(0);
                return;
            }

            // Ativa animacoes apos session.initialize() para manter compatibilidade segura com o probing do decoder.
            launchAnimActive = true
            launchView.progress = 0.52

            startSessionTimer.interval = 0

            var yOffset = 0
            for (var i = 0; i < session.launchWarnings.length; i++) {
                var text = session.launchWarnings[i]
                console.warn(text)

                var toast = Qt.createQmlObject('import QtQuick.Controls 2.15; ToolTip {}', parent, '')
                toast.timeout = 3000
                toast.text = text
                toast.y += yOffset
                toast.visible = true

                yOffset = toast.y + toast.padding + toast.height
                startSessionTimer.interval = toast.timeout + 500;
            }

            startSessionTimer.start()
        }

        sourceComponent: Item {}
    }

    JnLaunchScreen {
        id: launchView
        anchors.fill: parent
        appName: parent.appName || "GTA VI"
        eyebrowText: isResume ? "RETOMANDO NA NUVEM" : "INICIANDO NA NUVEM"
        stageText: parent.stageText
        currentStep: 1
        progress: 0.45
        animating: launchAnimActive
        animateEntry: !quitAfter
        onCancelRequested: Qt.quit()
    }
}

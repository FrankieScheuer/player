import QtQuick 2.15
import QtQuick.Controls 2.15
import QtQuick.Layouts 1.15

Item {
    id: root

    property string appName: "GTA VI"
    property string eyebrowText: "INICIANDO NA NUVEM"
    property string stageText: "Conectando ao servidor em São Paulo…"
    property string hintText: ""
    property real progress: 0.18
    property int currentStep: 0
    property bool animating: true
    property bool animateEntry: true
    property bool showCancel: true
    property bool showSteps: true
    property string badgeText: "SÃO PAULO · FULL HD 60 FPS"

    signal cancelRequested()

    readonly property var defaultTips: [
        "Controles Xbox, DualSense e DualShock 4 funcionam automaticamente por USB ou Bluetooth.",
        "Salve seu progresso no GTA VI antes de encerrar — o save fica guardado na sua conta.",
        "Para sair do vídeo a qualquer momento, use Ctrl+Alt+Shift+Q (ou Start+Select+L1+R1 no controle)."
    ]
    property int tipIndex: 0

    function mapStage(raw) {
        var s = (raw || "").toLowerCase()
        if (s.indexOf("platform") >= 0 || s.indexOf("name resolution") >= 0 || s.indexOf("establishing connection") >= 0) {
            return { text: "Conectando ao servidor em São Paulo…", step: 0, prog: 0.24 }
        }
        if (s.indexOf("app list") >= 0 || s.indexOf("loading") >= 0) {
            return { text: "Localizando sua sessão dedicada…", step: 1, prog: 0.36 }
        }
        if (s.indexOf("resuming") >= 0 || s.indexOf("starting") >= 0 && s.indexOf("stream") < 0 && s.indexOf("rtsp") < 0) {
            return { text: "Preparando " + root.appName + " na GPU dedicada…", step: 1, prog: 0.48 }
        }
        if (s.indexOf("rtsp") >= 0) {
            return { text: "Estabelecendo canal seguro de baixa latência…", step: 1, prog: 0.58 }
        }
        if (s.indexOf("control") >= 0) {
            return { text: "Sincronizando controle, teclado e mouse…", step: 2, prog: 0.68 }
        }
        if (s.indexOf("video") >= 0) {
            return { text: "Ativando vídeo Full HD a 60 FPS…", step: 2, prog: 0.80 }
        }
        if (s.indexOf("audio") >= 0) {
            return { text: "Conectando áudio estéreo 48 kHz…", step: 2, prog: 0.89 }
        }
        if (s.indexOf("input") >= 0) {
            return { text: "Tudo pronto! Entrando no jogo…", step: 3, prog: 0.96 }
        }
        if (s.indexOf("quitting") >= 0 || s.indexOf("encerrando") >= 0) {
            return { text: "Salvando seu progresso e encerrando…", step: 3, prog: 0.92 }
        }
        return { text: raw || "Conectando à GPU dedicada…", step: root.currentStep, prog: Math.max(root.progress, 0.52) }
    }

    function applyRawStage(raw) {
        var m = mapStage(raw)
        root.stageText = m.text
        if (m.step > root.currentStep) root.currentStep = m.step
        if (m.prog > root.progress) root.progress = m.prog
    }

    // Fundo escuro base (evita qualquer flash cinza/branco)
    Rectangle {
        anchors.fill: parent
        color: "#09090D"
    }

    // Arte principal GTA VI em tela cheia com Ken Burns suave
    Item {
        anchors.fill: parent
        clip: true

        Image {
            id: heroImg
            anchors.centerIn: parent
            width: parent.width
            height: parent.height
            source: "qrc:/res/jn_hero.jpg"
            fillMode: Image.PreserveAspectCrop
            smooth: true
            opacity: 0.56
            scale: 1.03

            SequentialAnimation on scale {
                running: root.animating && root.visible
                loops: Animation.Infinite
                NumberAnimation { from: 1.02; to: 1.09; duration: 14000; easing.type: Easing.InOutSine }
                NumberAnimation { from: 1.09; to: 1.02; duration: 14000; easing.type: Easing.InOutSine }
            }
        }

        // Orbe aurora Neon Dusk superior direito (magenta/violeta)
        Rectangle {
            width: Math.max(root.width * 0.55, 520)
            height: width
            radius: width / 2
            x: root.width * 0.56
            y: -height * 0.32
            color: "#FF5C8A"
            opacity: 0.14

            SequentialAnimation on opacity {
                running: root.animating && root.visible
                loops: Animation.Infinite
                NumberAnimation { from: 0.10; to: 0.20; duration: 3600; easing.type: Easing.InOutSine }
                NumberAnimation { from: 0.20; to: 0.10; duration: 3600; easing.type: Easing.InOutSine }
            }
        }

        // Orbe aurora Neon Dusk inferior esquerdo (dourado/coral)
        Rectangle {
            width: Math.max(root.width * 0.48, 440)
            height: width
            radius: width / 2
            x: -width * 0.24
            y: root.height * 0.58
            color: "#FFB867"
            opacity: 0.10

            SequentialAnimation on opacity {
                running: root.animating && root.visible
                loops: Animation.Infinite
                NumberAnimation { from: 0.07; to: 0.15; duration: 4200; easing.type: Easing.InOutSine }
                NumberAnimation { from: 0.15; to: 0.07; duration: 4200; easing.type: Easing.InOutSine }
            }
        }

        // Vinheta vertical cinematografica
        Rectangle {
            anchors.fill: parent
            gradient: Gradient {
                GradientStop { position: 0.0; color: "#C809090D" }
                GradientStop { position: 0.35; color: "#7809090D" }
                GradientStop { position: 0.68; color: "#B809090D" }
                GradientStop { position: 1.0; color: "#FA09090D" }
            }
        }

        // Vinheta horizontal para contraste central
        Rectangle {
            anchors.fill: parent
            gradient: Gradient {
                orientation: Gradient.Horizontal
                GradientStop { position: 0.0; color: "#CC09090D" }
                GradientStop { position: 0.5; color: "#5509090D" }
                GradientStop { position: 1.0; color: "#CC09090D" }
            }
        }
    }

    // Barra superior: logo Joga Nuvem + badge Sao Paulo + cancelar
    RowLayout {
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.topMargin: 28
        anchors.leftMargin: 36
        anchors.rightMargin: 36
        spacing: 14

        Row {
            spacing: 12
            Layout.alignment: Qt.AlignVCenter

            Image {
                source: "qrc:/res/jn_logo.svg"
                width: 38
                height: 38
                sourceSize.width: 76
                sourceSize.height: 76
                smooth: true
                anchors.verticalCenter: parent.verticalCenter
            }

            Row {
                anchors.verticalCenter: parent.verticalCenter
                spacing: 5
                Text {
                    text: "Joga"
                    color: "#FFFFFF"
                    font.pixelSize: 21
                    font.weight: Font.Bold
                }
                Text {
                    text: "Nuvem"
                    color: "#FF7A8A"
                    font.pixelSize: 21
                    font.weight: Font.Bold
                }
            }
        }

        Item { Layout.fillWidth: true }

        // Pill de status da nuvem
        Rectangle {
            height: 34
            radius: 17
            implicitWidth: statusRow.implicitWidth + 26
            color: "#AA10101A"
            border.color: "#28FFFFFF"
            border.width: 1
            Layout.alignment: Qt.AlignVCenter

            Row {
                id: statusRow
                anchors.centerIn: parent
                spacing: 9

                Item {
                    width: 10
                    height: 10
                    anchors.verticalCenter: parent.verticalCenter

                    Rectangle {
                        id: pingRing
                        anchors.centerIn: parent
                        width: 10
                        height: 10
                        radius: 5
                        color: "transparent"
                        border.color: "#3DDC97"
                        border.width: 2
                        opacity: 0.7

                        ParallelAnimation {
                            running: root.animating && root.visible
                            loops: Animation.Infinite
                            NumberAnimation { target: pingRing; property: "scale"; from: 1.0; to: 2.3; duration: 1500; easing.type: Easing.OutQuad }
                            NumberAnimation { target: pingRing; property: "opacity"; from: 0.75; to: 0.0; duration: 1500; easing.type: Easing.OutQuad }
                        }
                    }

                    Rectangle {
                        anchors.centerIn: parent
                        width: 8
                        height: 8
                        radius: 4
                        color: "#3DDC97"
                    }
                }

                Text {
                    text: root.badgeText
                    color: "#E4E6F2"
                    font.pixelSize: 12
                    font.weight: Font.DemiBold
                    font.letterSpacing: 0.9
                    anchors.verticalCenter: parent.verticalCenter
                }
            }
        }

        // Botao discreto ESC para cancelar
        Rectangle {
            visible: root.showCancel
            height: 34
            radius: 17
            implicitWidth: cancelTxt.implicitWidth + 26
            color: cancelArea.containsMouse ? "#30FFFFFF" : "#18FFFFFF"
            border.color: cancelArea.containsMouse ? "#55FFFFFF" : "#26FFFFFF"
            border.width: 1
            Layout.alignment: Qt.AlignVCenter

            Text {
                id: cancelTxt
                anchors.centerIn: parent
                text: "Cancelar (ESC)"
                color: "#D4D7E6"
                font.pixelSize: 12
                font.weight: Font.Medium
            }

            MouseArea {
                id: cancelArea
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: root.cancelRequested()
            }
        }
    }

    // Cartao central estilo Cloud Gaming AAA
    Item {
        id: cardWrap
        anchors.centerIn: parent
        width: Math.min(parent.width - 48, 610)
        height: cardCol.implicitHeight + 68
        opacity: root.animateEntry ? 0 : 1

        property real slideY: root.animateEntry ? 22 : 0
        transform: Translate { y: cardWrap.slideY }

        Component.onCompleted: if (root.animateEntry) entryAnim.start()

        ParallelAnimation {
            id: entryAnim
            NumberAnimation { target: cardWrap; property: "opacity"; from: 0.0; to: 1.0; duration: 420; easing.type: Easing.OutCubic }
            NumberAnimation { target: cardWrap; property: "slideY"; from: 24; to: 0; duration: 460; easing.type: Easing.OutCubic }
        }

        // Halo externo suave ao redor do cartao
        Rectangle {
            anchors.fill: parent
            anchors.margins: -3
            radius: 27
            color: "transparent"
            border.color: "#22FF5C8A"
            border.width: 3
        }

        Rectangle {
            id: card
            anchors.fill: parent
            radius: 24
            color: "#DF0D0E17"
            border.color: "#2AFFFFFF"
            border.width: 1
            clip: true

            // Faixa superior gradiente Neon Dusk
            Rectangle {
                anchors.top: parent.top
                anchors.left: parent.left
                anchors.right: parent.right
                height: 3
                gradient: Gradient {
                    orientation: Gradient.Horizontal
                    GradientStop { position: 0.0; color: "#FFB867" }
                    GradientStop { position: 0.52; color: "#FF5C8A" }
                    GradientStop { position: 1.0; color: "#8B5CF6" }
                }
            }

            ColumnLayout {
                id: cardCol
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                anchors.leftMargin: 42
                anchors.rightMargin: 42
                spacing: 16

                // Spinner orbital duplo com icone Joga Nuvem pulsando no centro
                Item {
                    Layout.alignment: Qt.AlignHCenter
                    width: 96
                    height: 96

                    // Halo central pulsante
                    Rectangle {
                        anchors.centerIn: parent
                        width: 78
                        height: 78
                        radius: 39
                        color: "#FF5C8A"
                        opacity: 0.14

                        SequentialAnimation on scale {
                            running: root.animating && root.visible
                            loops: Animation.Infinite
                            NumberAnimation { from: 0.92; to: 1.14; duration: 1300; easing.type: Easing.InOutSine }
                            NumberAnimation { from: 1.14; to: 0.92; duration: 1300; easing.type: Easing.InOutSine }
                        }
                    }

                    // Anel externo (sunset -> coral)
                    Canvas {
                        id: outerRing
                        anchors.fill: parent
                        onPaint: {
                            var ctx = getContext("2d")
                            ctx.clearRect(0, 0, width, height)
                            var cx = width / 2, cy = height / 2, r = width / 2 - 5
                            ctx.lineWidth = 3.5
                            ctx.strokeStyle = "rgba(255,255,255,0.10)"
                            ctx.beginPath()
                            ctx.arc(cx, cy, r, 0, Math.PI * 2)
                            ctx.stroke()

                            var grad = ctx.createLinearGradient(0, 0, width, height)
                            grad.addColorStop(0.0, "#FFB867")
                            grad.addColorStop(0.55, "#FF5C8A")
                            grad.addColorStop(1.0, "#8B5CF6")
                            ctx.lineCap = "round"
                            ctx.strokeStyle = grad
                            ctx.beginPath()
                            ctx.arc(cx, cy, r, -Math.PI * 0.5, Math.PI * 0.65)
                            ctx.stroke()
                        }

                        RotationAnimator on rotation {
                            from: 0
                            to: 360
                            duration: 1350
                            loops: Animation.Infinite
                            running: root.animating && root.visible
                        }
                    }

                    // Anel interno contra-rotativo (violeta -> rosa)
                    Canvas {
                        id: innerRing
                        anchors.centerIn: parent
                        width: 72
                        height: 72
                        onPaint: {
                            var ctx = getContext("2d")
                            ctx.clearRect(0, 0, width, height)
                            var cx = width / 2, cy = height / 2, r = width / 2 - 4
                            ctx.lineWidth = 2.5
                            ctx.lineCap = "round"
                            ctx.strokeStyle = "rgba(139,92,246,0.75)"
                            ctx.beginPath()
                            ctx.arc(cx, cy, r, Math.PI * 0.2, Math.PI * 1.15)
                            ctx.stroke()
                        }

                        RotationAnimator on rotation {
                            from: 360
                            to: 0
                            duration: 1900
                            loops: Animation.Infinite
                            running: root.animating && root.visible
                        }
                    }

                    // Logo central
                    Image {
                        anchors.centerIn: parent
                        width: 42
                        height: 42
                        source: "qrc:/res/jn_logo.svg"
                        sourceSize.width: 84
                        sourceSize.height: 84
                        smooth: true
                    }
                }

                // Eyebrow
                Text {
                    Layout.alignment: Qt.AlignHCenter
                    text: root.eyebrowText
                    color: "#FFB867"
                    font.pixelSize: 11
                    font.weight: Font.Bold
                    font.letterSpacing: 2.2
                }

                // Titulo do jogo
                Text {
                    Layout.alignment: Qt.AlignHCenter
                    text: root.appName
                    color: "#FFFFFF"
                    font.pixelSize: 38
                    font.weight: Font.ExtraBold
                    font.letterSpacing: -0.8
                }

                // Estado atual amigavel em PT-BR
                Text {
                    id: stageLabelTxt
                    Layout.fillWidth: true
                    horizontalAlignment: Text.AlignHCenter
                    wrapMode: Text.WordWrap
                    text: root.stageText
                    color: "#D7DAE8"
                    font.pixelSize: 16
                    font.weight: Font.Medium
                }

                // Barra de progresso fluida com shimmer animado
                Rectangle {
                    id: barTrack
                    Layout.fillWidth: true
                    Layout.topMargin: 4
                    height: 8
                    radius: 4
                    color: "#1CFFFFFF"
                    clip: true

                    Rectangle {
                        id: barFill
                        anchors.left: parent.left
                        anchors.top: parent.top
                        anchors.bottom: parent.bottom
                        width: Math.max(24, barTrack.width * Math.min(1.0, Math.max(0.08, root.progress)))
                        radius: 4
                        clip: true

                        Behavior on width {
                            NumberAnimation { duration: 480; easing.type: Easing.OutCubic }
                        }

                        gradient: Gradient {
                            orientation: Gradient.Horizontal
                            GradientStop { position: 0.0; color: "#FFB867" }
                            GradientStop { position: 0.52; color: "#FF5C8A" }
                            GradientStop { position: 1.0; color: "#8B5CF6" }
                        }

                        // Feixe de luz deslizando pela barra
                        Rectangle {
                            id: shimmer
                            width: 110
                            height: parent.height
                            x: -120
                            gradient: Gradient {
                                orientation: Gradient.Horizontal
                                GradientStop { position: 0.0; color: "#00FFFFFF" }
                                GradientStop { position: 0.5; color: "#99FFFFFF" }
                                GradientStop { position: 1.0; color: "#00FFFFFF" }
                            }

                            NumberAnimation on x {
                                from: -120
                                to: 620
                                duration: 1500
                                loops: Animation.Infinite
                                running: root.animating && root.visible
                                easing.type: Easing.InOutQuad
                            }
                        }
                    }
                }

                // Stepper de 4 etapas do pipeline Cloud Gaming
                RowLayout {
                    visible: root.showSteps
                    Layout.fillWidth: true
                    Layout.topMargin: 8
                    spacing: 0

                    Repeater {
                        model: ["Servidor", "GPU & Jogo", "Vídeo & Som", "Entrando"]

                        Item {
                            Layout.fillWidth: true
                            height: 46

                            property bool isDone: index < root.currentStep
                            property bool isCurr: index === root.currentStep

                            // Linha conectora a esquerda
                            Rectangle {
                                visible: index > 0
                                anchors.left: parent.left
                                anchors.right: nodeDot.left
                                anchors.verticalCenter: nodeDot.verticalCenter
                                height: 2
                                color: isDone || isCurr ? "#FF5C8A" : "#1FFFFFFF"

                                Behavior on color { ColorAnimation { duration: 300 } }
                            }

                            // Linha conectora a direita
                            Rectangle {
                                visible: index < 3
                                anchors.left: nodeDot.right
                                anchors.right: parent.right
                                anchors.verticalCenter: nodeDot.verticalCenter
                                height: 2
                                color: isDone ? "#3DDC97" : "#1FFFFFFF"

                                Behavior on color { ColorAnimation { duration: 300 } }
                            }

                            // Bolinha do passo
                            Rectangle {
                                id: nodeDot
                                anchors.top: parent.top
                                anchors.horizontalCenter: parent.horizontalCenter
                                width: 22
                                height: 22
                                radius: 11
                                color: isDone ? "#3DDC97" : (isCurr ? "#FF5C8A" : "#1B1D2B")
                                border.color: isDone ? "#3DDC97" : (isCurr ? "#FFB867" : "#30FFFFFF")
                                border.width: isCurr ? 2 : 1

                                Behavior on color { ColorAnimation { duration: 280 } }

                                Text {
                                    anchors.centerIn: parent
                                    text: isDone ? "✓" : String(index + 1)
                                    color: isDone ? "#091410" : (isCurr ? "#FFFFFF" : "#78809B")
                                    font.pixelSize: 11
                                    font.weight: Font.Bold
                                }
                            }

                            Text {
                                anchors.top: nodeDot.bottom
                                anchors.topMargin: 6
                                anchors.horizontalCenter: parent.horizontalCenter
                                text: modelData
                                color: isDone ? "#98F5CD" : (isCurr ? "#FFFFFF" : "#6E7690")
                                font.pixelSize: 12
                                font.weight: isCurr ? Font.DemiBold : Font.Normal
                            }
                        }
                    }
                }
            }
        }
    }

    // Dicas rotativas no rodape
    Rectangle {
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 30
        anchors.horizontalCenter: parent.horizontalCenter
        width: Math.min(parent.width - 48, tipRow.implicitWidth + 36)
        height: 40
        radius: 20
        color: "#A80E0F19"
        border.color: "#22FFFFFF"
        border.width: 1

        Row {
            id: tipRow
            anchors.centerIn: parent
            spacing: 10

            Rectangle {
                width: 6
                height: 6
                radius: 3
                color: "#FFB867"
                anchors.verticalCenter: parent.verticalCenter
            }

            Text {
                id: tipLabel
                width: Math.min(implicitWidth, root.width - 110)
                elide: Text.ElideRight
                text: root.hintText.length > 0 && root.tipIndex === 0
                      ? root.hintText
                      : root.defaultTips[root.tipIndex % root.defaultTips.length]
                color: "#C4C8DB"
                font.pixelSize: 13
                anchors.verticalCenter: parent.verticalCenter
            }
        }
    }

    Timer {
        interval: 4200
        running: root.animating && root.visible
        repeat: true
        onTriggered: tipFade.start()
    }

    SequentialAnimation {
        id: tipFade
        NumberAnimation { target: tipLabel; property: "opacity"; to: 0.0; duration: 220 }
        ScriptAction { script: root.tipIndex = (root.tipIndex + 1) % root.defaultTips.length }
        NumberAnimation { target: tipLabel; property: "opacity"; to: 1.0; duration: 260 }
    }
}

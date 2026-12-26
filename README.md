# Joga Nuvem Player

Cliente de streaming do [Joga Nuvem](https://joganuvem.cloud) para Windows. É uma versão modificada do [Moonlight PC](https://github.com/moonlight-stream/moonlight-qt), distribuída sob a [GPLv3](LICENSE). Veja [NOTICE.txt](NOTICE.txt).

O jogador não usa este programa direto. Ele vem dentro do app Joga Nuvem, que entra na conta, cuida da fila e abre o player com o servidor certo.

O README original do Moonlight está em [README.moonlight.md](README.moonlight.md).

## O que muda em relação ao Moonlight

| Mudança | Onde |
|---|---|
| Nome, ícone, executável `JogaNuvemPlayer.exe` e pasta de configuração próprios | `app/app.pro`, `app/main.cpp`, `app/joganuvem.ico`, `app/res/moonlight.svg` |
| Abre só pelo app (sem tela de PCs) | `app/main.cpp` |
| Sem busca de PCs na rede (mDNS) | `app/backend/computermanager.cpp` |
| Sem consultas a servidores de terceiros (compatibilidade, mapeamentos, teste de portas) | `computermanager.cpp`, `settings/mappingmanager.cpp`, `streaming/session.cpp` |
| Chave privada do cliente cifrada com DPAPI do Windows | `app/backend/identitymanager.cpp` |
| Nome do pareamento vindo do app (`JN_DEVICE_NAME`) | `app/backend/nvpairingmanager.cpp` |
| Avisos de fim do tempo e encerramento (`JN_SESSION_END`) | `app/streaming/session.cpp` |
| Textos em português | `app/cli/*.cpp`, `app/gui/CliPair.qml`, `app/gui/StreamSegue.qml` |
| Build Windows e CI próprios | `scripts/joganuvem-build.cmd`, `.github/workflows/build-windows.yml` |

## Uso (pelo app)

```text
JogaNuvemPlayer.exe list <host>
JogaNuvemPlayer.exe pair <host> --pin <4 dígitos>
JogaNuvemPlayer.exe stream <host> "GTA VI" --1080 --fps 60 --bitrate 20000 --video-codec H.264 --display-mode fullscreen
```

| Variável | Para quê |
|---|---|
| `JN_DEVICE_NAME` | nome que o servidor vê no pareamento (ex.: `jn-u12-t34`) |
| `JN_SESSION_END` | fim do tempo comprado, em segundos desde 1970; avisa 10, 5 e 1 min antes e fecha 30 s depois |

Configuração em `HKCU\Software\Joga Nuvem\Joga Nuvem Player`. Logs em `%TEMP%\JogaNuvem-*.log`.

## Compilar no Windows

Precisa de MSVC x64 (Visual Studio 2022/2026 ou Build Tools), Qt 6.12.1 `msvc2022_64` e PowerShell.

```bat
git clone --recursive https://github.com/FrankieScheuer/player.git
cd player
powershell -ExecutionPolicy Bypass -File setup-deps.ps1
rem num "x64 Native Tools Command Prompt", com o bin do Qt no PATH:
scripts\joganuvem-build.cmd
```

Saída: `build\JogaNuvemPlayer\` com o executável, Qt, FFmpeg, SDL e o runtime do Visual C++. Nada precisa ser instalado no PC do jogador.

O GitHub Actions compila cada push e publica o zip nas tags `v*` (aba Releases).

## Atualizar a base do Moonlight

```bat
git remote add upstream https://github.com/moonlight-stream/moonlight-qt.git
git fetch upstream
git rebase upstream/master
```

## Licença

GPLv3, igual ao Moonlight. Quem recebe o app Joga Nuvem pode pegar o código-fonte do player nesta página. "Moonlight" é nome do projeto original; o Joga Nuvem não é afiliado ao Moonlight Game Streaming Project.

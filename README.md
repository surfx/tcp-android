# tcp-android

![Ícone do aplicativo Android](android/app/src/main/res/mipmap-xxxhdpi/ic_launcher.png)

![Interface do aplicativo Android](android_tcp.jpg)

## Sobre

Projeto para controle remoto de computador (Linux/Windows) via Android, usando **TCP** para envio de comandos e **UDP broadcast** para descoberta automática do servidor na rede local.

Funcionalidades:
- Controle de volume do computador a partir do Android
- Desligar / bloquear tela do computador
- Controle do mouse (setas, clique) a partir do Android
- Descoberta automática do servidor TCP via UDP broadcast (porta 9875)
- Conexão manual por IP e porta (servidor TCP na porta 9876)

## Estrutura do repositório

```
tcp-android/
├── README.md                      # este arquivo
├── android_tcp.jpg                # imagem da aplicação
├── android/                       # aplicativo Android (Java + Gradle)
│   ├── README.md                  # instruções detalhadas do Android
│   ├── install_android.sh         # script Linux: build + instalação via ADB
│   ├── build_release.ps1          # script Windows: build release + instalação
│   ├── build_run.ps1              # script Windows: build debug + instalação
│   └── app/                       # código-fonte do app Android
└── csharp/                        # servidor TCP (C# / .NET)
    └── tcpserver_csharp/          # projeto do servidor
        ├── Program.cs             # ponto de entrada
        ├── tcp_csharp.sh          # script Linux: executa o servidor
        ├── tcp_csharp.bat         # script Windows: executa o servidor
        ├── teste_tcp.sh           # script de teste
        ├── README.md              # instruções do servidor C#
        └── auxiliar/              # classes de suporte (TCP, UDP, binário, áudio, etc.)
```

## Como usar

### 1. Servidor TCP (Linux)

No computador que será controlado, rode o servidor C#:

```bash
cd /mnt/disco_d/projetos/tcp-android/csharp/tcpserver_csharp
./tcp_csharp.sh
```

Saída esperada:

```
--------------------
Local LAN address:
192.168.0.27
Server TCP port 9876
--------------------
UDP Discovery listening on port 9875
Waiting for a connection... 
```

### 2. Firewall (Linux)

Liberar as portas no ufw (necessário para o Android se comunicar):

```bash
sudo ufw allow 9876/tcp
sudo ufw allow 9875/udp
sudo ufw reload
```

Também existe o script `liberar_firewall_ufw.sh` na pasta do servidor C#.

### 3. Aplicativo Android

No celular Android, instale o APK via cabo USB (ADB):

```bash
cd /mnt/disco_d/projetos/tcp-android/android
./install_android.sh
```

O script gera o APK debug, instala no dispositivo e inicia o aplicativo automaticamente.

Detalhes completos de build e instalação (Windows e Linux) estão em [`android/README.md`](android/README.md).

### 4. Conexão

No aplicativo Android:
- **Descoberta automática:** o app tenta encontrar o servidor sozinho via UDP broadcast. Se encontrar, preenche IP e porta automaticamente.
- **Conexão manual:** digite o IP do computador (ex: `192.168.0.27`) e a porta `9876`, depois toque em **Sincronizar**.

> **Observação:** desde o Android 12 (API 31), o discovery UDP exige a permissão de localização (`ACCESS_FINE_LOCATION`) em tempo de execução. Conceda a permissão quando o app solicitar para que a descoberta automática funcione.

## Tecnologias

- **Android:** Java, Gradle, SDK 33 (compileSdk), mínimo SDK 21
- **Servidor:** C# (.NET), `TcpListener`, `UdpClient`
- **Comunicação:** TCP binário na porta 9876, UDP broadcast na porta 9875

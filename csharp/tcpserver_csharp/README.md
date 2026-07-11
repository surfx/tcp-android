# About

Server TCP para controle windows - mouse, click, som (sound), shutdown

# Dotnet

```bash
sudo apt-get update
sudo apt-get install -y dotnet-sdk-9.0
dotnet --list-sdks
```

## Create project

```bash
dotnet new console --name tcpserver_csharp
```

## Dependência externa

```bash
dotnet add package AudioSwitcher.AudioApi.CoreAudio -v 3.0.3 -s https://api.nuget.org/v3/index.json
dotnet add package InputSimulator -v 1.0.4 -s https://api.nuget.org/v3/index.json
```

### InputSimulator

```cs
InputSimulator sim = new();

// Press 0 key
sim.Keyboard.KeyPress(VirtualKeyCode.VK_0);
// Press 1
sim.Keyboard.KeyPress(VirtualKeyCode.VK_1);
// Press b
sim.Keyboard.KeyPress(VirtualKeyCode.VK_B);
// Press v
sim.Keyboard.KeyPress(VirtualKeyCode.VK_V);
// Press enter
sim.Keyboard.KeyPress(VirtualKeyCode.RETURN);
// Press Left CTRL button
sim.Keyboard.KeyPress(VirtualKeyCode.LCONTROL);
```

## Start

```bash
dotnet run
```

# dotnet

```bash
wget https://dot.net/v1/dotnet-install.sh -O dotnet-install.sh
chmod +x dotnet-install.sh
./dotnet-install.sh --channel 9.0

vim ~/.bashrc
export PATH=$HOME/.dotnet:$PATH
source ~/.bashrc

dotnet --version
```

# Configuração de Firewall (Linux)

Para que o aplicativo Android consiga se conectar ao servidor, é necessário liberar as portas de entrada no firewall (geralmente `ufw` no Linux):

```bash
# Liberar porta TCP (Comunicação de dados/comandos)
sudo ufw allow 9876/tcp

# Liberar porta UDP (Descoberta automática / Discovery)
sudo ufw allow 9875/udp

# Verificar se as regras foram aplicadas
sudo ufw status
```

# urls

- [Audio C#](https://github.com/xenolightning/AudioSwitcher)
- [console c#](https://aka.ms/new-console-template)
- [tcp server](https://learn.microsoft.com/pt-br/dotnet/api/system.net.sockets.tcplistener?view=net-7.0)
- [mouse c#](https://stackoverflow.com/questions/2416748/how-do-you-simulate-mouse-click-in-c)
- [InputSimulator](https://ourcodeworld.com/articles/read/520/simulating-keypress-in-the-right-way-using-inputsimulator-with-csharp-in-winforms)

## TCP Ref

- [TcpListener](https://learn.microsoft.com/pt-br/dotnet/api/system.net.sockets.tcplistener?view=net-7.0)
- [TcpClient](https://learn.microsoft.com/pt-br/dotnet/api/system.net.sockets.tcpclient?view=net-7.0)
- [Multiple Clients](https://stackoverflow.com/questions/5339782/how-do-i-get-tcplistener-to-accept-multiple-connections-and-work-with-each-one-i)

## Ainda não 100%

- [Screen Size](https://stackoverflow.com/questions/43739898/c-sharp-screen-size-without-references-in-interactive)

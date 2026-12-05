# Build

```powershell
cd D:\projetos\tcp-android\android
.\gradlew.bat assembleDebug
```

# Emulador

```powershell
& "D:\programas\executaveis\androidsdk\emulator\emulator.exe" -avd Pixel_36 -wipe-data
```

# Instalar a aplicação

```powershell
& "D:\programas\executaveis\androidsdk\platform-tools\adb.exe" install -r "d:\projetos\tcp-android\android\app\build\outputs\apk\debug\app-debug.apk"
```

## Iniciar a aplicação

```powershell
& "D:\programas\executaveis\androidsdk\platform-tools\adb.exe" shell am start -n com.example.tcpandroid/br.com.controltcpandroid.MainActivity
```

# Build final - sem assinatura

```powershell
.\gradlew assembleRelease
```

Vai criar o `app-release-unsigned.apk`:

`"D:\projetos\tcp-android\android\app\build\outputs\apk\release\app-release-unsigned.apk"`

# Build final - com assinatura

## Gerar a chave:

Obs: a senha é `root123`

```powershell
cd D:\projetos\tcp-android\android\chave_apk
keytool -genkeypair -v -keystore my-release-key.jks -alias mykey -keyalg RSA -keysize 2048 -validity 10000 -storepass root123
```

Vai criar o arquivo `D:\projetos\tcp-android\android\chave_apk\my-release-key.jks`

Altere o arquivo: `D:\projetos\tcp-android\android\app\build.gradle`

```gradle
...
android {
    ...

    signingConfigs {
        release {
            storeFile file("../chave_apk/my-release-key.jks")
            storePassword "root123"
            keyAlias "mykey"
            keyPassword "root123"
        }
    }

    buildTypes {
        release {
            minifyEnabled false
            shrinkResources false
            proguardFiles getDefaultProguardFile('proguard-android-optimize.txt'), 'proguard-rules.pro'
            signingConfig signingConfigs.release
        }
    }
    compileOptions {
        sourceCompatibility JavaVersion.VERSION_1_8
        targetCompatibility JavaVersion.VERSION_1_8
    }
}
...
```

```powershell
.\gradlew assembleRelease
```

Vai criar o `app-release.apk`:

`"D:\projetos\tcp-android\android\app\build\outputs\apk\release\app-release.apk"`

# AAB (Play Store)

```powershell
.\gradlew bundleRelease
```

Vai criar o `pp-release.aab`:

`""D:\projetos\tcp-android\android\app\build\outputs\bundle\release\app-release.aab""`

# Resumo builds

| Objetivo         | Comando           |
| ---------------- | ----------------- |
| APK debug        | `assembleDebug`   |
| APK release      | `assembleRelease` |
| AAB (Play Store) | `bundleRelease`   |


# Install apk celular

No celular

1. Ativar Opções do desenvolvedor
2. Ativar Depuração USB
3. Conectar o celular no USB e autorizar o PC quando aparecer o popup

```powershell
cd "D:\programas\executaveis\androidsdk\platform-tools"
.\adb devices
```

```
List of devices attached
ABC123456	device
```

Se aparecer `unauthorized`, olhe a tela do celular e aceite.

```powershell
.\adb install -r "D:\projetos\tcp-android\android\app\build\outputs\apk\release\app-release.apk"
```

# Instalar via Linux (cabo USB + ADB)

O script `install_android.sh` automatiza build + instalação no celular via cabo USB.

## 1. Baixar "ferramentas de linha de comando" do Android SDK

- [developer.android.com](https://developer.android.com/studio?hl=pt-br#command-line-tools-only)
- [commandlinetools-linux_latest.zip](https://dl.google.com/android/repository/commandlinetools-linux_latest.zip?hl=pt-br)

## 2. Extrair o SDK

```bash
mkdir -p /mnt/disco_d/programas/executaveis/Android/Sdk
cd /mnt/disco_d/programas/executaveis/Android/Sdk
unzip ~/Downloads/commandlinetools-linux_latest.zip
```

## 3. Ajustar estrutura do cmdline-tools

```bash
cd /mnt/disco_d/programas/executaveis/Android/Sdk
mkdir -p cmdline-tools/latest
mv cmdline-tools/bin cmdline-tools/latest/
mv cmdline-tools/lib cmdline-tools/latest/
mv cmdline-tools/source.properties cmdline-tools/latest/ 2>/dev/null || true
```

## 4. Definir variáveis de ambiente

```bash
export ANDROID_HOME="/mnt/disco_d/programas/executaveis/Android/Sdk"
export PATH="$ANDROID_HOME/platform-tools:$PATH"
export PATH="$ANDROID_HOME/cmdline-tools/latest/bin:$PATH"
```

## 5. Instalar pacotes necessários

```bash
cd "$ANDROID_HOME/cmdline-tools/latest/bin"
./sdkmanager --sdk_root="$ANDROID_HOME" "platform-tools" "build-tools;34.0.0" "platforms;android-33"
```

## 6. Verificar o celular conectado

```bash
adb devices
```

Se aparecer o número de série do seu celular, está funcionando:

```
List of devices attached
RF8M22010MM    device
```

Se aparecer `unauthorized`, olhe a tela do celular e aceite a depuração USB.

## 7. Rodar o script de instalação

```bash
cd /mnt/disco_d/projetos/tcp-android/android
./install_android.sh
```

O script `install_android.sh` já define o `ANDROID_HOME` automaticamente via Gradle.  
Ele gera o APK debug, instala no dispositivo e inicia o aplicativo.

Para instalar a versão release:

```bash
./install_android.sh release
```

> **Requisito no celular:** Ativar Opções do desenvolvedor > Depuração USB e autorizar o PC quando aparecer o popup.

# Debug UDP Broadcast

Para debugar o discovery UDP (servidor não é encontrado automaticamente), veja os logs do lado do Android:

```bash
/mnt/disco_d/programas/executaveis/Android/Sdk/platform-tools/adb logcat | grep -i "UDPServerTCPDiscovery"
```

Exemplo de saída quando funciona:

```
D UDPServerTCPDiscovery: Modo Real: Broadcast calculado: 192.168.0.255
D UDPServerTCPDiscovery: Enviando pacote para 192.168.0.255
D UDPServerTCPDiscovery: Resposta do servidor: TCP_SERVER;192.168.0.27;9876
```

Se aparecer `Timeout na tentativa`, o servidor não respondeu ao broadcast (verifique se o servidor C# está rodando e se o ufw liberou a porta 9875/udp).

Se aparecer `NullPointerException` em `getApplicationContext()`, o app precisa ser reinstalado (o `install_android.sh` já desinstala a versão antiga antes de instalar).

# Correções de bugs aplicadas

## Android

| Bug | Arquivo | Correção |
|-----|---------|----------|
| `NullPointerException` no discovery UDP — `getApplicationContext()` retornava null | `MainActivity.java` | Movido `isto = this;` para antes da chamada a `udpDiscovery()` |
| `MouseActivity` usava `ip`/`porta` sem validação (podia ser null ou 0) | `MouseActivity.java` | Adicionados valores default (`192.168.0.2` / `9876`) e validação de faixa |
| `receivePackage` usava buffer fixo de 200 bytes, truncando respostas longas | `TCPUtil.java` | Lê cabeçalho de 10 bytes para descobrir tamanho real, depois lê os dados |
| APK não instalava por conflito de assinatura (`INSTALL_FAILED_UPDATE_INCOMPATIBLE`) | `install_android.sh` | Desinstala a versão antiga antes de instalar |
| `gradlew` sem permissão de execução | `install_android.sh` | Adicionado `chmod +x gradlew` no script |
| Java 25 incompatível com Gradle 8.9 | `install_android.sh` | Usa Java 17 via `JAVA_HOME` |
| `ANDROID_HOME` não definido | `install_android.sh` | Define automaticamente no script |

## Servidor C#

| Bug | Arquivo | Correção |
|-----|---------|----------|
| `mouseMove` lia `hc`, `xc`, `yc` com offsets errados (`+3` em vez de `+4` após o comando de 4 bits) | `TratarRequisicoesBinLinux.cs` e `TratarRequisicoesBinWindows.cs` | Corrigido para `4 + 13`, `4 + 13 + 13`, `4 + 13 + 13 + 13` |
| `receivePackage` usava buffer fixo de 200 bytes, truncando pacotes longos | `TCPUtil.cs` | Lê cabeçalho de 10 bytes para descobrir tamanho real, depois lê os dados |


#!/bin/bash

# Script para build e instalacao do APK no Android via cabo USB (ADB).
# Executa no Linux. Requer: adb instalado e depuracao USB ativada no Android.
#
# Uso:
#   chmod +x install_android.sh
#   ./install_android.sh          # build debug e instala
#   ./install_android.sh release  # build release e instala

set -euo pipefail

PROJECT_DIR="$(cd "$(dirname "$0")" && pwd)"
APK_DEBUG="$PROJECT_DIR/app/build/outputs/apk/debug/app-debug.apk"
APK_RELEASE="$PROJECT_DIR/app/build/outputs/apk/release/app-release.apk"

# Caminho do Android SDK (ajuste se estiver em outro lugar)
export ANDROID_HOME="${ANDROID_HOME:-/mnt/disco_d/programas/executaveis/Android/Sdk}"
export PATH="$ANDROID_HOME/platform-tools:$PATH"

MODE="${1:-debug}"

case "$MODE" in
    debug)
        BUILD_VARIANT="assembleDebug"
        APK_PATH="$APK_DEBUG"
        ;;
    release)
        BUILD_VARIANT="assembleRelease"
        APK_PATH="$APK_RELEASE"
        ;;
    *)
        echo "Uso: $0 [debug|release]"
        echo "  debug   - build e instala o APK de debug (padrao)"
        echo "  release - build e instala o APK de release"
        exit 1
        ;;
esac

echo "=============================================="
echo "  Build e instalacao via ADB ($MODE)"
echo "=============================================="

cd "$PROJECT_DIR"

# Usar Java 17 para o Gradle 8.9 (Java 25+, o default, nao e suportado)
export JAVA_HOME="/usr/lib/jvm/jdk-17-0-18"
export PATH="$JAVA_HOME/bin:$PATH"

echo ">> Usando Java: $(java -version 2>&1 | head -1)"

echo ">> Garantindo permissao de execucao do gradlew..."
chmod +x "$PROJECT_DIR/gradlew"

echo ">> Parando daemons do Gradle..."
./gradlew --stop >/dev/null 2>&1 || true

echo ">> Gerando APK ($BUILD_VARIANT)..."
./gradlew "$BUILD_VARIANT"

echo ">> Verificando APK gerado..."
if [ ! -f "$APK_PATH" ]; then
    echo "ERRO: APK nao encontrado em $APK_PATH"
    exit 1
fi
echo "APK: $APK_PATH"

echo ">> Dispositivos Android conectados (adb devices):"
adb devices

echo ">> Removendo versao existente (se houver) para evitar conflito de assinatura..."
adb uninstall com.example.tcpandroid >/dev/null 2>&1 || true

echo ">> Instalando APK no dispositivo..."
adb install -r "$APK_PATH"

echo ">> Iniciando aplicacao..."
adb shell am start -n com.example.tcpandroid/br.com.controltcpandroid.MainActivity

echo "=============================================="
echo "  Instalacao concluida com sucesso!"
echo "=============================================="

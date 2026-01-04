#!/bin/bash

# DevStack Tasks - ADB Wireless Connection Script
# Usage: ./scripts/connect_wifi.sh [device_ip]

set -e

echo "🔌 DevStack Tasks - ADB Wireless Setup"
echo "========================================"

# Get device IP automatically or from argument
if [ -n "$1" ]; then
    DEVICE_IP="$1"
else
    echo "📱 Conectando dispositivo vía USB para configurar..."
    DEVICE_IP=$(adb shell ip route | awk '{print $9}' | head -1)
fi

if [ -z "$DEVICE_IP" ]; then
    echo "❌ Error: No se pudo obtener la IP del dispositivo"
    echo "💡 Asegúrate de que el dispositivo esté conectado por USB"
    echo "💡 O proporciona la IP manualmente: ./connect_wifi.sh 192.168.1.100"
    exit 1
fi

echo "📡 IP del dispositivo: $DEVICE_IP"

# Set ADB to TCPIP mode
echo "🔧 Configurando ADB en modo TCP/IP..."
adb tcpip 5555

# Connect wirelessly
echo "🔗 Conectando vía WiFi..."
adb connect "$DEVICE_IP:5555"

# Verify connection
echo "✅ Verificando conexión..."
adb devices

echo ""
echo "✨ Listo! Ahora puedes desconectar el cable USB"
echo "📱 Para ejecutar la app:"
echo "   cd /Users/statick/apps/proyectos/task/devstack_tasks"
echo "   flutter run -d $DEVICE_IP:5555"

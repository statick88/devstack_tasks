#!/bin/bash

# DevStack Tasks - Verify and Run Script
# Usage: ./scripts/run_wifi.sh

set -e

PROJECT_DIR="/Users/statick/apps/proyectos/task/devstack_tasks"
DEVICE_IP="192.168.1.100"  # Cambia a la IP de tu dispositivo

echo "🚀 DevStack Tasks - Ejecución Rápida"
echo "====================================="

# Check if device is connected
if ! adb devices | grep -q "$DEVICE_IP:5555"; then
    echo "📱 Conectando dispositivo vía WiFi..."
    adb connect "$DEVICE_IP:5555"
    sleep 2
fi

# Check if device is available
if ! adb devices | grep -q "$DEVICE_IP:5555.*device"; then
    echo "❌ Dispositivo no encontrado"
    echo "💡 Ejecuta primero: ./scripts/connect_wifi.sh"
    exit 1
fi

echo "✅ Dispositivo conectado: $DEVICE_IP:5555"

# Run the app
echo "🏃 Ejecutando DevStack Tasks..."
cd "$PROJECT_DIR"
flutter run -d "$DEVICE_IP:5555" --verbose

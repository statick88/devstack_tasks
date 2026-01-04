#!/usr/bin/env bash
# devstack_tasks/scripts/reload.sh
# Hot reload rápido para DevStack Tasks - Versión simplificada

set -e

WIRELESS_DEVICE="22101316UG"
PROJECT_DIR="/Users/statick/apps/proyectos/task/devstack_tasks"

echo "🔥 DevStack Tasks - Hot Reload"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

# Verificar si hay una instancia de flutter run activa
echo ""
echo "📱 Dispositivo: $WIRELESS_DEVICE"

# Método 1: Usar flutter attach si hay un proceso de debug activo
ATTACH_URL=$(flutter attach --device-id "$WIRELESS_DEVICE" --debug-urls 2>&1 | grep -oE 'http://[0-9.]+:[0-9]+' | head -1)

if [ -n "$ATTACH_URL" ]; then
    echo "✅ Conectando a: $ATTACH_URL"
    curl -s -X POST "$ATTACH_URL.reloadSources" > /dev/null
    echo "🔥 Hot reload completado!"
    exit 0
fi

# Método 2: Buscar URL del VM Service en la terminal de flutter run activa
VM_URL=$(lsof -i :59220 2>/dev/null | grep -oE 'http://[0-9.]+:[0-9]+' | head -1 || echo "")

if [ -n "$VM_URL" ]; then
    echo "✅ VM Service encontrado: $VM_URL"
    curl -s -X POST "$VM_URL.reloadSources" > /dev/null
    echo "🔥 Hot reload completado!"
    exit 0
fi

# Método 3: Verificar conexión wireless y reconectar si es necesario
echo ""
echo "⚠️  No se encontró VM Service activo"
echo "   Verificando conexión wireless..."

# Verificar si el dispositivo está conectado
if flutter devices 2>&1 | grep -q "$WIRELESS_DEVICE"; then
    echo "✅ Dispositivo conectado, iniciando flutter attach..."
    
    # Iniciar flutter attach en background y capturar la URL
    (timeout 10 flutter attach --device-id "$WIRELESS_DEVICE" 2>&1 | grep -oE 'http://[0-9.]+:[0-9]+' | head -1 | xargs -I {} curl -s -X POST "{}.reloadSources") &
    
    sleep 2
    echo "🔥 Comandos de reload enviados!"
else
    echo "❌ Dispositivo no encontrado"
    echo ""
    flutter devices
    echo ""
    echo "💡 Para conectar dispositivo wireless:"
    echo "   1. Conectar via USB primero"
    echo "   2. Ejecutar: adb tcpip 5555"
    echo "   3. Desconectar USB"
    echo "   4. Ejecutar: adb connect <IP>:5555"
fi

echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
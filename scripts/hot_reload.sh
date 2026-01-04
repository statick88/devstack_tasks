#!/usr/bin/env bash
# devstack_tasks/scripts/hot_reload.sh
# Script para hot reload automático en dispositivo WiFi

set -e

DEVICE_ID="22101316UG"
VM_SERVICE_URL=""

get_vm_service_url() {
    local device=$1
    flutter devices | grep "$device" | grep -oE 'http://[0-9.]+:[0-9]+/[a-zA-Z0-9?=]+' | head -1
}

wait_for_vm_service() {
    local device=$1
    local max_attempts=30
    local attempt=0
    
    echo "⌛ Esperando VM Service para $device..."
    while [ $attempt -lt $max_attempts ]; do
        VM_SERVICE_URL=$(get_vm_service_url "$device")
        if [ -n "$VM_SERVICE_URL" ]; then
            echo "✅ VM Service encontrado: $VM_SERVICE_URL"
            return 0
        fi
        sleep 1
        ((attempt++))
    done
    echo "❌ No se encontró VM Service después de $max_attempts segundos"
    return 1
}

hot_reload() {
    local url=$1
    if [ -z "$url" ]; then
        echo "❌ URL no válida"
        return 1
    fi
    
    response=$(curl -s -X POST "$url/reloadSources" 2>/dev/null || echo '{"error":"failed"}')
    
    if echo "$response" | grep -q "error"; then
        echo "❌ Hot reload falló: $response"
        return 1
    fi
    echo "🔥 Hot reload exitoso!"
    return 0
}

main() {
    if [ -n "$1" ]; then
        DEVICE_ID="$1"
    fi
    
    echo "📱 Dispositivo: $DEVICE_ID"
    
    if ! wait_for_vm_service "$DEVICE_ID"; then
        exit 1
    fi
    
    hot_reload "$VM_SERVICE_URL"
}

main "$@"

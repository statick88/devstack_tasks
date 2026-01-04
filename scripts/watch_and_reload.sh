#!/usr/bin/env bash
# devstack_tasks/scripts/watch_and_reload.sh
# Watcher para hot reload automático

set -e

DEVICE_ID="22101316UG"
WATCH_DIR="/Users/statick/apps/proyectos/task/devstack_tasks/lib"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
VM_SERVICE_URL=""

get_vm_service_url() {
    flutter devices 2>/dev/null | grep "$DEVICE_ID" | grep -oE 'http://[0-9.]+:[0-9]+/[a-zA-Z0-9?=]+' | head -1
}

hot_reload() {
    if [ -z "$VM_SERVICE_URL" ]; then
        VM_SERVICE_URL=$(get_vm_service_url)
    fi
    
    if [ -z "$VM_SERVICE_URL" ]; then
        echo "⚠️  VM Service no disponible, esperando..."
        return 1
    fi
    
    response=$(curl -s -X POST "$VM_SERVICE_URL/reloadSources" 2>/dev/null || echo '{"error":"failed"}')
    
    if echo "$response" | grep -q "error"; then
        echo "⚠️  Hot reload fallado, reintentando..."
        VM_SERVICE_URL=""
        return 1
    fi
    
    echo "🔥 $(date '+%H:%M:%S') - Hot reload!"
    return 0
}

find_fswatch() {
    if command -v fswatch &> /dev/null; then
        echo "fswatch"
    elif command -v inotifywait &> /dev/null; then
        echo "inotify"
    else
        echo "poll"
    fi
}

watch_with_fswatch() {
    echo "👀 Usando fswatch..."
    fswatch -r "$WATCH_DIR" --exclude=".git" --exclude="build" | while read -r changed_file; do
        if [[ "$changed_file" == *.dart ]]; then
            hot_reload
        fi
    done
}

watch_with_inotify() {
    echo "👀 Usando inotifywait..."
    local temp_file=$(mktemp)
    inotifywait -m -r "$WATCH_DIR" --exclude "(\.git|build)" -e close_write | while read -r dir events filename; do
        if [[ "$filename" == *.dart ]]; then
            hot_reload
        fi
    done
    rm -f "$temp_file"
}

watch_with_poll() {
    echo "👀 Usando polling (menos eficiente)..."
    local last_hash=""
    
    while true; do
        find "$WATCH_DIR" -name "*.dart" -type f -exec md5 {} \; 2>/dev/null | sort | md5 > /tmp/dart_hash.txt
        
        current_hash=$(cat /tmp/dart_hash.txt 2>/dev/null || echo "")
        
        if [ -n "$last_hash" ] && [ "$current_hash" != "$last_hash" ]; then
            hot_reload
        fi
        
        last_hash="$current_hash"
        sleep 2
    done
}

main() {
    echo "=========================================="
    echo "  DevStack Tasks - Watch & Hot Reload"
    echo "=========================================="
    echo "📱 Dispositivo: $DEVICE_ID"
    echo "📁 Observando: $WATCH_DIR"
    echo ""
    
    # Obtener VM Service inicial
    VM_SERVICE_URL=$(get_vm_service_url)
    if [ -n "$VM_SERVICE_URL" ]; then
        echo "✅ VM Service: $VM_SERVICE_URL"
    else
        echo "⚠️  VM Service no detectado inicialmente"
        echo "   Se intentará conectar cuando esté disponible..."
    fi
    
    echo ""
    echo "Iniciando watcher..."
    echo "Presiona Ctrl+C para salir"
    echo ""
    
    local watcher=$(find_fswatch)
    
    case "$watcher" in
        fswatch)
            watch_with_fswatch
            ;;
        inotify)
            watch_with_inotify
            ;;
        poll)
            watch_with_poll
            ;;
    esac
}

main

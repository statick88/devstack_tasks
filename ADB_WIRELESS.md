# DevStack Tasks - Configuración ADB Wireless

## Requisitos Previos

1. **Dispositivo Android** con depuración USB habilitada
2. **相同WiFi** - Dispositivo y computadora en la misma red
3. **ADB instalado** - `brew install android-platform-tools` (macOS)

## Configuración Inicial (Una vez)

### Paso 1: Conectar por USB
```bash
adb devices
# Debe mostrar tu dispositivo como "device"
```

### Paso 2: Configurar ADB TCP/IP
```bash
adb tcpip 5555
```

### Paso 3: Obtener IP del dispositivo
```bash
adb shell ip route | awk '{print $9}' | head -1
# O en el dispositivo: Configuración >Acerca de > Estado > IP
```

### Paso 4: Desconectar USB y conectar por WiFi
```bash
adb connect <IP_DEL_DISPOSITIVO>:5555
# Ejemplo: adb connect 192.168.1.100:5555
```

## Uso Rápido

### Opción 1: Scripts automatizados
```bash
# Conectar dispositivo
./scripts/connect_wifi.sh

# Verificar y ejecutar
./scripts/run_wifi.sh
```

### Opción 2: Manual
```bash
# Conectar
adb connect 192.168.1.100:5555

# Ejecutar app
flutter run -d 192.168.1.100:5555
```

## Verificar Conexión
```bash
adb devices
# Debe mostrar: 192.168.1.100:5555    device
```

## Solución de Problemas

### "Device not found"
```bash
# Verificar que ambos están en la misma red
adb shell ping -c 3 192.168.1.1

# Reconectar
adb disconnect
adb connect 192.168.1.100:5555
```

### "Authentication failed"
```bash
# Revocar autorizaciones USB
adb shell rm /data/misc/adb/adb_keys

# Volver a conectar por USB y autorizar
```

### Firewall bloqueando
```bash
# macOS: Permitir en Preferencias del Sistema > Seguridad y Privacidad
# Linux: sudo ufw allow 5555/tcp
```

## Configuración del Proyecto

El proyecto incluye:
- `android/app/src/main/AndroidManifest.xml` - Permisos de red
- `gradle.properties` - Optimizaciones de compilación
- `scripts/connect_wifi.sh` - Script de conexión
- `scripts/run_wifi.sh` - Script de ejecución

## Notas

- La IP del dispositivo puede cambiar si se desconecta de la red
- Para desarrollo, es recomendable usar IP estática
- Mantén el dispositivo conectado a carga para evitar apagados

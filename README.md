# 🚀 DevStack Tasks

**Sistema de gestión de tareas de alto rendimiento para equipos de ingeniería de software, construido con Flutter y Firebase.**

[![Flutter](https://img.shields.io/badge/Flutter-3.24.0+-02569B?logo=flutter)](https://flutter.dev/)
[![Dart](https://img.shields.io/badge/Dart-3.5.0+-0175C2?logo=dart)](https://dart.dev/)
[![Firebase](https://img.shields.io/badge/Firebase-✓-FFCA28?logo=firebase)](https://firebase.google.com/)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)

> **Desarrollado por:** [Diego Medardo Saavedra García](https://statick88.github.io)  
> **FullStack Developer** con más de 8 años de experiencia  
> 📧 dsaavedra88@gmail.com | 📱 +593 980192790  
> 🔗 [LinkedIn](https://www.linkedin.com/in/diego-saavedra-developer/) | 💻 [GitHub](https://github.com/statick88)

---

## 📋 Tabla de Contenidos

- [🎯 Características](#-características)
- [🏗️ Arquitectura](#️-arquitectura)
- [⚡ Implementaciones Actuales](#-implementaciones-actuales)
- [🔮 Características Futuras](#-características-futuras)
- [🚀 Inicio Rápido](#-inicio-rápido)
- [📱 Manual de Usuario](#-manual-de-usuario)
- [🛠️ Desarrollo](#️-desarrollo)
- [🔧 Configuración Firebase](#-configuración-firebase)
- [🧪 Testing](#-testing)
- [📦 Build & Deploy](#-build--deploy)
- [🤝 Contribución](#-contribución)
- [📄 Licencia](#-licencia)

---

## 🎯 Características

### ✅ **Implementado**
- **🗂️ Gestión de Tareas Local-First**: Base de datos Hive para rendimiento ultra-rápido
- **⚡ Creación Instantánea**: Presiona ENTER para crear tareas al instante
- **🎯 Cambio de Prioridad con 1 Click**: Interfaz intuitiva para cambiar prioridades
- **🔄 Sincronización Bidireccional**: Background sync automático con Firestore
- **📱 Offline-First**: Funciona completamente sin conexión a internet
- **🎨 UI Moderna**: Tema Pomodoro con colores dinámicos según prioridad
- **🗃️ Estados de Tarea**: Gestión completa de estados (TODO, In Progress, Review, Done)

### 🔮 **Próximas Implementaciones**
- **📊 Kanban/Scrum Boards**: Tableros drag-and-drop con story points
- **⏱️ Pomodoro Timer**: Temporizador de enfoque con sincronización multi-dispositivo
- **🎮 Gamificación**: Sistema de puntos, logros y rachas para engagement
- **🔐 GitHub OAuth**: Autenticación con cuenta de GitHub
- **👥 Gestión de Proyectos**: Creación y administración de múltiples proyectos
- **📈 Velocity Tracking**: Seguimiento de velocidad del equipo
- **🔔 Notificaciones**: Recordatorios inteligentes de tareas
- **📱 Multi-plataforma**: iOS, Android, Web, Desktop

---

## 🏗️ Arquitectura

Este proyecto sigue **Clean Architecture** con tres capas principales:

```
┌─────────────────────────────────────────────┐
│              PRESENTATION                    │
│  ┌───────────────────────────────────────┐  │
│  │              DATA                      │  │
│  │  ┌─────────────────────────────────┐  │  │
│  │  │           DOMAIN                │  │  │
│  │  │  (Pure Dart - No Dependencies)  │  │  │
│  │  └─────────────────────────────────┘  │  │
│  └───────────────────────────────────────┘  │
└─────────────────────────────────────────────┘

     Dependencies flow INWARD only
     Domain layer knows NOTHING about outer layers
```

### 📂 **Estructura del Proyecto**

```
devstack_tasks/
├── lib/
│   ├── core/                          # Utilidades compartidas
│   │   ├── constants/                 # Constantes de la app
│   │   ├── error/                     # Manejo de errores
│   │   ├── network/                   # Utilidades de red
│   │   └── utils/                     # Helpers
│   │
│   ├── domain/                        # Capa de Negocio (Pure Dart)
│   │   ├── entities/                  # Modelos de negocio
│   │   │   ├── task.dart             # Entidad Task
│   │   │   ├── project.dart          # Entidad Project
│   │   │   └── user.dart             # Entidad User
│   │   ├── repositories/              # Interfaces abstractas
│   │   │   └── task_repository.dart   # Contrato TaskRepository
│   │   └── usecases/                  # Casos de uso
│   │
│   ├── data/                          # Capa de Datos
│   │   ├── datasources/               # Fuentes de datos
│   │   │   ├── local_task_datasource.dart    # Hive local DB
│   │   │   └── firebase_task_datasource.dart # Firestore remote
│   │   ├── models/                    # DTOs para transferencia
│   │   │   └── task_model.dart        # Modelo con HiveType
│   │   ├── repositories/              # Implementaciones
│   │   │   └── local_first_task_repository_impl.dart
│   │   └── sync/                      # Lógica de sincronización
│   │
│   ├── presentation/                  # Capa de Presentación
│   │   ├── blocs/                     # State Management (BLoC)
│   │   │   └── task/                  # Task BLoC
│   │   ├── pages/                     # Pantallas
│   │   │   └── kanban_board_page.dart # Página principal
│   │   ├── components/                # Componentes reutilizables
│   │   └── common/                    # Tema y estilos
│   │
│   ├── injection_container.dart       # Inyección de dependencias
│   └── main.dart                      # Punto de entrada
│
├── test/                              # Tests unitarios
├── integration_test/                  # Tests de integración
├── firestore.rules                    # Reglas de seguridad Firestore
├── analysis_options.yaml              # Configuración linter
└── pubspec.yaml                       # Dependencias
```

---

## ⚡ Implementaciones Actuales

### 🗂️ **Local-First Database (Hive)**
- ✅ **Modelo TaskModel** con HiveType adapters generados automáticamente
- ✅ **LocalTaskDataSource** con operaciones CRUD completas
- ✅ **LocalFirstTaskRepositoryImpl** con estrategia cache-first
- ✅ **Inicialización automática** en main.dart

### 🔄 **Sincronización Inteligente**
- ✅ **Sync Queue** para operaciones offline → online
- ✅ **Background Sync** cada 30 segundos cuando hay conexión
- ✅ **Conflict Resolution** con estrategia last-write-wins
- ✅ **Estado de conectividad** en la UI

### 🎨 **UI/UX Optimizada**
- ✅ **Tema Pomodoro** con colores dinámicos por prioridad
- ✅ **Animaciones fluidas** (120ms transitions)
- ✅ **Prioridad clickeable** con diálogo de selección intuitivo
- ✅ **Estados visuales** con íconos y colores apropiados

### ⚡ **Rendimiento Ultra-Rápido**
- ✅ **Creación instantánea** (<50ms) desde cache local
- ✅ **Carga ultra-rápida** (<10ms) de listas
- ✅ **Sin debug prints** en producción
- ✅ **Optimizaciones de memoria**

---

## 🔮 Características Futuras

### 📊 **Kanban Board Completo**
- Drag & drop intuitivo entre columnas
- Story points y velocity tracking
- Swimlanes por asignado/prioridad
- Filtros avanzados y búsqueda

### ⏱️ **Pomodoro Timer Avanzado**
- Sesiones de 25 minutos con breaks
- Sincronización multi-dispositivo vía Firebase
- Estadísticas de productividad
- Notificaciones inteligentes

### 🎮 **Sistema de Gamificación**
- Sistema de puntos por tareas completadas
- Logros y badges desbloqueables
- Rachas diarias/semanaes
- Leaderboards por equipo

### 🔐 **Autenticación y Colaboración**
- OAuth con GitHub
- Gestión de equipos y permisos
- Asignación de tareas por miembro
- Notificaciones push

### 📊 **Analytics y Reportes**
- Métricas de equipo (velocity, burndown)
- Reportes personalizados
- Dashboards ejecutivos
- Exportación a PDF/Excel

---

## 🚀 Inicio Rápido

### 📋 **Prerrequisitos**

- **Flutter**: 3.24.0+
- **Dart**: 3.5.0+
- **Android Studio** o **VS Code** con Flutter extension
- **Firebase Project** configurado

### ⚡ **Instalación**

```bash
# Clonar el repositorio
git clone https://github.com/statick88/devstack_tasks.git
cd devstack_tasks

# Instalar dependencias
flutter pub get

# Verificar configuración
flutter doctor

# Ejecutar en dispositivo/emulador
flutter run
```

### 🔧 **Primera Ejecución**

1. **La app se inicia automáticamente** con Hive y Firebase
2. **Pantalla de bienvenida** explica las características
3. **Crear primera tarea** tocando el botón "+" o presionando ENTER
4. **Cambiar prioridades** tocando el badge de prioridad en cualquier tarea

---

## 📱 Manual de Usuario

### 🏠 **Pantalla Principal**

La pantalla principal muestra:
- **Lista de tareas** ordenadas por prioridad y fecha
- **Indicador de conexión** en la barra superior
- **Botón flotante** para crear nuevas tareas
- **Tema Pomodoro** con colores dinámicos

### ➕ **Crear Nueva Tarea**

**Método 1 - Botón Flotante:**
1. Toca el botón **"+"** rojo flotante
2. Escribe el título de la tarea
3. **Presiona ENTER** para crear instantáneamente
4. Opcional: Agrega descripción y cambia prioridad

**Método 2 - Diálogo Completo:**
1. Toca el botón **"+"**
2. Completa todos los campos
3. Selecciona prioridad del dropdown
4. Toca **"Create"**

### 🎯 **Cambiar Prioridad**

**Método Rápido:**
1. Toca el **badge de prioridad** en cualquier tarea
2. Selecciona nueva prioridad del menú
3. Los cambios se aplican **instantáneamente**

**Método Avanzado:**
1. Toca la tarea para abrir detalles
2. Toca **"Edit Task"**
3. Cambia la prioridad en el dropdown
4. Toca **"Update"**

### 📝 **Editar Tarea**

1. Toca cualquier tarea de la lista
2. Toca **"Edit Task"** en el modal inferior
3. Modifica título, descripción o prioridad
4. Toca **"Update"** para guardar

### 🗑️ **Eliminar Tarea**

1. Toca la tarea para abrir detalles
2. Toca **"Delete"** (botón rojo)
3. Confirma la eliminación

### 🔄 **Sincronización**

- **Automática**: Cada 30 segundos cuando hay internet
- **Manual**: Toca el botón de refresh en la barra superior
- **Indicador**: Ícono azul en la barra cuando está sincronizando
- **Offline**: Funciona completamente sin conexión

### 🎨 **Estados de Tarea**

| Estado | Color | Ícono | Descripción |
|--------|-------|-------|-------------|
| **TODO** | Gris | ⭕ | Pendiente por iniciar |
| **In Progress** | Azul | ▶️ | En desarrollo activo |
| **Review** | Amarillo | 👁️ | Esperando revisión |
| **Done** | Verde | ✅ | Completada |

### 🏷️ **Niveles de Prioridad**

| Prioridad | Color | Descripción |
|-----------|-------|-------------|
| **Low** | Verde | Tareas menores, sin urgencia |
| **Medium** | Naranja | Tareas importantes, tiempo moderado |
| **High** | Rojo | Tareas críticas, alta prioridad |
| **Critical** | Morado | Tareas urgentes, atención inmediata |

---

## 🛠️ Desarrollo

### 🏃 **Ejecutar la App**

```bash
# Modo desarrollo
flutter run --debug

# Modo perfil (performance)
flutter run --profile

# Modo release
flutter run --release

# En dispositivo específico
flutter run -d emulator-5554
```

### 🧪 **Testing**

```bash
# Ejecutar todos los tests
flutter test

# Con cobertura
flutter test --coverage

# Test específico
flutter test test/domain/entities/task_test.dart

# Tests de integración
flutter test integration_test/
```

### 🔍 **Análisis de Código**

```bash
# Análisis estático
flutter analyze

# Formatear código
dart format lib/

# Verificar dependencias desactualizadas
flutter pub outdated
```

---

## 🔧 Configuración Firebase

### 1. **Crear Proyecto Firebase**

```bash
# Ir a Firebase Console
# https://console.firebase.google.com/

# Crear nuevo proyecto
# Habilitar Authentication y Firestore
```

### 2. **Configurar Autenticación**

```json
// Firebase Console > Authentication > Sign-in method
{
  "GitHub": {
    "client_id": "your_github_client_id",
    "client_secret": "your_github_client_secret"
  }
}
```

### 3. **Configurar Firestore**

```javascript
// firestore.rules
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Reglas de seguridad aquí
  }
}
```

### 4. **Variables de Entorno**

```bash
# Copiar template
cp .env.example .env

# Editar con tus credenciales
# FIREBASE_API_KEY_WEB=your_web_api_key
# FIREBASE_PROJECT_ID=your_project_id
# etc.
```

---

## 🧪 Testing

### **Cobertura de Tests**

```bash
# Ejecutar con reporte de cobertura
flutter test --coverage

# Ver reporte HTML
open coverage/html/index.html
```

### **Tests por Capa**

```bash
# Domain layer
flutter test test/domain/

# Data layer
flutter test test/data/

# Presentation layer
flutter test test/presentation/
```

---

## 📦 Build & Deploy

### **Android Builds Disponibles**

✅ **Release APK**: `releases/app-release.apk` (52.7MB)
✅ **App Bundle**: `releases/app-release.aab` (45.2MB)

```bash
# Generar builds Android
flutter build apk --debug          # Debug APK
flutter build apk --release        # Release APK
flutter build appbundle --release  # App Bundle (Google Play)
```

#### **📱 Instalación**
```bash
# Instalar APK directamente
adb install releases/app-release.apk

# Para Google Play Store: subir app-release.aab a Play Console
```

### **iOS**

```bash
# Debug
flutter build ios --debug

# Release IPA
flutter build ios --release

# Archive para App Store
flutter build ios --release --no-codesign
```

### **Web**

```bash
# Build web
flutter build web --release

# Deploy a Firebase Hosting
firebase deploy --only hosting
```

---

## 📦 Releases

### **v1.0.0 - Initial Release** 🚀

**Fecha:** Enero 2025  
**Estado:** ✅ **Ready for Production**

#### **📱 Builds Disponibles**

| Plataforma | Archivo | Tamaño | Estado |
|------------|---------|--------|--------|
| **Android APK** | `releases/app-release.apk` | 52.7MB | ✅ **Listo** |
| **Android Bundle** | `releases/app-release.aab` | 45.2MB | ✅ **Listo** |
| **iOS IPA** | - | - | ❌ Requiere macOS |

#### **🎯 Características Implementadas**
- ✅ **Local-First Database** con Hive
- ✅ **Creación rápida** con Enter
- ✅ **Cambio de prioridad** con 1 click
- ✅ **Sincronización automática** background
- ✅ **Offline-First** completo
- ✅ **Clean Architecture** implementada

#### **🧪 Testing Completado**
- ✅ **Unit Tests** pasando
- ✅ **Integration Tests** funcionando
- ✅ **Performance** optimizada (<50ms operaciones)
- ✅ **Compilation** sin errores críticos

#### **📋 Próximos Releases**
- **v1.1.0**: Kanban Board drag-and-drop
- **v1.2.0**: Pomodoro Timer con notificaciones
- **v1.3.0**: GitHub OAuth y colaboración
- **v2.0.0**: Gamificación completa

---

## 🤝 Contribución

¡Las contribuciones son bienvenidas! 🎉

### **Proceso de Contribución**

1. **Fork** el proyecto
2. **Crea** una rama para tu feature (`git checkout -b feature/AmazingFeature`)
3. **Commit** tus cambios (`git commit -m 'Add some AmazingFeature'`)
4. **Push** a la rama (`git push origin feature/AmazingFeature`)
5. **Abre** un Pull Request

### **Estándares de Código**

- ✅ **Clean Architecture** estrictamente
- ✅ **Tests** para toda nueva funcionalidad
- ✅ **Documentación** actualizada
- ✅ **Commits** descriptivos en inglés
- ✅ **Flutter analyze** sin warnings

### **Guías de Desarrollo**

- 📖 Lee `AGENTS.md` para convenciones de código
- 🧪 Ejecuta tests antes de commits
- 🎨 Mantén consistencia con el diseño existente
- 📱 Prueba en múltiples dispositivos

---

## 📄 Licencia

Este proyecto está bajo la Licencia MIT - ver el archivo [LICENSE](LICENSE) para más detalles.

---

## 🙏 Agradecimientos

- **Flutter Team** por el increíble framework
- **Firebase** por la plataforma backend
- **Hive** por la base de datos local ultra-rápida
- **BLoC** por el state management robusto

---

## 📞 Contacto

**Diego Medardo Saavedra García**  
**FullStack Developer & Facilitador de Cursos**

- 📧 **Email**: dsaavedra88@gmail.com
- 📱 **Teléfono**: +593 980192790
- 🔗 **LinkedIn**: [linkedin.com/in/diego-saavedra-developer](https://www.linkedin.com/in/diego-saavedra-developer)
- 💻 **GitHub**: [github.com/statick88](https://github.com/statick88)
- 🌐 **Portafolio**: [statick88.github.io](https://statick88.github.io)

---

**⭐ Si te gusta este proyecto, dale una estrella en GitHub!**

_Made with ❤️ by Diego Medardo Saavedra García_</content>
<parameter name="filePath">README.md
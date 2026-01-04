// lib/test_hive_initialization.dart
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:devstack_tasks/data/models/task_model.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  debugPrint('🚀 Iniciando prueba de inicialización de Hive...');

  try {
    // Inicializar Hive
    await Hive.initFlutter();
    debugPrint('✅ Hive.initFlutter() completado');

    // Registrar adapter
    Hive.registerAdapter(TaskModelAdapter());
    debugPrint('✅ TaskModelAdapter registrado');

    // Abrir una caja de prueba
    final box = await Hive.openBox<TaskModel>('test_tasks');
    debugPrint('✅ Caja de tareas abierta exitosamente');

    // Crear una tarea de prueba
    final testTask = TaskModel(
      id: 'test-123',
      title: 'Tarea de Prueba',
      description: 'Esta es una tarea de prueba para verificar Hive',
      projectId: 'test-project',
      assigneeId: 'test-user',
      storyPoints: 5,
      priority: 'high',
      status: 'todo',
      createdAt: DateTime.now().toIso8601String(),
      tags: ['test', 'hive'],
      technicalDebtNote: null,
    );

    // Guardar la tarea
    await box.put(testTask.id, testTask);
    debugPrint('✅ Tarea guardada en Hive: ${testTask.title}');

    // Leer la tarea
    final retrievedTask = box.get(testTask.id);
    if (retrievedTask != null) {
      debugPrint('✅ Tarea recuperada: ${retrievedTask.title}');
      debugPrint('📊 Tarea ID: ${retrievedTask.id}');
      debugPrint('📊 Proyecto ID: ${retrievedTask.projectId}');
      debugPrint('📊 Estado: ${retrievedTask.status}');
      debugPrint('📊 Prioridad: ${retrievedTask.priority}');
    } else {
      debugPrint('❌ Error: No se pudo recuperar la tarea');
    }

    // Cerrar la caja
    await box.close();
    debugPrint('✅ Caja cerrada exitosamente');

    debugPrint('🎉 ¡Prueba de Hive completada exitosamente!');
    debugPrint('📈 La base de datos local está funcionando correctamente');
  } catch (e, stackTrace) {
    debugPrint('❌ Error durante la inicialización de Hive: $e');
    debugPrint('📄 Stack trace: $stackTrace');
  }

  // Salir de la aplicación después de 2 segundos
  await Future.delayed(const Duration(seconds: 2));
}

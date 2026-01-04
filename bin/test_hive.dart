// bin/test_hive.dart
import 'dart:async';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:devstack_tasks/data/models/task_model.dart';

void main() async {
  print('🚀 Iniciando prueba de inicialización de Hive...');

  try {
    // Inicializar Hive
    await Hive.initFlutter();
    print('✅ Hive.initFlutter() completado');

    // Registrar adapter
    Hive.registerAdapter(TaskModelAdapter());
    print('✅ TaskModelAdapter registrado');

    // Abrir una caja de prueba
    final box = await Hive.openBox<TaskModel>('test_tasks');
    print('✅ Caja de tareas abierta exitosamente');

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
    print('✅ Tarea guardada en Hive: ${testTask.title}');

    // Leer la tarea
    final retrievedTask = box.get(testTask.id);
    if (retrievedTask != null) {
      print('✅ Tarea recuperada: ${retrievedTask.title}');
      print('📊 Tarea ID: ${retrievedTask.id}');
      print('📊 Proyecto ID: ${retrievedTask.projectId}');
      print('📊 Estado: ${retrievedTask.status}');
      print('📊 Prioridad: ${retrievedTask.priority}');
    } else {
      print('❌ Error: No se pudo recuperar la tarea');
    }

    // Cerrar la caja
    await box.close();
    print('✅ Caja cerrada exitosamente');

    print('🎉 ¡Prueba de Hive completada exitosamente!');
    print('📈 La base de datos local está funcionando correctamente');
  } catch (e, stackTrace) {
    print('❌ Error durante la inicialización de Hive: $e');
    print('📄 Stack trace: $stackTrace');
  }
}

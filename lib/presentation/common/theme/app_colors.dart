// lib/presentation/common/theme/app_colors.dart
import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // ============================================
  // PALETA INSPIRADA EN GOOGLE TASKS
  // Colores optimizados para fondos claros/blancos
  // Hot Reload: Colores actualizados - 2024-01-04
  // ============================================

  // Primary - Verde Google Tasks (uso principal)
  static const Color primary = Color(0xFF0B8043);
  static const Color primaryDark = Color(0xFF0A6B37);
  static const Color primaryLight = Color(0xFF34A853);

  // Secondary - Verde esmeralda (éxito)
  static const Color secondary = Color(0xFF1E8E3E);
  static const Color secondaryDark = Color(0xFF0D652D);
  static const Color secondaryLight = Color(0xFF34A853);

  // Accent - Ámbar oscuro para mejor contraste en fondos claros
  static const Color accent = Color(0xFFB25F00);
  static const Color accentDark = Color(0xFF8B4D00);
  static const Color accentLight = Color(0xFFFFE0B2);

  // Warning - Naranja oscuro para mejor contraste
  static const Color warning = Color(0xFFE65100);
  static const Color warningLight = Color(0xFFFFE0B2);
  static const Color warningDark = Color(0xFFBF360C);

  // Success - Verde mismo que secondary
  static const Color success = Color(0xFF1E8E3E);
  static const Color successLight = Color(0xFFE6F4EA);
  static const Color successDark = Color(0xFF0D652D);

  // Info - Azul Google
  static const Color info = Color(0xFF1A73E8);
  static const Color infoLight = Color(0xFFE8F0FE);
  static const Color infoDark = Color(0xFF0D652D);

  // Error - Rojo Google
  static const Color error = Color(0xFFD93025);
  static const Color errorLight = Color(0xFFE8EAED);
  static const Color errorDark = Color(0xFFC5221F);

  // ============================================
  // FONDOS Y SUPERFICIES
  // ============================================

  // Fondo principal - Blanco puro
  static const Color background = Color(0xFFFFFFFF);
  static const Color backgroundDark = Color(0xFF1F1F1F);

  // Superficie - Blanco para cards
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceDark = Color(0xFF2D2D2D);

  // Superficie variante - Gris muy claro (como Google Tasks input)
  static const Color surfaceVariant = Color(0xFFF1F3F4);
  static const Color surfaceVariantDark = Color(0xFF3C4043);

  // ============================================
  // TEXTOS
  // Optimizados para máximo contraste en fondos blancos
  // ============================================

  // Texto principal - Casi negro (no negro puro)
  static const Color textPrimary = Color(0xFF202124);
  static const Color textPrimaryDark = Color(0xFFE8EAED);

  // Texto secundario - Gris medio (buen contraste)
  static const Color textSecondary = Color(0xFF5F6368);
  static const Color textSecondaryDark = Color(0xFF9AA0A6);

  // Texto en botones de color (debe ser blanco)
  static const Color onPrimary = Color(0xFFFFFFFF);
  static const Color onSecondary = Color(0xFFFFFFFF);
  static const Color onAccent = Color(0xFF202124);
  static const Color onError = Color(0xFFFFFFFF);

  // ============================================
  // BORDES Y DIVISORES
  // ============================================

  // Bordes - Gris visible pero sutil
  static const Color border = Color(0xFFE0E0E0);
  static const Color borderDark = Color(0xFF5F6368);

  // Divisores
  static const Color divider = Color(0xFFE0E0E0);
  static const Color dividerDark = Color(0xFF3C4043);

  // ============================================
  // ESTADOS DE TAREA (KANBAN)
  // Colores muted pero visibles
  // ============================================

  // To Do - Gris azulado
  static const Color taskTodo = Color(0xFF5F6368);

  // In Progress - Azul Google
  static const Color taskInProgress = Color(0xFF1A73E8);

  // Review - Naranja oscuro para buen contraste en fondos claros
  static const Color taskReview = Color(0xFFE65100);

  // Done - Verde Google Tasks
  static const Color taskDone = Color(0xFF0B8043);

  // ============================================
  // PRIORIDADES
  // ============================================

  // Low - Verde
  static const Color priorityLow = Color(0xFF1E8E3E);

  // Medium - Azul
  static const Color priorityMedium = Color(0xFF1A73E8);

  // High - Naranja oscuro para buen contraste
  static const Color priorityHigh = Color(0xFFE65100);

  // Critical - Rojo
  static const Color priorityCritical = Color(0xFFD93025);

  // ============================================
  // POMODORO TIMER
  // Paleta oscura con acentos verdes
  // ============================================

  // Focus - Verde principal (concentración)
  static const Color pomodoroFocus = Color(0xFF1E8E3E);
  static const Color pomodoroFocusLight = Color(0xFF34A853);
  static const Color pomodoroFocusDark = Color(0xFF0D652D);

  // Short Break - Verde claro (relajante)
  static const Color pomodoroShortBreak = Color(0xFF4CAF50);
  static const Color pomodoroShortBreakLight = Color(0xFF81C784);
  static const Color pomodoroShortBreakDark = Color(0xFF2E7D32);

  // Long Break - Verde más claro (descanso prolongado)
  static const Color pomodoroLongBreak = Color(0xFF66BB6A);
  static const Color pomodoroLongBreakLight = Color(0xFF81C784);
  static const Color pomodoroLongBreakDark = Color(0xFF388E3C);

  // ============================================
  // FONDOS PARA MODO FOCO - Oscuros con verde
  // ============================================

  static const Color pomodoroBackgroundFocus = Color(0xFF121212);
  static const Color pomodoroBackgroundShortBreak = Color(0xFF1E1E1E);
  static const Color pomodoroBackgroundLongBreak = Color(0xFF2D2D2D);

  // ============================================
  // GAMIFICACIÓN
  // ============================================

  // Bronze - Marrón cobrizo
  static const Color gamificationBronze = Color(0xFFB06A00);

  // Silver - Gris plateado
  static const Color gamificationSilver = Color(0xFF5F6368);

  // Gold - Naranja oscuro para buen contraste
  static const Color gamificationGold = Color(0xFFE65100);

  // Platinum - Azul plateado
  static const Color gamificationPlatinum = Color(0xFF1A73E8);
}

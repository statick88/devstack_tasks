// Script para generar sonidos simples para el Pomodoro timer
// Ejecutar: dart scripts/generate_sounds.dart

import 'dart:io';
import 'dart:math';

void main() async {
  print('Generating Pomodoro timer sounds...');

  // Generar sonido de inicio (ding corto)
  await generateBeepSound(
    filename: 'assets/sounds/start.wav',
    frequency: 880, // A5
    durationMs: 200,
    sampleRate: 44100,
  );

  // Generar sonido de completado (campana larga)
  await generateBellSound(
    filename: 'assets/sounds/complete.wav',
    sampleRate: 44100,
  );

  print('Sounds generated successfully!');
}

// Generar un beep simple
Future<void> generateBeepSound({
  required String filename,
  required int frequency,
  required int durationMs,
  required int sampleRate,
}) async {
  final numSamples = (sampleRate * durationMs / 1000).round();
  final amplitude = 0.5;
  final bytes = <int>[];

  // WAV header
  final dataSize = numSamples * 2;
  final fileSize = 36 + dataSize;

  // RIFF header
  bytes.addAll('RIFF'.codeUnits);
  bytes.addAll(intToBytes(fileSize, 4));
  bytes.addAll('WAVE'.codeUnits);

  // fmt chunk
  bytes.addAll('fmt '.codeUnits);
  bytes.addAll(intToBytes(16, 4)); // chunk size
  bytes.addAll(intToBytes(1, 2)); // audio format (PCM)
  bytes.addAll(intToBytes(1, 2)); // num channels (mono)
  bytes.addAll(intToBytes(sampleRate, 4));
  bytes.addAll(intToBytes(sampleRate * 2, 4)); // byte rate
  bytes.addAll(intToBytes(2, 2)); // block align
  bytes.addAll(intToBytes(16, 2)); // bits per sample

  // data chunk
  bytes.addAll('data'.codeUnits);
  bytes.addAll(intToBytes(dataSize, 4));

  // Audio samples (sine wave)
  for (int i = 0; i < numSamples; i++) {
    final t = i / sampleRate;
    final angle = 2 * pi * frequency * t;
    final sample = (amplitude * 32767 * sin(angle)).round();
    bytes.addAll(intToBytes(sample.clamp(-32768, 32767), 2));
  }

  final file = File(filename);
  await file.writeAsBytes(bytes);
  print('Generated: $filename');
}

// Generar sonido de campana
Future<void> generateBellSound({
  required String filename,
  required int sampleRate,
}) async {
  final durationMs = 1500;
  final numSamples = (sampleRate * durationMs / 1000).round();
  final bytes = <int>[];

  // WAV header
  final dataSize = numSamples * 2;
  final fileSize = 36 + dataSize;

  bytes.addAll('RIFF'.codeUnits);
  bytes.addAll(intToBytes(fileSize, 4));
  bytes.addAll('WAVE'.codeUnits);

  bytes.addAll('fmt '.codeUnits);
  bytes.addAll(intToBytes(16, 4));
  bytes.addAll(intToBytes(1, 2));
  bytes.addAll(intToBytes(1, 2));
  bytes.addAll(intToBytes(sampleRate, 4));
  bytes.addAll(intToBytes(sampleRate * 2, 4));
  bytes.addAll(intToBytes(2, 2));
  bytes.addAll(intToBytes(16, 2));

  bytes.addAll('data'.codeUnits);
  bytes.addAll(intToBytes(dataSize, 4));

  // Bell-like sound with harmonics
  for (int i = 0; i < numSamples; i++) {
    final t = i / sampleRate;
    final envelope = 1.0 - (i / numSamples); // decay
    final sample = (0.5 *
            32767 *
            envelope *
            (0.5 * sin(2 * pi * 523.25 * t) +
                0.3 * sin(2 * pi * 659.25 * t) +
                0.2 * sin(2 * pi * 783.99 * t)))
        .round();
    bytes.addAll(intToBytes(sample.clamp(-32768, 32767), 2));
  }

  final file = File(filename);
  await file.writeAsBytes(bytes);
  print('Generated: $filename');
}

List<int> intToBytes(int value, int length) {
  final result = <int>[];
  for (int i = 0; i < length; i++) {
    result.add(value & 0xFF);
    value >>= 8;
  }
  return result;
}

// ignore_for_file: avoid_web_libraries_in_flutter
import 'dart:web_audio' as audio;
import 'package:flutter/services.dart';

audio.AudioContext? _audioContext;

audio.AudioContext? _getOrCreateAudioContext() {
  try {
    if (_audioContext == null || _audioContext!.state == 'closed') {
      _audioContext = audio.AudioContext();
    }
    if (_audioContext!.state == 'suspended') {
      _audioContext!.resume();
    }
    return _audioContext;
  } catch (_) {
    return null;
  }
}

/// Mensintesis bunyi 'BEEP' laser kasir supermarket (2200Hz).
void playWebScannerBeep({double frequency = 2200, int durationMs = 80}) {
  try {
    final ctx = _getOrCreateAudioContext();
    if (ctx == null) {
      SystemSound.play(SystemSoundType.click);
      return;
    }
    final osc = ctx.createOscillator();
    final gain = ctx.createGain();

    osc.type = 'sine';
    osc.frequency?.value = frequency;

    final now = ctx.currentTime ?? 0;
    gain.gain?.setValueAtTime(0.28, now);
    gain.gain?.exponentialRampToValueAtTime(0.001, now + (durationMs / 1000.0));

    osc.connectNode(gain);
    gain.connectNode(ctx.destination!);

    final dynamic dynamicOsc = osc;
    try {
      dynamicOsc.start(now);
      dynamicOsc.stop(now + (durationMs / 1000.0) + 0.02);
    } catch (_) {
      try {
        dynamicOsc.noteOn(now);
        dynamicOsc.noteOff(now + (durationMs / 1000.0) + 0.02);
      } catch (_) {}
    }
  } catch (_) {
    SystemSound.play(SystemSoundType.click);
  }
}

/// Bunyi nada rendah (warning/error) jika barcode rusak atau belum terdaftar
void playWebErrorBeep() {
  try {
    final ctx = _getOrCreateAudioContext();
    if (ctx == null) {
      HapticFeedback.heavyImpact();
      return;
    }
    final osc = ctx.createOscillator();
    final gain = ctx.createGain();

    osc.type = 'sawtooth';
    osc.frequency?.value = 350;

    final now = ctx.currentTime ?? 0;
    gain.gain?.setValueAtTime(0.2, now);
    gain.gain?.exponentialRampToValueAtTime(0.001, now + 0.25);

    osc.connectNode(gain);
    gain.connectNode(ctx.destination!);

    final dynamic dynamicOsc = osc;
    try {
      dynamicOsc.start(now);
      dynamicOsc.stop(now + 0.28);
    } catch (_) {
      try {
        dynamicOsc.noteOn(now);
        dynamicOsc.noteOff(now + 0.28);
      } catch (_) {}
    }
  } catch (_) {
    HapticFeedback.heavyImpact();
  }
}

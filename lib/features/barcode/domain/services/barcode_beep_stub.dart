import 'package:flutter/services.dart';

/// Implementasi beep scanner untuk platform native (Android, iOS, Desktop)
void playWebScannerBeep({double frequency = 2200, int durationMs = 80}) {
  SystemSound.play(SystemSoundType.click);
  HapticFeedback.lightImpact();
}

void playWebErrorBeep() {
  HapticFeedback.heavyImpact();
}

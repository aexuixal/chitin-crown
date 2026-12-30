import 'package:flutter/services.dart';

class BugSfx {
  static void tapChitin() {
    SystemSound.play(SystemSoundType.click);
    HapticFeedback.selectionClick();
  }

  static void placePlot() {
    SystemSound.play(SystemSoundType.click);
    HapticFeedback.lightImpact();
  }

  static void upgradeLv2() {
    HapticFeedback.mediumImpact();
  }

  static void cannibalCrunch() {
    HapticFeedback.heavyImpact();
  }

  static void errorBuzz() {
    HapticFeedback.vibrate();
  }
}

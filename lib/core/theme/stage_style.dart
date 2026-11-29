import 'package:finalproject/models/enums.dart';
import 'package:flutter/material.dart';

extension ApplicationStageStyle on ApplicationStage {
  Color get color => switch (this) {
        ApplicationStage.applied => const Color(0xFF6B7280),
        ApplicationStage.hrInterview => const Color(0xFF5E6AD2),
        ApplicationStage.technicalTest => const Color(0xFFF59E0B),
        ApplicationStage.offer => const Color(0xFF30A46C),
        ApplicationStage.rejected => const Color(0xFFE5484D),
      };
}

extension WorkModeStyle on WorkMode {
  IconData get icon => switch (this) {
        WorkMode.remote => Icons.laptop_mac,
        WorkMode.hybrid => Icons.home_work_outlined,
        WorkMode.onsite => Icons.apartment,
      };
}
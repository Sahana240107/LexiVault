import 'package:flutter/material.dart';
import '../../core/theme/theme.dart';
import '../../core/widgets/lv_icon.dart';

Future<void> showCaptureSheet(BuildContext context) => showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: const Color(0xFFFBF8F2),
      barrierColor: const Color(0x453E3339),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
      ),
      builder: (context) => SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(21, 14, 12, 32),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const SizedBox(height: 10),
              Text('Capture a word', style: display(24)),
              const SizedBox(height: 6),
              Text('The capture form is built in Phase 1.',
                  style: sans(12, color: LvColors.muted)),
            ]),
          ),
          IconButton(
            tooltip: 'Close without saving',
            onPressed: () => Navigator.pop(context),
            icon: const LvIcon(LvGlyph.close, color: LvColors.accent),
          ),
        ]),
      ),
    );

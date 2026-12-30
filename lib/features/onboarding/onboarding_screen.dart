import 'package:flutter/material.dart';
import '../../core/theme/theme.dart';
import '../../core/widgets/components.dart';
import '../../data/profile_store.dart';
import '../auth/auth_screens.dart';

/// Two optional steps. With [editStep] set it edits one step from Profile.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key, this.editStep});
  final int? editStep;

  @override
  State<OnboardingScreen> createState() => _OnboardingState();
}

class _OnboardingState extends State<OnboardingScreen> {
  late int _step = widget.editStep ?? 0;
  final _name = TextEditingController(text: profileStore.name);
  late String _level = profileStore.data['level'] ?? 'Beginner';
  late int _goal = profileStore.data['daily_goal'] ?? 6;
  late String? _time = profileStore.data['reminder_time'];
  late final Set<String> _interests = {...List<String>.from(profileStore.data['interests'] ?? [])};
  late final Set<String> _types = {...List<String>.from(profileStore.data['entry_types'] ?? [])};

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _finish({bool skip = false}) => guard(context, () async {
        await profileStore.save({
          if (!skip) ...{
            'display_name': _name.text.trim(),
            'level': _level,
            'interests': _interests.toList(),
            'daily_goal': _goal,
            'reminder_time': _time,
            'entry_types': _types.toList(),
          },
          'onboarded': true,
        });
        if (widget.editStep != null && mounted) Navigator.pop(context);
      });

  Widget _chips(List<String> options, Set<String> chosen) => Wrap(spacing: 6, children: [
        for (final o in options)
          FilterChip(
            label: Text(o, style: sans(11)),
            selected: chosen.contains(o),
            showCheckmark: false,
            backgroundColor: LvColors.card,
            selectedColor: const Color(0xFFE5ECE1),
            shape: const StadiumBorder(side: BorderSide(color: LvColors.line)),
            onSelected: (on) => setState(() => on ? chosen.add(o) : chosen.remove(o)),
          ),
      ]);

  Widget _select<T>(String label, T value, List<T> items, ValueChanged<T> onPick) => InputDecorator(
        decoration: InputDecoration(labelText: label, border: const OutlineInputBorder()),
        child: DropdownButtonHideUnderline(
          child: DropdownButton<T>(
            value: value,
            isDense: true,
            isExpanded: true,
            items: [for (final i in items) DropdownMenuItem(value: i, child: Text('$i'))],
            onChanged: (v) => setState(() => onPick(v as T)),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final editing = widget.editStep != null;
    final first = _step == 0;
    return AuthPage(
      eyebrow: editing ? 'Your space' : 'Step ${_step + 1} of 2 · optional',
      title: first ? 'About you' : 'Your rhythm',
      subtitle: first ? 'You can change these later.' : 'Set a pace that feels gentle.',
      children: [
        if (first) ...[
          lvField('Display name', _name),
          _select('English level', _level, const ['Beginner', 'Intermediate', 'Advanced'], (v) => _level = v),
          Text('Interests', style: sans(11, weight: 700)),
          _chips(['Technology', 'Literature', 'Everyday conversation', 'Business', 'Travel'], _interests),
        ] else ...[
          _select('Daily word goal', _goal, const [3, 6, 10], (v) => _goal = v),
          LvButton(_time == null ? 'Choose a reminder time' : 'Reminder time: $_time', kind: LvButtonKind.soft, onPressed: () async {
            final t = await showTimePicker(context: context, initialTime: const TimeOfDay(hour: 19, minute: 0));
            if (t != null && mounted) setState(() => _time = '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}');
          }),
          if (_time != null) TextButton(onPressed: () => setState(() => _time = null), child: Text('Turn off daily reminder', style: sans(11, weight: 700, color: const Color(0xFF8B7180)))),
          Text('Preferred entry types', style: sans(11, weight: 700)),
          _chips(['Words', 'Idioms', 'Phrasal verbs', 'Phrases'], _types),
        ],
        LvButton(editing ? 'Save' : (first ? 'Continue' : 'Start collecting'), onPressed: () {
          if (!editing && first) {
            setState(() => _step = 1);
          } else {
            _finish();
          }
        }),
        LvButton(editing ? 'Cancel' : 'Skip for now', kind: LvButtonKind.outline, onPressed: () {
          if (editing) {
            Navigator.pop(context);
          } else if (first) {
            setState(() => _step = 1);
          } else {
            _finish(skip: true);
          }
        }),
      ],
    );
  }
}

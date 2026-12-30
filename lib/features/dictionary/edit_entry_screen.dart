import 'package:flutter/material.dart';
import '../../core/theme/theme.dart';
import '../../core/widgets/components.dart';
import '../../core/widgets/section.dart';
import '../../data/library_store.dart';
import '../auth/auth_screens.dart';

class EditEntryScreen extends StatefulWidget {
  const EditEntryScreen({super.key, required this.id, required this.onDone, required this.onDeleted});
  final String id;
  final VoidCallback onDone, onDeleted;

  @override
  State<EditEntryScreen> createState() => _EditEntryState();
}

class _EditEntryState extends State<EditEntryScreen> {
  late final _word = library.byId(widget.id)!;
  late final _fields = {
    'name': TextEditingController(text: _word.name),
    'meaning': TextEditingController(text: _word.meaning),
    'usage': TextEditingController(text: _word.usage),
    'example': TextEditingController(text: _word.example),
    'context': TextEditingController(text: _word.context),
  };
  late String _category = _word.category;
  late bool _favorite = _word.favorite;
  bool _busy = false;

  @override
  void dispose() {
    for (final c in _fields.values) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _run(Future<void> Function() action) async {
    if (_busy) return;
    setState(() => _busy = true);
    await guard(context, action);
    if (mounted) setState(() => _busy = false);
  }

  void _save() {
    if (_fields['name']!.text.trim().isEmpty) {
      soon(context, 'The entry needs a name');
      return;
    }
    _run(() async {
      await library.update(widget.id, {
        for (final e in _fields.entries) e.key: e.value.text.trim(),
        'category': _category,
        'favorite': _favorite,
      });
      if (mounted) widget.onDone();
    });
  }

  Future<void> _delete() async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(title: const Text('Delete this entry?'), actions: [
        TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Cancel')),
        TextButton(onPressed: () => Navigator.pop(c, true), child: const Text('Delete')),
      ]),
    );
    if (yes != true || !mounted) return;
    _run(() async {
      await library.remove(widget.id);
      if (mounted) widget.onDeleted();
    });
  }

  @override
  Widget build(BuildContext context) {
    const labels = {'name': 'Entry', 'meaning': 'Meaning', 'usage': 'When to use it', 'example': 'Example', 'context': 'Original context'};
    return ListView(padding: pagePadding, children: [
      const PageHeader(eyebrow: 'Make it yours', title: 'Edit entry', subtitle: 'Change any detail of this card.'),
      for (final e in _fields.entries)
        Padding(
          padding: const EdgeInsets.only(top: 12),
          child: TextField(
            controller: e.value,
            minLines: 1,
            maxLines: e.key == 'name' ? 1 : 4,
            style: sans(13),
            decoration: InputDecoration(labelText: labels[e.key], filled: true, fillColor: LvColors.card, border: const OutlineInputBorder()),
          ),
        ),
      const SizedBox(height: 12),
      DropdownButton<String>(
        value: _category,
        isExpanded: true,
        items: [for (final c in {...library.categories, _category}) DropdownMenuItem(value: c, child: Text(c, style: sans(13)))],
        onChanged: (v) => setState(() => _category = v!),
      ),
      CheckboxListTile(title: Text('Favourite', style: sans(12)), value: _favorite, onChanged: (v) => setState(() => _favorite = v!)),
      LvButton(_busy ? 'Saving…' : 'Save changes', onPressed: _busy ? null : _save),
      const SizedBox(height: 10),
      LvButton('Delete entry', kind: LvButtonKind.outline, onPressed: _busy ? null : _delete),
      const SizedBox(height: 10),
      LvButton('Cancel', kind: LvButtonKind.soft, onPressed: widget.onDone),
    ]);
  }
}

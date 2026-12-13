import 'package:flutter/material.dart';

import '../app_colors.dart';
import '../constants.dart';
import '../models/course.dart';
import '../widgets/app_background.dart';

/// Form screen that returns a [Course] with Navigator.pop(context, course).
/// Pass [course] to edit an existing course instead of adding a new one.
class AddCourseScreen extends StatefulWidget {
  final Course? course;

  const AddCourseScreen({super.key, this.course});

  @override
  State<AddCourseScreen> createState() => _AddCourseScreenState();
}

class _AddCourseScreenState extends State<AddCourseScreen> {
  final _formKey = GlobalKey<FormState>();
  late final Course? _editing = widget.course;
  late final _nameCtrl = TextEditingController(text: _editing?.name);
  late final _codeCtrl = TextEditingController(text: _editing?.code);
  late final _semesterCtrl = TextEditingController(
    text: '${_editing?.semesterTotal ?? 3 * kClassesPerCreditHour}',
  );
  late final _heldCtrl = TextEditingController(text: '${_editing?.held ?? 0}');
  late final _attendedCtrl = TextEditingController(
    text: '${_editing?.attended ?? 0}',
  );
  late int _credit = _editing?.creditHours ?? 3;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _codeCtrl.dispose();
    _semesterCtrl.dispose();
    _heldCtrl.dispose();
    _attendedCtrl.dispose();
    super.dispose();
  }

  // ---------- Validators ----------

  String? _validateName(String? v) {
    final s = v?.trim() ?? '';
    if (s.isEmpty) return 'Course name is required';
    if (s.length < 3) return 'Name must be at least 3 characters';
    return null;
  }

  String? _validateCode(String? v) {
    final s = v?.trim().toUpperCase() ?? '';
    if (s.isEmpty) return 'Course code is required';
    if (!RegExp(r'^[A-Z]{2,4}\d{3}$').hasMatch(s)) {
      return 'Use a format like CSC303';
    }
    return null;
  }

  String? _validateSemester(String? v) {
    final n = int.tryParse(v?.trim() ?? '');
    if (n == null) return 'Enter a whole number';
    if (n < 1 || n > 200) return 'Must be between 1 and 200';
    return null;
  }

  String? _validateHeld(String? v) {
    final n = int.tryParse(v?.trim() ?? '');
    if (n == null) return 'Enter a whole number';
    final total = int.tryParse(_semesterCtrl.text.trim()) ?? 0;
    if (n < 0 || n > total) return 'Must be between 0 and $total';
    return null;
  }

  String? _validateAttended(String? v) {
    final n = int.tryParse(v?.trim() ?? '');
    if (n == null) return 'Enter a whole number';
    final held = int.tryParse(_heldCtrl.text.trim()) ?? 0;
    if (n < 0 || n > held) return 'Must be between 0 and $held (classes held)';
    return null;
  }

  // ---------- Save ----------

  void _save() {
    if (!_formKey.currentState!.validate()) return;

    // When editing, copyWith keeps the same id so Firestore updates it.
    final base =
        _editing ??
        const Course(
          id: '',
          name: '',
          code: '',
          creditHours: 3,
          semesterTotal: 0,
          held: 0,
          attended: 0,
        );
    final course = base.copyWith(
      name: _nameCtrl.text.trim(),
      code: _codeCtrl.text.trim().toUpperCase(),
      creditHours: _credit,
      semesterTotal: int.parse(_semesterCtrl.text.trim()),
      held: int.parse(_heldCtrl.text.trim()),
      attended: int.parse(_attendedCtrl.text.trim()),
    );

    // Send the new object back to the screen that opened this one.
    Navigator.pop(context, course);
  }

  Widget _field(
    TextEditingController c,
    String label,
    String? Function(String?) validator, {
    bool number = false,
    String? helper,
    TextCapitalization caps = TextCapitalization.words,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: c,
        validator: validator,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        keyboardType: number ? TextInputType.number : TextInputType.text,
        textCapitalization: number ? TextCapitalization.none : caps,
        decoration: InputDecoration(
          labelText: label,
          helperText: helper,
          filled: true,
          fillColor: Theme.of(context).colorScheme.surface,
          border: const OutlineInputBorder(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_editing == null ? 'Add Course' : 'Edit Course'),
      ),
      body: AppBackground(
        light: true,
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _field(_nameCtrl, 'Course name', _validateName),
              _field(
                _codeCtrl,
                'Course code',
                _validateCode,
                helper: 'e.g. CSC303',
                caps: TextCapitalization.characters,
              ),
              const Text(
                'Credit hours',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              SegmentedButton<int>(
                segments: const [
                  ButtonSegment(value: 1, label: Text('1')),
                  ButtonSegment(value: 2, label: Text('2')),
                  ButtonSegment(value: 3, label: Text('3')),
                  ButtonSegment(value: 4, label: Text('4')),
                ],
                selected: {_credit},
                onSelectionChanged: (s) {
                  setState(() {
                    _credit = s.first;
                    _semesterCtrl.text = '${_credit * kClassesPerCreditHour}';
                  });
                },
              ),
              const SizedBox(height: 16),
              _field(
                _semesterCtrl,
                'Total classes in the semester',
                _validateSemester,
                number: true,
                helper:
                    'Auto-filled as credit hours x $kClassesPerCreditHour. Edit if different.',
              ),
              _field(
                _heldCtrl,
                'Classes held so far',
                _validateHeld,
                number: true,
              ),
              _field(
                _attendedCtrl,
                'Classes you attended so far',
                _validateAttended,
                number: true,
              ),
              const SizedBox(height: 8),
              SizedBox(
                height: 48,
                child: ElevatedButton(
                  onPressed: _save,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                  ),
                  child: Text(
                    _editing == null ? 'Save Course' : 'Save changes',
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

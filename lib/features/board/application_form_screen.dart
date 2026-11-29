import 'dart:async';

import 'package:finalproject/core/utils/formatters.dart';
import 'package:finalproject/core/utils/validators.dart';
import 'package:finalproject/models/enums.dart';
import 'package:finalproject/models/job_application.dart';
import 'package:finalproject/providers/auth_providers.dart';
import 'package:finalproject/providers/data_providers.dart';
import 'package:finalproject/services/data_exception.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ApplicationFormScreen extends ConsumerStatefulWidget {
  const ApplicationFormScreen({super.key, this.existing});

  final JobApplication? existing;

  @override
  ConsumerState<ApplicationFormScreen> createState() =>
      _ApplicationFormScreenState();
}

class _ApplicationFormScreenState extends ConsumerState<ApplicationFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _title;
  late final TextEditingController _company;
  late final TextEditingController _salaryMin;
  late final TextEditingController _salaryMax;
  late final TextEditingController _notes;
  late ApplicationStage _stage;
  late WorkMode _mode;
  late DateTime _appliedAt;
  DateTime? _nextDate;
  bool _saving = false;
  String? _error;

  bool get _isEditing => widget.existing != null;

  /// Puesto, empresa y modalidad quedan bloqueados si viene de la Comunidad.
  bool get _isImported => widget.existing?.isImported ?? false;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _title = TextEditingController(text: e?.title ?? '');
    _company = TextEditingController(text: e?.company ?? '');
    _salaryMin = TextEditingController(text: e?.salaryMin?.toString() ?? '');
    _salaryMax = TextEditingController(text: e?.salaryMax?.toString() ?? '');
    _notes = TextEditingController(text: e?.notes ?? '');
    _stage = e?.stage ?? ApplicationStage.applied;
    _mode = e?.mode ?? WorkMode.remote;
    _appliedAt = e?.appliedAt ?? DateTime.now();
    _nextDate = e?.nextDate;
  }

  @override
  void dispose() {
    _title.dispose();
    _company.dispose();
    _salaryMin.dispose();
    _salaryMax.dispose();
    _notes.dispose();
    super.dispose();
  }

  Future<DateTime?> _pickDate(DateTime initial) {
    return showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
  }

  Future<void> _save() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _saving = true;
      _error = null;
    });

    final existing = widget.existing;
    // En importadas se reenvían los valores originales, no los del formulario.
    final locked = _isImported ? existing : null;
    final app = JobApplication(
      id: existing?.id ?? '',
      title: locked?.title ?? _title.text,
      company: locked?.company ?? _company.text,
      stage: _stage,
      mode: locked?.mode ?? _mode,
      salaryMin: int.tryParse(_salaryMin.text.trim()),
      salaryMax: int.tryParse(_salaryMax.text.trim()),
      appliedAt: _appliedAt,
      nextDate: _nextDate,
      notes: _notes.text,
      sourceJobId: existing?.sourceJobId,
      createdAt: existing?.createdAt ?? DateTime.now(),
    );

    final uid = ref.read(authServiceProvider).currentUser!.uid;
    final service = ref.read(applicationsServiceProvider);

    try {
      final write =
          _isEditing ? service.update(uid, app) : service.add(uid, app);
      await write.timeout(offlineWriteTimeout);
      if (mounted) Navigator.of(context).pop();
    } on TimeoutException {
      if (!mounted) return;
      final messenger = ScaffoldMessenger.of(context);
      Navigator.of(context).pop();
      messenger.showSnackBar(
        const SnackBar(content: Text(offlineSavedMessage)),
      );
    } on DataException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Editar postulación' : 'Nueva postulación'),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              if (_error != null) ...[
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: colors.error.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(_error!, style: TextStyle(color: colors.error)),
                ),
                const SizedBox(height: 16),
              ],
              if (_isImported) ...[
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: colors.primary.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.lock_outline, size: 18, color: colors.primary),
                      const SizedBox(width: 10),
                      const Expanded(
                        child: Text(
                          'Importada de la Comunidad: puesto, empresa y '
                          'modalidad se conservan como en la oferta original.',
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
              ],
              TextFormField(
                key: const ValueKey('field-title'),
                controller: _title,
                enabled: !_saving && !_isImported,
                textInputAction: TextInputAction.next,
                textCapitalization: TextCapitalization.sentences,
                inputFormatters: [LengthLimitingTextInputFormatter(100)],
                decoration: InputDecoration(
                  labelText: 'Puesto',
                  prefixIcon: const Icon(Icons.work_outline),
                  suffixIcon:
                      _isImported ? const Icon(Icons.lock_outline) : null,
                ),
                validator: (v) =>
                    Validators.required(v, field: 'El puesto', max: 100),
              ),
              const SizedBox(height: 14),
              TextFormField(
                key: const ValueKey('field-company'),
                controller: _company,
                enabled: !_saving && !_isImported,
                textInputAction: TextInputAction.next,
                textCapitalization: TextCapitalization.words,
                inputFormatters: [LengthLimitingTextInputFormatter(100)],
                decoration: InputDecoration(
                  labelText: 'Empresa',
                  prefixIcon: const Icon(Icons.business_outlined),
                  suffixIcon:
                      _isImported ? const Icon(Icons.lock_outline) : null,
                ),
                validator: (v) =>
                    Validators.required(v, field: 'La empresa', max: 100),
              ),
              const SizedBox(height: 14),
              DropdownButtonFormField<ApplicationStage>(
                initialValue: _stage,
                decoration: const InputDecoration(
                  labelText: 'Etapa',
                  prefixIcon: Icon(Icons.flag_outlined),
                ),
                items: [
                  for (final s in ApplicationStage.values)
                    DropdownMenuItem(value: s, child: Text(s.label)),
                ],
                onChanged: _saving
                    ? null
                    : (s) => setState(() => _stage = s ?? _stage),
              ),
              const SizedBox(height: 14),
              Text('Modalidad', style: Theme.of(context).textTheme.bodySmall),
              const SizedBox(height: 8),
              SegmentedButton<WorkMode>(
                showSelectedIcon: false,
                segments: [
                  for (final m in WorkMode.values)
                    ButtonSegment(value: m, label: Text(m.label)),
                ],
                selected: {_mode},
                onSelectionChanged: (_saving || _isImported)
                    ? null
                    : (s) => setState(() => _mode = s.first),
              ),
              const SizedBox(height: 14),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _salaryMin,
                      enabled: !_saving,
                      keyboardType: TextInputType.number,
                      textInputAction: TextInputAction.next,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(8),
                      ],
                      decoration:
                          const InputDecoration(labelText: 'Salario mínimo'),
                      validator: Validators.optionalSalary,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _salaryMax,
                      enabled: !_saving,
                      keyboardType: TextInputType.number,
                      textInputAction: TextInputAction.next,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(8),
                      ],
                      decoration:
                          const InputDecoration(labelText: 'Salario máximo'),
                      validator: (v) =>
                          Validators.optionalSalary(v) ??
                          Validators.salaryRange(_salaryMin.text, v),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              _DateField(
                label: 'Fecha de postulación',
                value: _appliedAt,
                onTap: _saving
                    ? null
                    : () async {
                        final d = await _pickDate(_appliedAt);
                        if (d != null && mounted) {
                          setState(() => _appliedAt = d);
                        }
                      },
              ),
              const SizedBox(height: 14),
              _DateField(
                label: 'Próxima fecha clave (opcional)',
                value: _nextDate,
                onTap: _saving
                    ? null
                    : () async {
                        final d = await _pickDate(_nextDate ?? DateTime.now());
                        if (d != null && mounted) {
                          setState(() => _nextDate = d);
                        }
                      },
                onClear: _saving ? null : () => setState(() => _nextDate = null),
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _notes,
                enabled: !_saving,
                minLines: 3,
                maxLines: 6,
                maxLength: 1000,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Notas de preparación',
                  alignLabelWithHint: true,
                ),
                validator: (v) => Validators.optionalMax(
                  v,
                  field: 'Las notas',
                  max: 1000,
                ),
              ),
              const SizedBox(height: 20),
              FilledButton(
                onPressed: _saving ? null : _save,
                child: _saving
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(_isEditing ? 'Guardar cambios' : 'Crear postulación'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DateField extends StatelessWidget {
  const _DateField({
    required this.label,
    required this.value,
    required this.onTap,
    this.onClear,
  });

  final String label;
  final DateTime? value;
  final VoidCallback? onTap;
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: onTap,
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: const Icon(Icons.event_outlined),
          suffixIcon: (onClear != null && value != null)
              ? IconButton(
                  tooltip: 'Quitar fecha',
                  icon: const Icon(Icons.close),
                  onPressed: onClear,
                )
              : null,
        ),
        child: Text(value == null ? 'Sin fecha' : formatDate(value!)),
      ),
    );
  }
}
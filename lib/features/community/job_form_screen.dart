import 'dart:async';

import 'package:finalproject/core/utils/validators.dart';
import 'package:finalproject/models/enums.dart';
import 'package:finalproject/models/shared_job.dart';
import 'package:finalproject/providers/auth_providers.dart';
import 'package:finalproject/providers/data_providers.dart';
import 'package:finalproject/services/data_exception.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class JobFormScreen extends ConsumerStatefulWidget {
  const JobFormScreen({super.key});

  @override
  ConsumerState<JobFormScreen> createState() => _JobFormScreenState();
}

class _JobFormScreenState extends ConsumerState<JobFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _company = TextEditingController();
  final _location = TextEditingController();
  final _link = TextEditingController();
  final _description = TextEditingController();
  WorkMode _mode = WorkMode.remote;
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _title.dispose();
    _company.dispose();
    _location.dispose();
    _link.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _publish() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _saving = true;
      _error = null;
    });

    final uid = ref.read(authServiceProvider).currentUser!.uid;
    final job = SharedJob(
      id: '',
      title: _title.text,
      company: _company.text,
      mode: _mode,
      location: _location.text,
      link: _link.text,
      description: _description.text,
      authorId: uid,
      saveCount: 0,
      reportCount: 0,
      createdAt: DateTime.now(),
    );

    try {
      await ref
          .read(jobsServiceProvider)
          .create(job)
          .timeout(offlineWriteTimeout);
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
      appBar: AppBar(title: const Text('Publicar vacante')),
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
              TextFormField(
                controller: _title,
                enabled: !_saving,
                textInputAction: TextInputAction.next,
                textCapitalization: TextCapitalization.sentences,
                inputFormatters: [LengthLimitingTextInputFormatter(100)],
                decoration: const InputDecoration(
                  labelText: 'Puesto',
                  prefixIcon: Icon(Icons.work_outline),
                ),
                validator: (v) =>
                    Validators.required(v, field: 'El puesto', max: 100),
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _company,
                enabled: !_saving,
                textInputAction: TextInputAction.next,
                textCapitalization: TextCapitalization.words,
                inputFormatters: [LengthLimitingTextInputFormatter(100)],
                decoration: const InputDecoration(
                  labelText: 'Empresa',
                  prefixIcon: Icon(Icons.business_outlined),
                ),
                validator: (v) =>
                    Validators.required(v, field: 'La empresa', max: 100),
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
                onSelectionChanged: _saving
                    ? null
                    : (s) => setState(() => _mode = s.first),
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _location,
                enabled: !_saving,
                textInputAction: TextInputAction.next,
                textCapitalization: TextCapitalization.words,
                inputFormatters: [LengthLimitingTextInputFormatter(100)],
                decoration: const InputDecoration(
                  labelText: 'Ubicación (opcional)',
                  prefixIcon: Icon(Icons.place_outlined),
                ),
                validator: (v) => Validators.optionalMax(
                  v,
                  field: 'La ubicación',
                  max: 100,
                ),
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _link,
                enabled: !_saving,
                keyboardType: TextInputType.url,
                textInputAction: TextInputAction.next,
                autocorrect: false,
                inputFormatters: [LengthLimitingTextInputFormatter(500)],
                decoration: const InputDecoration(
                  labelText: 'Enlace a la oferta (opcional)',
                  hintText: 'https://...',
                  prefixIcon: Icon(Icons.link),
                ),
                validator: Validators.optionalHttpsUrl,
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _description,
                enabled: !_saving,
                minLines: 4,
                maxLines: 8,
                maxLength: 2000,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Descripción (opcional)',
                  alignLabelWithHint: true,
                ),
                validator: (v) => Validators.optionalMax(
                  v,
                  field: 'La descripción',
                  max: 2000,
                ),
              ),
              const SizedBox(height: 20),
              FilledButton(
                onPressed: _saving ? null : _publish,
                child: _saving
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Publicar'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
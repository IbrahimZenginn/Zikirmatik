import 'package:flutter/material.dart';

import '../data/zikirmatik_repository.dart';
import '../models/category.dart';

class NewDhikrSheet extends StatefulWidget {
  const NewDhikrSheet({
    super.key,
    required this.repository,
    required this.categories,
  });

  final ZikirmatikRepository repository;
  final List<ZikirCategory> categories;

  @override
  State<NewDhikrSheet> createState() => _NewDhikrSheetState();
}

class _NewDhikrSheetState extends State<NewDhikrSheet> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _target = TextEditingController(text: '33');
  final _arabic = TextEditingController();
  final _transliteration = TextEditingController();
  final _meaning = TextEditingController();
  int? _categoryId;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _categoryId = widget.categories.firstOrNull?.id;
  }

  @override
  void dispose() {
    _name.dispose();
    _target.dispose();
    _arabic.dispose();
    _transliteration.dispose();
    _meaning.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate() || _categoryId == null) return;
    setState(() => _saving = true);
    try {
      final created = await widget.repository.createDhikr(
        name: _name.text,
        targetCount: int.parse(_target.text),
        categoryId: _categoryId!,
        arabicText: _arabic.text,
        transliteration: _transliteration.text,
        meaning: _meaning.text,
      );
      if (mounted) Navigator.pop(context, created);
    } catch (_) {
      if (mounted) {
        setState(() => _saving = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Zikir eklenemedi. Tekrar dene.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Yeni zikir',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close),
                    tooltip: 'Kapat',
                  ),
                ],
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _name,
                autofocus: true,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(labelText: 'Zikir adı *'),
                validator: (value) => value == null || value.trim().isEmpty
                    ? 'Zikir adı gerekli'
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _target,
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(labelText: 'Hedef sayı *'),
                validator: (value) {
                  final count = int.tryParse(value ?? '');
                  return count == null || count <= 0
                      ? 'Sıfırdan büyük bir sayı gir'
                      : null;
                },
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<int>(
                value: _categoryId,
                decoration: const InputDecoration(labelText: 'Kategori *'),
                items: widget.categories
                    .map(
                      (category) => DropdownMenuItem(
                        value: category.id,
                        child: Text(category.name),
                      ),
                    )
                    .toList(),
                onChanged: (value) => setState(() => _categoryId = value),
                validator: (value) => value == null ? 'Kategori seç' : null,
              ),
              const SizedBox(height: 20),
              Text(
                'İsteğe bağlı bilgiler',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _arabic,
                textDirection: TextDirection.rtl,
                decoration: const InputDecoration(labelText: 'Arapça metin'),
                maxLines: 2,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _transliteration,
                decoration: const InputDecoration(labelText: 'Okunuş'),
                maxLines: 2,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _meaning,
                decoration: const InputDecoration(labelText: 'Meal / anlam'),
                maxLines: 3,
              ),
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: _saving ? null : _save,
                icon: _saving
                    ? const SizedBox.square(
                        dimension: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.check),
                label: Text(_saving ? 'Kaydediliyor' : 'Zikri ekle'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

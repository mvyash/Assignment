import 'package:flutter/material.dart';
import '../models/field_models.dart';
import 'form_filler.dart'; // To show the live preview

// --- WIDGET 2: FORM BUILDER (Admin Edit Interface) ---

class FormBuilder extends StatefulWidget {
  final Map<String, dynamic> form;
  final Function(Map<String, dynamic>) onSave;
  final VoidCallback onCancel;

  const FormBuilder({
    super.key,
    required this.form,
    required this.onSave,
    required this.onCancel,
  });

  @override
  State<FormBuilder> createState() => _FormBuilderState();
}

class _FormBuilderState extends State<FormBuilder> {
  late Map<String, dynamic> _currentForm;
  late TextEditingController _titleController;
  late TextEditingController _descController;

  @override
  void initState() {
    super.initState();
    // Use a mutable copy of the form for the builder state
    _currentForm = Map<String, dynamic>.from(widget.form);
    _currentForm['fields'] = List.from(widget.form['fields']);
    _currentForm['style'] = Map<String, dynamic>.from(widget.form['style']);

    _titleController = TextEditingController(
      text: _currentForm['title'] as String,
    );
    _descController = TextEditingController(
      text: _currentForm['description'] as String,
    );
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    super.dispose();
  }

  void _addField(FieldType type) {
    final newField = {
      'id': 'q-${DateTime.now().millisecondsSinceEpoch}',
      'type': type,
      'label': 'New ${type.toString().split('.').last} Field',
      'required': false,
    };
    if (type == FieldType.dropdown ||
        type == FieldType.radio ||
        type == FieldType.checkbox) {
      newField['options'] = ['Option 1', 'Option 2', 'Option 3'];
    }

    setState(() {
      (_currentForm['fields'] as List).add(newField);
    });
  }

  void _updateField(int index, Map<String, dynamic> newField) {
    setState(() {
      (_currentForm['fields'] as List)[index] = newField;
    });
  }

  void _deleteField(int index) {
    setState(() {
      (_currentForm['fields'] as List).removeAt(index);
    });
  }

  void _updateStyle(Color newColor) {
    setState(() {
      _currentForm['style']['primaryColor'] = newColor.value;
    });
  }

  void _saveChanges() {
    _currentForm['title'] = _titleController.text.trim().isEmpty
        ? 'Untitled Form'
        : _titleController.text;
    _currentForm['description'] = _descController.text;
    widget.onSave(_currentForm);
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // --- Builder Panel (Left) ---
        Expanded(
          flex: 3,
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(color: Colors.grey.withOpacity(0.1), blurRadius: 10),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Form Settings',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 15),
                TextField(
                  controller: _titleController,
                  decoration: const InputDecoration(labelText: 'Form Title'),
                  onChanged: (val) => setState(() {}),
                ),
                const SizedBox(height: 15),
                TextField(
                  controller: _descController,
                  decoration: const InputDecoration(
                    labelText: 'Form Description',
                  ),
                  maxLines: 3,
                  onChanged: (val) => setState(() {}),
                ),
                const SizedBox(height: 20),
                const Text(
                  'Add Field',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: FieldType.values.map((type) {
                    return ElevatedButton.icon(
                      onPressed: () => _addField(type),
                      icon: _getIconForType(type),
                      label: Text(
                        type.toString().split('.').last.toUpperCase(),
                      ),
                    );
                  }).toList(),
                ),
                const Divider(height: 40),
                const Text(
                  'Field List',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                Expanded(
                  child: ListView.builder(
                    itemCount: (_currentForm['fields'] as List).length,
                    itemBuilder: (context, index) {
                      final field =
                          (_currentForm['fields'] as List)[index]
                              as Map<String, dynamic>;
                      return FieldConfigCard(
                        field: field,
                        index: index,
                        onUpdate: (newField) => _updateField(index, newField),
                        onDelete: () => _deleteField(index),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: widget.onCancel,
                      child: const Text(
                        'Cancel',
                        style: TextStyle(color: Colors.red),
                      ),
                    ),
                    const SizedBox(width: 10),
                    ElevatedButton(
                      onPressed: _saveChanges,
                      child: const Text('Save Form'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 20),
        // --- Preview Panel (Right) ---
        Expanded(
          flex: 2,
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.grey.shade100,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: Theme.of(context).primaryColor,
                width: 2,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Live Preview (User View)',
                  style: TextStyle(fontSize: 16, color: Colors.blueGrey),
                ),
                const Divider(),
                Expanded(
                  child: SingleChildScrollView(
                    child: FormFillerWidget(
                      form: _currentForm,
                      isBuilderPreview: true,
                    ),
                  ),
                ),
                const Divider(),
                _buildStyleEditor(),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStyleEditor() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Customization',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            const Text('Primary Color:'),
            const SizedBox(width: 10),
            ...[Colors.blue, Colors.green, Colors.purple, Colors.orange].map((
              color,
            ) {
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4.0),
                child: GestureDetector(
                  onTap: () => _updateStyle(color),
                  child: Container(
                    width: 30,
                    height: 30,
                    decoration: BoxDecoration(
                      color: color,
                      shape: BoxShape.circle,
                      border:
                          _currentForm['style']['primaryColor'] == color.value
                          ? Border.all(color: Colors.black, width: 2)
                          : null,
                    ),
                  ),
                ),
              );
            }),
          ],
        ),
      ],
    );
  }

  Icon _getIconForType(FieldType type) {
    switch (type) {
      case FieldType.text:
        return const Icon(Icons.text_fields);
      case FieldType.dropdown:
        return const Icon(Icons.arrow_drop_down_circle);
      case FieldType.checkbox:
        return const Icon(Icons.check_box);
      case FieldType.radio:
        return const Icon(Icons.radio_button_checked);
    }
  }
}

class FieldConfigCard extends StatefulWidget {
  final Map<String, dynamic> field;
  final int index;
  final Function(Map<String, dynamic>) onUpdate;
  final VoidCallback onDelete;

  const FieldConfigCard({
    super.key,
    required this.field,
    required this.index,
    required this.onUpdate,
    required this.onDelete,
  });

  @override
  State<FieldConfigCard> createState() => _FieldConfigCardState();
}

class _FieldConfigCardState extends State<FieldConfigCard> {
  late Map<String, dynamic> _field;
  late TextEditingController _labelController;
  late TextEditingController _optionsController;

  @override
  void initState() {
    super.initState();
    _field = Map<String, dynamic>.from(widget.field);
    _labelController = TextEditingController(text: _field['label'] as String);

    if (_field['options'] != null) {
      _optionsController = TextEditingController(
        text: (_field['options'] as List).join('\n'),
      );
    } else {
      _optionsController = TextEditingController();
    }
  }

  void _onLabelChange(String value) {
    _field['label'] = value;
    widget.onUpdate(_field);
  }

  void _onRequiredToggle(bool? value) {
    if (value != null) {
      setState(() {
        _field['required'] = value;
        widget.onUpdate(_field);
      });
    }
  }

  void _onOptionsChange(String value) {
    final options = value
        .split('\n')
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();
    _field['options'] = options;
    widget.onUpdate(_field);
  }

  @override
  Widget build(BuildContext context) {
    final isMultiOption =
        _field['type'] == FieldType.dropdown ||
        _field['type'] == FieldType.radio ||
        _field['type'] == FieldType.checkbox;

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      color: Colors.blue.shade50,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Field ${widget.index + 1}: ${_field['type'].toString().split('.').last.toUpperCase()}',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                IconButton(
                  icon: const Icon(Icons.close, color: Colors.red),
                  onPressed: widget.onDelete,
                ),
              ],
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _labelController,
              decoration: const InputDecoration(
                labelText: 'Field Label (Question)',
                isDense: true,
              ),
              onChanged: _onLabelChange,
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Checkbox(
                  value: _field['required'] as bool,
                  onChanged: _onRequiredToggle,
                ),
                const Text('Required Field'),
              ],
            ),
            if (isMultiOption) ...[
              const SizedBox(height: 10),
              TextField(
                controller: _optionsController,
                decoration: const InputDecoration(
                  labelText: 'Options (one per line)',
                  alignLabelWithHint: true,
                ),
                maxLines: 4,
                onChanged: _onOptionsChange,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import '../models/field_models.dart';

// --- WIDGET 3: FORM FILLER (User Interaction View) ---

class FormFiller extends StatelessWidget {
  final Map<String, dynamic> form;
  final VoidCallback onBack;
  final Function(Map<String, dynamic>) onSubmit;

  const FormFiller({
    super.key,
    required this.form,
    required this.onBack,
    required this.onSubmit,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: SingleChildScrollView(
            child: FormFillerWidget(
              form: form,
              isBuilderPreview: false,
              onSubmit: onSubmit,
            ),
          ),
        ),
      ],
    );
  }
}

class FormFillerWidget extends StatefulWidget {
  final Map<String, dynamic> form;
  final bool isBuilderPreview;
  final Function(Map<String, dynamic>)? onSubmit;

  const FormFillerWidget({
    super.key,
    required this.form,
    required this.isBuilderPreview,
    this.onSubmit,
  });

  @override
  State<FormFillerWidget> createState() => _FormFillerWidgetState();
}

class _FormFillerWidgetState extends State<FormFillerWidget> {
  final Map<String, dynamic> _responses = {};
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    // Initialize responses for fields that need multi-value support (checkbox)
    for (var field in widget.form['fields'] as List) {
      if (field['type'] == FieldType.checkbox) {
        _responses[field['id']] = <String>{};
      }
    }
  }

  void _handleSubmit() {
    if (widget.isBuilderPreview) return; // Cannot submit from preview

    // Custom validation for Radio and Checkbox groups outside of TextFormField validation
    bool isValid = _formKey.currentState!.validate();

    for (var field in widget.form['fields'] as List) {
      final id = field['id'];
      final isRequired = field['required'] as bool;
      final type = field['type'] as FieldType;

      if (isRequired) {
        if (type == FieldType.radio && _responses[id] == null) {
          isValid = false;
        } else if (type == FieldType.checkbox &&
            (_responses[id] as Set<String>).isEmpty) {
          isValid = false;
        }
      }
    }

    if (isValid) {
      widget.onSubmit!(_responses);
    } else {
      // Force a rebuild to show error messages for radio/checkbox groups
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final int primaryColorValue = widget.form['style']['primaryColor'] as int;
    final primaryColor = Color(primaryColorValue);

    return Container(
      width: 600,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: widget.isBuilderPreview
            ? null
            : const [BoxShadow(color: Colors.black26, blurRadius: 15)],
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.form['title'] as String,
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: primaryColor,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              widget.form['description'] as String,
              style: const TextStyle(fontSize: 16, color: Colors.grey),
            ),
            const Divider(height: 30),
            ...(widget.form['fields'] as List).map((field) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 20.0),
                child: _buildField(field, primaryColor),
              );
            }),
            if (!widget.isBuilderPreview)
              Center(
                child: ElevatedButton(
                  onPressed: _handleSubmit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryColor,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 40,
                      vertical: 15,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'Submit Form',
                    style: TextStyle(fontSize: 16),
                  ),
                ),
              ),
            if (widget.isBuilderPreview)
              Center(
                child: Padding(
                  padding: const EdgeInsets.only(top: 20),
                  child: Text(
                    'Submitting is disabled in preview mode.',
                    style: TextStyle(color: primaryColor),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildField(Map<String, dynamic> field, Color primaryColor) {
    final FieldType type = field['type'] as FieldType;
    final String label = field['label'] as String;
    final String id = field['id'] as String;
    final bool isRequired = field['required'] as bool;
    final List<String> options =
        (field['options'] as List?)?.cast<String>() ?? [];

    Widget fieldWidget;
    switch (type) {
      case FieldType.text:
        fieldWidget = TextFormField(
          decoration: const InputDecoration(hintText: 'Enter your answer'),
          enabled: !widget.isBuilderPreview,
          validator: (value) {
            if (isRequired && (value == null || value.isEmpty)) {
              return 'This field is required';
            }
            return null;
          },
          onChanged: (value) {
            if (!widget.isBuilderPreview) _responses[id] = value;
          },
        );
        break;

      case FieldType.dropdown:
        fieldWidget = DropdownButtonFormField<String>(
          decoration: const InputDecoration(hintText: 'Select an option'),
          items: options
              .map(
                (option) =>
                    DropdownMenuItem(value: option, child: Text(option)),
              )
              .toList(),
          onChanged: widget.isBuilderPreview
              ? null
              : (String? value) {
                  setState(() {
                    _responses[id] = value;
                  });
                },
          validator: (value) {
            if (isRequired && (value == null || value.isEmpty)) {
              return 'This field is required';
            }
            return null;
          },
        );
        break;

      case FieldType.radio:
        // Use a stateful widget or manage the error state manually for group validation visibility
        fieldWidget = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: options.map((option) {
            return RadioListTile<String>(
              title: Text(option),
              value: option,
              groupValue: _responses[id],
              activeColor: primaryColor,
              onChanged: widget.isBuilderPreview
                  ? null
                  : (String? value) {
                      setState(() {
                        _responses[id] = value;
                      });
                    },
            );
          }).toList(),
        );

        // Custom error message display for Radio group
        if (isRequired &&
            !widget.isBuilderPreview &&
            (_responses[id] == null) &&
            _formKey.currentState?.validate() == false) {
          fieldWidget = Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              fieldWidget,
              Padding(
                padding: const EdgeInsets.only(left: 15.0, top: 4.0),
                child: Text(
                  'This field is required',
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.error,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          );
        }
        break;

      case FieldType.checkbox:
        fieldWidget = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: options.map((option) {
            return CheckboxListTile(
              title: Text(option),
              value: (_responses[id] as Set<String>).contains(option),
              activeColor: primaryColor,
              onChanged: widget.isBuilderPreview
                  ? null
                  : (bool? value) {
                      setState(() {
                        if (value == true) {
                          (_responses[id] as Set<String>).add(option);
                        } else {
                          (_responses[id] as Set<String>).remove(option);
                        }
                      });
                    },
            );
          }).toList(),
        );

        // Custom error message display for Checkbox group
        if (isRequired &&
            !widget.isBuilderPreview &&
            (_responses[id] as Set<String>).isEmpty &&
            _formKey.currentState?.validate() == false) {
          fieldWidget = Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              fieldWidget,
              Padding(
                padding: const EdgeInsets.only(left: 15.0, top: 4.0),
                child: Text(
                  'Select at least one option',
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.error,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          );
        }
        break;
    }

    // Wrap the field with its label and required indicator
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Text(
                label,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            if (isRequired)
              Text(
                ' *',
                style: TextStyle(
                  color: primaryColor,
                  fontWeight: FontWeight.bold,
                ),
              ),
          ],
        ),
        const SizedBox(height: 10),
        fieldWidget,
      ],
    );
  }
}

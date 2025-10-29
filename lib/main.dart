import 'package:flutter/material.dart';
import 'models/field_models.dart';
import 'screens/form_manager.dart';
import 'screens/form_builder.dart';
import 'screens/form_filler.dart';

// --- MAIN APPLICATION SETUP ---

void main() {
  runApp(const DynamicFormApp());
}

// --- THE CORE APPLICATION WIDGET ---

class DynamicFormApp extends StatefulWidget {
  const DynamicFormApp({super.key});

  @override
  State<DynamicFormApp> createState() => _DynamicFormAppState();
}

class _DynamicFormAppState extends State<DynamicFormApp> {
  AppMode _currentMode = AppMode.manager;
  Map<String, dynamic>? _editingForm; // The form currently being built/filled

  // Simulated database for forms. Key: formId, Value: form object.
  final Map<String, Map<String, dynamic>> _forms = {
    'form-1': {
      'id': 'form-1',
      'title': 'Customer Feedback Survey',
      'description': 'Help us improve our service.',
      'fields': [
        {
          'id': 'q1',
          'type': FieldType.text,
          'label': 'Your Name',
          'required': true,
        },
        {
          'id': 'q2',
          'type': FieldType.radio,
          'label': 'How satisfied are you with our product?',
          'required': true,
          'options': ['Very Satisfied', 'Satisfied', 'Neutral', 'Unsatisfied'],
        },
        {
          'id': 'q3',
          'type': FieldType.checkbox,
          'label': 'What services did you use? (Select all that apply)',
          'required': false,
          'options': ['Consulting', 'Support', 'Training'],
        },
      ],
      'style': {'primaryColor': 0xFF007BFF, 'fontFamily': 'Roboto'},
    },
  };

  void _navigateToBuilder(Map<String, dynamic>? form) {
    setState(() {
      if (form == null) {
        // New Form
        _editingForm = {
          'id': DateTime.now().millisecondsSinceEpoch.toString(),
          'title': 'New Dynamic Form',
          'description': 'A form description.',
          'fields': [],
          'style': {'primaryColor': 0xFF1976D2, 'fontFamily': 'Roboto'},
        };
      } else {
        // Deep copy for editing to avoid modifying the original list until saved
        _editingForm = Map<String, dynamic>.from(form);
        _editingForm!['fields'] = List.from(form['fields']);
        _editingForm!['style'] = Map<String, dynamic>.from(form['style']);
      }
      _currentMode = AppMode.builder;
    });
  }

  void _navigateToFiller(Map<String, dynamic> form) {
    setState(() {
      _editingForm = form;
      _currentMode = AppMode.filler;
    });
  }

  void _navigateToManager() {
    setState(() {
      _editingForm = null;
      _currentMode = AppMode.manager;
    });
  }

  void _saveForm(Map<String, dynamic> form) {
    setState(() {
      _forms[form['id'] as String] = form;
      _navigateToManager();
    });
    _showSnackbar('Form "${form['title']}" saved successfully!', Colors.green);
  }

  void _deleteForm(String formId, String title) {
    setState(() {
      _forms.remove(formId);
      _navigateToManager();
    });
    _showSnackbar('Form "$title" deleted.', Colors.red);
  }

  void _duplicateForm(Map<String, dynamic> form) {
    final newId = DateTime.now().millisecondsSinceEpoch.toString();
    final newForm = Map<String, dynamic>.from(form);
    newForm['id'] = newId;
    newForm['title'] = '${form['title']} (Copy)';
    newForm['fields'] = List.from(form['fields']);
    newForm['style'] = Map<String, dynamic>.from(form['style']);

    setState(() {
      _forms[newId] = newForm;
      _navigateToManager();
    });
    _showSnackbar('Form duplicated as "${newForm['title']}"', Colors.blue);
  }

  void _showSnackbar(String message, Color color) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: color,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    Widget currentScreen;
    String title;

    switch (_currentMode) {
      case AppMode.manager:
        currentScreen = FormManager(
          forms: _forms.values.toList(),
          onCreateNew: () => _navigateToBuilder(null),
          onEdit: _navigateToBuilder,
          onDelete: _deleteForm,
          onDuplicate: _duplicateForm,
          onPreview: _navigateToFiller,
        );
        title = 'Form Manager Dashboard';
        break;
      case AppMode.builder:
        currentScreen = FormBuilder(
          form: _editingForm!,
          onSave: _saveForm,
          onCancel: _navigateToManager,
        );
        title = _editingForm!['title'] as String;
        break;
      case AppMode.filler:
        currentScreen = FormFiller(
          form: _editingForm!,
          onBack: _navigateToManager,
          onSubmit: (responses) {
            _showSnackbar(
              'Form submitted! Responses: $responses',
              Colors.green.shade800,
            );
            _navigateToManager();
          },
        );
        title = 'Fill Form: ${_editingForm!['title']}';
        break;
    }

    return MaterialApp(
      title: 'No-Code Dynamic Form Builder',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.blue,
        fontFamily: 'Inter',
        useMaterial3: true,
        inputDecorationTheme: InputDecorationTheme(
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 12,
          ),
        ),
        /*cardTheme: CardTheme(
          elevation: 4,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),*/
      ),
      home: Scaffold(
        appBar: AppBar(
          title: Text(
            title,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          backgroundColor: Theme.of(context).primaryColor,
          foregroundColor: Colors.white,
          leading: _currentMode != AppMode.manager
              ? IconButton(
                  icon: const Icon(Icons.arrow_back),
                  onPressed: _navigateToManager,
                )
              : null,
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1200),
              child: currentScreen,
            ),
          ),
        ),
      ),
    );
  }
}

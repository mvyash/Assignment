import 'package:flutter/material.dart';

// --- WIDGET 1: FORM MANAGER (Admin Dashboard) ---

class FormManager extends StatelessWidget {
  final List<Map<String, dynamic>> forms;
  final VoidCallback onCreateNew;
  final Function(Map<String, dynamic>) onEdit;
  final Function(String, String) onDelete;
  final Function(Map<String, dynamic>) onDuplicate;
  final Function(Map<String, dynamic>) onPreview;

  const FormManager({
    super.key,
    required this.forms,
    required this.onCreateNew,
    required this.onEdit,
    required this.onDelete,
    required this.onDuplicate,
    required this.onPreview,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Your Forms',
              style: TextStyle(fontSize: 28, fontWeight: FontWeight.w600),
            ),
            ElevatedButton.icon(
              onPressed: onCreateNew,
              icon: const Icon(Icons.add_circle),
              label: const Text('Create New Form'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 15,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ],
        ),
        const Divider(height: 30),
        if (forms.isEmpty)
          const Expanded(
            child: Center(
              child: Text(
                'No forms created yet. Click "Create New Form" to begin!',
                style: TextStyle(fontSize: 18, color: Colors.grey),
              ),
            ),
          )
        else
          Expanded(
            child: GridView.builder(
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 400,
                childAspectRatio: 3 / 2,
                crossAxisSpacing: 20,
                mainAxisSpacing: 20,
              ),
              itemCount: forms.length,
              itemBuilder: (context, index) {
                final form = forms[index];
                return FormCard(
                  form: form,
                  onEdit: onEdit,
                  onDelete: onDelete,
                  onDuplicate: onDuplicate,
                  onPreview: onPreview,
                );
              },
            ),
          ),
      ],
    );
  }
}

class FormCard extends StatelessWidget {
  final Map<String, dynamic> form;
  final Function(Map<String, dynamic>) onEdit;
  final Function(String, String) onDelete;
  final Function(Map<String, dynamic>) onDuplicate;
  final Function(Map<String, dynamic>) onPreview;

  const FormCard({
    super.key,
    required this.form,
    required this.onEdit,
    required this.onDelete,
    required this.onDuplicate,
    required this.onPreview,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              form['title'] as String,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 8),
            Text(
              form['description'] as String,
              style: const TextStyle(fontSize: 14, color: Colors.grey),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const Spacer(),
            Text(
              'Fields: ${(form['fields'] as List).length}',
              style: const TextStyle(fontSize: 14),
            ),
            const Divider(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                _buildActionButton(
                  context,
                  icon: Icons.visibility,
                  label: 'Preview',
                  color: Colors.blue.shade700,
                  onTap: () => onPreview(form),
                ),
                const SizedBox(width: 8),
                _buildActionButton(
                  context,
                  icon: Icons.edit,
                  label: 'Edit',
                  color: Colors.amber.shade700,
                  onTap: () => onEdit(form),
                ),
                PopupMenuButton<String>(
                  onSelected: (value) {
                    if (value == 'duplicate') {
                      onDuplicate(form);
                    } else if (value == 'delete') {
                      onDelete(form['id'] as String, form['title'] as String);
                    }
                  },
                  itemBuilder: (context) => [
                    const PopupMenuItem(
                      value: 'duplicate',
                      child: Row(
                        children: [
                          Icon(Icons.copy, size: 20),
                          SizedBox(width: 10),
                          Text('Duplicate'),
                        ],
                      ),
                    ),
                    const PopupMenuItem(
                      value: 'delete',
                      child: Row(
                        children: [
                          Icon(Icons.delete, color: Colors.red, size: 20),
                          SizedBox(width: 10),
                          Text('Delete', style: TextStyle(color: Colors.red)),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButton(
    BuildContext context, {
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Tooltip(
      message: label,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Icon(icon, color: color),
        ),
      ),
    );
  }
}

import 'package:material_ui/material_ui.dart';

import '../models/project.dart';

class AddProjectDialog extends StatefulWidget {
  final Function(Project) onAdd;

  AddProjectDialog({required this.onAdd});

  @override
  _AddProjectDialogState createState() => _AddProjectDialogState();
}

class _AddProjectDialogState extends State<AddProjectDialog> {
  final TextEditingController _controller = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Add Project'),
      content: TextFormField(
        controller: _controller,
        decoration: InputDecoration(labelText: 'Project Name'),
        validator: (value) {
          if (value == null || value.isEmpty) {
            return 'Please enter name Project';
          }
          return null;
        },
      ),
      actions: [
        TextButton(
          child: Text('Cancel'),
          onPressed: () => Navigator.of(context).pop(),
        ),
        TextButton(
          child: Text('Add'),
          onPressed: () {
            var newCategory = Project(
              id: DateTime.now().toString(),
              name: _controller.text,
            );

            widget.onAdd(newCategory);

            Navigator.of(context).pop();
          },
        ),
      ],
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
}

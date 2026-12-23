import 'package:provider/provider.dart';

import 'package:material_ui/material_ui.dart';

import '../models/task.dart';
import '../providers/time_entry_provider.dart';

class AddTaskDialog extends StatefulWidget {
  final Function(Task) onAdd;

  const AddTaskDialog({super.key, required this.onAdd});

  @override
  _AddTaskDialogState createState() => _AddTaskDialogState();
}

class _AddTaskDialogState extends State<AddTaskDialog> {
  final TextEditingController _controller = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Add Task'),
      content: Form(
        key: _formKey,
        child: TextFormField(
          controller: _controller,
          decoration: InputDecoration(labelText: 'Task Name'),
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return 'Please enter name Task';
            }
            return null;
          },
          onChanged: (value) => _formKey.currentState?.validate(),
        ),
      ),
      actions: [
        TextButton(
          child: Text('Cancel'),
          onPressed: () => Navigator.of(context).pop(),
        ),
        TextButton(
          child: Text('Add'),
          onPressed: () {
            if (!_formKey.currentState!.validate()) {
              return;
            }

            var newTag = Task(
              id: DateTime.now().toString(),
              name: _controller.text,
            );
            widget.onAdd(newTag);
            // Update the provider and UI
            Provider.of<TimeEntryProvider>(
              context,
              listen: false,
            ).addTask(newTag);
            // Clear the input field for next input
            _controller.clear();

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

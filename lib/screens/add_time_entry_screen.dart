import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:time_tracker/widgets/add_projects_dialog.dart';
import 'package:time_tracker/widgets/add_task_dialog.dart';

import '../models/time_entry.dart';
import '../providers/time_entry_provider.dart';

class AddExpenseScreen extends StatefulWidget {
  final TimeEntry? initialExpense;

  const AddExpenseScreen({Key? key, this.initialExpense}) : super(key: key);

  @override
  _AddExpenseScreenState createState() => _AddExpenseScreenState();
}

class _AddExpenseScreenState extends State<AddExpenseScreen> {
  final _formKey = GlobalKey<FormState>();
  String? projectId;
  String? taskId;
  double totalTime = 0.0;
  DateTime date = DateTime.now();
  String notes = '';

  @override
  void initState() {
    super.initState();

    if (widget.initialExpense != null) {
      final expense = widget.initialExpense!;

      projectId = expense.projectId;
      taskId = expense.taskId;
      totalTime = expense.totalTime;
      date = expense.date;
      notes = expense.notes;
    }
  }

  @override
  Widget build(BuildContext context) {
    final expenseProvider = Provider.of<TimeEntryProvider>(context);
    final projectIdItem =
        expenseProvider.projects.any((project) => project.name == projectId)
        ? projectId
        : null;

    final taksItem = expenseProvider.taks.any((task) => task.name == taskId)
        ? taskId
        : null;
    return SafeArea(
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            widget.initialExpense == null
                ? 'Add Time Entry'
                : 'Edit Time Entry',
          ),
          backgroundColor: Colors.deepPurple[400],
        ),
        body: SingleChildScrollView(
          padding: EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                DropdownButtonFormField<String>(
                  initialValue: projectIdItem,
                  validator: (value) {
                    if (value == null || value.isEmpty || value == "New") {
                      return 'Please enter total time';
                    }

                    return null;
                  },
                  onChanged: (String? newValue) {
                    if (newValue == "New") {
                      showDialog(
                        context: context,
                        builder: (context) => AddProjectDialog(
                          onAdd: (newProject) {
                            Provider.of<TimeEntryProvider>(
                              context,
                              listen: false,
                            ).addProject(newProject);
                            setState(() {
                              projectId = newProject.name;
                            });
                          },
                        ),
                      );
                      return;
                    }

                    setState(() {
                      projectId = newValue;
                    });

                    _formKey.currentState?.validate();
                  },
                  decoration: InputDecoration(labelText: 'Project'),
                  items:
                      expenseProvider.projects.map<DropdownMenuItem<String>>((
                        expense,
                      ) {
                        return DropdownMenuItem<String>(
                          value: expense.name,
                          child: Text(expense.name),
                        );
                      }).toList()..add(
                        DropdownMenuItem(
                          value: "New",
                          child: Text("Add New Project"),
                        ),
                      ),
                ),
                DropdownButtonFormField<String>(
                  initialValue: taksItem,
                  validator: (value) {
                    if (value == null || value.isEmpty || value == "New") {
                      return 'Please enter a valid task';
                    }

                    return null;
                  },
                  onChanged: (String? newValue) {
                    if (newValue == "New") {
                      showDialog(
                        context: context,
                        builder: (context) => AddTaskDialog(
                          onAdd: (newTag) {
                            Provider.of<TimeEntryProvider>(
                              context,
                              listen: false,
                            ).addTask(newTag);
                            setState(() {
                              taskId = newTag.name;
                            });
                          },
                        ),
                      );
                      return;
                    }

                    setState(() {
                      taskId = newValue;
                    });

                    _formKey.currentState?.validate();
                  },
                  decoration: InputDecoration(labelText: 'Task'),
                  items:
                      expenseProvider.taks.map<DropdownMenuItem<String>>((
                        expense,
                      ) {
                        return DropdownMenuItem<String>(
                          value: expense.name,
                          child: Text(expense.name),
                        );
                      }).toList()..add(
                        DropdownMenuItem(
                          value: "New",
                          child: Text("Add New Task"),
                        ),
                      ),
                ),
                buildDateField(date),
                TextFormField(
                  initialValue: widget.initialExpense?.totalTime.toString(),
                  decoration: InputDecoration(labelText: 'Total Time (hours)'),
                  keyboardType: TextInputType.numberWithOptions(decimal: true),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter total time';
                    }

                    final number = double.tryParse(value.replaceAll(',', '.'));

                    if (number == null || number <= 0) {
                      return 'Please enter a valid time';
                    }

                    return null;
                  },
                  onSaved: (value) {
                    totalTime = double.parse(value!.replaceAll(',', '.'));
                  },
                ),
                TextFormField(
                  initialValue: widget.initialExpense?.notes ?? '',
                  decoration: InputDecoration(labelText: 'Notes'),
                  validator: (value) {
                    if (value == null || value.isEmpty || value == "New") {
                      return 'Please enter some notes';
                    }
                    return null;
                  },
                  onSaved: (value) => notes = value!,
                ),
                const SizedBox(height: 25),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.deepPurple,
                    foregroundColor: Colors.white,
                    minimumSize: Size(double.infinity, 50),
                  ),
                  onPressed: _saveExpense,
                  child: Text('Save Time Entry'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
  // Helper methods for building the form elements go here (omitted for brevity)

  void _saveExpense() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (projectId == null || taskId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a project and task')),
      );
      return;
    }

    _formKey.currentState!.save();

    final newEntry = TimeEntry(
      id:
          widget.initialExpense?.id ??
          DateTime.now().microsecondsSinceEpoch.toString(),
      projectId: projectId!,
      taskId: taskId!,
      totalTime: totalTime,
      date: date,
      notes: notes,
    );

    final provider = Provider.of<TimeEntryProvider>(context, listen: false);

    provider.addOrUpdateTimeEntrie(newEntry);

    Navigator.pop(context);
  }

  // Helper method to build a text field
  Widget buildTextField(
    TextEditingController controller,
    String label,
    TextInputType type,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: TextField(
        controller: controller,
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(),
        ),
        keyboardType: type,
      ),
    );
  }

  // Helper method to build the date picker field
  Widget buildDateField(DateTime selectedDate) {
    return ListTile(
      title: Text("Date: ${DateFormat('yyyy-MM-dd').format(selectedDate)}"),
      trailing: Icon(Icons.calendar_today),
      onTap: () async {
        final DateTime? picked = await showDatePicker(
          context: context,
          initialDate: selectedDate,
          firstDate: DateTime(2000),
          lastDate: DateTime(2100),
        );
        if (picked != null && picked != selectedDate) {
          setState(() {
            date = picked;
          });
        }
      },
    );
  }
}

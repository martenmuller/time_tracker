import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../providers/time_entry_provider.dart';
import '../widgets/add_task_dialog.dart';

class TasksManagementScreen extends StatelessWidget {
  const TasksManagementScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Manage Tasks"),
        centerTitle: true,

        backgroundColor:
            Colors.deepPurple, // Themed color similar to your inspirations
        foregroundColor: Colors.white,
      ),
      body: Consumer<TimeEntryProvider>(
        builder: (context, provider, child) {
          return ListView.builder(
            itemCount: provider.taks.length,
            itemBuilder: (context, index) {
              final task = provider.taks[index];
              return ListTile(
                title: Text(task.name),
                trailing: IconButton(
                  icon: Icon(Icons.delete, color: Colors.red),
                  onPressed: () {
                    // Delete the tag
                    provider.deleteTask(task.id);
                  },
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          showDialog(
            context: context,
            builder: (context) => AddTaskDialog(
              onAdd: (newTag) {
                Provider.of<TimeEntryProvider>(
                  context,
                  listen: false,
                ).addTask(newTag);
                Navigator.pop(
                  context,
                ); // Close the dialog after adding the new tag
              },
            ),
          );
        },
        tooltip: 'Add Task',
        child: Icon(Icons.add),
      ),
    );
  }
}

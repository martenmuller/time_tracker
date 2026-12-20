import 'package:material_ui/material_ui.dart';

Widget buildLeerCenter() {
  return Center(
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.hourglass_empty, size: 60, color: Colors.grey.shade400),
        const SizedBox(height: 16),
        Text(
          "No time entries yet",
          style: TextStyle(color: Colors.grey[600], fontSize: 18),
        ),
        const SizedBox(height: 8),
        Text(
          "Tap the + button to add your first entry",
          style: TextStyle(color: Colors.grey[600], fontSize: 14),
        ),
      ],
    ),
  );
}

FloatingActionButton floatingActionButton(
  BuildContext context,
  String tooltip,
  VoidCallback function,
) {
  return FloatingActionButton(
    onPressed: function,
    tooltip: tooltip,
    child: Icon(Icons.add),
  );
}

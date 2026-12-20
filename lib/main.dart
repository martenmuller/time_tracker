import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:time_tracker/screens/project_management_screen.dart';

import 'providers/time_entry_provider.dart';

import 'screens/home_screen.dart';
import 'screens/task_management_screen.dart';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  const storage = FlutterSecureStorage();
  runApp(MyApp(storage: storage));
}

class MyApp extends StatelessWidget {
  final FlutterSecureStorage storage;

  const MyApp({super.key, required this.storage});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => TimeEntryProvider(storage: storage),
        ),
      ],
      child: MaterialApp(
        title: 'Time Tracking',
        debugShowCheckedModeBanner: false,
        initialRoute: '/',
        routes: {
          '/': (context) => HomeScreen(),
          '/manage_projects': (context) => ProjectManagementScreen(),
          '/manage_tasks': (context) => TasksManagementScreen(),
        },
      ),
    );
  }
}

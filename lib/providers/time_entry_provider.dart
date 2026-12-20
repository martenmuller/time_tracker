import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../models/time_entry.dart';
import '../models/project.dart';
import '../models/task.dart';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class TimeEntryProvider with ChangeNotifier {
  final FlutterSecureStorage storage;
  // List of timeEntrie
  List<TimeEntry> _timeEntrie = [];

  // List of projects
  List<Project> _projects = [];

  // List of taks
  List<Task> _task = [];

  // Getters
  List<TimeEntry> get timeEntrie => _timeEntrie;
  List<Project> get projects => _projects;
  List<Task> get taks => _task;

  TimeEntryProvider({required this.storage}) {
    _loadtimeEntrieFromStorage();
  }

  Future<void> _loadtimeEntrieFromStorage() async {
    var projects = await storage.read(key: '_projects');
    if (projects != null) {
      _projects = List<Project>.from(
        (jsonDecode(projects) as List).map(
          (item) => Project.fromJson(item as Map<String, dynamic>),
        ),
      );
    }

    var task = await storage.read(key: '_task');
    if (task != null) {
      _task = List<Task>.from(
        (jsonDecode(task) as List).map(
          (item) => Task.fromJson(item as Map<String, dynamic>),
        ),
      );
    }

    var timeEntrie = await storage.read(key: '_timeEntrie');
    if (timeEntrie != null) {
      _timeEntrie = List<TimeEntry>.from(
        (jsonDecode(timeEntrie) as List).map(
          (item) => TimeEntry.fromJson(item as Map<String, dynamic>),
        ),
      );
    }

    if (_projects.isEmpty && _task.isEmpty && _timeEntrie.isEmpty) {
      addProject(Project(id: '1', name: 'Project Alpha'));
      addProject(Project(id: '2', name: 'Project Beta'));
      addProject(Project(id: '3', name: 'Project Gamma'));

      addTask(Task(id: '1', name: 'Task A'));
      addTask(Task(id: '2', name: 'Task B'));
      addTask(Task(id: '3', name: 'Task C'));

      addOrUpdateTimeEntrie(
        TimeEntry(
          id: "1",
          projectId: "Project Gamma",
          taskId: "Task A",
          totalTime: 1,
          date: DateTime.now(),
          notes: "new work",
        ),
      );

      addOrUpdateTimeEntrie(
        TimeEntry(
          id: "2",
          projectId: "Project Alpha",
          taskId: "Task B",
          totalTime: 12,
          date: DateTime.now(),
          notes: "more work",
        ),
      );

      addOrUpdateTimeEntrie(
        TimeEntry(
          id: "3",
          projectId: "Project Alpha",
          taskId: "Task C",
          totalTime: 3,
          date: DateTime.now(),
          notes: "final lab",
        ),
      );
    }

    notifyListeners();
  }

  Future<void> _saveTimeEntryToStorage() async {
    await storage.write(
      key: '_timeEntrie',
      value: jsonEncode(
        _timeEntrie.map((timeEntrie) => timeEntrie.toJson()).toList(),
      ),
    );
  }

  Future<void> addOrUpdateTimeEntrie(TimeEntry timeEntrie) async {
    int index = _timeEntrie.indexWhere((e) => e.id == timeEntrie.id);
    if (index != -1) {
      _timeEntrie[index] = timeEntrie;
    } else {
      // Add new timeEntrie
      _timeEntrie.add(timeEntrie);
    }
    notifyListeners();
    await _saveTimeEntryToStorage();
  }

  // Delete an timeEntrie
  Future<void> removeTimeEntry(String id) async {
    _timeEntrie.removeWhere((timeEntrie) => timeEntrie.id == id);
    notifyListeners();
    await _saveTimeEntryToStorage();
  }

  Future<void> _saveProjectToStorage() async {
    await storage.write(
      key: '_projects',
      value: jsonEncode(_projects.map((project) => project.toJson()).toList()),
    );
  }

  // Add a Project
  void addProject(Project project) {
    if (!_projects.any((cat) => cat.name == project.name)) {
      _projects.add(project);
      _saveProjectToStorage();
      notifyListeners();
    }
  }

  // Delete a category
  void deleteProject(String id) {
    _projects.removeWhere((project) => project.id == id);
    _saveProjectToStorage();
    notifyListeners();
  }

  Future<void> _saveTaskToStorage() async {
    await storage.write(
      key: '_task',
      value: jsonEncode(_task.map((task) => task.toJson()).toList()),
    );
  }

  // Add a tag
  void addTask(Task task) {
    if (!_task.any((t) => t.name == task.name)) {
      _task.add(task);
      _saveTaskToStorage();
      notifyListeners();
    }
  }

  // Delete a Task
  void deleteTask(String id) {
    _task.removeWhere((task) => task.id == id);
    _saveTaskToStorage();
    notifyListeners();
  }
}

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:time_tracker/widgets/widgets.dart';

import '../providers/time_entry_provider.dart';
import '../screens/add_time_entry_screen.dart';

import 'package:intl/intl.dart';
import 'package:collection/collection.dart';

import '../models/time_entry.dart';
import '../models/project.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Time Tracking"),
        backgroundColor: Colors.deepPurple[800],
        foregroundColor: Colors.white,
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          tabs: [
            Tab(text: "All Entries"),
            Tab(text: "Group by Projects"),
          ],
        ),
      ),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: <Widget>[
            DrawerHeader(
              decoration: BoxDecoration(color: Colors.deepPurple),
              child: Center(
                child: Text(
                  'Menu',
                  style: TextStyle(color: Colors.white, fontSize: 24),
                ),
              ),
            ),
            ListTile(
              leading: Icon(Icons.folder, color: Colors.deepPurple),
              title: Text('Projects'),
              onTap: () {
                Navigator.pop(context); // This closes the drawer
                Navigator.pushNamed(context, '/manage_projects');
              },
            ),
            ListTile(
              leading: Icon(Icons.assignment, color: Colors.deepPurple),
              title: Text('Tasks'),
              onTap: () {
                Navigator.pop(context); // This closes the drawer
                Navigator.pushNamed(context, '/manage_tasks');
              },
            ),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          buildExpensAllEntries(context),
          buildExpensesGroupedByProjects(context),
        ],
      ),
      floatingActionButton: floatingActionButton(
        context,
        'Add Expense',
        () => Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => AddExpenseScreen()),
        ),
      ),
    );
  }

  Widget buildExpensAllEntries(BuildContext context) {
    return Consumer<TimeEntryProvider>(
      builder: (context, provider, child) {
        if (provider.timeEntrie.isEmpty) {
          return buildLeerCenter();
        }
        return ListView.builder(
          itemCount: provider.timeEntrie.length,
          itemBuilder: (context, index) {
            final timeEntrie = provider.timeEntrie[index];
            String formattedDate = DateFormat('MMM dd, yyyy')
                .format(timeEntrie.date);
            return Dismissible(
              key: Key(timeEntrie.id),
              direction: DismissDirection.endToStart,
              onDismissed: (direction) {
                provider.removeTimeEntry(timeEntrie.id);
              },
              background: Container(
                color: Colors.red,
                padding: EdgeInsets.symmetric(horizontal: 10),
                alignment: Alignment.centerRight,
                child: Icon(Icons.delete, color: Colors.white),
              ),
              child: Card(
                color: Colors.purple[50],
                margin: EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "${timeEntrie.projectId} - ${timeEntrie.taskId}",
                              style: const TextStyle(
                                color: Color(0xFF00796B),
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              "Total Time: ${timeEntrie.totalTime.toString().replaceAll(RegExp(r"\.0+$"), "")} hours",
                              style: const TextStyle(
                                color: Colors.black87,
                                fontSize: 14,
                              ),
                            ),
                            Text(
                              "Date: $formattedDate",
                              style: const TextStyle(
                                color: Colors.grey,
                                fontSize: 14,
                              ),
                            ),
                            Text(
                              "Note: ${timeEntrie.notes}",
                              style: const TextStyle(
                                color: Colors.black87,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                AddExpenseScreen(initialExpense: timeEntrie),
                          ),
                        ),
                        icon: Icon(
                          Icons.edit,
                          color: Colors.blueGrey,
                          size: 30,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  //int indexProjecct = 0;
  Widget buildExpensesGroupedByProjects(BuildContext context) {
    //final list = ["Project Gamma", "Project Alpha"];
    //String categoryNameN = list[indexProjecct];
    return Consumer<TimeEntryProvider>(
      builder: (context, provider, child) {
        if (provider.projects.isEmpty) {
          return buildLeerCenter();
        }

        // Grouping expenses by category
        var grouped = groupBy(
          provider.timeEntrie,
          (TimeEntry e) => e.projectId,
        );
        return ListView(
          children: grouped.entries.map((entry) {
            //categoryNameN = list[indexProjecct];
            //indexProjecct++;
            final project = provider.projects.firstWhere(
              (p) =>
                  p
                      .name // weil id nicht
                      ==
                  entry.key,
              orElse: () => Project(id: entry.key, name: 'Unknown Project'),
            );

            String categoryName = project.name;
            return Card(
              color: Colors.purple[50],
              margin: EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Padding(
                      padding: EdgeInsets.all(8.0),
                      child: Text(
                        //categoryNameN,
                        categoryName,
                        style: const TextStyle(
                          color: Color(0xFF00796B),
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    ListView.builder(
                      physics: NeverScrollableScrollPhysics(), // to disable scrolling within the inner list view
                      shrinkWrap: true, // necessary to integrate a ListView within another ListView
                      itemCount: entry.value.length,
                      itemBuilder: (context, index) {
                        TimeEntry timeEntrie = entry.value[index];
                        String formattedDate = DateFormat('MMM dd, yyyy')
                            .format(timeEntrie.date);
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 6),
                          child: Text(
                            "- ${timeEntrie.taskId}: ${timeEntrie.totalTime.toString().replaceAll(RegExp(r"\.0+$"), "")} hours ($formattedDate)",
                            style: const TextStyle(
                              color: Colors.black87,
                              fontSize: 14,
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        );
      },
    );
  }
}

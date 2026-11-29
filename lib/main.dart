import 'package:flutter/material.dart';
import 'database_helper.dart' as dbHelper;

// STATIC
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dbHelper.initDatabase();
  runApp(const MyApp());
}

// STATIC
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'My Study Planner',
      home: const HomeScreen(),
    );
  }
}

// STATIC
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

// LOGIC
class _HomeScreenState extends State<HomeScreen> {
  List<Map<String, dynamic>> goals = [];

  @override
  void initState() {
    super.initState();
    loadGoals();
  }

  // CONNECTION
  Future<void> loadGoals() async {
    List<Map<String, dynamic>> data = await dbHelper.getGoals();
    setState(() {
      goals = data;
    });
  }

  // LOGIC
  int get totalHours {
    int total = 0;
    for (var goal in goals) {
      total += goal['hours'] as int;
    }
    return total;
  }

  int get completedCount =>
      goals.where((goal) => goal['done'] == true).length;

  int get remainingCount =>
      goals.where((goal) => goal['done'] == false).length;

  // CONNECTION
  Future<void> addGoal() async {
    Map<String, dynamic>? newGoal = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const AddGoalScreen()),
    );
    if (newGoal == null) return;

    newGoal['id'] = await dbHelper.insertGoal(newGoal);
    setState(() {
      goals.add(newGoal);
    });
  }

  // CONNECTION
  Future<void> toggleGoal(int index) async {
    bool value = !goals[index]['done'];
    await dbHelper.updateGoal(goals[index]['id'], value);
    setState(() {
      goals[index]['done'] = value;
    });
  }

  // CONNECTION
  Future<void> deleteGoal(int index) async {
    await dbHelper.deleteGoal(goals[index]['id']);
    setState(() {
      goals.removeAt(index);
    });
  }

  // STATIC
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Study Planner'),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('My Study Goals',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            const SizedBox(height: 15),
            Row(
              children: [
                Expanded(child: StatCard(title: 'Total Hours', value: '$totalHours')),
                Expanded(child: StatCard(title: 'Completed', value: '$completedCount')),
                Expanded(child: StatCard(title: 'Remaining', value: '$remainingCount')),
              ],
            ),
            const SizedBox(height: 15),
            const Text('My Goals',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            Expanded(
              child: goals.isEmpty
                  ? const Center(child: Text('No study goals yet'))
                  : ListView.builder(
                      itemCount: goals.length,
                      itemBuilder: (context, index) {
                        Map<String, dynamic> goal = goals[index];
                        bool isDone = goal['done'];
                        return Card(
                          child: ListTile(
                            leading: Checkbox(
                              value: isDone,
                              onChanged: (value) => toggleGoal(index),
                            ),
                            title: Text(
                              goal['subject'],
                              style: TextStyle(
                                decoration: isDone
                                    ? TextDecoration.lineThrough
                                    : TextDecoration.none,
                              ),
                            ),
                            subtitle: Text('${goal['hours']} Hours'),
                            trailing: IconButton(
                              icon: const Icon(Icons.delete),
                              onPressed: () => deleteGoal(index),
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: addGoal,
        child: const Icon(Icons.add),
      ),
    );
  }
}

// STATIC
class StatCard extends StatelessWidget {
  final String title;
  final String value;

  const StatCard({super.key, required this.title, required this.value});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Column(
          children: [
            Text(title),
            const SizedBox(height: 5),
            Text(value, style: const TextStyle(
              fontSize: 20, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }
}

// STATIC
class AddGoalScreen extends StatefulWidget {
  const AddGoalScreen({super.key});

  @override
  State<AddGoalScreen> createState() => _AddGoalScreenState();
}

// LOGIC
class _AddGoalScreenState extends State<AddGoalScreen> {
  final subjectController = TextEditingController();
  final hoursController = TextEditingController();
  String? subjectError;
  String? hoursError;

  @override
  void dispose() {
    subjectController.dispose();
    hoursController.dispose();
    super.dispose();
  }

  // LOGIC
  void saveGoal() {
    String subject = subjectController.text.trim();
    int? hours = int.tryParse(hoursController.text.trim());

    setState(() {
      subjectError = subject.isEmpty ? 'Enter subject name' : null;
      hoursError = hours == null || hours <= 0
          ? 'Enter valid study hours' : null;
    });
    if (subjectError != null || hoursError != null) return;

    Navigator.pop(context, {
      'subject': subject,
      'hours': hours,
      'done': false,
    });
  }

  // STATIC
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add Study Goal')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(
              controller: subjectController,
              decoration: InputDecoration(
                labelText: 'Subject Name',
                border: const OutlineInputBorder(),
                errorText: subjectError,
              ),
            ),
            const SizedBox(height: 15),
            TextField(
              controller: hoursController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: 'Study Hours',
                border: const OutlineInputBorder(),
                errorText: hoursError,
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: saveGoal,
              child: const Text('Save Goal'),
            ),
          ],
        ),
      ),
    );
  }
}
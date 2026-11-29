import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

// LOGIC
late Database db;

// LOGIC
Future<void> initDatabase() async {
  String path = join(
    await getDatabasesPath(),
    'goals.db',
  );

  db = await openDatabase(
    path,
    version: 1,
    onCreate: (database, version) async {
      await database.execute('''
        CREATE TABLE goals (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          subject TEXT,
          hours INTEGER,
          done INTEGER
        )
      ''');
    },
  );
}

// LOGIC
Future<int> insertGoal(Map<String, dynamic> goal) async {
  int id = await db.insert('goals', {
    'subject': goal['subject'],
    'hours': goal['hours'],
    'done': goal['done'] ? 1 : 0,
  });

  return id;
}

// LOGIC
Future<List<Map<String, dynamic>>> getGoals() async {
  List<Map<String, dynamic>> data = await db.query('goals');

  return data.map((goal) {
    return {
      'id': goal['id'],
      'subject': goal['subject'],
      'hours': goal['hours'],
      'done': goal['done'] == 1,
    };
  }).toList();
}

// LOGIC
Future<void> updateGoal(int id, bool done) async {
  await db.update(
    'goals',
    {'done': done ? 1 : 0},
    where: 'id = ?',
    whereArgs: [id],
  );
}

// LOGIC
Future<void> deleteGoal(int id) async {
  await db.delete(
    'goals',
    where: 'id = ?',
    whereArgs: [id],
  );
}
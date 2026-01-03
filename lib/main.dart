import 'package:flutter/material.dart';

void main() => runApp(const AttendanceApp());

class AttendanceApp extends StatelessWidget {
  const AttendanceApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Attendance Offline',
      theme: ThemeData(useMaterial3: true),
      home: const HomeScreen(),
    );
  }
}

// ---------- In-memory data (offline) ----------
class AppState {
  static const int startId = 2000;
  static const int count = 70;

  // presentIds holds checked-in student IDs
  static final Set<int> presentIds = <int>{};

  // logs: newest first
  static final List<LogEntry> logs = <LogEntry>[];

  static void reset() {
    presentIds.clear();
    logs.clear();
  }

  static bool markPresent(int id) {
    final added = presentIds.add(id);
    final time = TimeOfDay.now();
    logs.insert(0, LogEntry(id: id, time: time));
    return added;
  }

  static bool isValidId(int id) {
    return id >= startId && id < startId + count;
  }
}

class LogEntry {
  final int id;
  final TimeOfDay time;
  LogEntry({required this.id, required this.time});
}

// ---------- Screens ----------
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Attendance Offline')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            ElevatedButton(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const StudentCheckInScreen()),
              ),
              child: const Text('Student Check-in'),
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const TeacherTableScreen()),
              ),
              child: const Text('Teacher Table'),
            ),
            const SizedBox(height: 24),
            const Text(
              'IDs from 2000 to 2069 (70 students)\nNo Firebase • No Terminal • Offline',
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class StudentCheckInScreen extends StatefulWidget {
  const StudentCheckInScreen({super.key});

  @override
  State<StudentCheckInScreen> createState() => _StudentCheckInScreenState();
}

class _StudentCheckInScreenState extends State<StudentCheckInScreen> {
  final TextEditingController idCtrl = TextEditingController();
  String message = '';

  void checkIn() {
    final text = idCtrl.text.trim();
    final id = int.tryParse(text);

    if (id == null) {
      setState(() => message = 'Enter a number ID (ex: 2000)');
      return;
    }
    if (!AppState.isValidId(id)) {
      setState(() => message = 'ID must be between 2000 and 2069');
      return;
    }

    final already = AppState.presentIds.contains(id);
    AppState.markPresent(id);

    setState(() {
      message = already ? 'Already Present ✅ (logged again)' : 'Marked Present ✅';
      idCtrl.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final presentCount = AppState.presentIds.length;

    return Scaffold(
      appBar: AppBar(title: const Text('Student Check-in')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text('Present today: $presentCount / ${AppState.count}'),
            const SizedBox(height: 12),
            TextField(
              controller: idCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Student ID (2000 - 2069)',
                border: OutlineInputBorder(),
              ),
              onSubmitted: (_) => checkIn(),
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: checkIn,
              child: const Text('Mark Present'),
            ),
            const SizedBox(height: 12),
            Text(message, style: const TextStyle(fontSize: 16)),
            const SizedBox(height: 24),
            const Text('Last logs:'),
            const SizedBox(height: 8),
            Expanded(
              child: ListView.builder(
                itemCount: AppState.logs.length,
                itemBuilder: (context, i) {
                  final l = AppState.logs[i];
                  final t = l.time.format(context);
                  return ListTile(
                    leading: const Icon(Icons.history),
                    title: Text('ID: ${l.id}'),
                    subtitle: Text('Time: $t'),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class TeacherTableScreen extends StatefulWidget {
  const TeacherTableScreen({super.key});

  @override
  State<TeacherTableScreen> createState() => _TeacherTableScreenState();
}

class _TeacherTableScreenState extends State<TeacherTableScreen> {
  void reset() {
    AppState.reset();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final presentCount = AppState.presentIds.length;
    final absentCount = AppState.count - presentCount;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Teacher Table'),
        actions: [
          IconButton(
            onPressed: () {
              reset();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Reset done')),
              );
            },
            icon: const Icon(Icons.refresh),
            tooltip: 'Reset Today',
          )
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Text('Present: $presentCount   Absent: $absentCount'),
            const SizedBox(height: 12),
            Expanded(
              child: ListView.builder(
                itemCount: AppState.count,
                itemBuilder: (context, i) {
                  final id = AppState.startId + i;
                  final isPresent = AppState.presentIds.contains(id);

                  return Card(
                    child: ListTile(
                      title: Text('Student ID: $id'),
                      trailing: Text(
                        isPresent ? 'Present ✅' : 'Absent ❌',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: isPresent ? Colors.green : Colors.red,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
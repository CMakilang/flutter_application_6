// main.dart
import 'package:flutter/material.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Todo',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.light(
          primary: Colors.black,
          secondary: Colors.grey[800]!,
          surface: Colors.white,
        ),
        useMaterial3: true,
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.white,
          elevation: 0,
          centerTitle: true,
          titleTextStyle: TextStyle(
            color: Colors.black,
            fontSize: 18,
            fontWeight: FontWeight.w500,
          ),
        ),
        scaffoldBackgroundColor: Colors.white,
      ),
      home: const TodoScreen(),
    );
  }
}

class TodoScreen extends StatefulWidget {
  const TodoScreen({super.key});

  @override
  State<TodoScreen> createState() => _TodoScreenState();
}

class _TodoScreenState extends State<TodoScreen> {
  // Task list stored as state: each entry has 'task' (String) and 'done' (bool)
  final List<Map<String, dynamic>> _tasks = [];
  final TextEditingController _controller = TextEditingController();

  // setState() adds a new task map to _tasks and triggers a UI rebuild
  // so the new task appears in the ListView immediately.
  void _addTask() {
    final text = _controller.text.trim();

    if (text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Task cannot be empty'),
          backgroundColor: Colors.grey[800],
          duration: Duration(seconds: 2),
        ),
      );
      return;
    }

    setState(() {
      _tasks.add({'task': text, 'done': false});
    });

    // Debug Console: prints current task count after adding
    debugPrint('✅ Task added: "$text" | Total tasks: ${_tasks.length}');

    _controller.clear();
  }

  // setState() flips the 'done' boolean of the selected task and rebuilds
  // the list so the checkbox and strikethrough update immediately.
  void _toggleTask(int index) {
    setState(() {
      _tasks[index]['done'] = !_tasks[index]['done'];
    });

    // Debug Console: prints which task was toggled and its current done state
    debugPrint(
        '🔄 Toggled: "${_tasks[index]['task']}" | Done: ${_tasks[index]['done']} | Total tasks: ${_tasks.length}');
  }

  // setState() removes all tasks where 'done' == true and rebuilds the list
  // so completed tasks disappear from the ListView immediately.
  void _clearDone() {
    setState(() {
      _tasks.removeWhere((task) => task['done'] == true);
    });

    // Debug Console: prints remaining task count after clearing done tasks
    debugPrint('🗑️ Cleared done tasks | Remaining tasks: ${_tasks.length}');
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Todo'),
        actions: [
          if (_tasks.isNotEmpty)
            IconButton(
              onPressed: _clearDone,
              icon: const Icon(Icons.delete_outline),
              color: Colors.grey[600],
            ),
        ],
      ),
      body: Column(
        children: [
          // ── Input Area ──
          Container(
            margin: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey[300]!),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    decoration: const InputDecoration(
                      hintText: 'Add a task',
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                    ),
                    onSubmitted: (_) => _addTask(),
                  ),
                ),
                IconButton(
                  onPressed: _addTask,
                  icon: const Icon(Icons.add),
                  color: Colors.black,
                ),
              ],
            ),
          ),



          // ── Task List using ListView.builder ──
          Expanded(
            child: _tasks.isEmpty
                ? Center(
                    child: Text(
                      'No tasks',
                      style: TextStyle(color: Colors.grey[400], fontSize: 16),
                    ),
                  )
                : ListView.builder(
                    itemCount: _tasks.length,
                    itemBuilder: (context, index) {
                      final task = _tasks[index];
                      final bool isDone = task['done'];

                      return Container(
                        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
                        decoration: BoxDecoration(
                          border: Border(
                            bottom: BorderSide(color: Colors.grey[200]!),
                          ),
                        ),
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(horizontal: 0),
                          leading: Icon(
                            isDone ? Icons.check_circle_outline : Icons.circle_outlined,
                            color: isDone ? Colors.grey[400] : Colors.grey[600],
                          ),
                          title: Text(
                            task['task'],
                            style: TextStyle(
                              fontSize: 16,
                              decoration: isDone
                                  ? TextDecoration.lineThrough
                                  : TextDecoration.none,
                              color: isDone ? Colors.grey[400] : Colors.black87,
                            ),
                          ),
                          onTap: () => _toggleTask(index),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
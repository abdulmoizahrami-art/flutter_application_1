import 'package:flutter/material.dart';
import 'database/database_helper.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: '  دیتابیس',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: const HomePage(),
    );
  }
}

// صفحه اصلی اپ
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

// تمام متدها و UI در این کلاس
class _HomePageState extends State<HomePage> {
  final _titleController = TextEditingController();
  final _descController = TextEditingController();
  final _searchController = TextEditingController();
  List<Map<String, dynamic>> _tasks = [];

  @override
  void initState() {
    super.initState();
    _refreshTasks();
  }

  // گرفتن همه کارها
  void _refreshTasks() async {
    final data = await DatabaseHelper.instance.getTasks();
    setState(() {
      _tasks = data;
    });
  }

  // اضافه کردن کار
  void _addTask() async {
    if (_titleController.text.isEmpty || _descController.text.isEmpty) return;
    await DatabaseHelper.instance.insertTask({
      'title': _titleController.text,
      'description': _descController.text,
    });
    _titleController.clear();
    _descController.clear();
    _refreshTasks();
    _showSnackBar('کار اضافه شد');
  }

  // حذف کار
  void _deleteTask(int id) async {
    await DatabaseHelper.instance.deleteTask(id);
    _refreshTasks();
    _showSnackBar('کار حذف شد', color: Colors.red);
  }

  // ویرایش کار
  void _editTask(Map<String, dynamic> task) {
    _titleController.text = task['title'];
    _descController.text = task['description'];

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('ویرایش کار'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _titleController,
              decoration: const InputDecoration(labelText: 'عنوان کار'),
            ),
            TextField(
              controller: _descController,
              decoration: const InputDecoration(labelText: 'توضیحات'),
            ),
          ],
        ),
        actions: [
          ElevatedButton(
            onPressed: () async {
              await DatabaseHelper.instance.updateTask({
                'id': task['id'],
                'title': _titleController.text,
                'description': _descController.text,
              });
              _titleController.clear();
              _descController.clear();
              _refreshTasks();
              Navigator.of(context).pop();
              _showSnackBar('کار ویرایش شد');
            },
            child: const Text('ذخیره تغییرات'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('انصراف'),
          ),
        ],
      ),
    );
  }

  // جستجو
  void _searchTasks(String query) async {
    final allTasks = await DatabaseHelper.instance.getTasks();
    final filtered = allTasks.where((task) {
      final titleLower = task['title'].toString().toLowerCase();
      final descLower = task['description'].toString().toLowerCase();
      final searchLower = query.toLowerCase();
      return titleLower.contains(searchLower) ||
          descLower.contains(searchLower);
    }).toList();
    setState(() {
      _tasks = filtered;
    });
  }

  // مرتب سازی
  void _sortTasksByTitle() {
    setState(() {
      _tasks.sort(
        (a, b) => a['title'].toString().compareTo(b['title'].toString()),
      );
    });
    _showSnackBar('کارها مرتب شدند');
  }

  // نمایش Snackbar
  void _showSnackBar(String message, {Color color = Colors.blue}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: const TextStyle(color: Colors.white)),
        backgroundColor: color,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('To-Do App SQLite')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // جستجو
            TextField(
              controller: _searchController,
              onChanged: _searchTasks,
              decoration: const InputDecoration(
                labelText: 'جستجو کارها',
                prefixIcon: Icon(Icons.search),
              ),
            ),
            const SizedBox(height: 10),

            // عنوان و توضیح کار
            TextField(
              controller: _titleController,
              decoration: InputDecoration(
                labelText: 'عنوان کار',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                contentPadding: const EdgeInsets.symmetric(horizontal: 12),
              ),
            ),
            const SizedBox(height: 5),
            TextField(
              controller: _descController,
              decoration: InputDecoration(
                labelText: 'توضیحات',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                contentPadding: const EdgeInsets.symmetric(horizontal: 12),
              ),
            ),
            const SizedBox(height: 10),

            // دکمه‌ها
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    onPressed: _addTask,
                    child: const Text(
                      'اضافه کردن کار',
                      style: TextStyle(fontSize: 16),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                ElevatedButton(
                  onPressed: _sortTasksByTitle,
                  child: const Text('مرتب‌سازی'),
                ),
              ],
            ),

            const SizedBox(height: 20),

            // لیست کارها
            Expanded(
              child: _tasks.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: const [
                          Icon(Icons.inbox, size: 60, color: Colors.grey),
                          SizedBox(height: 10),
                          Text(
                            'هیچ کاری موجود نیست',
                            style: TextStyle(color: Colors.grey),
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      itemCount: _tasks.length,
                      itemBuilder: (context, index) {
                        final task = _tasks[index];
                        return Card(
                          color: Colors.blue[50],
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          elevation: 3,
                          margin: const EdgeInsets.symmetric(vertical: 6),
                          child: ListTile(
                            title: Text(
                              task['title'],
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                            subtitle: Text(
                              task['description'],
                              style: const TextStyle(fontSize: 14),
                            ),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  icon: const Icon(
                                    Icons.edit,
                                    color: Colors.orange,
                                  ),
                                  onPressed: () => _editTask(task),
                                ),
                                IconButton(
                                  icon: const Icon(
                                    Icons.delete,
                                    color: Colors.red,
                                  ),
                                  onPressed: () => _deleteTask(task['id']),
                                ),
                              ],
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

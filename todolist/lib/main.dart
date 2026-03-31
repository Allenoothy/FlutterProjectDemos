
/// * ✅ 添加待办事项（输入框 + 提交按钮）
/// * ✅ 展示待办列表（支持删除、标记完成）
/// * ✅ 本地存储（退出重启后数据不丢失）
/// * ✅ 基础 UI（区分已完成 / 未完成事项）

library; // main作为库名称推荐省略
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';


class Todo {
  final String id;
  final String content;
  final bool isCompleted;

  Todo({
    required this.id,
    required this.content,
    required this.isCompleted,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'content': content,
      'isCompleted': isCompleted,
    };
  }

  static Todo fromMap(Map<String, dynamic> map) {
    return Todo(
      id: map['id'],
      content: map['content'],
      isCompleted: map['isCompleted'],
    );
  }
}

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key}); // key表示组件实例ID

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter TodoList',
      theme: ThemeData(
        // This is the theme of your application.
        //
        // TRY THIS: Try running your application with "flutter run". You'll see
        // the application has a purple toolbar. Then, without quitting the app,
        // try changing the seedColor in the colorScheme below to Colors.green
        // and then invoke "hot reload" (save your changes or press the "hot
        // reload" button in a Flutter-supported IDE, or press "r" if you used
        // the command line to start the app).
        //
        // Notice that the counter didn't reset back to zero; the application
        // state is not lost during the reload. To reset the state, use hot
        // restart instead.
        //
        // This works for code too, not just values: Most code changes can be
        // tested with just a hot reload.
        // colorScheme: .fromSeed(seedColor: Colors.deepPurple),
        primarySwatch: Colors.blue,
      ),
      home: const TodoListPage(),
    );
  }
}

class TodoListPage extends StatefulWidget {
  const TodoListPage({super.key});

  // This widget is the home page of your application. It is stateful, meaning
  // that it has a State object (defined below) that contains fields that affect
  // how it looks.

  // This class is the configuration for the state. It holds the values (in this
  // case the title) provided by the parent (in this case the App widget) and
  // used by the build method of the State. Fields in a Widget subclass are
  // always marked "final".

  @override
  State<TodoListPage> createState() => _TodoListPageState(); // State<WidgetName> 用来说明这个状态是属于谁的
}

class _TodoListPageState extends State<TodoListPage> {
  List<Todo> _todoList = [];
  final TextEditingController _inputController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadTodos();
  }

  Future<void> _loadTodos() async {
    final prefs = await SharedPreferences.getInstance();
    final String? todosJson = prefs.getString('todos');
    if (todosJson != null) {
      final List<dynamic> todosList = jsonDecode(todosJson);
      setState(() {
        _todoList = todosList.map((e) => Todo.fromMap(e)).toList();
      });
    }
  }

  Future<void> _saveTodos() async {
    final prefs = await SharedPreferences.getInstance();
    final List<Map<String, dynamic>> todosMap =
    _todoList.map((todo) => todo.toMap()).toList();
    await prefs.setString('todos', jsonEncode(todosMap));
  }

  void _addTodo() {
    final String content = _inputController.text.trim();
    if (content.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('请输入待办内容！')),
      );
      return;
    }

    final String id = DateTime.now().millisecondsSinceEpoch.toString();
    setState(() {
      _todoList.add(Todo(id: id, content: content, isCompleted: false));
    });

    _inputController.clear();
    _saveTodos();
  }

  void _toggleTodoList(String id) {
    setState(() {
      _todoList = _todoList.map((todo) {
        if (todo.id == id) {
          return Todo(
            id: todo.id,
            content: todo.content,
            isCompleted: !todo.isCompleted,
          );
        }
        return todo;
      }).toList();
    });
    _saveTodos();
  }

  void _deleteTodo(String id) {
    setState(() {
      _todoList.removeWhere((todo) => todo.id == id);
    });
    _saveTodos();
  }

  @override
  Widget build(BuildContext context) {
    // This method is rerun every time setState is called, for instance as done
    // by the _incrementCounter method above.
    //
    // The Flutter framework has been optimized to make rerunning build methods
    // fast, so that you can just rebuild anything that needs updating rather
    // than having to individually change instances of widgets.
    return Scaffold(
      appBar: AppBar(
        // TRY THIS: Try changing the color here to a specific color (to
        // Colors.amber, perhaps?) and trigger a hot reload to see the AppBar
        // change color while the other colors stay the same.
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        // Here we take the value from the MyHomePage object that was created by
        // the App.build method, and use it to set our appbar title.
        title: const Text('TodoList 待办清单'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _inputController,
                    decoration: const InputDecoration(
                      hintText: '请输入待办事项...',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 10,),
                ElevatedButton(
                  onPressed: _addTodo,
                  child: const Text('添加'),
                ),
              ],
            ),
            const SizedBox(height: 10,),
            Expanded(
                child: _todoList.isEmpty
                    ? const Center(
                  child: Text('暂无待办事项，添加一个吧！'),
                ): ListView.builder(
                  itemCount: _todoList.length,
                  itemBuilder: (context, index) {
                    final Todo todo = _todoList[index];
                    return ListTile(
                      title: Text(
                        todo.content,
                        style: TextStyle(
                          decoration: todo.isCompleted
                              ? TextDecoration.lineThrough
                              : TextDecoration.none,
                          color: todo.isCompleted
                              ? Colors.grey
                              : Colors.black,
                        ),
                      ),
                      leading: Checkbox(
                          value: todo.isCompleted,
                          onChanged: (value) => _toggleTodoList(todo.id)
                      ),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () => _deleteTodo(todo.id),
                      ),
                      onTap: () => _toggleTodoList(todo.id),
                    );
                  },
                )
            )
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _inputController.dispose();
    super.dispose();
  }
}

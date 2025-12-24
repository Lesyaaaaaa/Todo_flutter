import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'task.dart';
import 'task_edit.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  List<Task> tasks = [];
  String currentFilter = "all";

  @override
  void initState() {
    super.initState();
    loadTasks();
  }

  Future<void> loadTasks() async {
    final prefs = await SharedPreferences.getInstance();
    String? data = prefs.getString("tasks");
    if (data != null) {
      List list = jsonDecode(data);
      tasks = list.map((e) => Task.fromJson(e)).toList();
      setState(() {});
    }
  }

  Future<void> saveTasks() async {
    final prefs = await SharedPreferences.getInstance();
    List<Map<String, dynamic>> jsonList = tasks.map((t) => t.toJson()).toList();
    prefs.setString("tasks", jsonEncode(jsonList));
  }

  List<Task> getFilteredTasks() {
    if (currentFilter == "active") {
      return tasks.where((t) => !t.done).toList();
    } else if (currentFilter == "done") {
      return tasks.where((t) => t.done).toList();
    }
    return tasks;
  }

  Future<void> openEditPage(Task? task, int? index) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => EditTaskPage(task: task)),
    );

    if (result is Task) {
      setState(() {
        if (index == null) {
          tasks.add(result);
        } else {
          tasks[index] = result;
        }
      });
      saveTasks();
    } else if (result == false && index != null) {
      setState(() {
        tasks.removeAt(index);
      });
      saveTasks();
    }
  }

  @override
  Widget build(BuildContext context) {
    final visibleTasks = getFilteredTasks();

    return Scaffold(
      appBar: AppBar(
        title: const Text("Мои задачи"),
        backgroundColor: const Color.fromARGB(255, 130, 164, 233),
        actions: [
          PopupMenuButton<String>(
            onSelected: (value) {
              setState(() {
                currentFilter = value;
              });
            },
            itemBuilder: (context) => const [
              PopupMenuItem(value: "all", child: Text("Все")),
              PopupMenuItem(value: "active", child: Text("Текущие")),
              PopupMenuItem(value: "done", child: Text("Выполненные")),
            ],
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          openEditPage(null, null);
        },

        backgroundColor: const Color.fromARGB(255, 130, 164, 233),
        tooltip: "Добавить задачу",
        child: const Icon(Icons.add),
      ),
      body: tasks.isEmpty
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.task_alt,
                    size: 64,
                    color: Color.fromARGB(255, 57, 99, 197),
                  ),
                  SizedBox(height: 16),
                  Text("Нет запланированных задач"),
                  SizedBox(height: 4),
                  Text("Нажмите +, чтобы добавить новую"),
                ],
              ),
            )
          : visibleTasks.isEmpty
          ? const Center(child: Text("Нет задач по выбранному фильтру"))
          : ListView.builder(
              itemCount: visibleTasks.length,
              itemBuilder: (context, i) {
                Task task = visibleTasks[i];
                int realIndex = tasks.indexOf(task);

                return Card(
                  margin: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  child: ListTile(
                    leading: Checkbox(
                      value: task.done,
                      onChanged: (value) {
                        setState(() {
                          task.done = value ?? false;
                        });
                        saveTasks();
                      },
                    ),
                    title: Text(
                      task.title,
                      style: TextStyle(
                        decoration: task.done
                            ? TextDecoration.lineThrough
                            : TextDecoration.none,
                      ),
                    ),
                    subtitle: Text(
                      task.description,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    trailing: const Icon(Icons.edit, size: 20),
                    onTap: () {
                      openEditPage(task, realIndex);
                    },
                  ),
                );
              },
            ),
    );
  }
}

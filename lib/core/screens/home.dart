import 'package:flutter/material.dart';
import 'package:flutter_application_1/core/providers/task_provider.dart';
import 'package:flutter_application_1/core/screens/add_task.dart';
import 'package:flutter_application_1/core/screens/edit_task.dart';
import 'package:flutter_application_1/core/screens/profile.dart';

import 'package:provider/provider.dart';
import 'package:flutter_application_1/core/providers/auth_provider.dart';
import 'package:flutter_application_1/core/network/apis.dart';

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  @override
  void initState() {
    super.initState();

    Future.microtask(() {
      context.read<TaskProvider>().fetchTasks();
    });
  }

  Future<void> deleteTask(String id) async {
    try {
      await Api.deleteTask(id);

      await context.read<TaskProvider>().fetchTasks();

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Task deleted")));
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Delete failed")));
    }
  }

  void goToUpdateScreen(task) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => EditTask(task: task)),
    );
  }

  Widget buildTaskCard(task) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(blurRadius: 8, color: Colors.black12, offset: Offset(0, 4)),
        ],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: CircleAvatar(
          radius: 24,
          backgroundColor: Colors.blue.shade100,
          child: Icon(Icons.task_alt, color: Colors.blue),
        ),
        title: Text(
          task.title ?? '',
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Text(
            task.description ?? '',
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        trailing: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: task.status == "completed"
                ? Colors.green.shade100
                : Colors.orange.shade100,
            borderRadius: BorderRadius.circular(30),
          ),
          child: Text(
            task.status ?? '',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: task.status == "completed" ? Colors.green : Colors.orange,
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xfff5f7fa),

      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.blueAccent,
        automaticallyImplyLeading: false,
        title: const Text(
          "My Tasks",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => AddTask()),
              );
            },
            icon: const Icon(Icons.add, color: Colors.white),
          ),
          IconButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => Profile()),
              );
            },
            icon: const Icon(Icons.person, color: Colors.white),
          ),
          IconButton(
            onPressed: () {
              context.read<AuthProvider>().logout();
            },
            icon: const Icon(Icons.logout, color: Colors.white),
          ),
        ],
      ),

      body: Consumer<TaskProvider>(
        builder: (context, taskProvider, child) {
          if (taskProvider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (taskProvider.error != null) {
            return Center(child: Text(taskProvider.error!));
          }

          if (taskProvider.tasks.isEmpty) {
            return const Center(
              child: Text("No tasks found", style: TextStyle(fontSize: 18)),
            );
          }

          return RefreshIndicator(
            onRefresh: () async {
              await context.read<TaskProvider>().fetchTasks();
            },
            child: ListView.builder(
              padding: const EdgeInsets.only(top: 10, bottom: 20),
              itemCount: taskProvider.tasks.length,
              itemBuilder: (context, index) {
                final task = taskProvider.tasks[index];

                return Dismissible(
                  key: Key(task.id ?? index.toString()),

                  // swipe right => delete
                  background: Container(
                    alignment: Alignment.centerLeft,
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    color: Colors.red,
                    child: const Icon(Icons.delete, color: Colors.white),
                  ),

                  // swipe left => edit
                  secondaryBackground: Container(
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    color: Colors.blue,
                    child: const Icon(Icons.edit, color: Colors.white),
                  ),

                  confirmDismiss: (direction) async {
                    if (direction == DismissDirection.startToEnd) {
                      await deleteTask(task.id!);
                      return true;
                    } else {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => EditTask(task: task)),
                      );
                      return false;
                    }
                  },

                  child: buildTaskCard(task),
                );
              },
            ),
          );
        },
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_application_1/core/models/task_model.dart';
import 'package:flutter_application_1/core/network/apis.dart';

class TaskProvider extends ChangeNotifier {
  List<TaskModel> tasks = [];
  bool isLoading = false;
  String? error;

  Future<void> fetchTasks() async {
    try {
      isLoading = true;
      error = null;
      notifyListeners();

      tasks = await Api.getTasks();
    } catch (e) {
      error = e.toString();
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> deleteTask(String id) async {
    try {
      isLoading = true;
      error = null;
      notifyListeners();

      await Api.deleteTask(id);
      tasks.removeWhere((task) => task.id == id);
    } catch (e) {
      error = e.toString();
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  //update task
  Future<void> updateTask(String id, String status) async {
    try {
      isLoading = true;
      error = null;
      notifyListeners();

      await Api.updateTask(id, status);
      tasks.firstWhere((task) => task.id == id).status = status;
    } catch (e) {
      error = e.toString();
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }
}

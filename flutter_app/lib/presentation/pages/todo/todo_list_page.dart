import 'package:flutter/material.dart';

/**
 * 待办任务列表页面
 */
class TodoListPage extends StatelessWidget {
  const TodoListPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('我的待办'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () {
              // TODO: 实现创建待办功能
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('创建待办功能开发中...')),
              );
            },
          ),
        ],
      ),
      body: const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.assignment,
              size: 64,
              color: Colors.grey,
            ),
            SizedBox(height: 16),
            Text(
              '待办任务列表',
              style: TextStyle(fontSize: 18),
            ),
            SizedBox(height: 8),
            Text(
              '功能开发中...',
              style: TextStyle(color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }
}
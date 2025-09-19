import 'package:flutter/material.dart';

/**
 * 项目列表页面
 */
class ProjectListPage extends StatelessWidget {
  const ProjectListPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('项目列表'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () {
              // TODO: 实现创建项目功能
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('创建项目功能开发中...')),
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
              Icons.folder_open,
              size: 64,
              color: Colors.grey,
            ),
            SizedBox(height: 16),
            Text(
              '项目列表页面',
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
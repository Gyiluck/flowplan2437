import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/excel_provider.dart';
import 'dart:io';

/**
 * Excel功能页面
 */
class ExcelPage extends ConsumerWidget {
  const ExcelPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final excelState = ref.watch(excelStateProvider);
    final fileInfo = ref.watch(fileInfoProvider);
    final excelData = ref.watch(excelDataProvider);
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Excel需求管理'),
        actions: [
          IconButton(
            icon: const Icon(Icons.help_outline),
            onPressed: () => _showHelpDialog(context),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 文件选择区域
            _buildFileSelectionArea(context, ref, excelState, fileInfo),
            const SizedBox(height: 24),
            
            // Excel数据预览区域
            if (excelState is ExcelUploaded)
              Expanded(
                child: _buildDataPreviewArea(context, ref, excelData),
              )
            else
              Expanded(
                child: _buildEmptyState(context),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildFileSelectionArea(
    BuildContext context,
    WidgetRef ref,
    ExcelState state,
    Map<String, dynamic>? fileInfo,
  ) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.upload_file, color: Colors.blue),
                const SizedBox(width: 8),
                Text(
                  'Excel文件上传',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            
            if (state is ExcelInitial) ...[
              _buildUploadArea(context, ref),
            ] else if (state is ExcelFileSelected) ...[
              _buildSelectedFileInfo(context, ref, fileInfo!),
            ] else if (state is ExcelLoading) ...[
              _buildLoadingState(context),
            ] else if (state is ExcelUploaded) ...[
              _buildUploadedFileInfo(context, ref, fileInfo!),
            ] else if (state is ExcelError) ...[
              _buildErrorState(context, ref, state.message),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildUploadArea(BuildContext context, WidgetRef ref) {
    return Container(
      width: double.infinity,
      height: 120,
      decoration: BoxDecoration(
        border: Border.all(
          color: Colors.grey[300]!,
          style: BorderStyle.solid,
          width: 2,
        ),
        borderRadius: BorderRadius.circular(8),
      ),
      child: InkWell(
        onTap: () => ref.read(excelStateProvider.notifier).pickExcelFile(),
        borderRadius: BorderRadius.circular(8),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.cloud_upload,
              size: 48,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 8),
            Text(
              '点击选择Excel文件',
              style: TextStyle(
                color: Colors.grey[600],
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '支持 .xlsx, .xls 格式',
              style: TextStyle(
                color: Colors.grey[500],
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSelectedFileInfo(
    BuildContext context,
    WidgetRef ref,
    Map<String, dynamic> fileInfo,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.blue[50],
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.blue[200]!),
          ),
          child: Row(
            children: [
              const Icon(Icons.description, color: Colors.blue),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      fileInfo['fileName'] as String,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '文件大小: ${_formatFileSize(fileInfo['fileSize'] as int)}',
                      style: TextStyle(
                        color: Colors.grey[600],
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(Icons.close, color: Colors.red),
                onPressed: () => ref.read(excelStateProvider.notifier).clearSelectedFile(),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: ElevatedButton.icon(
                onPressed: () {
                  final selectedFile = ref.read(selectedExcelFileProvider);
                  if (selectedFile != null) {
                    ref.read(excelStateProvider.notifier).uploadExcelFile(selectedFile);
                  }
                },
                icon: const Icon(Icons.upload),
                label: const Text('上传文件'),
              ),
            ),
            const SizedBox(width: 12),
            OutlinedButton(
              onPressed: () => ref.read(excelStateProvider.notifier).reSelectFile(),
              child: const Text('重新选择'),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildLoadingState(BuildContext context) {
    return const Column(
      children: [
        CircularProgressIndicator(),
        SizedBox(height: 16),
        Text('正在解析Excel文件...'),
      ],
    );
  }

  Widget _buildUploadedFileInfo(
    BuildContext context,
    WidgetRef ref,
    Map<String, dynamic> fileInfo,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.green[50],
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.green[200]!),
          ),
          child: Row(
            children: [
              const Icon(Icons.check_circle, color: Colors.green),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      fileInfo['fileName'] as String,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '共 ${fileInfo['totalRows']} 行数据',
                      style: TextStyle(
                        color: Colors.grey[600],
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: ElevatedButton.icon(
                onPressed: () => ref.read(excelStateProvider.notifier).generateTodoSuggestions(),
                icon: const Icon(Icons.auto_awesome),
                label: const Text('AI生成待办建议'),
              ),
            ),
            const SizedBox(width: 12),
            OutlinedButton(
              onPressed: () => ref.read(excelStateProvider.notifier).reSelectFile(),
              child: const Text('重新上传'),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildErrorState(BuildContext context, WidgetRef ref, String message) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.red[50],
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.red[200]!),
          ),
          child: Row(
            children: [
              const Icon(Icons.error, color: Colors.red),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  message,
                  style: const TextStyle(color: Colors.red),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        ElevatedButton(
          onPressed: () => ref.read(excelStateProvider.notifier).pickExcelFile(),
          child: const Text('重新选择文件'),
        ),
      ],
    );
  }

  Widget _buildDataPreviewArea(
    BuildContext context,
    WidgetRef ref,
    List<ExcelRowData> data,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.preview, color: Colors.green),
            const SizedBox(width: 8),
            Text(
              'Excel数据预览',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const Spacer(),
            Text(
              '共 ${data.length} 行',
              style: TextStyle(
                color: Colors.grey[600],
                fontSize: 14,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Expanded(
          child: Card(
            child: data.isEmpty
                ? const Center(
                    child: Text('暂无数据'),
                  )
                : ListView.builder(
                    itemCount: data.length,
                    itemBuilder: (context, index) {
                      final rowData = data[index];
                      return _buildDataRow(context, rowData, index);
                    },
                  ),
          ),
        ),
      ],
    );
  }

  Widget _buildDataRow(BuildContext context, ExcelRowData rowData, int index) {
    return Container(
      margin: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey[200]!),
        borderRadius: BorderRadius.circular(8),
      ),
      child: ExpansionTile(
        title: Text(
          '第${rowData.rowIndex}行: ${rowData.data['需求标题'] ?? '无标题'}',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(
          rowData.data['需求描述']?.toString().substring(0, 
            (rowData.data['需求描述']?.toString().length ?? 0) > 30 
              ? 30 
              : (rowData.data['需求描述']?.toString().length ?? 0)
          ) ?? '无描述',
          style: TextStyle(color: Colors.grey[600]),
        ),
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: rowData.data.entries.map((entry) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        width: 80,
                        child: Text(
                          '${entry.key}:',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.grey,
                          ),
                        ),
                      ),
                      Expanded(
                        child: Text(entry.value?.toString() ?? ''),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.description,
            size: 64,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            '上传Excel文件查看数据预览',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '支持需求管理和任务生成',
            style: TextStyle(
              color: Colors.grey[500],
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  String _formatFileSize(int bytes) {
    if (bytes < 1024) {
      return '${bytes}B';
    } else if (bytes < 1024 * 1024) {
      return '${(bytes / 1024).toStringAsFixed(1)}KB';
    } else {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(1)}MB';
    }
  }

  void _showHelpDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Excel功能说明'),
        content: const SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('• 支持上传 .xlsx 和 .xls 格式的Excel文件'),
              SizedBox(height: 8),
              Text('• 自动解析Excel内容并生成数据预览'),
              SizedBox(height: 8),
              Text('• 可基于Excel内容生成AI待办任务建议'),
              SizedBox(height: 8),
              Text('• 建议Excel包含以下列：'),
              SizedBox(height: 4),
              Text('  - 需求标题'),
              Text('  - 需求描述'),
              Text('  - 优先级'),
              Text('  - 预计工时'),
              Text('  - 负责人'),
              Text('  - 状态'),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('知道了'),
          ),
        ],
      ),
    );
  }
}
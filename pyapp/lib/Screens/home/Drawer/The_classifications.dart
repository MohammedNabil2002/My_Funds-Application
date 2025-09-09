// ignore_for_file: file_names, library_private_types_in_public_api, avoid_print, camel_case_types, use_build_context_synchronously

import 'package:flutter/material.dart';
import '../../../Database/DatabaseOperations.dart';

class The_classifications extends StatefulWidget {
  const The_classifications({super.key});

  @override
  _The_classificationsState createState() => _The_classificationsState();
}

class _The_classificationsState extends State<The_classifications> {
  List<Map<String, dynamic>> _categories = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchData();
  }

  Future<void> _fetchData() async {
    try {
      final categories = await DatabaseOperations.getCategories();
      setState(() {
        _categories = categories;
        _isLoading = false;
      });
    } catch (e) {
      print('خطأ في جلب البيانات: $e');
      setState(() {
        _isLoading = false;
      });
    }
  }

  // إضافة فئة جديدة
  void _addCategory() {
    final nameController = TextEditingController();
    bool isEnabled = true;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("إضافة فئة جديدة"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(labelText: "اسم الفئة"),
            ),
            SwitchListTile(
              title: const Text("مفعل"),
              value: isEnabled,
              onChanged: (val) {
                setState(() => isEnabled = val);
              },
            )
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("إلغاء"),
          ),
          ElevatedButton(
            onPressed: () async {
              if (nameController.text.isNotEmpty) {
                await DatabaseOperations.insertCategory(
                    nameController.text, isEnabled ? 1 : 0);
                Navigator.pop(ctx);
                _fetchData();
              }
            },
            child: const Text("حفظ"),
          ),
        ],
      ),
    );
  }

  // تعديل فئة
  void _editCategory(Map<String, dynamic> category) {
    final nameController = TextEditingController(text: category['ctgry_name']);
    bool isEnabled = category['is_enabled'] == 1;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("تعديل الفئة"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(labelText: "اسم الفئة"),
            ),
            SwitchListTile(
              title: const Text("مفعل"),
              value: isEnabled,
              onChanged: (val) {
                setState(() => isEnabled = val);
              },
            )
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("إلغاء"),
          ),
          ElevatedButton(
            onPressed: () async {
              await DatabaseOperations.updateCategory(
                  category['ctgry_no'], nameController.text, isEnabled ? 1 : 0);
              Navigator.pop(ctx);
              _fetchData();
            },
            child: const Text("تحديث"),
          ),
        ],
      ),
    );
  }

  // حذف فئة
  void _deleteCategory(int id) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("تأكيد الحذف"),
        content: const Text("هل أنت متأكد أنك تريد حذف هذه الفئة؟"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("إلغاء"),
          ),
          ElevatedButton(
            onPressed: () async {
              await DatabaseOperations.deleteCategory(id);
              Navigator.pop(ctx);
              _fetchData();
            },
            child: const Text("حذف"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('الفئات'),
        centerTitle: true,
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Colors.green))
          : Padding(
              padding: const EdgeInsets.all(16.0),
              child: _categories.isEmpty
                  ? const Center(child: Text('لا توجد فئات لعرضها'))
                  : ListView.builder(
                      itemCount: _categories.length,
                      itemBuilder: (context, index) {
                        final category = _categories[index];
                        return Card(
                          elevation: 2,
                          margin: const EdgeInsets.symmetric(vertical: 4),
                          child: ListTile(
                            title: Text(
                              category['ctgry_name'],
                              style:
                                  const TextStyle(fontWeight: FontWeight.bold),
                            ),
                            subtitle: Text(
                                'رقم: ${category['ctgry_no']}, مفعل: ${category['is_enabled'] == 1 ? 'نعم' : 'لا'}'),
                            onTap: () => _editCategory(category),
                            trailing: IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () =>
                                  _deleteCategory(category['ctgry_no']),
                            ),
                          ),
                        );
                      },
                    ),
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addCategory,
        backgroundColor: Colors.green,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}

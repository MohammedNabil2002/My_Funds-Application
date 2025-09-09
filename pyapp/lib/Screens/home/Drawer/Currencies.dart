// ignore_for_file: file_names, library_private_types_in_public_api, avoid_print, use_build_context_synchronously

import 'package:flutter/material.dart';

import '../../../Database/DatabaseOperations.dart';

class Currencies extends StatefulWidget {
  const Currencies({super.key});

  @override
  _CurrenciesState createState() => _CurrenciesState();
}

class _CurrenciesState extends State<Currencies> {
  List<Map<String, dynamic>> _currencies = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchData();
  }

  Future<void> _fetchData() async {
    try {
      final currencies = await DatabaseOperations.getCurrencies();
      setState(() {
        _currencies = currencies;
        _isLoading = false;
      });
    } catch (e) {
      print('خطأ في جلب البيانات: $e');
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _showSnackBar(String message, {Color color = Colors.green}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: const TextStyle(color: Colors.white)),
        backgroundColor: color,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  // 🔹 إضافة سجل جديد
  Future<void> _addCurrencyDialog() async {
    final controller = TextEditingController();

    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('إضافة عملة جديدة'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(hintText: 'اسم العملة'),
        ),
        actions: [
          TextButton(
            child: const Text('إلغاء'),
            onPressed: () => Navigator.pop(ctx),
          ),
          ElevatedButton(
            child: const Text('حفظ'),
            onPressed: () async {
              if (controller.text.isNotEmpty) {
await DatabaseOperations.insertCurrency(controller.text);

                Navigator.pop(ctx);
                _fetchData();
                _showSnackBar("تمت إضافة العملة بنجاح ✅");
              }
            },
          ),
        ],
      ),
    );
  }

  // 🔹 تعديل سجل
  Future<void> _editCurrencyDialog(int id, String oldName) async {
    final controller = TextEditingController(text: oldName);

    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('تعديل العملة'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(hintText: 'اسم العملة الجديد'),
        ),
        actions: [
          TextButton(
            child: const Text('إلغاء'),
            onPressed: () => Navigator.pop(ctx),
          ),
          ElevatedButton(
            child: const Text('تحديث'),
            onPressed: () async {
              if (controller.text.isNotEmpty) {
                await DatabaseOperations.updateCurrency(id, controller.text);
                Navigator.pop(ctx);
                _fetchData();
                _showSnackBar("تم تعديل العملة بنجاح ✏️");
              }
            },
          ),
        ],
      ),
    );
  }

  // 🔹 حذف سجل مع تأكيد
  Future<void> _deleteCurrencyDialog(int id) async {
    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('تأكيد الحذف'),
        content: const Text('هل أنت متأكد أنك تريد حذف هذا السجل؟'),
        actions: [
          TextButton(
            child: const Text('إلغاء'),
            onPressed: () => Navigator.pop(ctx),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('حذف'),
            onPressed: () async {
              await DatabaseOperations.deleteCurrency(id);
              Navigator.pop(ctx);
              _fetchData();
              _showSnackBar("تم حذف العملة 🗑️", color: Colors.red);
            },
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('عرض بيانات قاعدة البيانات'),
        centerTitle: true,
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Colors.green))
          : Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  const Text(
                    'العملات',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Expanded(
                    child: _currencies.isEmpty
                        ? const Center(child: Text('لا توجد عملات لعرضها'))
                        : ListView.builder(
                            itemCount: _currencies.length,
                            itemBuilder: (context, index) {
                              final currency = _currencies[index];
                              return Card(
                                elevation: 2,
                                margin:
                                    const EdgeInsets.symmetric(vertical: 4),
                                child: ListTile(
                                  title: Text(
                                    currency['c_name'],
                                    style: const TextStyle(
                                        fontWeight: FontWeight.bold),
                                  ),
                                  subtitle:
                                      Text('رقم: ${currency['c_id']}'),
                                  onTap: () => _editCurrencyDialog(
                                    currency['c_id'],
                                    currency['c_name'],
                                  ),
                                  trailing: IconButton(
                                    icon: const Icon(Icons.delete,
                                        color: Colors.red),
                                    onPressed: () =>
                                        _deleteCurrencyDialog(currency['c_id']),
                                  ),
                                ),
                              );
                            },
                          ),
                  ),
                ],
              ),
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addCurrencyDialog,
        backgroundColor: Colors.green,
        child: const Icon(Icons.add),
      ),
    );
  }
}



// ignore_for_file: file_names

import 'Database.dart';




/// A class containing external functions for common database operations.
///
/// This helps keep the main DatabaseHelper class clean and focused on
/// initialization, while providing a clear API for interacting with the data.
class DatabaseOperations {
  /// Inserts a new currency record into the 'Currency_tbl'.
  static Future<int> insertCurrency(String cName) async {
    final db = await DatabaseHelper().database;
    return await db.insert(
      'Currency_tbl',
      {'c_name': cName},
    );
  }

  /// Inserts a new category record into the 'gategory_tbl'.
  static Future<int> insertCategory(String ctgryName, int isEnabled) async {
    final db = await DatabaseHelper().database;
    return await db.insert(
      'gategory_tbl',
      {'ctgry_name': ctgryName, 'is_enabled': isEnabled},
    );
  }

  /// Inserts a new details record into the 'details_tbl'.
  static Future<int> insertDetails(Map<String, dynamic> details) async {
    final db = await DatabaseHelper().database;
    return await db.insert(
      'details_tbl',
      details,
    );
  }




  /// عرض البيانات للعملات  والفئات  " التصانيف " 
  

  /// Retrieves all currency records from the 'Currency_tbl'.
  static Future<List<Map<String, dynamic>>> getCurrencies() async {
    final db = await DatabaseHelper().database;
    return await db.query('Currency_tbl');
  }

  /// Retrieves all category records from the 'gategory_tbl'.
  static Future<List<Map<String, dynamic>>> getCategories() async {
    final db = await DatabaseHelper().database;
    return await db.query('gategory_tbl');
  }
  


  // --- عمليات التعديل (Update) ---
  
  /// Updates a currency record in the 'Currency_tbl'.
  static Future<int> updateCurrency(int id, String newName) async {
    final db = await DatabaseHelper().database;
    return await db.update(
      'Currency_tbl',
      {'c_name': newName},
      where: 'c_id = ?',
      whereArgs: [id],
    );
  }

  /// Updates a category record in the 'gategory_tbl'.
  static Future<int> updateCategory(int id, String newName, int newIsEnabled) async {
    final db = await DatabaseHelper().database;
    return await db.update(
      'gategory_tbl',
      {'ctgry_name': newName, 'is_enabled': newIsEnabled},
      where: 'ctgry_no = ?',
      whereArgs: [id],
    );
  }

  // --- عمليات الحذف (Delete) ---
  
  /// Deletes a currency record from the 'Currency_tbl' by ID.
  static Future<int> deleteCurrency(int id) async {
    final db = await DatabaseHelper().database;
    return await db.delete(
      'Currency_tbl',
      where: 'c_id = ?',
      whereArgs: [id],
    );
  }

  /// Deletes a category record from the 'gategory_tbl' by ID.
  static Future<int> deleteCategory(int id) async {
    final db = await DatabaseHelper().database;
    return await db.delete(
      'gategory_tbl',
      where: 'ctgry_no = ?',
      whereArgs: [id],
    );
  }
  
}
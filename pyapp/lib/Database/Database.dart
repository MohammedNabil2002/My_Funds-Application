// ignore_for_file: file_names, depend_on_referenced_packages

import 'dart:io';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  factory DatabaseHelper() => _instance;
  static Database? _database;

  DatabaseHelper._internal();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    Directory documentsDirectory = await getApplicationDocumentsDirectory();
    String path = join(documentsDirectory.path, "my_database.db");
    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  Future _onCreate(Database db, int version) async {
    // إنشاء الجداول
    await db.execute('''
      CREATE TABLE IF NOT EXISTS "Currency_tbl" (
        "c_id"	INTEGER UNIQUE,
        "c_name"	TEXT NOT NULL UNIQUE,
        PRIMARY KEY("c_id" AUTOINCREMENT)
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS "gategory_tbl" (
        "ctgry_no"	INTEGER UNIQUE,
        "ctgry_name"	TEXT UNIQUE,
        "is_enabled"	INTEGER DEFAULT 1,
        PRIMARY KEY("ctgry_no" AUTOINCREMENT)
      )
    ''');
    
    await db.execute('''
      CREATE TABLE IF NOT EXISTS "accounts_tbl" (
        "account_name"	TEXT,
        "ctgry_no"	INTEGER,
        "total_balance"	NUMERIC DEFAULT 0,
        "trans_date"	DATETIME,
        "account_no"	INTEGER UNIQUE,
        "mobile"	TEXT,
        "alarm_date"	TEXT,
        "alram_req_id"	INTEGER,
        "alarm_status"	TEXT DEFAULT 'false',
        CONSTRAINT "UC_accounts_tbl" UNIQUE("account_name","ctgry_no"),
        PRIMARY KEY("account_name","ctgry_no","account_no"),
        CONSTRAINT "fk_ctgry_no" FOREIGN KEY("ctgry_no") REFERENCES "gategory_tbl"("ctgry_no") ON DELETE CASCADE ON UPDATE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS "account_limit_tbl" (
        "l_trans_id"	INTEGER,
        "c_id"	INTEGER,
        "account_no"	INTEGER,
        "account_name"	TEXT,
        "credit_limit_enbled"	TEXT DEFAULT 'false',
        "debit_limit_enbled"	TEXT DEFAULT 'false',
        "credit_limit"	NUMERIC,
        "debit_limit"	NUMERIC,
        PRIMARY KEY("l_trans_id" AUTOINCREMENT),
        CONSTRAINT "fk_account_no" FOREIGN KEY("account_no") REFERENCES "accounts_tbl"("account_no") ON DELETE CASCADE ON UPDATE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS "details_tbl" (
        "account_no"	INTEGER,
        "amount"	NUMERIC,
        "trans_date"	DATETIME,
        "details"	TEXT,
        "trans_id"	INTEGER,
        "total_balance"	NUMERIC,
        "transfer_id"	INTEGER,
        "tranfer_account_no"	INTEGER,
        "img_path"	TEXT,
        "c_id"	INTEGER DEFAULT 1,
        PRIMARY KEY("trans_id" AUTOINCREMENT),
        CONSTRAINT "fk_account_no" FOREIGN KEY("account_no") REFERENCES "accounts_tbl"("account_no") ON DELETE CASCADE ON UPDATE CASCADE,
        CONSTRAINT "fk_c_id" FOREIGN KEY("c_id") REFERENCES "Currency_tbl"("c_id")
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS "alarm_tbl" (
        "account_name"	TEXT,
        "c_name"	TEXT,
        "ctgry_no"	INTEGER,
        "total_balance"	NUMERIC DEFAULT 0,
        "trans_date"	DATETIME,
        "account_no"	INTEGER UNIQUE,
        "mobile"	TEXT,
        "alarm_date"	TEXT,
        "alram_req_id"	INTEGER,
        "alarm_status"	TEXT DEFAULT 'false',
        "c_id"	INTEGER
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS "android_metadata" (
        "locale"	TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS "app_info_tbl" (
        "app_name"	TEXT,
        "app_version"	TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS "notification_preferences_tbl" (
        "account_no"	INTEGER,
        "notification_type"	INTEGER,
        "send_via"	INTEGER,
        "shr_btn_aply_auto"	INTEGER,
        PRIMARY KEY("account_no"),
        FOREIGN KEY("account_no") REFERENCES "accounts_tbl"("account_no") ON DELETE CASCADE
      )
    ''');

    // إدراج البيانات الأولية
    await db.execute('''INSERT INTO "Currency_tbl" ("c_name") VALUES ('محلي');''');
    await db.execute('''INSERT INTO "gategory_tbl" ("ctgry_name", "is_enabled") VALUES ('عام', 1);''');

    // إنشاء الفهارس
    await db.execute('''
      CREATE INDEX IF NOT EXISTS "idx_account_limit_tbl_account_no" ON "account_limit_tbl" (
        "account_no"
      )
    ''');

    await db.execute('''
      CREATE INDEX IF NOT EXISTS "idx_accounts_account_no" ON "accounts_tbl" (
        "account_no"
      )
    ''');

    await db.execute('''
      CREATE INDEX IF NOT EXISTS "idx_accounts_ctgry_no" ON "accounts_tbl" (
        "ctgry_no", "total_balance", "account_name"
      )
    ''');

    await db.execute('''
      CREATE INDEX IF NOT EXISTS "idx_currency_c_id" ON "Currency_tbl" (
        "c_id"
      )
    ''');

    await db.execute('''
      CREATE INDEX IF NOT EXISTS "idx_details_account_c_date" ON "details_tbl" (
        "account_no", "c_id", "trans_date", "amount", "details"
      )
    ''');

    await db.execute('''
      CREATE INDEX IF NOT EXISTS "idx_details_tbl_c_id" ON "details_tbl" (
        "c_id"
      )
    ''');
    
    await db.execute('''
      CREATE INDEX IF NOT EXISTS "idx_gategory_ctgry_no" ON "gategory_tbl" (
        "ctgry_no"
      )
    ''');
  }

  Future _onUpgrade(Database db, int oldVersion, int newVersion) async {
    // هنا يمكنك إضافة منطق الترقية إذا قمت بتغيير هيكل قاعدة البيانات في المستقبل
  }

  // يمكنك إضافة دوال CRUD (Create, Read, Update, Delete) هنا
  // مثال:
  // Future<int> insertCategory(Map<String, dynamic> row) async {
  //   Database db = await _instance.database;
  //   return await db.insert('gategory_tbl', row);
  // }
}

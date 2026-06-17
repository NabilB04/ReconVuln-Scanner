// services/db_service.dart
// SQLite wrapper untuk menyimpan dan mengambil scan history (Phase 3).

import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/scan_history.dart';
import '../models/scan_result.dart';

class DbService {
  static Database? _db;

  static Future<Database> get database async {
    _db ??= await _initDb();
    return _db!;
  }

  static Future<Database> _initDb() async {
    final dbPath = await getDatabasesPath();
    final path   = join(dbPath, 'reconvuln.db');

    return openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE scan_history (
            id               INTEGER PRIMARY KEY AUTOINCREMENT,
            target           TEXT NOT NULL,
            input_url        TEXT NOT NULL,
            scan_time        TEXT NOT NULL,
            risk_score       REAL NOT NULL,
            risk_level       TEXT NOT NULL,
            executive_summary TEXT NOT NULL,
            vuln_count       INTEGER NOT NULL,
            raw_json         TEXT NOT NULL
          )
        ''');
      },
    );
  }

  // ── Save scan result ──────────────────────────────────────
  static Future<int> saveScan(ScanResult result, String rawJson) async {
    final db = await database;
    return db.insert(
      'scan_history',
      ScanHistory(
        target:           result.target,
        inputUrl:         result.inputUrl,
        scanTime:         result.scanTime,
        riskScore:        result.riskScore,
        riskLevel:        result.riskLevel,
        executiveSummary: result.executiveSummary,
        vulnCount:        result.vulnerabilities.length,
        rawJson:          rawJson,
      ).toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // ── Get all history (newest first) ───────────────────────
  static Future<List<ScanHistory>> getAllHistory() async {
    final db   = await database;
    final maps = await db.query(
      'scan_history',
      orderBy: 'scan_time DESC',
    );
    return maps.map(ScanHistory.fromMap).toList();
  }

  // ── Get single history detail ─────────────────────────────
  static Future<ScanHistory?> getById(int id) async {
    final db   = await database;
    final maps = await db.query(
      'scan_history',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    return maps.isNotEmpty ? ScanHistory.fromMap(maps.first) : null;
  }

  // ── Delete single entry ───────────────────────────────────
  static Future<void> deleteById(int id) async {
    final db = await database;
    await db.delete('scan_history', where: 'id = ?', whereArgs: [id]);
  }

  // ── Clear all history ─────────────────────────────────────
  static Future<void> clearAll() async {
    final db = await database;
    await db.delete('scan_history');
  }

  // ── Count total scans ─────────────────────────────────────
  static Future<int> countScans() async {
    final db     = await database;
    final result = await db.rawQuery('SELECT COUNT(*) as count FROM scan_history');
    return result.first['count'] as int;
  }
}

import 'dart:convert';
import 'package:get/get.dart';
import 'package:path/path.dart';
import 'package:random_select/db_select/select_entity.dart';
import 'package:sqflite/sqflite.dart';

class DBSelect extends GetxService {
  late Database dbBase;

  Future<DBSelect> init() async {
    await createSelectDB();
    return this;
  }

  createSelectDB() async {
    var dbPath = await getDatabasesPath();
    String path = join(dbPath, 'select.db');

    dbBase = await openDatabase(path, version: 3,
        onCreate: (Database db, int version) async {
          await createProjectTable(db);
          await createRecordsTable(db);
          await createCategoriesTable(db);
        },
        onUpgrade: (Database db, int oldVersion, int newVersion) async {
          if (oldVersion < 2) {
            try {
              await db.execute('ALTER TABLE project ADD COLUMN weights TEXT');
              await db.execute('ALTER TABLE project ADD COLUMN useWeight INTEGER DEFAULT 0');
              await db.execute('ALTER TABLE project ADD COLUMN excludeRecentCount INTEGER DEFAULT 0');
            } catch (e) {
            }
          }
          if (oldVersion < 3) {
            try {
              await db.execute('ALTER TABLE project ADD COLUMN category TEXT');
              await db.execute('ALTER TABLE project ADD COLUMN tags TEXT');
              await createCategoriesTable(db);
            } catch (e) {
            }
          }
        });
  }

  createProjectTable(Database db) async {
    await db.execute(
        'CREATE TABLE IF NOT EXISTS project (id INTEGER PRIMARY KEY, createdTime TEXT, name TEXT, list TEXT, weights TEXT, useWeight INTEGER DEFAULT 0, excludeRecentCount INTEGER DEFAULT 0, category TEXT, tags TEXT)');
  }

  createRecordsTable(Database db) async {
    await db.execute(
        'CREATE TABLE IF NOT EXISTS records (id INTEGER PRIMARY KEY, createdTime TEXT, name TEXT, content TEXT)');
  }

  createCategoriesTable(Database db) async {
    await db.execute(
        'CREATE TABLE IF NOT EXISTS categories (id INTEGER PRIMARY KEY, name TEXT UNIQUE, color TEXT, createdTime TEXT)');
  }

  insertProject(ProjectEntity entity) async {
    final id = await dbBase.insert('project', {
      'createdTime': entity.createdTime.toIso8601String(),
      'name': entity.name,
      'list': jsonEncode(entity.list),
      if (entity.weights != null) 'weights': jsonEncode(entity.weights),
      'useWeight': entity.useWeight ? 1 : 0,
      'excludeRecentCount': entity.excludeRecentCount,
      if (entity.category != null) 'category': entity.category,
      if (entity.tags != null && entity.tags!.isNotEmpty) 'tags': jsonEncode(entity.tags),
    });
    return id;
  }

  updateProject(ProjectEntity entity) async {
    await dbBase.update('project', {
      'name': entity.name,
      'list': jsonEncode(entity.list),
      if (entity.weights != null) 'weights': jsonEncode(entity.weights),
      'useWeight': entity.useWeight ? 1 : 0,
      'excludeRecentCount': entity.excludeRecentCount,
      if (entity.category != null) 'category': entity.category,
      if (entity.tags != null && entity.tags!.isNotEmpty) 'tags': jsonEncode(entity.tags),
    }, where: 'id = ?', whereArgs: [entity.id]);
  }

  deleteProject(int id) async {
    await dbBase.delete('project', where: 'id = ?', whereArgs: [id]);
  }

  insertRecords(RecordEntity entity) async {
    final id = await dbBase.insert('records', {
      'createdTime': entity.createdTime.toIso8601String(),
      'name': entity.name,
      'content': entity.content,
    });
    return id;
  }

  cleanRecordsData() async {
    await dbBase.delete('records');
  }

  Future<List<ProjectEntity>> getProjectAllData() async {
    var result = await dbBase.query('project', orderBy: 'createdTime DESC');
    return result.map((e) => ProjectEntity.fromJson(e)).toList();
  }

  Future<List<RecordEntity>> getRecordsAllData() async {
    var result = await dbBase.query('records', orderBy: 'createdTime DESC');
    return result.map((e) => RecordEntity.fromJson(e)).toList();
  }

  Future<List<RecordEntity>> getRecentRecordsByProject(String projectName, int count) async {
    var result = await dbBase.query(
      'records',
      where: 'name = ?',
      whereArgs: [projectName],
      orderBy: 'createdTime DESC',
      limit: count,
    );
    return result.map((e) => RecordEntity.fromJson(e)).toList();
  }

  Future<Map<String, int>> getRecordStatistics(String projectName) async {
    var result = await dbBase.query(
      'records',
      where: 'name = ?',
      whereArgs: [projectName],
    );
    final Map<String, int> stats = {};
    for (var record in result) {
      final content = record['content'] as String;
      stats[content] = (stats[content] ?? 0) + 1;
    }
    return stats;
  }

  Future<List<ProjectEntity>> getProjectsByCategory(String? category) async {
    if (category == null || category.isEmpty) {
      return await getProjectAllData();
    }
    var result = await dbBase.query(
      'project',
      where: 'category = ?',
      whereArgs: [category],
      orderBy: 'createdTime DESC',
    );
    return result.map((e) => ProjectEntity.fromJson(e)).toList();
  }

  Future<List<String>> getAllCategories() async {
    var result = await dbBase.rawQuery(
      'SELECT DISTINCT category FROM project WHERE category IS NOT NULL AND category != ""',
    );
    return result.map((e) => e['category'] as String).toList();
  }

  Future<List<ProjectEntity>> searchProjects(String query) async {
    var result = await dbBase.query(
      'project',
      where: 'name LIKE ? OR category LIKE ?',
      whereArgs: ['%$query%', '%$query%'],
      orderBy: 'createdTime DESC',
    );
    return result.map((e) => ProjectEntity.fromJson(e)).toList();
  }
}

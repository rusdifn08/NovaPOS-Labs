import 'database_schema.dart';

abstract interface class LocalDatabase {
  int get version;
  Set<String> get tableNames;
  Future<void> initialize();
  Future<void> insert(String table, Map<String, Object?> row);
  Future<void> update(
      String table, String key, Object value, Map<String, Object?> row);
  Future<List<Map<String, Object?>>> query(String table);
}

class InMemoryLocalDatabase implements LocalDatabase {
  final Map<String, List<Map<String, Object?>>> _tables = {};
  @override
  int get version => DatabaseSchema.version;
  @override
  Set<String> get tableNames => _tables.keys.toSet();
  @override
  Future<void> initialize() async {
    for (final table in DatabaseSchema.tables.keys) {
      _tables.putIfAbsent(table, () => []);
    }
  }

  @override
  Future<void> insert(String table, Map<String, Object?> row) async {
    if (!_tables.containsKey(table))
      throw ArgumentError('Unknown table: $table');
    _tables[table]!.add(Map.unmodifiable(Map<String, Object?>.from(row)));
  }

  @override
  Future<void> update(
      String table, String key, Object value, Map<String, Object?> row) async {
    if (!_tables.containsKey(table))
      throw ArgumentError('Unknown table: $table');
    final index = _tables[table]!.indexWhere((item) => item[key] == value);
    if (index < 0) throw StateError('Row not found: $value');
    _tables[table]![index] = Map.unmodifiable(Map<String, Object?>.from(row));
  }

  @override
  Future<List<Map<String, Object?>>> query(String table) async {
    if (!_tables.containsKey(table))
      throw ArgumentError('Unknown table: $table');
    return List.unmodifiable(_tables[table]!);
  }
}

import 'package:smartpark/core/supabase/supabase_gateway.dart';

/// Rows reused when a staff page is opened again shortly after. Any write or
/// live database change starts a new generation, which discards them.
final _cache = <String, ({DateTime at, int generation, List<Map<String, dynamic>> rows})>{};
const _fresh = Duration(seconds: 45);

Future<List<Map<String, dynamic>>> staffRows(
  String table, {
  String columns = '*',
  String? orderBy,
  int limit = 100,
  bool descending = true,
  Map<String, Object> equals = const {},
}) async {
  final client = SupabaseGateway.requireClientOrNull();
  final key = [
    client?.auth.currentUser?.id,
    table,
    columns,
    orderBy,
    limit,
    descending,
    for (final entry in equals.entries) '${entry.key}=${entry.value}',
  ].join('|');
  final hit = _cache[key];
  if (hit != null &&
      hit.generation == SupabaseGateway.changeGeneration &&
      DateTime.now().difference(hit.at) < _fresh) {
    return [for (final row in hit.rows) Map<String, dynamic>.of(row)];
  }
  final generation = SupabaseGateway.changeGeneration;
  final rows = await SupabaseGateway.guard(read: true, () async {
    final client = SupabaseGateway.requireClient();
    dynamic query = client.from(table).select(columns);
    for (final entry in equals.entries) {
      query = query.eq(entry.key, entry.value);
    }
    final rows = orderBy == null
        ? await query.limit(limit)
        : await query.order(orderBy, ascending: !descending).limit(limit);
    return [for (final row in rows) Map<String, dynamic>.from(row as Map)];
  });
  // Rows fetched while something changed may already be stale; do not keep them.
  if (generation == SupabaseGateway.changeGeneration) {
    if (_cache.length > 64) _cache.clear();
    _cache[key] = (at: DateTime.now(), generation: generation, rows: rows);
  }
  return [for (final row in rows) Map<String, dynamic>.of(row)];
}

Future<Map<String, dynamic>?> staffOne(String table, String id) async {
  final rows = await staffRows(table, equals: {'id': id}, limit: 1);
  return rows.isEmpty ? null : rows.first;
}

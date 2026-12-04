import 'package:smartpark/core/supabase/supabase_gateway.dart';

Future<List<Map<String, dynamic>>> staffRows(
  String table, {
  String columns = '*',
  String? orderBy,
  int limit = 100,
  bool descending = true,
  Map<String, Object> equals = const {},
}) {
  return SupabaseGateway.guard(() async {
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
}

Future<Map<String, dynamic>?> staffOne(String table, String id) async {
  final rows = await staffRows(table, equals: {'id': id}, limit: 1);
  return rows.isEmpty ? null : rows.first;
}

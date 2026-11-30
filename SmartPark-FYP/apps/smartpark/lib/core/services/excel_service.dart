class ExcelService {
  const ExcelService();

  Future<List<int>> exportRows({
    required String sheetName,
    required List<String> headers,
    required List<List<Object?>> rows,
  }) {
    throw UnimplementedError(
      'Spreadsheet export is not implemented in Phase 1.',
    );
  }
}

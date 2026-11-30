class PaginationModel {
  const PaginationModel({
    required this.page,
    required this.pageSize,
    required this.total,
  });

  final int page;
  final int pageSize;
  final int total;

  int get pageCount {
    if (pageSize <= 0) {
      return 1;
    }
    final pages = (total / pageSize).ceil();
    return pages == 0 ? 1 : pages;
  }
}

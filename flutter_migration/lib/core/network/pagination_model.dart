class PaginationModel<T> {
  const PaginationModel({
    required this.content,
    required this.page,
    required this.size,
    required this.total,
    required this.totalPages,
    required this.hasNextPage,
    required this.hasPrevPage,
  });

  final List<T> content;
  final int page;
  final int size;
  final int total;
  final int totalPages;
  final bool hasNextPage;
  final bool hasPrevPage;

  factory PaginationModel.fromJson(
    Map<String, dynamic> json,
    T Function(Map<String, dynamic> json) fromItem,
  ) {
    final rawContent = (json['content'] as List<dynamic>? ?? <dynamic>[])
        .whereType<Map<String, dynamic>>()
        .map(fromItem)
        .toList();

    return PaginationModel(
      content: rawContent,
      page: json['page'] as int? ?? 1,
      size: json['size'] as int? ?? 10,
      total: json['total'] as int? ?? 0,
      totalPages: json['totalPages'] as int? ?? 0,
      hasNextPage: json['hasNextPage'] as bool? ?? false,
      hasPrevPage: json['hasPrevPage'] as bool? ?? false,
    );
  }
}

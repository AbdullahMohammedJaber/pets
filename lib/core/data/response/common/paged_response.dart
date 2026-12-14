/// `data` of a paged list endpoint:
/// `{items, totalCount, pageNumber, pageSize, totalPages}`.
class PagedResponse<T> {
  final List<T> items;
  final int totalCount;
  final int pageNumber;
  final int pageSize;
  final int totalPages;

  const PagedResponse({
    required this.items,
    this.totalCount = 0,
    this.pageNumber = 1,
    this.pageSize = 0,
    this.totalPages = 0,
  });

  bool get hasMore => pageNumber < totalPages;

  /// [json] is either the whole envelope `{success, ..., data}` or its `data`.
  factory PagedResponse.fromJson(
    dynamic json,
    T Function(Map<String, dynamic> json) parse,
  ) {
    final data = json is Map && json['data'] is Map ? json['data'] : json;
    int integer(dynamic value) =>
        value is int ? value : int.tryParse('${value ?? ''}') ?? 0;

    final items = data is Map ? data['items'] : data;
    return PagedResponse(
      items: [
        for (final item in items as List? ?? const [])
          parse(Map<String, dynamic>.from(item)),
      ],
      totalCount: data is Map ? integer(data['totalCount']) : 0,
      pageNumber: data is Map ? integer(data['pageNumber']) : 1,
      pageSize: data is Map ? integer(data['pageSize']) : 0,
      totalPages: data is Map ? integer(data['totalPages']) : 0,
    );
  }
}

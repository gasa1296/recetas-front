class PaginationMeta {
  final int currentPage;
  final int lastPage;
  final int perPage;
  final int total;
  final int? from;
  final int? to;

  PaginationMeta({
    this.currentPage = 1,
    this.lastPage = 1,
    this.perPage = 0,
    this.total = 0,
    this.from,
    this.to,
  });

  bool get hasNext => currentPage < lastPage;

  bool get hasPrevious => currentPage > 1;

  factory PaginationMeta.fromJson(Map<String, dynamic>? json) {
    if (json == null) return PaginationMeta();
    return PaginationMeta(
      currentPage: json['current_page'] ?? 1,
      lastPage: json['last_page'] ?? 1,
      perPage: json['per_page'] ?? 0,
      total: json['total'] ?? 0,
      from: json['from'],
      to: json['to'],
    );
  }
}

class Paged<T> {
  final List<T> items;
  final PaginationMeta meta;

  Paged({required this.items, required this.meta});
}

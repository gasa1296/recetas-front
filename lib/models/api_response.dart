class ApiResponse<T> {
  final bool success;
  final String message;
  final T data;
  final dynamic meta;
  final dynamic links;

  ApiResponse({
    required this.success,
    required this.message,
    required this.data,
    this.meta,
    this.links,
  });

  factory ApiResponse.fromJson(Map<String, dynamic> json, T Function(dynamic) fromData) {
    return ApiResponse(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      data: fromData(json['data']),
      meta: json['meta'],
      links: json['links'],
    );
  }
}

/// Generic API response model matching backend format
class ApiResponse<T> {
  final bool success;
  final String message;
  final T? data;
  final String? error;

  ApiResponse({
    required this.success,
    required this.message,
    this.data,
    this.error,
  });

  factory ApiResponse.fromJson(
    Map<String, dynamic> json,
    T Function(dynamic)? fromJsonT,
  ) {
    return ApiResponse<T>(
      success: json['success'] as bool,
      message: json['message'] as String? ?? '',
      data: json['data'] != null && fromJsonT != null
          ? fromJsonT(json['data'])
          : json['data'] as T?,
      error: json['error'] as String?,
    );
  }

  bool get isSuccess => success && error == null;
  bool get isError => !success || error != null;
}

/// Paginated response model matching backend format
/// Note: Backend returns items: null (not []) when empty
class PaginatedResponse<T> {
  final List<T>? items;
  final int total;
  final int page;
  final int limit;
  final int totalPages;
  final bool hasMore;

  PaginatedResponse({
    this.items,
    required this.total,
    required this.page,
    required this.limit,
    required this.totalPages,
    required this.hasMore,
  });

  factory PaginatedResponse.fromJson(
    Map<String, dynamic> json,
    T Function(Map<String, dynamic>) fromJsonT,
  ) {
    final itemsJson = json['items'];
    List<T>? items;

    // Handle null items (backend returns null for empty list)
    if (itemsJson != null && itemsJson is List) {
      items = itemsJson
          .map((item) => fromJsonT(item as Map<String, dynamic>))
          .toList();
    }

    final page = json['page'] as int? ?? 1;
    final totalPages = json['total_pages'] as int? ?? 0;

    return PaginatedResponse<T>(
      items: items,
      total: json['total'] as int? ?? 0,
      page: page,
      limit: json['limit'] as int? ?? 20,
      totalPages: totalPages,
      hasMore: json['has_more'] as bool? ?? (page < totalPages),
    );
  }

  bool get isEmpty => items == null || items!.isEmpty;
  bool get isNotEmpty => items != null && items!.isNotEmpty;
}

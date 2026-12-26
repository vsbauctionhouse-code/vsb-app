class MySellResponse {
  MySellResponse({
    this.code = 0,
    this.message = '',
    this.items = const [],
    this.totalPages = 0,
  });

  final int code;
  final String message;
  final List<MySellItem> items;
  final int totalPages;

  factory MySellResponse.fromJson(Map<String, dynamic> json) {
    final data = json['data'];
    final list = data is Map ? data['data'] : null;
    return MySellResponse(
      code: json['code'] ?? 0,
      message: json['message'] ?? '',
      items: list is List
          ? list.map((x) => MySellItem.fromJson(x as Map<String, dynamic>)).toList()
          : [],
      totalPages: data is Map ? data['totalPages'] ?? 0 : 0,
    );
  }
}

class MySellItem {
  MySellItem({
    this.id = '',
    this.categoryName = '',
    this.sellType = '',
    this.status = '',
    this.adminMessage = '',
    this.description = '',
    this.country = '',
    this.acquiredFrom = '',
    this.listingPeriod = '',
    this.photos = const [],
    this.addedDate,
  });

  final String id;
  final String categoryName;
  final String sellType;
  final String status;
  final String adminMessage;
  final String description;
  final String country;
  final String acquiredFrom;
  final String listingPeriod;
  final List<String> photos;
  final DateTime? addedDate;

  factory MySellItem.fromJson(Map<String, dynamic> json) {
    return MySellItem(
      id: json['_id'] ?? '',
      categoryName: json['categoryName'] ?? '',
      sellType: json['sellType'] ?? '',
      status: json['status'] ?? '',
      adminMessage: json['adminMessage'] ?? '',
      description: json['description'] ?? '',
      country: json['country'] ?? '',
      acquiredFrom: json['acquiredFrom'] ?? '',
      listingPeriod: json['listingPeriod'] ?? '',
      photos: List<String>.from(json['photos'] ?? const []),
      addedDate: DateTime.tryParse(json['addedDate'] ?? ''),
    );
  }
}

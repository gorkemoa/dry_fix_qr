int _int(dynamic v) => v is num ? v.toInt() : int.tryParse('$v') ?? 0;

class HistoryResponse {
  final bool success;
  final List<HistoryItem> data;
  final HistoryMeta meta;

  HistoryResponse({
    required this.success,
    required this.data,
    required this.meta,
  });

  factory HistoryResponse.fromJson(Map<String, dynamic> json) {
    return HistoryResponse(
      success: json['success'] == true,
      data: (json['data'] as List? ?? const [])
          .whereType<Map>()
          .map((e) => HistoryItem.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
      meta: HistoryMeta.fromJson(
        json['meta'] is Map
            ? Map<String, dynamic>.from(json['meta'])
            : const <String, dynamic>{},
      ),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'success': success,
      'data': data.map((e) => e.toJson()).toList(),
      'meta': meta.toJson(),
    };
  }
}

class HistoryItem {
  final int id;
  final String direction;
  final int tokenAmount;
  final String reason;
  final String note;
  final QrModel? qr;
  final int? orderId;
  final String createdAt;

  HistoryItem({
    required this.id,
    required this.direction,
    required this.tokenAmount,
    required this.reason,
    required this.note,
    this.qr,
    this.orderId,
    required this.createdAt,
  });

  factory HistoryItem.fromJson(Map<String, dynamic> json) {
    return HistoryItem(
      id: _int(json['id']),
      direction: json['direction'] as String? ?? 'credit',
      tokenAmount: _int(json['token_amount']),
      reason: json['reason'] as String? ?? '',
      note: json['note'] as String? ?? '',
      qr: json['qr'] is Map
          ? QrModel.fromJson(Map<String, dynamic>.from(json['qr']))
          : null,
      orderId: json['order_id'] == null ? null : _int(json['order_id']),
      createdAt: json['created_at'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'direction': direction,
      'token_amount': tokenAmount,
      'reason': reason,
      'note': note,
      'qr': qr?.toJson(),
      'order_id': orderId,
      'created_at': createdAt,
    };
  }
}

class QrModel {
  final int id;
  final String code;
  final int productId;

  /// Kampanya ödülü hareketlerinde `null` gelebilir.
  final ProductModel? product;

  QrModel({
    required this.id,
    required this.code,
    required this.productId,
    this.product,
  });

  factory QrModel.fromJson(Map<String, dynamic> json) {
    return QrModel(
      id: _int(json['id']),
      code: json['code'] as String? ?? '',
      productId: _int(json['product_id']),
      product: json['product'] is Map
          ? ProductModel.fromJson(Map<String, dynamic>.from(json['product']))
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'code': code,
      'product_id': productId,
      'product': product?.toJson(),
    };
  }
}

class ProductModel {
  final int id;
  final String name;
  final String image;

  ProductModel({required this.id, required this.name, required this.image});

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    return ProductModel(
      id: _int(json['id']),
      name: json['name'] as String? ?? '',
      image: json['image'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {'id': id, 'name': name, 'image': image};
  }
}

class HistoryMeta {
  final int currentPage;
  final int perPage;
  final int total;
  final int lastPage;

  HistoryMeta({
    required this.currentPage,
    required this.perPage,
    required this.total,
    required this.lastPage,
  });

  factory HistoryMeta.fromJson(Map<String, dynamic> json) {
    return HistoryMeta(
      currentPage: json['current_page'] == null ? 1 : _int(json['current_page']),
      perPage: _int(json['per_page']),
      total: _int(json['total']),
      lastPage: json['last_page'] == null ? 1 : _int(json['last_page']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'current_page': currentPage,
      'per_page': perPage,
      'total': total,
      'last_page': lastPage,
    };
  }
}

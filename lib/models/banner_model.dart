int _int(dynamic v) => v is num ? v.toInt() : int.tryParse('$v') ?? 0;

class BannerProductModel {
  final int id;
  final String name;
  final String image;
  final String price;
  final int tokenPrice;

  BannerProductModel({
    required this.id,
    required this.name,
    required this.image,
    required this.price,
    required this.tokenPrice,
  });

  factory BannerProductModel.fromJson(Map<String, dynamic> json) {
    return BannerProductModel(
      id: _int(json['id']),
      name: json['name'] as String? ?? '',
      image: json['image'] as String? ?? '',
      price: json['price']?.toString() ?? '',
      tokenPrice: _int(json['token_price']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'image': image,
      'price': price,
      'token_price': tokenPrice,
    };
  }
}

class BannerModel {
  final int id;
  final String title;
  final String image;
  final int productId;
  final int sortOrder;
  final int clickCount;
  final String startsAt;
  final String endsAt;
  final BannerProductModel? product;

  BannerModel({
    required this.id,
    required this.title,
    required this.image,
    required this.productId,
    required this.sortOrder,
    required this.clickCount,
    required this.startsAt,
    required this.endsAt,
    this.product,
  });

  factory BannerModel.fromJson(Map<String, dynamic> json) {
    return BannerModel(
      id: _int(json['id']),
      title: json['title'] as String? ?? '',
      image: json['image'] as String? ?? '',
      productId: _int(json['product_id']),
      sortOrder: _int(json['sort_order']),
      clickCount: _int(json['click_count']),
      // Panelde "Sınırsız" seçilen tarihler null gelir; boş metin = sınırsız.
      startsAt: json['starts_at'] as String? ?? '',
      endsAt: json['ends_at'] as String? ?? '',
      product: json['product'] is Map
          ? BannerProductModel.fromJson(
              Map<String, dynamic>.from(json['product'] as Map),
            )
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'image': image,
      'product_id': productId,
      'sort_order': sortOrder,
      'click_count': clickCount,
      'starts_at': startsAt,
      'ends_at': endsAt,
      'product': product?.toJson(),
    };
  }
}

class BannerResponse {
  final List<BannerModel> data;
  final bool success;

  BannerResponse({required this.data, required this.success});

  factory BannerResponse.fromJson(Map<String, dynamic> json) {
    return BannerResponse(
      data: (json['data'] as List? ?? const [])
          .whereType<Map>()
          .map((e) => BannerModel.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
      success: json['success'] == true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'data': data.map((e) => e.toJson()).toList(),
      'success': success,
    };
  }
}

class Phone {
  final dynamic id; // can be int or String (UUID)
  final String model;
  final String brand;
  final String imageUrl;
  final double price;
  final String description;
  final double rating;
  final double ram;
  final double storage;

  Phone({
    required this.id,
    required this.model,
    required this.brand,
    required this.imageUrl,
    required this.price,
    required this.description,
    required this.rating,
    required this.ram,
    required this.storage,
  });

  factory Phone.fromJson(Map<String, dynamic> json) {
    final rawId = json['id'];
    dynamic finalId;

    // Haddii backend id uu yahay integer, isticmaal integer
    if (rawId != null && int.tryParse(rawId.toString()) != null) {
      finalId = int.parse(rawId.toString());
    } else if (rawId != null && rawId.toString().isNotEmpty) {
      // haddii uu string yahay oo aanu integer ahayn (rare), ku isticmaal sida uu yahay
      finalId = rawId.toString();
    } else {
      // haddii id maqan yahay, abuur consistent ID based on brand and model
      final brand = json['Brand'] ?? json['brand'] ?? '';
      final model = json['Model'] ?? json['model_name'] ?? json['model'] ?? '';
      finalId = '${brand}_$model'
          .replaceAll(' ', '_')
          .replaceAll('.', '_')
          .toLowerCase();
    }

    final imageUrl =
        json['Image_URL'] ?? json['image_url'] ?? json['image'] ?? '';
    print(
        'DEBUG: Phone.fromJson - Brand: ${json['Brand'] ?? json['brand'] ?? ''}, Model: ${json['Model'] ?? json['model_name'] ?? json['model'] ?? ''}, ImageUrl: $imageUrl');

    return Phone(
      id: finalId,
      model: json['Model'] ?? json['model_name'] ?? json['model'] ?? '',
      brand: json['Brand'] ?? json['brand'] ?? '',
      imageUrl: imageUrl,
      price: (json['Price'] ?? json['price'] ?? 0).toDouble(),
      description: json['formatted_message'] ?? json['description'] ?? '',
      rating: (json['Rating'] ?? json['rating'] ?? 0).toDouble(),
      ram: double.tryParse(json['RAM']?.toString() ?? '') ?? 0,
      storage: double.tryParse(json['Storage']?.toString() ?? '') ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'model_name': model,
      'brand': brand,
      'image_url': imageUrl,
      'price': price,
      'description': description,
      'rating': rating,
      'ram': ram,
      'storage': storage,
    };
  }
}

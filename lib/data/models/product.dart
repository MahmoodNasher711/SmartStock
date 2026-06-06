class Product {
  int? id;
  int clientId;
  String name;
  String type;
  String? image;
  int quantity;
  String startDate;
  String endDate;
  String? barcode;

  Product({
    this.id,
    required this.clientId,
    required this.name,
    required this.type,
    this.image,
    required this.quantity,
    required this.startDate,
    required this.endDate,
    this.barcode,
  });

  /// CopyWith method for immutability
  Product copyWith({
    int? id,
    int? clientId,
    String? name,
    String? type,
    String? image,
    int? quantity,
    String? startDate,
    String? endDate,
    String? barcode,
  }) {
    return Product(
      id: id ?? this.id,
      clientId: clientId ?? this.clientId,
      name: name ?? this.name,
      type: type ?? this.type,
      image: image ?? this.image,
      quantity: quantity ?? this.quantity,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      barcode: barcode ?? this.barcode,
    );
  }

  /// Convert Product to a Map (for database storage)
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'clientId': clientId,
      'name': name,
      'type': type,
      'image': image,
      'quantity': quantity,
      'startDate': startDate,
      'endDate': endDate,
      'barcode': barcode,
    };
  }

  /// Create a Product from a database Map
  factory Product.fromMap(Map<String, dynamic> map) {
    return Product(
      id: map['id'],
      clientId: map['clientId'],
      name: map['name'],
      type: map['type'],
      image: map['image'] as String?,
      quantity: map['quantity'],
      startDate: map['startDate'],
      endDate: map['endDate'],
      barcode: map['barcode'] as String?,
    );
  }

  /// Convert Product to JSON
  Map<String, dynamic> toJson() {
    final json = {
      "id": id,
      "clientId": clientId,
      "name": name,
      "type": type,
      "quantity": quantity,
      "startDate": startDate,
      "endDate": endDate,
      "barcode": barcode,
    };

    // Add 'image' only if it's not null
    if (image != null) {
      json['image'] = image;
    }

    return json;
  }

  /// Create a Product from JSON
  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'],
      clientId: json['clientId'],
      name: json['name'],
      type: json['type'],
      image: json['image'] as String?,
      quantity: json['quantity'],
      startDate: json['startDate'],
      endDate: json['endDate'],
      barcode: json['barcode'] as String?,
    );
  }
}
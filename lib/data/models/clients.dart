import 'package:smartstock/data/models/product.dart';

class Client {
  int? id;
  String name;
  String company;
  String date;
  String? imageUrl;
  List<Product> products;

  Client({
    this.id,
    required this.name,
    required this.company,
    required this.date,
    this.imageUrl,
    this.products = const [],
  });

  /// CopyWith method for immutability
  Client copyWith({
    int? id,
    String? name,
    String? company,
    String? date,
    String? imageUrl,
    List<Product>? products,
  }) {
    return Client(
      id: id ?? this.id,
      name: name ?? this.name,
      company: company ?? this.company,
      date: date ?? this.date,
      imageUrl: imageUrl ?? this.imageUrl,
      products: products != null ? List.from(products) : List.from(this.products),
    );
  }

  /// Convert Client object to a Map for database storage
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'company': company,
      'date': date,
      'imageUrl': imageUrl,
    };
  }

  /// Create a Client object from a Map (excluding products)
  factory Client.fromMap(Map<String, dynamic> map) {
    return Client(
      id: map['id'],
      name: map['name'],
      company: map['company'],
      date: map['date'],
      imageUrl: map['imageUrl'],
    );
  }

  /// Convert Client object to JSON
  Map<String, dynamic> toJson() {
    return {
      "id": id,
      "name": name,
      "company": company,
      "date": date,
      "imageUrl": imageUrl,
    };
  }

  /// Create a Client object from JSON, including product list
  factory Client.fromJson(Map<String, dynamic> json) {
    return Client(
      id: json['id'],
      name: json['name'],
      company: json['company'],
      date: json['date'],
      imageUrl: json['imageUrl'],
      products: json['products'] != null
          ? List<Product>.from(json['products'].map((p) => Product.fromJson(p)))
          : [],
    );
  }
}
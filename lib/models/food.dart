class Food {
  final int? id;
  final String? createdAt;
  final String? foodDate;
  final String? foodMeal;
  final String? foodName;
  final double? foodPrice;
  final int? foodPerson;
  final String? foodImageUrl;

  Food({
    this.id,
    this.createdAt,
    this.foodDate,
    this.foodMeal,
    this.foodName,
    this.foodPrice,
    this.foodPerson,
    this.foodImageUrl,
  });

  factory Food.fromJson(Map<String, dynamic> json) {
    return Food(
      id: json['id'],
      createdAt: json['created_at'],
      foodDate: json['foodDate'],
      foodMeal: json['foodMeal'],
      foodName: json['foodName'],
      foodPrice: json['foodPrice'] != null
          ? double.tryParse(json['foodPrice'].toString())
          : null,
      foodPerson: json['foodPerson'],
      foodImageUrl: json['foodImageUrl'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'foodDate': foodDate,
      'foodMeal': foodMeal,
      'foodName': foodName,
      'foodPrice': foodPrice,
      'foodPerson': foodPerson,
      'foodImageUrl': foodImageUrl,
    };
  }
}

/// Video channel category item returned in `GET /fa/home/推荐`.
class CategoryModel {
  const CategoryModel({
    required this.name,
    required this.count,
  });

  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    final rawCount = json['count'];
    return CategoryModel(
      name: json['name']?.toString() ?? '',
      count: rawCount is int
          ? rawCount
          : int.tryParse(rawCount?.toString() ?? '') ?? 0,
    );
  }

  final String name;
  final int count;
}

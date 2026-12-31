import 'banner_model.dart';

/// Paginated response payload for `GET /notice`.
class NoticeListModel {
  const NoticeListModel({
    required this.total,
    required this.list,
  });

  factory NoticeListModel.fromJson(Map<String, dynamic> json) {
    final items = (json['list'] as List<dynamic>? ?? const <dynamic>[])
        .whereType<Map<String, dynamic>>()
        .map(BannerModel.fromJson)
        .toList();
    final rawTotal = json['total'];
    return NoticeListModel(
      total: rawTotal is int
          ? rawTotal
          : int.tryParse(rawTotal?.toString() ?? '') ?? items.length,
      list: items,
    );
  }

  final int total;
  final List<BannerModel> list;
}

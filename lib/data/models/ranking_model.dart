import 'video_model.dart';

/// Ranking sort rules accepted by `GET /fa/ranking?sort=...`.
enum RankingSort {
  like('like', '最热'),
  pubdate('pubdate', '最新'),
  favorite('favorite', '收藏');

  const RankingSort(this.apiValue, this.label);

  final String apiValue;
  final String label;
}

/// Paginated video list payload shared by `GET /fa/ranking` and `GET /fa/favorites`.
class RankingModel {
  const RankingModel({
    required this.total,
    required this.list,
  });

  factory RankingModel.fromJson(Map<String, dynamic> json) {
    final items = (json['list'] as List<dynamic>? ?? const <dynamic>[])
        .whereType<Map<String, dynamic>>()
        .map(VideoModel.fromJson)
        .toList();
    final rawTotal = json['total'];
    return RankingModel(
      total: rawTotal is int
          ? rawTotal
          : int.tryParse(rawTotal?.toString() ?? '') ?? items.length,
      list: items,
    );
  }

  final int total;
  final List<VideoModel> list;
}

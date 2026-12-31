import '../../core/utils/json_parser.dart';

/// Banner item returned by Home (Recommended), Profile, and Notice Banner APIs.
class BannerModel {
  const BannerModel({
    required this.id,
    required this.sticky,
    required this.type,
    required this.title,
    required this.subtitle,
    required this.url,
    required this.cover,
    required this.createTime,
  });

  factory BannerModel.fromJson(Map<String, dynamic> json) {
    return BannerModel(
      id: JsonParser.toStr(json['id']),
      sticky: JsonParser.toInt(json['sticky']),
      type: JsonParser.toStr(json['type'], defaultValue: 'recommend'),
      title: JsonParser.toStr(json['title']),
      subtitle: JsonParser.toStr(json['subtitle']),
      url: JsonParser.toStr(json['url']),
      cover: JsonParser.toStr(json['cover']),
      createTime: JsonParser.toStr(json['createTime']),
    );
  }

  final String id;
  final int sticky;

  /// Typically `'video'` (points to a `vid` in [url]) or `'recommend'` / external URL.
  final String type;
  final String title;
  final String subtitle;
  final String url;
  final String cover;
  final String createTime;

  bool get isVideo => type == 'video';
}

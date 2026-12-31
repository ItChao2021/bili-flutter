import '../../core/utils/json_parser.dart';

/// Response payload for `GET /fa/profile`.
class ProfileModel {
  const ProfileModel({
    required this.name,
    required this.face,
    required this.fans,
    required this.favorite,
    required this.like,
    required this.coin,
    required this.browsing,
  });

  factory ProfileModel.fromJson(Map<String, dynamic> json) {
    return ProfileModel(
      name: JsonParser.toStr(json['name'], defaultValue: 'Flutter开发者'),
      face: JsonParser.toStr(json['face']),
      fans: JsonParser.toInt(json['fans']),
      favorite: JsonParser.toInt(json['favorite']),
      like: JsonParser.toInt(json['like']),
      coin: JsonParser.toInt(json['coin']),
      browsing: JsonParser.toInt(json['browsing']),
    );
  }

  final String name;
  final String face;
  final int fans;
  final int favorite;
  final int like;
  final int coin;
  final int browsing;
}

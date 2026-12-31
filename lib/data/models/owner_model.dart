import '../../core/utils/json_parser.dart';

/// Video uploader (creator) metadata embedded in [VideoModel].
class OwnerModel {
  const OwnerModel({
    required this.name,
    required this.face,
    required this.fans,
  });

  factory OwnerModel.fromJson(Map<String, dynamic> json) {
    return OwnerModel(
      name: JsonParser.toStr(json['name'], defaultValue: 'UP主'),
      face: JsonParser.toStr(json['face']),
      fans: JsonParser.toInt(json['fans']),
    );
  }

  final String name;
  final String face;
  final int fans;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'name': name,
        'face': face,
        'fans': fans,
      };
}

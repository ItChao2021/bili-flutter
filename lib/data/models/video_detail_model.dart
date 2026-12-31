import 'video_model.dart';

/// Response payload for `GET /fa/detail/{vid}`.
class VideoDetailModel {
  const VideoDetailModel({
    required this.isFavorite,
    required this.isLike,
    required this.videoInfo,
    required this.videoList,
  });

  factory VideoDetailModel.fromJson(Map<String, dynamic> json) {
    final infoRaw = json['videoInfo'];
    final related = (json['videoList'] as List<dynamic>? ?? const <dynamic>[])
        .whereType<Map<String, dynamic>>()
        .map(VideoModel.fromJson)
        .toList();

    return VideoDetailModel(
      isFavorite: json['isFavorite'] == true,
      isLike: json['isLike'] == true,
      videoInfo: infoRaw is Map<String, dynamic>
          ? VideoModel.fromJson(infoRaw)
          : VideoModel.fromJson(const <String, dynamic>{}),
      videoList: related,
    );
  }

  final bool isFavorite;
  final bool isLike;
  final VideoModel videoInfo;
  final List<VideoModel> videoList;

  VideoDetailModel copyWith({
    bool? isFavorite,
    bool? isLike,
    VideoModel? videoInfo,
    List<VideoModel>? videoList,
  }) {
    return VideoDetailModel(
      isFavorite: isFavorite ?? this.isFavorite,
      isLike: isLike ?? this.isLike,
      videoInfo: videoInfo ?? this.videoInfo,
      videoList: videoList ?? this.videoList,
    );
  }
}

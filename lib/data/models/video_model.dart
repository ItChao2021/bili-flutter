import '../../core/utils/json_parser.dart';
import 'owner_model.dart';

/// Core video entity shared across Home, Ranking, Favorites, and Video Detail.
class VideoModel {
  const VideoModel({
    required this.id,
    required this.vid,
    required this.title,
    required this.tname,
    required this.url,
    required this.cover,
    required this.pubdate,
    required this.desc,
    required this.view,
    required this.duration,
    required this.owner,
    required this.reply,
    required this.favorite,
    required this.like,
    required this.coin,
    required this.share,
    required this.createTime,
    required this.size,
  });

  factory VideoModel.fromJson(Map<String, dynamic> json) {
    final ownerRaw = json['owner'];
    return VideoModel(
      id: JsonParser.toStr(json['id']),
      vid: JsonParser.toStr(json['vid'] ?? json['bvid']),
      title: JsonParser.toStr(json['title']),
      tname: JsonParser.toStr(json['tname'], defaultValue: '综合'),
      url: JsonParser.toStr(json['url']),
      cover: JsonParser.toStr(json['cover']),
      pubdate: JsonParser.toInt(json['pubdate']),
      desc: JsonParser.toStr(json['desc']),
      view: JsonParser.toInt(json['view']),
      duration: JsonParser.toInt(json['duration']),
      owner: ownerRaw is Map<String, dynamic>
          ? OwnerModel.fromJson(ownerRaw)
          : const OwnerModel(name: 'UP主', face: '', fans: 0),
      reply: JsonParser.toInt(json['reply']),
      favorite: JsonParser.toInt(json['favorite']),
      like: JsonParser.toInt(json['like']),
      coin: JsonParser.toInt(json['coin']),
      share: JsonParser.toInt(json['share']),
      createTime: JsonParser.toStr(json['createTime']),
      size: JsonParser.toInt(json['size']),
    );
  }

  final String id;
  final String vid;
  final String title;
  final String tname;
  final String url;
  final String cover;
  final int pubdate;
  final String desc;
  final int view;
  final int duration;
  final OwnerModel owner;
  final int reply;
  final int favorite;
  final int like;
  final int coin;
  final int share;
  final String createTime;
  final int size;

  VideoModel copyWith({
    int? like,
    int? favorite,
    int? view,
  }) {
    return VideoModel(
      id: id,
      vid: vid,
      title: title,
      tname: tname,
      url: url,
      cover: cover,
      pubdate: pubdate,
      desc: desc,
      view: view ?? this.view,
      duration: duration,
      owner: owner,
      reply: reply,
      favorite: favorite ?? this.favorite,
      like: like ?? this.like,
      coin: coin,
      share: share,
      createTime: createTime,
      size: size,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'vid': vid,
        'title': title,
        'tname': tname,
        'url': url,
        'cover': cover,
        'pubdate': pubdate,
        'desc': desc,
        'view': view,
        'duration': duration,
        'owner': owner.toJson(),
        'reply': reply,
        'favorite': favorite,
        'like': like,
        'coin': coin,
        'share': share,
        'createTime': createTime,
        'size': size,
      };
}

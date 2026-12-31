import '../../core/utils/json_parser.dart';
import 'banner_model.dart';

/// Course card entry inside `GET /fa/profile`.
class CourseModel {
  const CourseModel({
    required this.name,
    required this.cover,
    required this.url,
    required this.group,
  });

  factory CourseModel.fromJson(Map<String, dynamic> json) {
    return CourseModel(
      name: JsonParser.toStr(json['name']),
      cover: JsonParser.toStr(json['cover']),
      url: JsonParser.toStr(json['url']),
      group: JsonParser.toInt(json['group']),
    );
  }

  final String name;
  final String cover;
  final String url;
  final int group;
}

/// Benefit service item inside `GET /fa/profile`.
class BenefitModel {
  const BenefitModel({
    required this.name,
    required this.url,
  });

  factory BenefitModel.fromJson(Map<String, dynamic> json) {
    return BenefitModel(
      name: JsonParser.toStr(json['name']),
      url: JsonParser.toStr(json['url']),
    );
  }

  final String name;
  final String url;
}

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
    required this.bannerList,
    required this.courseList,
    required this.benefitList,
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
      bannerList: JsonParser.toModelList(
        json['bannerList'],
        BannerModel.fromJson,
      ),
      courseList: JsonParser.toModelList(
        json['courseList'],
        CourseModel.fromJson,
      ),
      benefitList: JsonParser.toModelList(
        json['benefitList'],
        BenefitModel.fromJson,
      ),
    );
  }

  final String name;
  final String face;
  final int fans;
  final int favorite;
  final int like;
  final int coin;
  final int browsing;
  final List<BannerModel> bannerList;
  final List<CourseModel> courseList;
  final List<BenefitModel> benefitList;
}

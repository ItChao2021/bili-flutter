import '../../core/utils/json_parser.dart';
import 'banner_model.dart';
import 'category_model.dart';
import 'video_model.dart';

/// Response payload for `GET /fa/home/{categoryName}`.
///
/// Per Swagger specification, only the Recommended (`推荐`) category includes
/// [bannerList] and [categoryList].
class HomeModel {
  const HomeModel({
    required this.bannerList,
    required this.categoryList,
    required this.videoList,
  });

  factory HomeModel.fromJson(Map<String, dynamic> json) {
    return HomeModel(
      bannerList: JsonParser.toModelList(
        json['bannerList'],
        BannerModel.fromJson,
      ),
      categoryList: JsonParser.toModelList(
        json['categoryList'],
        CategoryModel.fromJson,
      ),
      videoList: JsonParser.toModelList(
        json['videoList'],
        VideoModel.fromJson,
      ),
    );
  }

  final List<BannerModel> bannerList;

  List<BannerModel> get videoBanners => bannerList
      .where((banner) => banner.isVideo && banner.url.trim().isNotEmpty)
      .toList();
  final List<CategoryModel> categoryList;
  final List<VideoModel> videoList;
}

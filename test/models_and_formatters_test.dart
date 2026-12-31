import 'package:bili_flutter/core/utils/formatters.dart';
import 'package:bili_flutter/data/models/home_model.dart';
import 'package:bili_flutter/data/models/profile_model.dart';
import 'package:bili_flutter/data/models/ranking_model.dart';
import 'package:bili_flutter/data/models/video_detail_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Formatters', () {
    test('formats counts into compact Chinese units', () {
      expect(Formatters.count(520), '520');
      expect(Formatters.count(18420), '1.8万');
      expect(Formatters.count(125000000), '1.3亿');
    });

    test('formats duration seconds into MM:SS and HH:MM:SS', () {
      expect(Formatters.duration(0), '00:00');
      expect(Formatters.duration(65), '01:05');
      expect(Formatters.duration(3661), '01:01:01');
    });
  });

  group('API Models JSON serialization', () {
    test('parses HomeModel from Swagger-shaped JSON', () {
      final home = HomeModel.fromJson(<String, dynamic>{
        'bannerList': <Map<String, dynamic>>[
          <String, dynamic>{
            'id': '1',
            'sticky': 1,
            'type': 'video',
            'title': '推荐专题',
            'subtitle': '架构解析',
            'url': 'BV1fa411x7A1',
            'cover': '',
            'createTime': '2026-12-31',
          },
          <String, dynamic>{'type': 'recommend', 'url': 'https://example.org'},
          <String, dynamic>{'type': 'video', 'url': ''},
        ],
        'categoryList': <Map<String, dynamic>>[
          <String, dynamic>{'name': '推荐', 'count': 10},
          <String, dynamic>{'name': '科技', 'count': 8},
        ],
        'videoList': <Map<String, dynamic>>[
          <String, dynamic>{
            'id': '10',
            'vid': 'BV1fa411x7A1',
            'title': 'Flutter 实战',
            'tname': '科技',
            'view': 12000,
            'duration': 600,
            'owner': <String, dynamic>{
              'name': 'Devio',
              'face': '',
              'fans': 1000,
            },
          },
        ],
      });

      expect(home.videoBanners.single.url, 'BV1fa411x7A1');
      expect(home.bannerList.first.isVideo, isTrue);
      expect(home.categoryList.map((c) => c.name), <String>['推荐', '科技']);
      expect(home.videoList.first.vid, 'BV1fa411x7A1');
      expect(home.videoList.first.owner.name, 'Devio');
    });

    test('parses VideoDetailModel and supports copyWith', () {
      final detail = VideoDetailModel.fromJson(<String, dynamic>{
        'isFavorite': false,
        'isLike': true,
        'videoInfo': <String, dynamic>{
          'vid': 'BV1test',
          'title': 'Detail Test',
          'like': 10,
          'favorite': 5,
        },
        'videoList': <Map<String, dynamic>>[],
      });

      expect(detail.isLike, isTrue);
      expect(detail.isFavorite, isFalse);

      final updated = detail.copyWith(isFavorite: true);
      expect(updated.isFavorite, isTrue);
      expect(updated.videoInfo.vid, 'BV1test');
    });

    test('parses ProfileModel and RankingModel', () {
      final profile = ProfileModel.fromJson(<String, dynamic>{
        'name': 'Tester',
        'favorite': 3,
        'like': 4,
        'browsing': 50,
        'coin': 100,
        'fans': 20,
        'courseList': <Map<String, dynamic>>[
          <String, dynamic>{'name': 'Flutter 进阶', 'url': 'https://example.com'},
        ],
        'benefitList': <Map<String, dynamic>>[
          <String, dynamic>{'name': '交流群', 'url': 'https://example.com'},
        ],
      });

      expect(profile.name, 'Tester');
      expect(profile.favorite, 3);
      expect(profile.like, 4);
      expect(profile.browsing, 50);
      expect(profile.coin, 100);
      expect(profile.fans, 20);
      final ranking = RankingModel.fromJson(<String, dynamic>{
        'total': 1,
        'list': <Map<String, dynamic>>[
          <String, dynamic>{'vid': 'BV1rank', 'title': 'Top Video'},
        ],
      });
      expect(ranking.total, 1);
      expect(ranking.list.first.vid, 'BV1rank');
    });
  });
}

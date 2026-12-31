/// 通用格式化工具类：负责播放量/点赞数缩略、视频时长以及发布日期转换。
abstract final class Formatters {
  /// 将大数字格式化为中文简写（如 `18420` -> `1.8万`）。
  static String count(int value) {
    if (value >= 100000000) {
      return '${(value / 100000000).toStringAsFixed(1)}亿';
    }
    if (value >= 10000) {
      return '${(value / 10000).toStringAsFixed(1)}万';
    }
    return '$value';
  }

  /// 将秒数格式化为 `MM:SS` 或 `HH:MM:SS` 字符串。
  static String duration(int totalSeconds) {
    if (totalSeconds <= 0) return '00:00';
    final hours = totalSeconds ~/ 3600;
    final minutes = (totalSeconds % 3600) ~/ 60;
    final seconds = totalSeconds % 60;
    final mm = minutes.toString().padLeft(2, '0');
    final ss = seconds.toString().padLeft(2, '0');
    if (hours > 0) {
      return '${hours.toString().padLeft(2, '0')}:$mm:$ss';
    }
    return '$mm:$ss';
  }

  /// 将 [Duration] 对象格式化为时长文本。
  static String durationObj(Duration value) => duration(value.inSeconds);

  /// 将秒/毫秒时间戳或日期字符串统一裁剪为 `YYYY-MM-DD`。
  static String date(Object? raw) {
    if (raw == null) return '';
    if (raw is int) {
      final millis = raw > 9999999999 ? raw : raw * 1000;
      final dt = DateTime.fromMillisecondsSinceEpoch(millis);
      return '${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}';
    }
    final text = raw.toString();
    return text.length >= 10 ? text.substring(0, 10) : text;
  }
}

/// 通用空安全 JSON 解析工具，避免各个 Model 重复编写类型容错逻辑。
abstract final class JsonParser {
  /// 安全解析整数（兼容 `int`、`double` 和数字字符串）。
  static int toInt(Object? value, {int defaultValue = 0}) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '') ?? defaultValue;
  }

  /// 安全解析字符串，为 null 时返回默认值。
  static String toStr(Object? value, {String defaultValue = ''}) {
    if (value == null) return defaultValue;
    return value.toString();
  }

  /// 安全解析对象数组，自动过滤掉非 Map 的脏数据元素。
  static List<T> toModelList<T>(
    Object? raw,
    T Function(Map<String, dynamic> json) fromJson,
  ) {
    if (raw is! List<dynamic>) return const <Never>[];
    return raw.whereType<Map<String, dynamic>>().map(fromJson).toList();
  }
}

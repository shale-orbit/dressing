import '../models/enums.dart';

/// 配色和谐度：黑白灰百搭 1.0、同色系 0.8、对比色 0.5、高冲突撞色 0.3
double colorHarmony(ColorFamily a, ColorFamily b) {
  if (a == b) return a.isNeutral ? 1.0 : 0.8;
  if (a.isNeutral || b.isNeutral) return 1.0;
  if (a.temperature == b.temperature) return 0.5;
  return 0.3;
}

/// 一套搭配的配色得分：所有单品两两组合的均值
double outfitColorScore(Iterable<ColorFamily> colors) {
  final list = colors.toList();
  if (list.length < 2) return 1.0;
  var total = 0.0;
  var pairs = 0;
  for (var i = 0; i < list.length; i++) {
    for (var j = i + 1; j < list.length; j++) {
      total += colorHarmony(list[i], list[j]);
      pairs++;
    }
  }
  return total / pairs;
}

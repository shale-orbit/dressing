import 'package:flutter/material.dart';

import '../../data/models/enums.dart';
import '../../l10n/app_localizations.dart';

extension ClothesTypeLabel on ClothesType {
  String label(AppLocalizations l10n) => switch (this) {
        ClothesType.top => l10n.typeTop,
        ClothesType.pants => l10n.typePants,
        ClothesType.skirt => l10n.typeSkirt,
        ClothesType.coat => l10n.typeCoat,
        ClothesType.sweater => l10n.typeSweater,
      };
}

extension StyleTypeLabel on StyleType {
  String label(AppLocalizations l10n) => switch (this) {
        StyleType.casual => l10n.styleCasual,
        StyleType.sweet => l10n.styleSweet,
        StyleType.commute => l10n.styleCommute,
        StyleType.sport => l10n.styleSport,
        StyleType.minimal => l10n.styleMinimal,
        StyleType.business => l10n.styleBusiness,
      };
}

extension SeasonTypeLabel on SeasonType {
  String label(AppLocalizations l10n) => switch (this) {
        SeasonType.spring => l10n.seasonSpring,
        SeasonType.summer => l10n.seasonSummer,
        SeasonType.autumn => l10n.seasonAutumn,
        SeasonType.winter => l10n.seasonWinter,
        SeasonType.all => l10n.seasonAll,
      };
}

extension ColorFamilyLabel on ColorFamily {
  String label(AppLocalizations l10n) => switch (this) {
        ColorFamily.black => l10n.colorBlack,
        ColorFamily.white => l10n.colorWhite,
        ColorFamily.gray => l10n.colorGray,
        ColorFamily.beige => l10n.colorBeige,
        ColorFamily.brown => l10n.colorBrown,
        ColorFamily.red => l10n.colorRed,
        ColorFamily.orange => l10n.colorOrange,
        ColorFamily.yellow => l10n.colorYellow,
        ColorFamily.pink => l10n.colorPink,
        ColorFamily.green => l10n.colorGreen,
        ColorFamily.blue => l10n.colorBlue,
        ColorFamily.purple => l10n.colorPurple,
        ColorFamily.denim => l10n.colorDenim,
      };

  /// 色系在界面上展示的实际颜色
  Color get swatch => switch (this) {
        ColorFamily.black => const Color(0xFF1C1C1A),
        ColorFamily.white => const Color(0xFFFFFFFF),
        ColorFamily.gray => const Color(0xFF9E9E9E),
        ColorFamily.beige => const Color(0xFFD9C7A7),
        ColorFamily.brown => const Color(0xFF7B4B2A),
        ColorFamily.red => const Color(0xFFC0392B),
        ColorFamily.orange => const Color(0xFFE67E22),
        ColorFamily.yellow => const Color(0xFFF1C40F),
        ColorFamily.pink => const Color(0xFFF49AC2),
        ColorFamily.green => const Color(0xFF27AE60),
        ColorFamily.blue => const Color(0xFF2F6DB5),
        ColorFamily.purple => const Color(0xFF7D5BA6),
        ColorFamily.denim => const Color(0xFF4A6E8A),
      };
}

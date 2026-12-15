import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_th.dart';
import 'app_localizations_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('th'),
    Locale('zh'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In zh, this message translates to:
  /// **'妙搭穿搭'**
  String get appTitle;

  /// No description provided for @tabHome.
  ///
  /// In zh, this message translates to:
  /// **'首页'**
  String get tabHome;

  /// No description provided for @tabWardrobe.
  ///
  /// In zh, this message translates to:
  /// **'衣物库'**
  String get tabWardrobe;

  /// No description provided for @tabFavorites.
  ///
  /// In zh, this message translates to:
  /// **'收藏夹'**
  String get tabFavorites;

  /// No description provided for @tabProfile.
  ///
  /// In zh, this message translates to:
  /// **'我的'**
  String get tabProfile;

  /// No description provided for @homeGreeting.
  ///
  /// In zh, this message translates to:
  /// **'今天穿点什么？'**
  String get homeGreeting;

  /// No description provided for @homeSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'记录衣物，找到今日搭配'**
  String get homeSubtitle;

  /// No description provided for @quickWardrobe.
  ///
  /// In zh, this message translates to:
  /// **'我的衣物库'**
  String get quickWardrobe;

  /// No description provided for @quickRecommend.
  ///
  /// In zh, this message translates to:
  /// **'穿搭推荐'**
  String get quickRecommend;

  /// No description provided for @quickFavorites.
  ///
  /// In zh, this message translates to:
  /// **'我的收藏夹'**
  String get quickFavorites;

  /// No description provided for @wardrobeOverview.
  ///
  /// In zh, this message translates to:
  /// **'衣橱概览'**
  String get wardrobeOverview;

  /// No description provided for @viewAll.
  ///
  /// In zh, this message translates to:
  /// **'查看全部'**
  String get viewAll;

  /// No description provided for @manageClothes.
  ///
  /// In zh, this message translates to:
  /// **'管理衣物'**
  String get manageClothes;

  /// No description provided for @chooseStyle.
  ///
  /// In zh, this message translates to:
  /// **'选择风格'**
  String get chooseStyle;

  /// No description provided for @viewFavorites.
  ///
  /// In zh, this message translates to:
  /// **'查看收藏'**
  String get viewFavorites;

  /// No description provided for @save.
  ///
  /// In zh, this message translates to:
  /// **'保存'**
  String get save;

  /// No description provided for @cancel.
  ///
  /// In zh, this message translates to:
  /// **'取消'**
  String get cancel;

  /// No description provided for @delete.
  ///
  /// In zh, this message translates to:
  /// **'删除'**
  String get delete;

  /// No description provided for @retry.
  ///
  /// In zh, this message translates to:
  /// **'重试'**
  String get retry;

  /// No description provided for @done.
  ///
  /// In zh, this message translates to:
  /// **'完成'**
  String get done;

  /// No description provided for @goSettings.
  ///
  /// In zh, this message translates to:
  /// **'去设置'**
  String get goSettings;

  /// No description provided for @all.
  ///
  /// In zh, this message translates to:
  /// **'全部'**
  String get all;

  /// No description provided for @typeTop.
  ///
  /// In zh, this message translates to:
  /// **'上衣'**
  String get typeTop;

  /// No description provided for @typePants.
  ///
  /// In zh, this message translates to:
  /// **'裤子'**
  String get typePants;

  /// No description provided for @typeSkirt.
  ///
  /// In zh, this message translates to:
  /// **'半身裙'**
  String get typeSkirt;

  /// No description provided for @typeCoat.
  ///
  /// In zh, this message translates to:
  /// **'外套'**
  String get typeCoat;

  /// No description provided for @typeSweater.
  ///
  /// In zh, this message translates to:
  /// **'毛衣'**
  String get typeSweater;

  /// No description provided for @styleCasual.
  ///
  /// In zh, this message translates to:
  /// **'休闲'**
  String get styleCasual;

  /// No description provided for @styleSweet.
  ///
  /// In zh, this message translates to:
  /// **'甜妹'**
  String get styleSweet;

  /// No description provided for @styleCommute.
  ///
  /// In zh, this message translates to:
  /// **'通勤'**
  String get styleCommute;

  /// No description provided for @styleSport.
  ///
  /// In zh, this message translates to:
  /// **'运动'**
  String get styleSport;

  /// No description provided for @styleMinimal.
  ///
  /// In zh, this message translates to:
  /// **'简约'**
  String get styleMinimal;

  /// No description provided for @styleBusiness.
  ///
  /// In zh, this message translates to:
  /// **'商务'**
  String get styleBusiness;

  /// No description provided for @seasonSpring.
  ///
  /// In zh, this message translates to:
  /// **'春季'**
  String get seasonSpring;

  /// No description provided for @seasonSummer.
  ///
  /// In zh, this message translates to:
  /// **'夏季'**
  String get seasonSummer;

  /// No description provided for @seasonAutumn.
  ///
  /// In zh, this message translates to:
  /// **'秋季'**
  String get seasonAutumn;

  /// No description provided for @seasonWinter.
  ///
  /// In zh, this message translates to:
  /// **'冬季'**
  String get seasonWinter;

  /// No description provided for @seasonAll.
  ///
  /// In zh, this message translates to:
  /// **'四季'**
  String get seasonAll;

  /// No description provided for @colorBlack.
  ///
  /// In zh, this message translates to:
  /// **'黑色'**
  String get colorBlack;

  /// No description provided for @colorWhite.
  ///
  /// In zh, this message translates to:
  /// **'白色'**
  String get colorWhite;

  /// No description provided for @colorGray.
  ///
  /// In zh, this message translates to:
  /// **'灰色'**
  String get colorGray;

  /// No description provided for @colorBeige.
  ///
  /// In zh, this message translates to:
  /// **'米色'**
  String get colorBeige;

  /// No description provided for @colorBrown.
  ///
  /// In zh, this message translates to:
  /// **'棕色'**
  String get colorBrown;

  /// No description provided for @colorRed.
  ///
  /// In zh, this message translates to:
  /// **'红色'**
  String get colorRed;

  /// No description provided for @colorOrange.
  ///
  /// In zh, this message translates to:
  /// **'橙色'**
  String get colorOrange;

  /// No description provided for @colorYellow.
  ///
  /// In zh, this message translates to:
  /// **'黄色'**
  String get colorYellow;

  /// No description provided for @colorPink.
  ///
  /// In zh, this message translates to:
  /// **'粉色'**
  String get colorPink;

  /// No description provided for @colorGreen.
  ///
  /// In zh, this message translates to:
  /// **'绿色'**
  String get colorGreen;

  /// No description provided for @colorBlue.
  ///
  /// In zh, this message translates to:
  /// **'蓝色'**
  String get colorBlue;

  /// No description provided for @colorPurple.
  ///
  /// In zh, this message translates to:
  /// **'紫色'**
  String get colorPurple;

  /// No description provided for @colorDenim.
  ///
  /// In zh, this message translates to:
  /// **'牛仔蓝'**
  String get colorDenim;

  /// No description provided for @clothesCount.
  ///
  /// In zh, this message translates to:
  /// **'{count} 件衣物'**
  String clothesCount(int count);

  /// No description provided for @addClothes.
  ///
  /// In zh, this message translates to:
  /// **'添加衣物'**
  String get addClothes;

  /// No description provided for @fromCamera.
  ///
  /// In zh, this message translates to:
  /// **'拍照'**
  String get fromCamera;

  /// No description provided for @fromGallery.
  ///
  /// In zh, this message translates to:
  /// **'从相册选择'**
  String get fromGallery;

  /// No description provided for @editClothes.
  ///
  /// In zh, this message translates to:
  /// **'编辑衣物'**
  String get editClothes;

  /// No description provided for @clothesName.
  ///
  /// In zh, this message translates to:
  /// **'衣物名称'**
  String get clothesName;

  /// No description provided for @clothesNameHint.
  ///
  /// In zh, this message translates to:
  /// **'例如：白色衬衫'**
  String get clothesNameHint;

  /// No description provided for @category.
  ///
  /// In zh, this message translates to:
  /// **'品类'**
  String get category;

  /// No description provided for @colorFamily.
  ///
  /// In zh, this message translates to:
  /// **'色系'**
  String get colorFamily;

  /// No description provided for @styleTags.
  ///
  /// In zh, this message translates to:
  /// **'风格标签'**
  String get styleTags;

  /// No description provided for @season.
  ///
  /// In zh, this message translates to:
  /// **'适穿季节'**
  String get season;

  /// No description provided for @deleteClothes.
  ///
  /// In zh, this message translates to:
  /// **'删除衣物'**
  String get deleteClothes;

  /// No description provided for @deleteClothesConfirm.
  ///
  /// In zh, this message translates to:
  /// **'删除后该衣物不再出现在推荐中，图片文件同步清理。确定删除吗？'**
  String get deleteClothesConfirm;

  /// No description provided for @clothesSaved.
  ///
  /// In zh, this message translates to:
  /// **'已保存'**
  String get clothesSaved;

  /// No description provided for @clothesDeleted.
  ///
  /// In zh, this message translates to:
  /// **'已删除'**
  String get clothesDeleted;

  /// No description provided for @nameRequired.
  ///
  /// In zh, this message translates to:
  /// **'请填写衣物名称'**
  String get nameRequired;

  /// No description provided for @imageRequired.
  ///
  /// In zh, this message translates to:
  /// **'请先选择衣物图片'**
  String get imageRequired;

  /// No description provided for @styleRequired.
  ///
  /// In zh, this message translates to:
  /// **'请至少选择一个风格标签'**
  String get styleRequired;

  /// No description provided for @addPhotoHint.
  ///
  /// In zh, this message translates to:
  /// **'点击选择图片'**
  String get addPhotoHint;

  /// No description provided for @recommendTitle.
  ///
  /// In zh, this message translates to:
  /// **'穿搭推荐'**
  String get recommendTitle;

  /// No description provided for @allStyles.
  ///
  /// In zh, this message translates to:
  /// **'全部风格'**
  String get allStyles;

  /// No description provided for @changeBatch.
  ///
  /// In zh, this message translates to:
  /// **'换一批'**
  String get changeBatch;

  /// No description provided for @outfitTitle.
  ///
  /// In zh, this message translates to:
  /// **'{style}套装'**
  String outfitTitle(String style);

  /// No description provided for @previewOutfit.
  ///
  /// In zh, this message translates to:
  /// **'预览效果'**
  String get previewOutfit;

  /// No description provided for @addToFavorites.
  ///
  /// In zh, this message translates to:
  /// **'收藏'**
  String get addToFavorites;

  /// No description provided for @favorited.
  ///
  /// In zh, this message translates to:
  /// **'已收藏'**
  String get favorited;

  /// No description provided for @lockItem.
  ///
  /// In zh, this message translates to:
  /// **'锁定单品'**
  String get lockItem;

  /// No description provided for @unlockItem.
  ///
  /// In zh, this message translates to:
  /// **'取消锁定'**
  String get unlockItem;

  /// No description provided for @anchorTag.
  ///
  /// In zh, this message translates to:
  /// **'锚点'**
  String get anchorTag;

  /// No description provided for @missingTypeHint.
  ///
  /// In zh, this message translates to:
  /// **'还差一件{type}'**
  String missingTypeHint(String type);

  /// No description provided for @missingTypeHintDesc.
  ///
  /// In zh, this message translates to:
  /// **'先看两件套方案，补齐衣物后推荐会更完整'**
  String get missingTypeHintDesc;

  /// No description provided for @noOutfitTitle.
  ///
  /// In zh, this message translates to:
  /// **'暂时凑不出搭配'**
  String get noOutfitTitle;

  /// No description provided for @noOutfitDesc.
  ///
  /// In zh, this message translates to:
  /// **'再多添加几件衣物，推荐会更丰富'**
  String get noOutfitDesc;

  /// No description provided for @batchExhausted.
  ///
  /// In zh, this message translates to:
  /// **'当前风格的方案已全部展示'**
  String get batchExhausted;

  /// No description provided for @scorePoints.
  ///
  /// In zh, this message translates to:
  /// **'{score} 分'**
  String scorePoints(int score);

  /// No description provided for @previewTitle.
  ///
  /// In zh, this message translates to:
  /// **'相机预览'**
  String get previewTitle;

  /// No description provided for @outfitDesc.
  ///
  /// In zh, this message translates to:
  /// **'由 {items} 组成，风格统一、配色协调'**
  String outfitDesc(String items);

  /// No description provided for @uncollected.
  ///
  /// In zh, this message translates to:
  /// **'已取消收藏'**
  String get uncollected;

  /// No description provided for @favoritedToast.
  ///
  /// In zh, this message translates to:
  /// **'已加入收藏夹'**
  String get favoritedToast;

  /// No description provided for @showReference.
  ///
  /// In zh, this message translates to:
  /// **'显示人形参考线'**
  String get showReference;

  /// No description provided for @hideReference.
  ///
  /// In zh, this message translates to:
  /// **'隐藏人形参考线'**
  String get hideReference;

  /// No description provided for @flipCamera.
  ///
  /// In zh, this message translates to:
  /// **'切换摄像头'**
  String get flipCamera;

  /// No description provided for @opacityLabel.
  ///
  /// In zh, this message translates to:
  /// **'贴图透明度'**
  String get opacityLabel;

  /// No description provided for @capture.
  ///
  /// In zh, this message translates to:
  /// **'拍摄'**
  String get capture;

  /// No description provided for @capturedToast.
  ///
  /// In zh, this message translates to:
  /// **'已保存到应用相册'**
  String get capturedToast;

  /// No description provided for @cameraUnavailable.
  ///
  /// In zh, this message translates to:
  /// **'无法使用相机，请检查权限或设备'**
  String get cameraUnavailable;

  /// No description provided for @cameraInitFailed.
  ///
  /// In zh, this message translates to:
  /// **'相机启动失败，请重试'**
  String get cameraInitFailed;

  /// No description provided for @switchStyle.
  ///
  /// In zh, this message translates to:
  /// **'换个风格'**
  String get switchStyle;

  /// No description provided for @dragHint.
  ///
  /// In zh, this message translates to:
  /// **'拖动调整位置，双指缩放大小'**
  String get dragHint;

  /// No description provided for @favoritesCount.
  ///
  /// In zh, this message translates to:
  /// **'{count} 套搭配'**
  String favoritesCount(int count);

  /// No description provided for @favoritesEmptyTitle.
  ///
  /// In zh, this message translates to:
  /// **'还没有收藏的搭配'**
  String get favoritesEmptyTitle;

  /// No description provided for @favoritesEmptyDesc.
  ///
  /// In zh, this message translates to:
  /// **'在推荐页点「收藏」，喜欢的搭配就会出现在这里'**
  String get favoritesEmptyDesc;

  /// No description provided for @removeFavorite.
  ///
  /// In zh, this message translates to:
  /// **'取消收藏'**
  String get removeFavorite;

  /// No description provided for @filterCategory.
  ///
  /// In zh, this message translates to:
  /// **'按品类筛选'**
  String get filterCategory;

  /// No description provided for @filterStyle.
  ///
  /// In zh, this message translates to:
  /// **'风格'**
  String get filterStyle;

  /// No description provided for @profileName.
  ///
  /// In zh, this message translates to:
  /// **'妙搭用户'**
  String get profileName;

  /// No description provided for @editNickname.
  ///
  /// In zh, this message translates to:
  /// **'修改昵称'**
  String get editNickname;

  /// No description provided for @nicknameLabel.
  ///
  /// In zh, this message translates to:
  /// **'昵称'**
  String get nicknameLabel;

  /// No description provided for @nicknameHint.
  ///
  /// In zh, this message translates to:
  /// **'请输入昵称'**
  String get nicknameHint;

  /// No description provided for @nicknameUpdated.
  ///
  /// In zh, this message translates to:
  /// **'昵称已更新'**
  String get nicknameUpdated;

  /// No description provided for @changeAvatar.
  ///
  /// In zh, this message translates to:
  /// **'更换头像'**
  String get changeAvatar;

  /// No description provided for @avatarUpdated.
  ///
  /// In zh, this message translates to:
  /// **'头像已更新'**
  String get avatarUpdated;

  /// No description provided for @statClothes.
  ///
  /// In zh, this message translates to:
  /// **'衣物'**
  String get statClothes;

  /// No description provided for @statFavorites.
  ///
  /// In zh, this message translates to:
  /// **'收藏'**
  String get statFavorites;

  /// No description provided for @sectionStyle.
  ///
  /// In zh, this message translates to:
  /// **'风格偏好'**
  String get sectionStyle;

  /// No description provided for @stylePrefDesc.
  ///
  /// In zh, this message translates to:
  /// **'选择常穿的风格，推荐时会优先展示'**
  String get stylePrefDesc;

  /// No description provided for @sectionBody.
  ///
  /// In zh, this message translates to:
  /// **'身材数据'**
  String get sectionBody;

  /// No description provided for @heightLabel.
  ///
  /// In zh, this message translates to:
  /// **'身高'**
  String get heightLabel;

  /// No description provided for @weightLabel.
  ///
  /// In zh, this message translates to:
  /// **'体重'**
  String get weightLabel;

  /// No description provided for @sectionSettings.
  ///
  /// In zh, this message translates to:
  /// **'设置'**
  String get sectionSettings;

  /// No description provided for @languageLabel.
  ///
  /// In zh, this message translates to:
  /// **'语言'**
  String get languageLabel;

  /// No description provided for @langZh.
  ///
  /// In zh, this message translates to:
  /// **'简体中文'**
  String get langZh;

  /// No description provided for @langTh.
  ///
  /// In zh, this message translates to:
  /// **'泰语'**
  String get langTh;

  /// No description provided for @darkModeLabel.
  ///
  /// In zh, this message translates to:
  /// **'深色模式'**
  String get darkModeLabel;

  /// No description provided for @clearCacheLabel.
  ///
  /// In zh, this message translates to:
  /// **'清理缓存'**
  String get clearCacheLabel;

  /// No description provided for @clearCacheDesc.
  ///
  /// In zh, this message translates to:
  /// **'仅清理缩略图与临时截图，衣物与收藏不受影响'**
  String get clearCacheDesc;

  /// No description provided for @cacheSize.
  ///
  /// In zh, this message translates to:
  /// **'当前占用 {size}'**
  String cacheSize(String size);

  /// No description provided for @clearedToast.
  ///
  /// In zh, this message translates to:
  /// **'已清理 {count} 个文件'**
  String clearedToast(int count);

  /// No description provided for @usageGuide.
  ///
  /// In zh, this message translates to:
  /// **'使用说明'**
  String get usageGuide;

  /// No description provided for @guideContent.
  ///
  /// In zh, this message translates to:
  /// **'1. 在「衣橱」里为每件衣物拍一张平铺图，选择品类、色系和风格标签。\n2. 点开任意衣物进入「穿搭推荐」，选择风格或保留「全部风格」，系统会给出 3–5 套搭配。\n3. 点击单品胶囊可锁定该单品，再点「换一批」换组合；点「收藏」保存喜欢的搭配。\n4. 点「预览效果」打开相机，把贴图拖到身上，支持双指缩放与透明度调节，按快门保存截图。\n5. 在「我的」设置常穿风格、身高体重与语言，推荐结果和参考人形会同步变化。'**
  String get guideContent;

  /// No description provided for @close.
  ///
  /// In zh, this message translates to:
  /// **'关闭'**
  String get close;

  /// No description provided for @pieceCount.
  ///
  /// In zh, this message translates to:
  /// **'{count} 件搭配'**
  String pieceCount(int count);

  /// No description provided for @shuffleOutfit.
  ///
  /// In zh, this message translates to:
  /// **'换一套'**
  String get shuffleOutfit;

  /// No description provided for @alignHint.
  ///
  /// In zh, this message translates to:
  /// **'拖动「肩」「裆」两点，让服装贴合身体'**
  String get alignHint;

  /// No description provided for @retakePhoto.
  ///
  /// In zh, this message translates to:
  /// **'重拍'**
  String get retakePhoto;

  /// No description provided for @brightnessLabel.
  ///
  /// In zh, this message translates to:
  /// **'亮度'**
  String get brightnessLabel;

  /// No description provided for @resetAdjust.
  ///
  /// In zh, this message translates to:
  /// **'重置'**
  String get resetAdjust;

  /// No description provided for @cutoutProcessing.
  ///
  /// In zh, this message translates to:
  /// **'正在去除服装背景…'**
  String get cutoutProcessing;

  /// No description provided for @autoAligned.
  ///
  /// In zh, this message translates to:
  /// **'已识别姿态并自动对齐'**
  String get autoAligned;

  /// No description provided for @fineTune.
  ///
  /// In zh, this message translates to:
  /// **'微调'**
  String get fineTune;

  /// No description provided for @fitHint.
  ///
  /// In zh, this message translates to:
  /// **'拖动衣服调整位置，双指缩放大小'**
  String get fitHint;

  /// No description provided for @wardrobeEmptyTitle.
  ///
  /// In zh, this message translates to:
  /// **'衣橱还是空的'**
  String get wardrobeEmptyTitle;

  /// No description provided for @wardrobeEmptyDesc.
  ///
  /// In zh, this message translates to:
  /// **'先添加几件常穿的衣物，推荐才有素材'**
  String get wardrobeEmptyDesc;

  /// No description provided for @addFirstClothes.
  ///
  /// In zh, this message translates to:
  /// **'添加第一件衣物'**
  String get addFirstClothes;

  /// No description provided for @camPermTitle.
  ///
  /// In zh, this message translates to:
  /// **'需要相机权限'**
  String get camPermTitle;

  /// No description provided for @camPermDesc.
  ///
  /// In zh, this message translates to:
  /// **'用于拍摄衣物照片，并在相机预览页叠加穿搭贴图'**
  String get camPermDesc;

  /// No description provided for @camPermGrant.
  ///
  /// In zh, this message translates to:
  /// **'允许使用'**
  String get camPermGrant;

  /// No description provided for @camPermDenied.
  ///
  /// In zh, this message translates to:
  /// **'未获得相机权限，可稍后重试'**
  String get camPermDenied;

  /// No description provided for @camPermPermanentlyDenied.
  ///
  /// In zh, this message translates to:
  /// **'相机权限已被永久拒绝，请到系统设置中开启'**
  String get camPermPermanentlyDenied;

  /// No description provided for @galleryFailed.
  ///
  /// In zh, this message translates to:
  /// **'图片读取失败，请重试'**
  String get galleryFailed;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['th', 'zh'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'th':
      return AppLocalizationsTh();
    case 'zh':
      return AppLocalizationsZh();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}

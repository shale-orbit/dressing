// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get appTitle => '妙搭穿搭';

  @override
  String get tabHome => '首页';

  @override
  String get tabWardrobe => '衣物库';

  @override
  String get tabFavorites => '收藏夹';

  @override
  String get tabProfile => '我的';

  @override
  String get homeGreeting => '今天穿点什么？';

  @override
  String get homeSubtitle => '记录衣物，找到今日搭配';

  @override
  String get quickWardrobe => '我的衣物库';

  @override
  String get quickRecommend => '穿搭推荐';

  @override
  String get quickFavorites => '我的收藏夹';

  @override
  String get wardrobeOverview => '衣橱概览';

  @override
  String get viewAll => '查看全部';

  @override
  String get manageClothes => '管理衣物';

  @override
  String get chooseStyle => '选择风格';

  @override
  String get viewFavorites => '查看收藏';

  @override
  String get save => '保存';

  @override
  String get cancel => '取消';

  @override
  String get delete => '删除';

  @override
  String get retry => '重试';

  @override
  String get done => '完成';

  @override
  String get goSettings => '去设置';

  @override
  String get all => '全部';

  @override
  String get typeTop => '上衣';

  @override
  String get typePants => '裤子';

  @override
  String get typeSkirt => '半身裙';

  @override
  String get typeCoat => '外套';

  @override
  String get typeSweater => '毛衣';

  @override
  String get styleCasual => '休闲';

  @override
  String get styleSweet => '甜妹';

  @override
  String get styleCommute => '通勤';

  @override
  String get styleSport => '运动';

  @override
  String get styleMinimal => '简约';

  @override
  String get styleBusiness => '商务';

  @override
  String get seasonSpring => '春季';

  @override
  String get seasonSummer => '夏季';

  @override
  String get seasonAutumn => '秋季';

  @override
  String get seasonWinter => '冬季';

  @override
  String get seasonAll => '四季';

  @override
  String get colorBlack => '黑色';

  @override
  String get colorWhite => '白色';

  @override
  String get colorGray => '灰色';

  @override
  String get colorBeige => '米色';

  @override
  String get colorBrown => '棕色';

  @override
  String get colorRed => '红色';

  @override
  String get colorOrange => '橙色';

  @override
  String get colorYellow => '黄色';

  @override
  String get colorPink => '粉色';

  @override
  String get colorGreen => '绿色';

  @override
  String get colorBlue => '蓝色';

  @override
  String get colorPurple => '紫色';

  @override
  String get colorDenim => '牛仔蓝';

  @override
  String clothesCount(int count) {
    return '$count 件衣物';
  }

  @override
  String get addClothes => '添加衣物';

  @override
  String get fromCamera => '拍照';

  @override
  String get fromGallery => '从相册选择';

  @override
  String get editClothes => '编辑衣物';

  @override
  String get clothesName => '衣物名称';

  @override
  String get clothesNameHint => '例如：白色衬衫';

  @override
  String get category => '品类';

  @override
  String get colorFamily => '色系';

  @override
  String get styleTags => '风格标签';

  @override
  String get season => '适穿季节';

  @override
  String get deleteClothes => '删除衣物';

  @override
  String get deleteClothesConfirm => '删除后该衣物不再出现在推荐中，图片文件同步清理。确定删除吗？';

  @override
  String get clothesSaved => '已保存';

  @override
  String get clothesDeleted => '已删除';

  @override
  String get nameRequired => '请填写衣物名称';

  @override
  String get imageRequired => '请先选择衣物图片';

  @override
  String get styleRequired => '请至少选择一个风格标签';

  @override
  String get addPhotoHint => '点击选择图片';

  @override
  String get recommendTitle => '穿搭推荐';

  @override
  String get allStyles => '全部风格';

  @override
  String get changeBatch => '换一批';

  @override
  String outfitTitle(String style) {
    return '$style套装';
  }

  @override
  String get previewOutfit => '预览效果';

  @override
  String get addToFavorites => '收藏';

  @override
  String get favorited => '已收藏';

  @override
  String get lockItem => '锁定单品';

  @override
  String get unlockItem => '取消锁定';

  @override
  String get anchorTag => '锚点';

  @override
  String missingTypeHint(String type) {
    return '还差一件$type';
  }

  @override
  String get missingTypeHintDesc => '先看两件套方案，补齐衣物后推荐会更完整';

  @override
  String get noOutfitTitle => '暂时凑不出搭配';

  @override
  String get noOutfitDesc => '再多添加几件衣物，推荐会更丰富';

  @override
  String get batchExhausted => '当前风格的方案已全部展示';

  @override
  String scorePoints(int score) {
    return '$score 分';
  }

  @override
  String get previewTitle => '相机预览';

  @override
  String outfitDesc(String items) {
    return '由 $items 组成，风格统一、配色协调';
  }

  @override
  String get uncollected => '已取消收藏';

  @override
  String get favoritedToast => '已加入收藏夹';

  @override
  String get showReference => '显示人形参考线';

  @override
  String get hideReference => '隐藏人形参考线';

  @override
  String get flipCamera => '切换摄像头';

  @override
  String get opacityLabel => '贴图透明度';

  @override
  String get capture => '拍摄';

  @override
  String get capturedToast => '已保存到应用相册';

  @override
  String get cameraUnavailable => '无法使用相机，请检查权限或设备';

  @override
  String get cameraInitFailed => '相机启动失败，请重试';

  @override
  String get switchStyle => '换个风格';

  @override
  String get dragHint => '拖动调整位置，双指缩放大小';

  @override
  String favoritesCount(int count) {
    return '$count 套搭配';
  }

  @override
  String get favoritesEmptyTitle => '还没有收藏的搭配';

  @override
  String get favoritesEmptyDesc => '在推荐页点「收藏」，喜欢的搭配就会出现在这里';

  @override
  String get removeFavorite => '取消收藏';

  @override
  String get filterCategory => '按品类筛选';

  @override
  String get filterStyle => '风格';

  @override
  String get profileName => '妙搭用户';

  @override
  String get editNickname => '修改昵称';

  @override
  String get nicknameLabel => '昵称';

  @override
  String get nicknameHint => '请输入昵称';

  @override
  String get nicknameUpdated => '昵称已更新';

  @override
  String get changeAvatar => '更换头像';

  @override
  String get avatarUpdated => '头像已更新';

  @override
  String get statClothes => '衣物';

  @override
  String get statFavorites => '收藏';

  @override
  String get sectionStyle => '风格偏好';

  @override
  String get stylePrefDesc => '选择常穿的风格，推荐时会优先展示';

  @override
  String get sectionBody => '身材数据';

  @override
  String get heightLabel => '身高';

  @override
  String get weightLabel => '体重';

  @override
  String get sectionSettings => '设置';

  @override
  String get languageLabel => '语言';

  @override
  String get langZh => '简体中文';

  @override
  String get langTh => '泰语';

  @override
  String get darkModeLabel => '深色模式';

  @override
  String get clearCacheLabel => '清理缓存';

  @override
  String get clearCacheDesc => '仅清理缩略图与临时截图，衣物与收藏不受影响';

  @override
  String cacheSize(String size) {
    return '当前占用 $size';
  }

  @override
  String clearedToast(int count) {
    return '已清理 $count 个文件';
  }

  @override
  String get usageGuide => '使用说明';

  @override
  String get guideContent =>
      '1. 在「衣橱」里为每件衣物拍一张平铺图，选择品类、色系和风格标签。\n2. 点开任意衣物进入「穿搭推荐」，选择风格或保留「全部风格」，系统会给出 3–5 套搭配。\n3. 点击单品胶囊可锁定该单品，再点「换一批」换组合；点「收藏」保存喜欢的搭配。\n4. 点「预览效果」打开相机，把贴图拖到身上，支持双指缩放与透明度调节，按快门保存截图。\n5. 在「我的」设置常穿风格、身高体重与语言，推荐结果和参考人形会同步变化。';

  @override
  String get close => '关闭';

  @override
  String pieceCount(int count) {
    return '$count 件搭配';
  }

  @override
  String get shuffleOutfit => '换一套';

  @override
  String get alignHint => '拖动「肩」「裆」两点，让服装贴合身体';

  @override
  String get retakePhoto => '重拍';

  @override
  String get brightnessLabel => '亮度';

  @override
  String get resetAdjust => '重置';

  @override
  String get cutoutProcessing => '正在去除服装背景…';

  @override
  String get autoAligned => '已识别姿态并自动对齐';

  @override
  String get fineTune => '微调';

  @override
  String get fitHint => '拖动衣服调整位置，双指缩放大小';

  @override
  String get wardrobeEmptyTitle => '衣橱还是空的';

  @override
  String get wardrobeEmptyDesc => '先添加几件常穿的衣物，推荐才有素材';

  @override
  String get addFirstClothes => '添加第一件衣物';

  @override
  String get camPermTitle => '需要相机权限';

  @override
  String get camPermDesc => '用于拍摄衣物照片，并在相机预览页叠加穿搭贴图';

  @override
  String get camPermGrant => '允许使用';

  @override
  String get camPermDenied => '未获得相机权限，可稍后重试';

  @override
  String get camPermPermanentlyDenied => '相机权限已被永久拒绝，请到系统设置中开启';

  @override
  String get galleryFailed => '图片读取失败，请重试';
}

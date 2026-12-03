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
  String get tabWardrobe => '衣橱';

  @override
  String get tabFavorites => '收藏';

  @override
  String get tabProfile => '我的';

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

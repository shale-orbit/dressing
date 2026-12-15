// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Thai (`th`).
class AppLocalizationsTh extends AppLocalizations {
  AppLocalizationsTh([String locale = 'th']) : super(locale);

  @override
  String get appTitle => 'เดรสซิ่ง';

  @override
  String get tabHome => 'หน้าแรก';

  @override
  String get tabWardrobe => 'ตู้เสื้อผ้า';

  @override
  String get tabFavorites => 'รายการโปรด';

  @override
  String get tabProfile => 'ของฉัน';

  @override
  String get homeGreeting => 'วันนี้ใส่ชุดอะไรดี?';

  @override
  String get homeSubtitle => 'บันทึกเสื้อผ้า แล้วเจอลุคของวันนี้';

  @override
  String get quickWardrobe => 'ตู้เสื้อผ้าของฉัน';

  @override
  String get quickRecommend => 'แนะนำการแต่งตัว';

  @override
  String get quickFavorites => 'รายการโปรดของฉัน';

  @override
  String get wardrobeOverview => 'ภาพรวมตู้เสื้อผ้า';

  @override
  String get viewAll => 'ดูทั้งหมด';

  @override
  String get manageClothes => 'จัดการเสื้อผ้า';

  @override
  String get chooseStyle => 'เลือกสไตล์';

  @override
  String get viewFavorites => 'ดูรายการโปรด';

  @override
  String get save => 'บันทึก';

  @override
  String get cancel => 'ยกเลิก';

  @override
  String get delete => 'ลบ';

  @override
  String get retry => 'ลองอีกครั้ง';

  @override
  String get done => 'เสร็จสิ้น';

  @override
  String get goSettings => 'ไปที่การตั้งค่า';

  @override
  String get all => 'ทั้งหมด';

  @override
  String get typeTop => 'เสื้อ';

  @override
  String get typePants => 'กางเกง';

  @override
  String get typeSkirt => 'กระโปรง';

  @override
  String get typeCoat => 'แจ็คเก็ต';

  @override
  String get typeSweater => 'เสื้อสเวตเตอร์';

  @override
  String get styleCasual => 'ลำลอง';

  @override
  String get styleSweet => 'สวีท';

  @override
  String get styleCommute => 'ออฟฟิศ';

  @override
  String get styleSport => 'สปอร์ต';

  @override
  String get styleMinimal => 'มินิมอล';

  @override
  String get styleBusiness => 'ธุรกิจ';

  @override
  String get seasonSpring => 'ใบไม้ผลิ';

  @override
  String get seasonSummer => 'ฤดูร้อน';

  @override
  String get seasonAutumn => 'ใบไม้ร่วง';

  @override
  String get seasonWinter => 'ฤดูหนาว';

  @override
  String get seasonAll => 'ทุกฤดู';

  @override
  String get colorBlack => 'ดำ';

  @override
  String get colorWhite => 'ขาว';

  @override
  String get colorGray => 'เทา';

  @override
  String get colorBeige => 'เบจ';

  @override
  String get colorBrown => 'น้ำตาล';

  @override
  String get colorRed => 'แดง';

  @override
  String get colorOrange => 'ส้ม';

  @override
  String get colorYellow => 'เหลือง';

  @override
  String get colorPink => 'ชมพู';

  @override
  String get colorGreen => 'เขียว';

  @override
  String get colorBlue => 'น้ำเงิน';

  @override
  String get colorPurple => 'ม่วง';

  @override
  String get colorDenim => 'ยีนส์';

  @override
  String clothesCount(int count) {
    return '$count ชิ้น';
  }

  @override
  String get addClothes => 'เพิ่มเสื้อผ้า';

  @override
  String get fromCamera => 'ถ่ายรูป';

  @override
  String get fromGallery => 'เลือกจากอัลบั้ม';

  @override
  String get editClothes => 'แก้ไขเสื้อผ้า';

  @override
  String get clothesName => 'ชื่อเสื้อผ้า';

  @override
  String get clothesNameHint => 'เช่น เสื้อเชิ้ตสีขาว';

  @override
  String get category => 'หมวดหมู่';

  @override
  String get colorFamily => 'โทนสี';

  @override
  String get styleTags => 'แท็กสไตล์';

  @override
  String get season => 'ฤดูกาล';

  @override
  String get deleteClothes => 'ลบเสื้อผ้า';

  @override
  String get deleteClothesConfirm =>
      'หลังลบแล้วเสื้อผ้าชิ้นนี้จะไม่ถูกใช้แนะนำ และไฟล์รูปจะถูกลบด้วย ยืนยันการลบหรือไม่';

  @override
  String get clothesSaved => 'บันทึกแล้ว';

  @override
  String get clothesDeleted => 'ลบแล้ว';

  @override
  String get nameRequired => 'กรุณากรอกชื่อเสื้อผ้า';

  @override
  String get imageRequired => 'กรุณาเลือกรูปเสื้อผ้าก่อน';

  @override
  String get styleRequired => 'กรุณาเลือกแท็กสไตล์อย่างน้อยหนึ่งรายการ';

  @override
  String get addPhotoHint => 'แตะเพื่อเลือกภาพ';

  @override
  String get recommendTitle => 'แนะนำลุค';

  @override
  String get allStyles => 'ทุกสไตล์';

  @override
  String get changeBatch => 'เปลี่ยนชุดใหม่';

  @override
  String outfitTitle(String style) {
    return 'ลุค$style';
  }

  @override
  String get previewOutfit => 'พรีวิว';

  @override
  String get addToFavorites => 'เก็บ';

  @override
  String get favorited => 'เก็บแล้ว';

  @override
  String get lockItem => 'ล็อกชิ้นนี้';

  @override
  String get unlockItem => 'ปลดล็อก';

  @override
  String get anchorTag => 'ชิ้นหลัก';

  @override
  String missingTypeHint(String type) {
    return 'ขาด$typeอีกหนึ่งชิ้น';
  }

  @override
  String get missingTypeHintDesc =>
      'ดูชุดสองชิ้นไปก่อน เพิ่มชิ้นที่ขาดแล้วคำแนะนำจะสมบูรณ์ขึ้น';

  @override
  String get noOutfitTitle => 'ยังจัดลุคไม่ได้';

  @override
  String get noOutfitDesc => 'เพิ่มเสื้อผ้าอีกสักสองสามชิ้นแล้วลองใหม่';

  @override
  String get batchExhausted => 'แสดงลุคของสไตล์นี้ครบแล้ว';

  @override
  String scorePoints(int score) {
    return '$score คะแนน';
  }

  @override
  String get previewTitle => 'พรีวิวกล้อง';

  @override
  String outfitDesc(String items) {
    return 'ประกอบด้วย $items สไตล์เข้าชุดและสีสันกลมกล่อม';
  }

  @override
  String get uncollected => 'ยกเลิกการเก็บแล้ว';

  @override
  String get favoritedToast => 'เก็บเข้าคอลเลกชันแล้ว';

  @override
  String get showReference => 'แสดงเส้นสัดส่วน';

  @override
  String get hideReference => 'ซ่อนเส้นสัดส่วน';

  @override
  String get flipCamera => 'สลับกล้อง';

  @override
  String get opacityLabel => 'ความโปร่งใสของภาพ';

  @override
  String get capture => 'ถ่ายภาพ';

  @override
  String get capturedToast => 'บันทึกลงอัลบั้มแอปแล้ว';

  @override
  String get cameraUnavailable =>
      'ใช้กล้องไม่ได้ กรุณาตรวจสอบสิทธิ์หรืออุปกรณ์';

  @override
  String get cameraInitFailed => 'เปิดกล้องไม่สำเร็จ กรุณาลองใหม่';

  @override
  String get switchStyle => 'เปลี่ยนสไตล์';

  @override
  String get dragHint => 'ลากเพื่อย้ายตำแหน่ง สองนิ้วเพื่อย่อขยาย';

  @override
  String favoritesCount(int count) {
    return '$count ลุค';
  }

  @override
  String get favoritesEmptyTitle => 'ยังไม่มีลุคที่เก็บไว้';

  @override
  String get favoritesEmptyDesc =>
      'กด «เก็บ» ในหน้าคำแนะนำ ลุคที่ชอบจะมาแสดงที่นี่';

  @override
  String get removeFavorite => 'ยกเลิกการเก็บ';

  @override
  String get filterCategory => 'กรองตามหมวดหมู่';

  @override
  String get filterStyle => 'สไตล์';

  @override
  String get profileName => 'ผู้ใช้เดรสซิ่ง';

  @override
  String get editNickname => 'แก้ไขชื่อเล่น';

  @override
  String get nicknameLabel => 'ชื่อเล่น';

  @override
  String get nicknameHint => 'กรอกชื่อเล่น';

  @override
  String get nicknameUpdated => 'อัปเดตชื่อเล่นแล้ว';

  @override
  String get changeAvatar => 'เปลี่ยนรูปโปรไฟล์';

  @override
  String get avatarUpdated => 'อัปเดตรูปโปรไฟล์แล้ว';

  @override
  String get statClothes => 'เสื้อผ้า';

  @override
  String get statFavorites => 'รายการโปรด';

  @override
  String get sectionStyle => 'สไตล์ที่ชอบ';

  @override
  String get stylePrefDesc => 'เลือกสไตล์ที่ใส่บ่อย ระบบจะแนะนำก่อน';

  @override
  String get sectionBody => 'ข้อมูลรูปร่าง';

  @override
  String get heightLabel => 'ส่วนสูง';

  @override
  String get weightLabel => 'น้ำหนัก';

  @override
  String get sectionSettings => 'ตั้งค่า';

  @override
  String get languageLabel => 'ภาษา';

  @override
  String get langZh => 'จีนตัวย่อ';

  @override
  String get langTh => 'ไทย';

  @override
  String get darkModeLabel => 'โหมดมืด';

  @override
  String get clearCacheLabel => 'ล้างแคช';

  @override
  String get clearCacheDesc =>
      'ล้างเฉพาะภาพย่อและภาพชั่วคราว ข้อมูลเสื้อผ้าและรายการโปรดยังอยู่';

  @override
  String cacheSize(String size) {
    return 'ใช้พื้นที่ $size';
  }

  @override
  String clearedToast(int count) {
    return 'ล้างแล้ว $count ไฟล์';
  }

  @override
  String get usageGuide => 'วิธีใช้งาน';

  @override
  String get guideContent =>
      '1. ใน «ตู้เสื้อผ้า» ถ่ายภาพเสื้อผ้าแต่ละชิ้น แล้วเลือกหมวดหมู่ โทนสี และแท็กสไตล์\n2. แตะเสื้อผ้าชิ้นใดก็ได้เพื่อเข้าสู่ «แนะนำลุค» เลือกสไตล์หรือใช้ «ทุกสไตล์» ระบบจะเสนอ 3–5 ลุค\n3. แตะป้ายของชิ้นไหนเพื่อล็อกชิ้นนั้น แล้วกด «เปลี่ยนชุดใหม่» เพื่อสลับชุด กด «เก็บ» เพื่อบันทึกลุคที่ชอบ\n4. กด «พรีวิว» เพื่อเปิดกล้อง ลากภาพไปทับตัว สองนิ้วเพื่อย่อขยาย ปรับความโปร่งใส แล้วกดชัตเตอร์เพื่อบันทึกภาพ\n5. ใน «ของฉัน» ตั้งสไตล์ที่ใส่บ่อย ส่วนสูง น้ำหนัก และภาษา คำแนะนำกับหุ่นอ้างอิงจะเปลี่ยนตาม';

  @override
  String get close => 'ปิด';

  @override
  String pieceCount(int count) {
    return '$count ชิ้น';
  }

  @override
  String get shuffleOutfit => 'สลับชุด';

  @override
  String get alignHint => 'ลากจุด «ไหล่» และ «เป้า» ให้เสื้อผ้าพอดีกับร่างกาย';

  @override
  String get retakePhoto => 'ถ่ายใหม่';

  @override
  String get brightnessLabel => 'ความสว่าง';

  @override
  String get resetAdjust => 'รีเซ็ต';

  @override
  String get cutoutProcessing => 'กำลังตัดพื้นหลังเสื้อผ้า…';

  @override
  String get autoAligned => 'ตรวจจับท่าทางและจัดแนวอัตโนมัติแล้ว';

  @override
  String get fineTune => 'ปรับละเอียด';

  @override
  String get fitHint => 'ลากเสื้อผ้าเพื่อจัดตำแหน่ง ใช้นิ้วสองนิ้วย่อ/ขยาย';

  @override
  String get wardrobeEmptyTitle => 'ตู้เสื้อผ้ายังว่างอยู่';

  @override
  String get wardrobeEmptyDesc =>
      'เพิ่มเสื้อผ้าที่ใส่บ่อยก่อน เพื่อให้ระบบมีข้อมูลแนะนำ';

  @override
  String get addFirstClothes => 'เพิ่มเสื้อผ้าชิ้นแรก';

  @override
  String get camPermTitle => 'ต้องการสิทธิ์ใช้กล้อง';

  @override
  String get camPermDesc => 'ใช้ถ่ายรูปเสื้อผ้าและแสดงลุคซ้อนบนภาพกล้อง';

  @override
  String get camPermGrant => 'อนุญาตให้ใช้';

  @override
  String get camPermDenied => 'ยังไม่ได้รับสิทธิ์กล้อง ลองใหม่อีกครั้งได้';

  @override
  String get camPermPermanentlyDenied =>
      'สิทธิ์กล้องถูกปิดถาวร กรุณาเปิดในการตั้งค่าระบบ';

  @override
  String get galleryFailed => 'อ่านรูปภาพไม่สำเร็จ กรุณาลองใหม่';
}

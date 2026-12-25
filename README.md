<div align="center">

# 妙搭穿搭 dressing

**记录衣物，找到今日搭配**

一款基于 Flutter 的本地衣物管理与智能穿搭推荐 App，支持拍照试穿

![Flutter](https://img.shields.io/badge/Flutter-3.47-02569B?logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-3.13-0175C2?logo=dart&logoColor=white)
![Platform](https://img.shields.io/badge/Platform-Android-3DDC84?logo=android&logoColor=white)
![Version](https://img.shields.io/badge/Version-1.0.0-brightgreen)

</div>

## 简介

妙搭穿搭是一款面向学生群体的手机穿搭 App。把衣柜里的衣服拍照存进来，按风格、色系、季节分类管理，App 会根据风格匹配度和色彩协调度自动推荐整套搭配，并支持「拍照试穿」——拍一张全身照，就能看到这套衣服穿在自己身上的效果。

- **完全离线**：衣物、搭配、照片全部保存在手机本地，不依赖账号和网络
- **智能推荐**：结合风格标签与色彩和谐度打分，给出匹配度和推荐理由
- **拍照试穿**：基于人体姿态识别自动对齐服装，可手动微调，支持保存效果图
- **简洁易用**：三个入口直达核心功能，支持深色模式与中/泰双语

## 下载安装

<div align="center">

<img src="image/qrcode.png" width="240"/>

**扫码下载 APK**（Android 8.0 及以上）

</div>

也可以直接前往 [Releases](https://github.com/shale-orbit/dressing/releases/latest) 页面下载最新版 `dressing.apk`。

安装说明：

1. 用手机扫描上方二维码，或在浏览器打开 Release 链接
2. 下载 `dressing.apk`
3. 按提示允许「安装未知来源应用」，完成安装
4. 首次进入试穿功能时，允许相机与相册权限

### 扫码与下载常见问题

- **无法识别二维码**：已重新生成纯黑白、完整留白边距的二维码，并放大页面显示尺寸；如仍无法识别，可直接使用上方 Releases 链接。
- **提示 `ERR_CONNECTION_TIMED_OUT`**：表示二维码已识别，但手机当前网络连接 GitHub 超时，并非 APK 不存在。可尝试在系统浏览器中打开、切换 Wi-Fi/流量，或换用可正常访问 GitHub 的网络。
- **微信中无法下载 APK**：微信内置浏览器可能限制下载，请复制链接到系统浏览器，打开 Release 页面后点击 `dressing.apk`。

## 界面预览

<table>
  <tr>
    <td align="center"><img src="image/01-home.jpg" width="220"/><br/><sub><b>首页</b> · 三大功能入口</sub></td>
    <td align="center"><img src="image/02-wardrobe.jpg" width="220"/><br/><sub><b>我的衣物库</b> · 分类管理衣物</sub></td>
    <td align="center"><img src="image/03-add-clothes.jpg" width="220"/><br/><sub><b>添加衣物</b> · 图片与多维度标签</sub></td>
  </tr>
  <tr>
    <td align="center"><img src="image/04-recommend.jpg" width="220"/><br/><sub><b>穿搭推荐</b> · 搭配方案与匹配度</sub></td>
    <td align="center"><img src="image/05-favorites.jpg" width="220"/><br/><sub><b>收藏夹</b> · 按品类与风格筛选</sub></td>
    <td align="center"><img src="image/06-camera.jpg" width="220"/><br/><sub><b>相机预览</b> · 取景与单品开关</sub></td>
  </tr>
  <tr>
    <td align="center"><img src="image/07-tryon.jpg" width="220"/><br/><sub><b>拍照试穿</b> · 服装合成效果</sub></td>
    <td align="center"><img src="image/08-profile.jpg" width="220"/><br/><sub><b>我的</b> · 风格偏好与身材数据</sub></td>
    <td align="center"><img src="image/09-settings.jpg" width="220"/><br/><sub><b>设置</b> · 语言、深色模式、缓存</sub></td>
  </tr>
</table>

## 功能

### 我的衣物库

- 拍照或从相册导入衣物，自动生成缩略图，原图保存在应用私有目录
- 每件衣物可设置名称、品类（上衣 / 裤子 / 半身裙 / 外套 / 毛衣）、色系（13 种）、风格标签（休闲 / 甜美 / 通勤 / 运动 / 简约 / 商务）、适穿季节（春 / 夏 / 秋 / 冬 / 四季）
- 支持编辑与删除，衣物数量实时统计

### 穿搭推荐

- 选择风格偏好后一键生成搭配，也可切换「全部风格」浏览
- 推荐引擎综合**风格匹配度**与**色彩和谐度**打分，输出 0–100 匹配度与推荐理由
- 每个搭配展示单品缩略图与标签，可直接收藏或进入试穿

### 收藏夹

- 保存喜欢的搭配，展示评分与组成单品
- 支持按**品类**与**风格**两行胶囊筛选，快速找回某一类搭配
- 可直接取消收藏或跳转试穿

### 拍照试穿

完整流程：**选中搭配 → 拍摄（或选择）全身照 → 自动对齐 → 微调 → 保存**

- 自动抠图：从衣物照片中分离主体，边缘羽化、去除背景色残留
- 姿态识别：使用 ML Kit 检测 33 个人体关键点，取肩、髋、踝等位置自动对齐服装
- 服装合成：按服装自身宽高比铺贴，网格变形贴合身体，叠加接触阴影统一光影
- 手动微调：识别不理想时可用单指拖动位置、双指缩放大小
- 一键保存合成后的效果图到相册

> **当前局限**：本版本的服装贴合基于肩、髋、踝等关键点做整体对齐，并**不会**按身体轮廓逐像素避让。因此遇到连帽卫衣、蓬松毛领等体积较大的单品时，帽子部分可能覆盖到面部区域（如上图所示）；袖子与手臂的贴合也只在正面姿态下成立。实际使用中可通过**单指下移、双指缩小**手动修正。后续可引入人体分割（把服装裁剪到"人体区域"内）来彻底解决遮挡问题。

### 我的

- 头像与昵称可修改，与衣物、收藏数据一起持久化
- 设置常穿风格与身高体重，推荐时优先考虑
- 支持简体中文 / 泰语切换、深色模式、缓存清理与使用说明

## 开发

### 技术栈

| 类别 | 技术 |
| --- | --- |
| 框架 | Flutter 3.47 / Dart 3.13 |
| 状态管理 | `ChangeNotifier` + `InheritedWidget`，不引入第三方状态库 |
| 本地存储 | Hive 2.2.3（自定义 TypeAdapter，二进制存取） |
| 相机与选图 | `camera`、`image_picker`、`permission_handler` |
| 图像处理 | `image` 包在 Isolate 中完成解码、缩放、抠图与合成 |
| 姿态识别 | `google_mlkit_pose_detection`（设备端推理） |
| 国际化 | `flutter_localizations` + ARB，支持 zh / th |

### 目录结构

```
lib/
├── core/            主题、枚举文案、通用组件、权限流程
├── data/
│   ├── models/      衣物、搭配、用户偏好与 Hive 适配器
│   ├── services/    Hive、图片、抠图、姿态识别
│   ├── repositories/ 衣物、收藏、偏好仓库
│   └── recommendation/ 推荐引擎与配色和谐算法
├── features/
│   ├── home/        首页
│   ├── wardrobe/    衣物库、添加/编辑衣物
│   ├── recommend/   穿搭推荐
│   ├── favorites/   收藏夹
│   ├── camera/      相机预览、试穿合成
│   ├── profile/     我的
│   └── shell/       底部导航容器
└── l10n/            多语言资源
```

### 本地运行

```bash
flutter pub get
flutter gen-l10n
flutter run
```

### 构建安装包

```bash
flutter build apk --release --split-per-abi
```

产物位于 `build/app/outputs/flutter-apk/`。

## 隐私

- **数据不出手机**：衣物信息、搭配记录、个人偏好全部存储在本机 Hive 数据库，不上传任何服务器
- **照片仅本地使用**：导入的衣物图片、试穿照片保存在应用私有目录，其他 App 无法访问
- **权限最小化**：相机权限仅用于拍摄试穿照片，相册权限仅用于选择衣物图片与读取照片
- **设备端识别**：姿态识别由 ML Kit 在手机本地完成，照片不会发送到云端
- **随时清除**：卸载 App 或在设置中清理缓存即可删除全部数据

---

<div align="center"><sub>Flutter 课程期末作业 · 妙搭穿搭 dressing</sub></div>

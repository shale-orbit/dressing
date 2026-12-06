import 'dart:io';

import 'package:flutter/material.dart';

import '../../app_scope.dart';
import '../../core/i18n/enum_labels.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/common.dart';
import '../../core/widgets/image_pick_sheet.dart';
import '../../data/models/enums.dart';
import '../../data/models/user_pref.dart';
import '../../l10n/app_localizations.dart';

/// 我的页：统计、风格偏好、身材数据与设置
class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  int? _cacheBytes;
  bool _clearing = false;
  late int _height;
  late int _weight;

  @override
  void initState() {
    super.initState();
    final pref = AppScope.read(context).prefs.value;
    _height = pref.height;
    _weight = pref.weight;
    _loadCacheSize();
  }

  Future<void> _loadCacheSize() async {
    final bytes = await AppScope.read(context).images.cacheSize();
    if (mounted) setState(() => _cacheBytes = bytes);
  }

  void _toggleStyle(StyleType style) {
    final prefs = AppScope.read(context).prefs;
    final next = {...prefs.value.selectedStyles};
    if (!next.remove(style)) next.add(style);
    prefs.update((pref) => pref.copyWith(selectedStyles: next.toList()));
  }

  void _saveBody({int? height, int? weight}) {
    AppScope.read(context).prefs.update(
          (pref) => pref.copyWith(height: height, weight: weight),
        );
  }

  void _setLanguage(String language) {
    AppScope.read(context).prefs.update(
          (pref) => pref.copyWith(language: language),
        );
  }

  /// 更换头像：选图 → 落到 avatars 目录 → 写回偏好 → 清理旧文件
  Future<void> _changeAvatar() async {
    final scope = AppScope.read(context);
    final file = await ImagePickSheet.pick(context);
    if (file == null) return;
    final oldName = scope.prefs.value.avatarName;
    final name = await scope.images.saveAvatar(file);
    await scope.prefs.update((pref) => pref.copyWith(avatarName: name));
    if (oldName.isNotEmpty && oldName != name) {
      await scope.images.deleteAvatar(oldName);
    }
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(AppLocalizations.of(context).avatarUpdated)),
    );
  }

  /// 修改昵称：留空则回退到默认名称
  Future<void> _editNickname() async {
    final l10n = AppLocalizations.of(context);
    final prefs = AppScope.read(context).prefs;
    final initial = prefs.value.nickname;
    var text = initial;
    final result = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.editNickname),
        content: TextFormField(
          initialValue: initial,
          autofocus: true,
          maxLength: 16,
          textInputAction: TextInputAction.done,
          decoration: InputDecoration(
            labelText: l10n.nicknameLabel,
            hintText: l10n.nicknameHint,
          ),
          onChanged: (value) => text = value,
          onFieldSubmitted: (value) => Navigator.pop(dialogContext, value.trim()),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, text.trim()),
            child: Text(l10n.save),
          ),
        ],
      ),
    );
    if (result == null) return;
    await prefs.update((pref) => pref.copyWith(nickname: result));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(l10n.nicknameUpdated)),
    );
  }

  Future<void> _clearCache() async {
    if (_clearing) return;
    final l10n = AppLocalizations.of(context);
    final scope = AppScope.read(context);
    setState(() => _clearing = true);
    final result = await scope.images.clearCache();
    if (!mounted) return;
    setState(() {
      _clearing = false;
      _cacheBytes = 0;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(l10n.clearedToast(result.removedFiles))),
    );
  }

  void _showGuide() {
    final l10n = AppLocalizations.of(context);
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.usageGuide),
        content: SingleChildScrollView(
          child: Text(
            l10n.guideContent,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(l10n.close),
          ),
        ],
      ),
    );
  }

  String _formatBytes(int bytes) {
    if (bytes >= 1024 * 1024) {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    }
    if (bytes >= 1024) return '${(bytes / 1024).round()} KB';
    return '$bytes B';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scope = AppScope.of(context);
    final pref = scope.prefs.value;

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          PageHeader(
            title: l10n.tabProfile,
            padding: EdgeInsets.zero,
          ),
          const SizedBox(height: 14),
          _profileCard(l10n, pref, scope.clothes.count, scope.favorites.count),
          const SizedBox(height: 26),
          _sectionTitle(l10n.sectionStyle, l10n.stylePrefDesc),
          const SizedBox(height: 12),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              for (final style in StyleType.values)
                SelectPill(
                  label: style.label(l10n),
                  selected: pref.selectedStyles.contains(style),
                  onTap: () => _toggleStyle(style),
                ),
            ],
          ),
          const SizedBox(height: 26),
          _sectionTitle(l10n.sectionBody, null),
          const SizedBox(height: 12),
          _bodyCard(l10n),
          const SizedBox(height: 26),
          _sectionTitle(l10n.sectionSettings, null),
          const SizedBox(height: 12),
          _settingsCard(l10n, pref),
        ],
      ),
    );
  }

  Widget _profileCard(
    AppLocalizations l10n,
    UserPref pref,
    int clothesCount,
    int favoritesCount,
  ) {
    final colors = Theme.of(context).colorScheme;
    final isLight = colors.brightness == Brightness.light;

    return Container(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadii.xl),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isLight
              ? const [AppColors.accentSoft, AppColors.surface]
              : [AppColors.darkSurfaceAlt, AppColors.darkSurface],
        ),
        border: Border.all(
          color: isLight ? AppColors.line : AppColors.darkLine,
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              _avatar(l10n, pref),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    InkWell(
                      onTap: _editNickname,
                      borderRadius: BorderRadius.circular(8),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 2,
                          vertical: 2,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Flexible(
                              child: Text(
                                pref.nickname.isEmpty
                                    ? l10n.profileName
                                    : pref.nickname,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style:
                                    Theme.of(context).textTheme.titleLarge,
                              ),
                            ),
                            const SizedBox(width: 6),
                            const Icon(
                              Icons.edit_rounded,
                              size: 15,
                              color: AppColors.inkFaint,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      pref.isThai ? l10n.langTh : l10n.langZh,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Divider(color: isLight ? AppColors.line : AppColors.darkLine),
          Row(
            children: [
              _statItem('$clothesCount', l10n.statClothes),
              Container(
                width: 1,
                height: 32,
                color: isLight ? AppColors.line : AppColors.darkLine,
              ),
              _statItem('$favoritesCount', l10n.statFavorites),
            ],
          ),
        ],
      ),
    );
  }

  /// 头像：有自定义图片就显示图片，否则用默认图标；点击可更换
  Widget _avatar(AppLocalizations l10n, UserPref pref) {
    final images = AppScope.of(context).images;
    File? file;
    if (pref.avatarName.isNotEmpty) {
      final candidate = images.avatarFile(pref.avatarName);
      if (candidate.existsSync()) file = candidate;
    }
    final colors = Theme.of(context).colorScheme;
    final isLight = colors.brightness == Brightness.light;

    return Tooltip(
      message: l10n.changeAvatar,
      child: InkWell(
        onTap: _changeAvatar,
        customBorder: const CircleBorder(),
        child: SizedBox(
          width: 58,
          height: 58,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              ClipOval(
                child: Container(
                  width: 56,
                  height: 56,
                  color: AppColors.accent,
                  child: file != null
                      ? Image.file(file, fit: BoxFit.cover, cacheWidth: 168)
                      : const Icon(
                          Icons.person_rounded,
                          size: 30,
                          color: AppColors.accentInk,
                        ),
                ),
              ),
              Positioned(
                right: 0,
                bottom: 0,
                child: Container(
                  width: 20,
                  height: 20,
                  decoration: BoxDecoration(
                    color: colors.surface,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: isLight ? AppColors.line : AppColors.darkLine,
                    ),
                  ),
                  child: const Icon(
                    Icons.edit_rounded,
                    size: 11,
                    color: AppColors.accentDeep,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _statItem(String value, String label) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: Column(
          children: [
            Text(
              value,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 2),
            Text(label, style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
      ),
    );
  }

  Widget _bodyCard(AppLocalizations l10n) {
    return SoftCard(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
      child: Column(
        children: [
          _sliderRow(
            label: l10n.heightLabel,
            value: '$_height cm',
            slider: Slider(
              value: _height.toDouble(),
              min: UserPref.minHeight.toDouble(),
              max: UserPref.maxHeight.toDouble(),
              divisions: UserPref.maxHeight - UserPref.minHeight,
              onChanged: (v) => setState(() => _height = v.round()),
              onChangeEnd: (v) => _saveBody(height: v.round()),
            ),
          ),
          Divider(color: Theme.of(context).dividerColor),
          _sliderRow(
            label: l10n.weightLabel,
            value: '$_weight kg',
            slider: Slider(
              value: _weight.toDouble(),
              min: UserPref.minWeight.toDouble(),
              max: UserPref.maxWeight.toDouble(),
              divisions: UserPref.maxWeight - UserPref.minWeight,
              onChanged: (v) => setState(() => _weight = v.round()),
              onChangeEnd: (v) => _saveBody(weight: v.round()),
            ),
          ),
        ],
      ),
    );
  }

  Widget _sliderRow({
    required String label,
    required String value,
    required Widget slider,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(label, style: Theme.of(context).textTheme.titleMedium),
            const Spacer(),
            Text(
              value,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.accentDeep,
              ),
            ),
          ],
        ),
        SizedBox(height: 34, child: slider),
      ],
    );
  }

  Widget _settingsCard(AppLocalizations l10n, UserPref pref) {
    final divider = Divider(color: Theme.of(context).dividerColor);
    final cacheText = _cacheBytes == null
        ? l10n.clearCacheDesc
        : l10n.cacheSize(_formatBytes(_cacheBytes!));

    return SoftCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          _SettingRow(
            icon: Icons.translate_rounded,
            title: l10n.languageLabel,
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                SelectPill(
                  label: l10n.langZh,
                  selected: !pref.isThai,
                  dense: true,
                  onTap: () => _setLanguage(UserPref.zh),
                ),
                const SizedBox(width: 8),
                SelectPill(
                  label: l10n.langTh,
                  selected: pref.isThai,
                  dense: true,
                  onTap: () => _setLanguage(UserPref.th),
                ),
              ],
            ),
          ),
          divider,
          _SettingRow(
            icon: Icons.dark_mode_outlined,
            title: l10n.darkModeLabel,
            trailing: Switch(
              value: pref.darkMode,
              onChanged: (value) => AppScope.read(context).prefs.update(
                    (p) => p.copyWith(darkMode: value),
                  ),
            ),
          ),
          divider,
          _SettingRow(
            icon: Icons.cleaning_services_outlined,
            title: l10n.clearCacheLabel,
            subtitle: cacheText,
            onTap: _clearing ? null : _clearCache,
            trailing: _clearing
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(
                    Icons.chevron_right_rounded,
                    color: AppColors.inkFaint,
                  ),
          ),
          divider,
          _SettingRow(
            icon: Icons.menu_book_outlined,
            title: l10n.usageGuide,
            onTap: _showGuide,
            trailing: const Icon(
              Icons.chevron_right_rounded,
              color: AppColors.inkFaint,
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String title, String? subtitle) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: Theme.of(context).textTheme.titleLarge),
        if (subtitle != null) ...[
          const SizedBox(height: 4),
          Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
        ],
      ],
    );
  }
}

class _SettingRow extends StatelessWidget {
  const _SettingRow({
    required this.icon,
    required this.title,
    this.subtitle,
    this.trailing,
    this.onTap,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Icon(
              icon,
              size: 20,
              color: Theme.of(context).colorScheme.onSurface.withValues(alpha: .7),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitle!,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ],
              ),
            ),
            ?trailing,
          ],
        ),
      ),
    );
  }
}

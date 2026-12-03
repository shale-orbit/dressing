import 'dart:io';

import 'package:flutter/material.dart';

import '../../app_scope.dart';
import '../../core/i18n/enum_labels.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/image_pick_sheet.dart';
import '../../data/models/clothes.dart';
import '../../data/models/enums.dart';
import '../../l10n/app_localizations.dart';

/// 衣物新增/编辑子页面
class EditClothesPage extends StatefulWidget {
  const EditClothesPage({super.key, this.existing, this.initialImage});

  final Clothes? existing;
  final File? initialImage;

  @override
  State<EditClothesPage> createState() => _EditClothesPageState();
}

class _EditClothesPageState extends State<EditClothesPage> {
  late final TextEditingController _name;
  late ClothesType _type;
  late ColorFamily _color;
  late Set<StyleType> _styles;
  late SeasonType _season;
  File? _pickedImage;
  bool _saving = false;

  bool get _isEdit => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    _name = TextEditingController(text: existing?.name ?? '');
    _type = existing?.type ?? ClothesType.top;
    _color = existing?.color ?? ColorFamily.white;
    _styles = {...?existing?.tagList};
    _season = existing?.season ?? SeasonType.all;
    _pickedImage = widget.initialImage;
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final file = await ImagePickSheet.pick(context);
    if (file == null || !mounted) return;
    setState(() => _pickedImage = file);
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    final name = _name.text.trim();
    if (name.isEmpty) {
      _toast(l10n.nameRequired);
      return;
    }
    if (!_isEdit && _pickedImage == null) {
      _toast(l10n.imageRequired);
      return;
    }
    if (_styles.isEmpty) {
      _toast(l10n.styleRequired);
      return;
    }

    setState(() => _saving = true);
    final scope = AppScope.of(context);
    try {
      if (!_isEdit) {
        final imported = await scope.images.importImage(_pickedImage!);
        final now = DateTime.now();
        await scope.clothes.save(
          Clothes(
            id: now.microsecondsSinceEpoch,
            name: name,
            type: _type,
            color: _color,
            tagList: _styles.toList(),
            season: _season,
            imgPath: imported.imgName,
            thumbPath: imported.thumbName,
            createdAt: now.millisecondsSinceEpoch,
          ),
        );
      } else {
        var imgName = widget.existing!.imgPath;
        var thumbName = widget.existing!.thumbPath;
        if (_pickedImage != null) {
          final imported = await scope.images.importImage(_pickedImage!);
          await scope.images
              .deleteClothesImages(widget.existing!.imgPath, widget.existing!.thumbPath);
          imgName = imported.imgName;
          thumbName = imported.thumbName;
        }
        await scope.clothes.save(
          widget.existing!.copyWith(
            name: name,
            type: _type,
            color: _color,
            tagList: _styles.toList(),
            season: _season,
            imgPath: imgName,
            thumbPath: thumbName,
          ),
        );
      }
      if (!mounted) return;
      Navigator.pop(context, true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _delete() async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.deleteClothes),
        content: Text(l10n.deleteClothesConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
              foregroundColor: Theme.of(context).colorScheme.onError,
            ),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(l10n.delete),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    final scope = AppScope.of(context);
    final existing = widget.existing!;
    await scope.clothes.archive(existing);
    await scope.images.deleteClothesImages(existing.imgPath, existing.thumbPath);
    if (!mounted) return;
    Navigator.pop(context, false);
  }

  void _toast(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.close_rounded),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(_isEdit ? l10n.editClothes : l10n.addClothes),
        actions: [
          TextButton(
            onPressed: _saving ? null : _save,
            child: Text(
              l10n.save,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: colors.brightness == Brightness.light
                    ? AppColors.accentDeep
                    : AppColors.accent,
              ),
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 40),
        children: [
          _imageBox(l10n),
          const SizedBox(height: 24),
          _sectionLabel(l10n.clothesName),
          const SizedBox(height: 10),
          TextField(
            controller: _name,
            maxLength: 24,
            decoration: InputDecoration(
              hintText: l10n.clothesNameHint,
              counterText: '',
            ),
            textInputAction: TextInputAction.done,
          ),
          const SizedBox(height: 22),
          _sectionLabel(l10n.category),
          const SizedBox(height: 10),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              for (final type in ClothesType.values)
                _SelectPill(
                  label: type.label(l10n),
                  selected: _type == type,
                  onTap: () => setState(() => _type = type),
                ),
            ],
          ),
          const SizedBox(height: 22),
          _sectionLabel(l10n.colorFamily),
          const SizedBox(height: 12),
          Wrap(
            spacing: 14,
            runSpacing: 14,
            children: [
              for (final color in ColorFamily.values)
                _ColorDot(
                  color: color,
                  label: color.label(l10n),
                  selected: _color == color,
                  onTap: () => setState(() => _color = color),
                ),
            ],
          ),
          const SizedBox(height: 22),
          _sectionLabel(l10n.styleTags),
          const SizedBox(height: 10),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              for (final style in StyleType.values)
                _SelectPill(
                  label: style.label(l10n),
                  selected: _styles.contains(style),
                  onTap: () => setState(() {
                    if (!_styles.remove(style)) _styles.add(style);
                  }),
                ),
            ],
          ),
          const SizedBox(height: 22),
          _sectionLabel(l10n.season),
          const SizedBox(height: 10),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              for (final season in SeasonType.values)
                _SelectPill(
                  label: season.label(l10n),
                  selected: _season == season,
                  onTap: () => setState(() => _season = season),
                ),
            ],
          ),
          if (_isEdit) ...[
            const SizedBox(height: 32),
            TextButton.icon(
              onPressed: _delete,
              icon: Icon(Icons.delete_outline_rounded,
                  color: colors.error, size: 20),
              label: Text(
                l10n.deleteClothes,
                style: TextStyle(color: colors.error),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _imageBox(AppLocalizations l10n) {
    final existing = widget.existing;
    final radius = BorderRadius.circular(AppRadii.lg);
    Widget child;
    if (_pickedImage != null) {
      child = Image.file(_pickedImage!, fit: BoxFit.cover);
    } else if (existing != null) {
      final file = AppScope.of(context)
          .images
          .displayFile(existing.thumbPath, existing.imgPath);
      child = file == null
          ? const ColoredBox(color: AppColors.surfaceAlt)
          : Image.file(file, fit: BoxFit.cover);
    } else {
      child = ColoredBox(
        color: AppColors.surfaceAlt,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.add_photo_alternate_outlined,
                size: 34, color: AppColors.inkFaint),
            const SizedBox(height: 8),
            Text(l10n.addPhotoHint,
                style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
      );
    }

    return GestureDetector(
      onTap: _pickImage,
      child: ClipRRect(
        borderRadius: radius,
        child: AspectRatio(
          aspectRatio: 4 / 3,
          child: Stack(
            fit: StackFit.expand,
            children: [
              child,
              Positioned(
                right: 12,
                bottom: 12,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: .55),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.autorenew_rounded,
                          size: 14, color: Colors.white),
                      const SizedBox(width: 5),
                      Text(
                        l10n.fromGallery,
                        style: const TextStyle(
                          fontSize: 11,
                          color: Colors.white,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _sectionLabel(String text) {
    return Text(
      text,
      style: Theme.of(context).textTheme.labelLarge,
    );
  }
}

class _SelectPill extends StatelessWidget {
  const _SelectPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final isLight = colors.brightness == Brightness.light;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: selected
              ? (isLight ? AppColors.accentSoft : AppColors.accent.withValues(alpha: .18))
              : colors.surface,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: selected
                ? AppColors.accent
                : (isLight ? AppColors.line : AppColors.darkLine),
            width: selected ? 1.4 : 1,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
            color: selected
                ? (isLight ? AppColors.accentDeep : AppColors.accent)
                : colors.onSurface.withValues(alpha: .82),
          ),
        ),
      ),
    );
  }
}

class _ColorDot extends StatelessWidget {
  const _ColorDot({
    required this.color,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final ColorFamily color;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: SizedBox(
          width: 62,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 160),
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: color.swatch,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: selected ? AppColors.accent : colors.onSurface.withValues(alpha: .12),
                    width: selected ? 2.4 : 1,
                  ),
                  boxShadow: selected
                      ? [
                          BoxShadow(
                            color: AppColors.accent.withValues(alpha: .28),
                            blurRadius: 10,
                          ),
                        ]
                      : null,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11,
                  color: selected
                      ? colors.onSurface
                      : colors.onSurface.withValues(alpha: .6),
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

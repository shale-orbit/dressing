import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../../app_scope.dart';
import '../../core/i18n/enum_labels.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/clothes_image.dart';
import '../../core/widgets/common.dart';
import '../../core/widgets/image_pick_sheet.dart';
import '../../data/models/clothes.dart';
import '../../l10n/app_localizations.dart';
import '../recommend/recommend_page.dart';
import 'edit_clothes_page.dart';

class WardrobePage extends StatelessWidget {
  const WardrobePage({super.key});

  Future<void> _addClothes(BuildContext context) async {
    final file = await ImagePickSheet.pick(context);
    if (file == null || !context.mounted) return;
    await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => EditClothesPage(initialImage: file),
      ),
    );
  }

  Future<void> _editClothes(BuildContext context, Clothes clothes) async {
    await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => EditClothesPage(existing: clothes)),
    );
  }

  void _openRecommend(BuildContext context, Clothes clothes) {
    Navigator.push<void>(
      context,
      MaterialPageRoute(builder: (_) => RecommendPage(anchor: clothes)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final repo = AppScope.of(context).clothes;

    return ValueListenableBuilder<Box<Clothes>>(
      valueListenable: repo.listenable,
      builder: (context, box, _) {
        final clothes = repo.active;
        return SafeArea(
          bottom: false,
          child: Stack(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  PageHeader(
                    title: l10n.tabWardrobe,
                    subtitle: l10n.clothesCount(clothes.length),
                  ),
                  Expanded(
                    child: clothes.isEmpty
                        ? EmptyState(
                            icon: Icons.checkroom_rounded,
                            title: l10n.wardrobeEmptyTitle,
                            description: l10n.wardrobeEmptyDesc,
                            actionLabel: l10n.addFirstClothes,
                            onAction: () => _addClothes(context),
                          )
                        : GridView.builder(
                            padding: const EdgeInsets.fromLTRB(20, 4, 20, 96),
                            gridDelegate:
                                const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              mainAxisSpacing: 14,
                              crossAxisSpacing: 14,
                              childAspectRatio: .74,
                            ),
                            itemCount: clothes.length,
                            itemBuilder: (context, index) {
                              final item = clothes[index];
                              return _ClothesCard(
                                clothes: item,
                                onTap: () => _openRecommend(context, item),
                                onEdit: () => _editClothes(context, item),
                              );
                            },
                          ),
                  ),
                ],
              ),
              Positioned(
                right: 20,
                bottom: 20,
                child: _AddButton(onTap: () => _addClothes(context)),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _AddButton extends StatelessWidget {
  const _AddButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: AppLocalizations.of(context).addClothes,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: 58,
          height: 58,
          decoration: BoxDecoration(
            color: AppColors.ink,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: AppColors.ink.withValues(alpha: .22),
                blurRadius: 18,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: const Icon(Icons.add_rounded, color: Colors.white, size: 28),
        ),
      ),
    );
  }
}

class _ClothesCard extends StatelessWidget {
  const _ClothesCard({
    required this.clothes,
    required this.onTap,
    required this.onEdit,
  });

  final Clothes clothes;
  final VoidCallback onTap;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    final radius = BorderRadius.circular(AppRadii.lg);

    return Material(
      color: colors.surface,
      borderRadius: radius,
      child: InkWell(
        onTap: onTap,
        onLongPress: onEdit,
        borderRadius: radius,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: radius,
            border: Border.all(
              color: colors.brightness == Brightness.light
                  ? AppColors.line
                  : AppColors.darkLine,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(AppRadii.lg),
                  ),
                  child: SizedBox.expand(
                    child: ClothesImage(
                      thumbName: clothes.thumbPath,
                      imgName: clothes.imgPath,
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      clothes.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Container(
                          width: 10,
                          height: 10,
                          decoration: BoxDecoration(
                            color: clothes.color.swatch,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: colors.onSurface.withValues(alpha: .18),
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          clothes.type.label(l10n),
                          style: Theme.of(context).textTheme.labelSmall,
                        ),
                        const Spacer(),
                        if (clothes.tagList.isNotEmpty)
                          Flexible(
                            child: Text(
                              clothes.tagList.map((e) => e.label(l10n)).join(' / '),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.right,
                              style: const TextStyle(
                                fontSize: 10.5,
                                color: AppColors.inkFaint,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

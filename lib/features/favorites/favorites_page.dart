import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';

class FavoritesPage extends StatelessWidget {
  const FavoritesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Center(
        child: Text(
          AppLocalizations.of(context).tabFavorites,
          style: Theme.of(context).textTheme.titleLarge,
        ),
      ),
    );
  }
}

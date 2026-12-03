import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';

class WardrobePage extends StatelessWidget {
  const WardrobePage({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Center(
        child: Text(
          AppLocalizations.of(context).tabWardrobe,
          style: Theme.of(context).textTheme.titleLarge,
        ),
      ),
    );
  }
}

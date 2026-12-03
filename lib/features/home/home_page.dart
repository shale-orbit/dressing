import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Center(
        child: Text(
          AppLocalizations.of(context).tabHome,
          style: Theme.of(context).textTheme.titleLarge,
        ),
      ),
    );
  }
}

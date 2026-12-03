import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Center(
        child: Text(
          AppLocalizations.of(context).tabProfile,
          style: Theme.of(context).textTheme.titleLarge,
        ),
      ),
    );
  }
}

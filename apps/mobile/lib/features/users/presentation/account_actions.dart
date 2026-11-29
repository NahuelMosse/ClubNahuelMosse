// kit-boundary: uses the domain types of another feature directly; features export no public index yet.
import 'package:material_ui/material_ui.dart';

import '../../../common/button.dart';
import '../../../l10n/app_localizations.dart';
import '../../../theme/tokens.dart';
import '../../session/presentation/account_card.dart';
import '../../session/presentation/session.dart';

/// «Cerrar sesión» and «Eliminar cuenta»; with the deletion in progress, neither
/// responds.
class AccountActions extends StatelessWidget {
  const AccountActions({
    super.key,
    required this.session,
    required this.deactivating,
    required this.onConfirmDeactivation,
  });

  final Session session;
  final bool deactivating;
  final VoidCallback onConfirmDeactivation;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        OutlineButton(
          label: l10n.accountSignOutUpper,
          onTap: deactivating ? null : () => signOut(context, session),
        ),
        const SizedBox(height: Spacing.s8),
        OutlineButton(
          label: deactivating ? l10n.accountDeleting : l10n.accountDeleteUpper,
          danger: true,
          onTap: deactivating ? null : onConfirmDeactivation,
        ),
      ],
    );
  }
}

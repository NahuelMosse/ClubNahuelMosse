// kit-boundary: uses the domain types of another feature directly; features export no public index yet.
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../common/appearance.dart';
import '../../../common/motion.dart';
import '../../../l10n/app_localizations.dart';
import '../../../theme/tokens.dart';
import '../../session/domain/profile.dart';
import '../../session/presentation/session.dart';
import 'account_actions.dart';
import 'dark_mode.dart';
import 'profile_card.dart';
import 'profile_data.dart';
import 'profile_editor.dart';
import 'profile_header.dart';
import 'profile_row.dart';
import 'small_button.dart';

/// The cards of «Mi perfil»: data, security, appearance and the account actions.
class MyProfileContent extends StatelessWidget {
  const MyProfileContent({
    super.key,
    required this.profile,
    required this.session,
    required this.appearance,
    required this.editing,
    required this.deactivating,
    required this.onEdit,
    required this.onSave,
    required this.onConfirmDeactivation,
  });

  final Profile profile;
  final Session session;
  final Appearance appearance;
  final bool editing;
  final bool deactivating;
  final VoidCallback onEdit;
  final ValueChanged<Profile> onSave;
  final VoidCallback onConfirmDeactivation;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    // A short, fixed screen: everything stays built even if it leaves the view.
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ProfileHeader(profile: profile),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              Spacing.s24,
              Spacing.s20,
              Spacing.s24,
              Spacing.s48,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                FadeIn(
                  delay: const Duration(milliseconds: 100),
                  child: ProfileCard(
                    title: l10n.profilePersonalUpper,
                    action: editing
                        ? null
                        : SmallButton(
                            text: l10n.profileEdit,
                            icon: Icons.edit_outlined,
                            onTap: onEdit,
                          ),
                    child: editing
                        ? ProfileEditor(
                            profile: profile,
                            session: session,
                            onSave: onSave,
                          )
                        : ProfileData(profile: profile),
                  ),
                ),
                const SizedBox(height: Spacing.s16),
                FadeIn(
                  delay: const Duration(milliseconds: 180),
                  child: ProfileCard(
                    title: l10n.profileSecurityUpper,
                    child: ProfileRow(
                      icon: Icons.lock_outline_rounded,
                      text: l10n.changePasswordTitle,
                      onTap: () => context.push('/profile/password'),
                    ),
                  ),
                ),
                const SizedBox(height: Spacing.s16),
                FadeIn(
                  delay: const Duration(milliseconds: 260),
                  child: ProfileCard(
                    title: l10n.profileAppearanceUpper,
                    child: DarkMode(appearance: appearance),
                  ),
                ),
                const SizedBox(height: Spacing.s20),
                FadeIn(
                  delay: const Duration(milliseconds: 340),
                  child: AccountActions(
                    session: session,
                    deactivating: deactivating,
                    onConfirmDeactivation: onConfirmDeactivation,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

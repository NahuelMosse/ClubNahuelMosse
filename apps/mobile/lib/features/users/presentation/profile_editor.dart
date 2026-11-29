// kit-shape: a screen or error family kept with its private parts.
// kit-boundary: uses the domain types of another feature directly; features export no public index yet.
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../common/button.dart';
import '../../../common/calendar.dart';
import '../../../common/clock.dart';
import '../../../common/date_format.dart';
import '../../../common/text_field.dart';
import '../../../l10n/app_localizations.dart';
import '../../../theme/tokens.dart';
import '../../session/domain/profile.dart';
import '../../session/domain/session_exceptions.dart';
import '../../session/presentation/load_failure.dart';
import '../../session/presentation/request_failure.dart';
import '../../session/presentation/session.dart';
import '../domain/registration_rules.dart';

enum _Field {
  firstName('first_name'),
  lastName('last_name'),
  dni('dni'),
  birthDate('birth_date');

  const _Field(this.key);

  /// The name of the field in the API.
  final String key;
}

/// The personal data in edit mode. Everything can be changed except the email (RF 2).
class ProfileEditor extends StatefulWidget {
  const ProfileEditor({
    super.key,
    required this.profile,
    required this.session,
    required this.onSave,
  });

  final Profile profile;
  final Session session;
  final ValueChanged<Profile> onSave;

  @override
  State<ProfileEditor> createState() => _ProfileEditorState();
}

class _ProfileEditorState extends State<ProfileEditor> {
  late final _controllers = [
    for (final field in _Field.values)
      TextEditingController(
        text: switch (field) {
          _Field.firstName => widget.profile.firstName,
          _Field.lastName => widget.profile.lastName,
          _Field.dni => readableDni(widget.profile.dni),
          _Field.birthDate => formatDate(widget.profile.birthDate),
        },
      ),
  ];
  late final _email = TextEditingController(text: widget.profile.email);
  final _errors = <_Field, String>{};
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    for (final field in _Field.values) {
      final controller = _controllers[field.index];
      var previous = controller.text;
      controller.addListener(() {
        if (controller.text == previous) return;
        previous = controller.text;
        if (_errors.containsKey(field)) setState(() => _errors.remove(field));
      });
    }
  }

  @override
  void dispose() {
    for (final controller in _controllers) {
      controller.dispose();
    }
    _email.dispose();
    super.dispose();
  }

  String _valueOf(_Field field) => _controllers[field.index].text;

  /// The fields that do not pass the registration rules. The prototype marks them all
  /// with the same message.
  Set<_Field> _invalidFields() {
    final today = clubNow();
    return {
      for (final field in [_Field.firstName, _Field.lastName])
        if (validateName(_valueOf(field)) != null) field,
      if (validateDni(_valueOf(_Field.dni)) != null) _Field.dni,
      if (validateBirthDate(_valueOf(_Field.birthDate), today) != null)
        _Field.birthDate,
    };
  }

  Future<void> _save() async {
    if (_submitting) return;
    FocusScope.of(context).unfocus();
    final invalidMessage = AppLocalizations.of(context).profileInvalidData;
    final invalidFields = _invalidFields();
    final date = readDate(_valueOf(_Field.birthDate));
    if (invalidFields.isNotEmpty || date == null) {
      setState(() {
        _errors
          ..clear()
          ..addEntries(invalidFields.map((c) => MapEntry(c, invalidMessage)));
      });
      return;
    }
    setState(() => _submitting = true);
    var saved = false;
    final outcome = await captureRequestFailure(() async {
      try {
        final profile = await widget.session.updateProfile(
          firstName: _valueOf(_Field.firstName).trim(),
          lastName: _valueOf(_Field.lastName).trim(),
          dni: normalizeDni(_valueOf(_Field.dni)),
          birthDate: isoDate(date),
        );
        saved = true;
        if (mounted) widget.onSave(profile);
      } on DataRejected catch (e) {
        if (mounted) {
          setState(() {
            for (final field in _Field.values) {
              final message = e.errors[field.key];
              if (message == null) continue;
              // The datum of another account has its own message; the rest is about
              // format.
              _errors[field] = e.duplicate ? message : invalidMessage;
            }
          });
        }
      }
    });
    if (mounted) setState(() => _submitting = false);
    if (saved) return;
    if (!mounted) {
      // It left the screen while saving: the expired session is closed anyway.
      if (outcome.expired) {
        try {
          await widget.session.close();
        } on Exception {
          // The next request finds it expired again.
        }
      }
      return;
    }
    await notifySendFailure(
      context,
      session: widget.session,
      expired: outcome.expired,
      error: outcome.error,
      retry: _save,
    );
  }

  Future<void> _pickDate() async {
    final picked = await pickBirthDate(
      context,
      readDate(_valueOf(_Field.birthDate)) ?? widget.profile.birthDate,
    );
    if (picked == null || !mounted) return;
    _controllers[_Field.birthDate.index].text = formatDate(picked);
  }

  FormTextField _field(
    _Field field, {
    required String label,
    required String accessible,
    TextInputType? keyboard,
    List<TextInputFormatter>? formatters,
    Widget? trailingAction,
  }) => FormTextField(
    label: label,
    semanticLabel: accessible,
    controller: _controllers[field.index],
    error: _errors[field],
    keyboardType: keyboard,
    inputFormatters: formatters,
    enabled: !_submitting,
    trailing: trailingAction,
    textInputAction: TextInputAction.next,
  );

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _field(
          _Field.firstName,
          label: l10n.profileFirstNameUpper,
          accessible: l10n.profileFirstName,
        ),
        const SizedBox(height: Spacing.s12),
        _field(
          _Field.lastName,
          label: l10n.profileLastNameUpper,
          accessible: l10n.profileLastName,
        ),
        const SizedBox(height: Spacing.s12),
        _field(
          _Field.dni,
          label: l10n.profileDni,
          accessible: l10n.profileDni,
          keyboard: TextInputType.number,
          formatters: [dniInputFormatter],
        ),
        const SizedBox(height: Spacing.s12),
        _field(
          _Field.birthDate,
          label: l10n.profileBirthUpper,
          accessible: l10n.profileBirth,
          keyboard: TextInputType.number,
          formatters: const [DateInputFormatter()],
          trailingAction: IconButton(
            tooltip: l10n.profilePickDate,
            onPressed: _submitting ? null : _pickDate,
            icon: Icon(Icons.calendar_today_outlined, color: p.textSecondary),
          ),
        ),
        const SizedBox(height: Spacing.s12),
        // The email is shown but not edited.
        Opacity(
          opacity: 0.4,
          child: FormTextField(
            label: l10n.profileEmailUpper,
            semanticLabel: l10n.profileEmail,
            controller: _email,
            enabled: false,
            trailing: Padding(
              padding: const EdgeInsets.only(right: Spacing.s12),
              child: Icon(Icons.lock_outline_rounded, color: p.textSecondary),
            ),
          ),
        ),
        const SizedBox(height: Spacing.s16),
        PrimaryButton(
          label: l10n.profileSave,
          loading: _submitting,
          onTap: _save,
        ),
      ],
    );
  }
}

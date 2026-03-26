/// Values for bootstrap admin self-registration.
///
/// **Security:** The same invite string must appear in [firestore.rules] under the
/// `users` create rule (`registrationInviteToken`). If you change the token, update
/// both places or use `--dart-define=ADMIN_INVITE=your-secret` and mirror that
/// value in deployed rules.
class AdminRegistrationConfig {
  AdminRegistrationConfig._();

  /// Invite code required to register with role `admin` (validated in app + Firestore).
  static const String inviteToken = String.fromEnvironment(
    'ADMIN_INVITE',
    defaultValue: 'roadside-admin-2024',
  );
}

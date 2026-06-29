import 'dart:convert';

import 'package:private_email_agent/core/domain/domain.dart';
import 'package:private_email_agent/mail/domain/mail_models.dart';

/// Derives the stable opaque [AccountId] for a [MailAccountConfig].
///
/// Deterministic so the same account always maps to the same id across
/// sessions; reversibility is irrelevant because consumers treat the id as
/// opaque. This is the single source of truth for account identity — the mail
/// provider and the account-configuration layer must both use it so a stored
/// account resolves back to the same id the provider hands out.
AccountId deriveMailAccountId(MailAccountConfig config) {
  final identity =
      '${config.emailAddress.address}|${config.imap.host}|${config.imap.username}';
  return AccountId('acct_${base64Url.encode(utf8.encode(identity))}');
}

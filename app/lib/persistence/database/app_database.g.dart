// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $AccountsTable extends Accounts with TableInfo<$AccountsTable, Account> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AccountsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _displayNameMeta = const VerificationMeta(
    'displayName',
  );
  @override
  late final GeneratedColumn<String> displayName = GeneratedColumn<String>(
    'display_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _emailAddressMeta = const VerificationMeta(
    'emailAddress',
  );
  @override
  late final GeneratedColumn<String> emailAddress = GeneratedColumn<String>(
    'email_address',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _emailDisplayNameMeta = const VerificationMeta(
    'emailDisplayName',
  );
  @override
  late final GeneratedColumn<String> emailDisplayName = GeneratedColumn<String>(
    'email_display_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    displayName,
    emailAddress,
    emailDisplayName,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'accounts';
  @override
  VerificationContext validateIntegrity(
    Insertable<Account> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('display_name')) {
      context.handle(
        _displayNameMeta,
        displayName.isAcceptableOrUnknown(
          data['display_name']!,
          _displayNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_displayNameMeta);
    }
    if (data.containsKey('email_address')) {
      context.handle(
        _emailAddressMeta,
        emailAddress.isAcceptableOrUnknown(
          data['email_address']!,
          _emailAddressMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_emailAddressMeta);
    }
    if (data.containsKey('email_display_name')) {
      context.handle(
        _emailDisplayNameMeta,
        emailDisplayName.isAcceptableOrUnknown(
          data['email_display_name']!,
          _emailDisplayNameMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Account map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Account(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      displayName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}display_name'],
      )!,
      emailAddress: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}email_address'],
      )!,
      emailDisplayName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}email_display_name'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $AccountsTable createAlias(String alias) {
    return $AccountsTable(attachedDatabase, alias);
  }
}

class Account extends DataClass implements Insertable<Account> {
  final String id;
  final String displayName;
  final String emailAddress;
  final String? emailDisplayName;
  final DateTime createdAt;
  const Account({
    required this.id,
    required this.displayName,
    required this.emailAddress,
    this.emailDisplayName,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['display_name'] = Variable<String>(displayName);
    map['email_address'] = Variable<String>(emailAddress);
    if (!nullToAbsent || emailDisplayName != null) {
      map['email_display_name'] = Variable<String>(emailDisplayName);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  AccountsCompanion toCompanion(bool nullToAbsent) {
    return AccountsCompanion(
      id: Value(id),
      displayName: Value(displayName),
      emailAddress: Value(emailAddress),
      emailDisplayName: emailDisplayName == null && nullToAbsent
          ? const Value.absent()
          : Value(emailDisplayName),
      createdAt: Value(createdAt),
    );
  }

  factory Account.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Account(
      id: serializer.fromJson<String>(json['id']),
      displayName: serializer.fromJson<String>(json['displayName']),
      emailAddress: serializer.fromJson<String>(json['emailAddress']),
      emailDisplayName: serializer.fromJson<String?>(json['emailDisplayName']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'displayName': serializer.toJson<String>(displayName),
      'emailAddress': serializer.toJson<String>(emailAddress),
      'emailDisplayName': serializer.toJson<String?>(emailDisplayName),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  Account copyWith({
    String? id,
    String? displayName,
    String? emailAddress,
    Value<String?> emailDisplayName = const Value.absent(),
    DateTime? createdAt,
  }) => Account(
    id: id ?? this.id,
    displayName: displayName ?? this.displayName,
    emailAddress: emailAddress ?? this.emailAddress,
    emailDisplayName: emailDisplayName.present
        ? emailDisplayName.value
        : this.emailDisplayName,
    createdAt: createdAt ?? this.createdAt,
  );
  Account copyWithCompanion(AccountsCompanion data) {
    return Account(
      id: data.id.present ? data.id.value : this.id,
      displayName: data.displayName.present
          ? data.displayName.value
          : this.displayName,
      emailAddress: data.emailAddress.present
          ? data.emailAddress.value
          : this.emailAddress,
      emailDisplayName: data.emailDisplayName.present
          ? data.emailDisplayName.value
          : this.emailDisplayName,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Account(')
          ..write('id: $id, ')
          ..write('displayName: $displayName, ')
          ..write('emailAddress: $emailAddress, ')
          ..write('emailDisplayName: $emailDisplayName, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, displayName, emailAddress, emailDisplayName, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Account &&
          other.id == this.id &&
          other.displayName == this.displayName &&
          other.emailAddress == this.emailAddress &&
          other.emailDisplayName == this.emailDisplayName &&
          other.createdAt == this.createdAt);
}

class AccountsCompanion extends UpdateCompanion<Account> {
  final Value<String> id;
  final Value<String> displayName;
  final Value<String> emailAddress;
  final Value<String?> emailDisplayName;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const AccountsCompanion({
    this.id = const Value.absent(),
    this.displayName = const Value.absent(),
    this.emailAddress = const Value.absent(),
    this.emailDisplayName = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AccountsCompanion.insert({
    required String id,
    required String displayName,
    required String emailAddress,
    this.emailDisplayName = const Value.absent(),
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       displayName = Value(displayName),
       emailAddress = Value(emailAddress),
       createdAt = Value(createdAt);
  static Insertable<Account> custom({
    Expression<String>? id,
    Expression<String>? displayName,
    Expression<String>? emailAddress,
    Expression<String>? emailDisplayName,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (displayName != null) 'display_name': displayName,
      if (emailAddress != null) 'email_address': emailAddress,
      if (emailDisplayName != null) 'email_display_name': emailDisplayName,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AccountsCompanion copyWith({
    Value<String>? id,
    Value<String>? displayName,
    Value<String>? emailAddress,
    Value<String?>? emailDisplayName,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return AccountsCompanion(
      id: id ?? this.id,
      displayName: displayName ?? this.displayName,
      emailAddress: emailAddress ?? this.emailAddress,
      emailDisplayName: emailDisplayName ?? this.emailDisplayName,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (displayName.present) {
      map['display_name'] = Variable<String>(displayName.value);
    }
    if (emailAddress.present) {
      map['email_address'] = Variable<String>(emailAddress.value);
    }
    if (emailDisplayName.present) {
      map['email_display_name'] = Variable<String>(emailDisplayName.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AccountsCompanion(')
          ..write('id: $id, ')
          ..write('displayName: $displayName, ')
          ..write('emailAddress: $emailAddress, ')
          ..write('emailDisplayName: $emailDisplayName, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AccountConfigsTable extends AccountConfigs
    with TableInfo<$AccountConfigsTable, AccountConfig> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AccountConfigsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _accountIdMeta = const VerificationMeta(
    'accountId',
  );
  @override
  late final GeneratedColumn<String> accountId = GeneratedColumn<String>(
    'account_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _displayNameMeta = const VerificationMeta(
    'displayName',
  );
  @override
  late final GeneratedColumn<String> displayName = GeneratedColumn<String>(
    'display_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _emailAddressMeta = const VerificationMeta(
    'emailAddress',
  );
  @override
  late final GeneratedColumn<String> emailAddress = GeneratedColumn<String>(
    'email_address',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _emailDisplayNameMeta = const VerificationMeta(
    'emailDisplayName',
  );
  @override
  late final GeneratedColumn<String> emailDisplayName = GeneratedColumn<String>(
    'email_display_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _imapHostMeta = const VerificationMeta(
    'imapHost',
  );
  @override
  late final GeneratedColumn<String> imapHost = GeneratedColumn<String>(
    'imap_host',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _imapPortMeta = const VerificationMeta(
    'imapPort',
  );
  @override
  late final GeneratedColumn<int> imapPort = GeneratedColumn<int>(
    'imap_port',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _imapTlsModeMeta = const VerificationMeta(
    'imapTlsMode',
  );
  @override
  late final GeneratedColumn<String> imapTlsMode = GeneratedColumn<String>(
    'imap_tls_mode',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _imapUsernameMeta = const VerificationMeta(
    'imapUsername',
  );
  @override
  late final GeneratedColumn<String> imapUsername = GeneratedColumn<String>(
    'imap_username',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _imapCredentialRefMeta = const VerificationMeta(
    'imapCredentialRef',
  );
  @override
  late final GeneratedColumn<String> imapCredentialRef =
      GeneratedColumn<String>(
        'imap_credential_ref',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _smtpHostMeta = const VerificationMeta(
    'smtpHost',
  );
  @override
  late final GeneratedColumn<String> smtpHost = GeneratedColumn<String>(
    'smtp_host',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _smtpPortMeta = const VerificationMeta(
    'smtpPort',
  );
  @override
  late final GeneratedColumn<int> smtpPort = GeneratedColumn<int>(
    'smtp_port',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _smtpTlsModeMeta = const VerificationMeta(
    'smtpTlsMode',
  );
  @override
  late final GeneratedColumn<String> smtpTlsMode = GeneratedColumn<String>(
    'smtp_tls_mode',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _smtpUsernameMeta = const VerificationMeta(
    'smtpUsername',
  );
  @override
  late final GeneratedColumn<String> smtpUsername = GeneratedColumn<String>(
    'smtp_username',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _smtpCredentialRefMeta = const VerificationMeta(
    'smtpCredentialRef',
  );
  @override
  late final GeneratedColumn<String> smtpCredentialRef =
      GeneratedColumn<String>(
        'smtp_credential_ref',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  @override
  List<GeneratedColumn> get $columns => [
    accountId,
    displayName,
    emailAddress,
    emailDisplayName,
    imapHost,
    imapPort,
    imapTlsMode,
    imapUsername,
    imapCredentialRef,
    smtpHost,
    smtpPort,
    smtpTlsMode,
    smtpUsername,
    smtpCredentialRef,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'account_configs';
  @override
  VerificationContext validateIntegrity(
    Insertable<AccountConfig> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('account_id')) {
      context.handle(
        _accountIdMeta,
        accountId.isAcceptableOrUnknown(data['account_id']!, _accountIdMeta),
      );
    } else if (isInserting) {
      context.missing(_accountIdMeta);
    }
    if (data.containsKey('display_name')) {
      context.handle(
        _displayNameMeta,
        displayName.isAcceptableOrUnknown(
          data['display_name']!,
          _displayNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_displayNameMeta);
    }
    if (data.containsKey('email_address')) {
      context.handle(
        _emailAddressMeta,
        emailAddress.isAcceptableOrUnknown(
          data['email_address']!,
          _emailAddressMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_emailAddressMeta);
    }
    if (data.containsKey('email_display_name')) {
      context.handle(
        _emailDisplayNameMeta,
        emailDisplayName.isAcceptableOrUnknown(
          data['email_display_name']!,
          _emailDisplayNameMeta,
        ),
      );
    }
    if (data.containsKey('imap_host')) {
      context.handle(
        _imapHostMeta,
        imapHost.isAcceptableOrUnknown(data['imap_host']!, _imapHostMeta),
      );
    } else if (isInserting) {
      context.missing(_imapHostMeta);
    }
    if (data.containsKey('imap_port')) {
      context.handle(
        _imapPortMeta,
        imapPort.isAcceptableOrUnknown(data['imap_port']!, _imapPortMeta),
      );
    } else if (isInserting) {
      context.missing(_imapPortMeta);
    }
    if (data.containsKey('imap_tls_mode')) {
      context.handle(
        _imapTlsModeMeta,
        imapTlsMode.isAcceptableOrUnknown(
          data['imap_tls_mode']!,
          _imapTlsModeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_imapTlsModeMeta);
    }
    if (data.containsKey('imap_username')) {
      context.handle(
        _imapUsernameMeta,
        imapUsername.isAcceptableOrUnknown(
          data['imap_username']!,
          _imapUsernameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_imapUsernameMeta);
    }
    if (data.containsKey('imap_credential_ref')) {
      context.handle(
        _imapCredentialRefMeta,
        imapCredentialRef.isAcceptableOrUnknown(
          data['imap_credential_ref']!,
          _imapCredentialRefMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_imapCredentialRefMeta);
    }
    if (data.containsKey('smtp_host')) {
      context.handle(
        _smtpHostMeta,
        smtpHost.isAcceptableOrUnknown(data['smtp_host']!, _smtpHostMeta),
      );
    } else if (isInserting) {
      context.missing(_smtpHostMeta);
    }
    if (data.containsKey('smtp_port')) {
      context.handle(
        _smtpPortMeta,
        smtpPort.isAcceptableOrUnknown(data['smtp_port']!, _smtpPortMeta),
      );
    } else if (isInserting) {
      context.missing(_smtpPortMeta);
    }
    if (data.containsKey('smtp_tls_mode')) {
      context.handle(
        _smtpTlsModeMeta,
        smtpTlsMode.isAcceptableOrUnknown(
          data['smtp_tls_mode']!,
          _smtpTlsModeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_smtpTlsModeMeta);
    }
    if (data.containsKey('smtp_username')) {
      context.handle(
        _smtpUsernameMeta,
        smtpUsername.isAcceptableOrUnknown(
          data['smtp_username']!,
          _smtpUsernameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_smtpUsernameMeta);
    }
    if (data.containsKey('smtp_credential_ref')) {
      context.handle(
        _smtpCredentialRefMeta,
        smtpCredentialRef.isAcceptableOrUnknown(
          data['smtp_credential_ref']!,
          _smtpCredentialRefMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_smtpCredentialRefMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {accountId};
  @override
  AccountConfig map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AccountConfig(
      accountId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}account_id'],
      )!,
      displayName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}display_name'],
      )!,
      emailAddress: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}email_address'],
      )!,
      emailDisplayName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}email_display_name'],
      ),
      imapHost: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}imap_host'],
      )!,
      imapPort: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}imap_port'],
      )!,
      imapTlsMode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}imap_tls_mode'],
      )!,
      imapUsername: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}imap_username'],
      )!,
      imapCredentialRef: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}imap_credential_ref'],
      )!,
      smtpHost: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}smtp_host'],
      )!,
      smtpPort: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}smtp_port'],
      )!,
      smtpTlsMode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}smtp_tls_mode'],
      )!,
      smtpUsername: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}smtp_username'],
      )!,
      smtpCredentialRef: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}smtp_credential_ref'],
      )!,
    );
  }

  @override
  $AccountConfigsTable createAlias(String alias) {
    return $AccountConfigsTable(attachedDatabase, alias);
  }
}

class AccountConfig extends DataClass implements Insertable<AccountConfig> {
  final String accountId;
  final String displayName;
  final String emailAddress;
  final String? emailDisplayName;
  final String imapHost;
  final int imapPort;
  final String imapTlsMode;
  final String imapUsername;
  final String imapCredentialRef;
  final String smtpHost;
  final int smtpPort;
  final String smtpTlsMode;
  final String smtpUsername;
  final String smtpCredentialRef;
  const AccountConfig({
    required this.accountId,
    required this.displayName,
    required this.emailAddress,
    this.emailDisplayName,
    required this.imapHost,
    required this.imapPort,
    required this.imapTlsMode,
    required this.imapUsername,
    required this.imapCredentialRef,
    required this.smtpHost,
    required this.smtpPort,
    required this.smtpTlsMode,
    required this.smtpUsername,
    required this.smtpCredentialRef,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['account_id'] = Variable<String>(accountId);
    map['display_name'] = Variable<String>(displayName);
    map['email_address'] = Variable<String>(emailAddress);
    if (!nullToAbsent || emailDisplayName != null) {
      map['email_display_name'] = Variable<String>(emailDisplayName);
    }
    map['imap_host'] = Variable<String>(imapHost);
    map['imap_port'] = Variable<int>(imapPort);
    map['imap_tls_mode'] = Variable<String>(imapTlsMode);
    map['imap_username'] = Variable<String>(imapUsername);
    map['imap_credential_ref'] = Variable<String>(imapCredentialRef);
    map['smtp_host'] = Variable<String>(smtpHost);
    map['smtp_port'] = Variable<int>(smtpPort);
    map['smtp_tls_mode'] = Variable<String>(smtpTlsMode);
    map['smtp_username'] = Variable<String>(smtpUsername);
    map['smtp_credential_ref'] = Variable<String>(smtpCredentialRef);
    return map;
  }

  AccountConfigsCompanion toCompanion(bool nullToAbsent) {
    return AccountConfigsCompanion(
      accountId: Value(accountId),
      displayName: Value(displayName),
      emailAddress: Value(emailAddress),
      emailDisplayName: emailDisplayName == null && nullToAbsent
          ? const Value.absent()
          : Value(emailDisplayName),
      imapHost: Value(imapHost),
      imapPort: Value(imapPort),
      imapTlsMode: Value(imapTlsMode),
      imapUsername: Value(imapUsername),
      imapCredentialRef: Value(imapCredentialRef),
      smtpHost: Value(smtpHost),
      smtpPort: Value(smtpPort),
      smtpTlsMode: Value(smtpTlsMode),
      smtpUsername: Value(smtpUsername),
      smtpCredentialRef: Value(smtpCredentialRef),
    );
  }

  factory AccountConfig.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AccountConfig(
      accountId: serializer.fromJson<String>(json['accountId']),
      displayName: serializer.fromJson<String>(json['displayName']),
      emailAddress: serializer.fromJson<String>(json['emailAddress']),
      emailDisplayName: serializer.fromJson<String?>(json['emailDisplayName']),
      imapHost: serializer.fromJson<String>(json['imapHost']),
      imapPort: serializer.fromJson<int>(json['imapPort']),
      imapTlsMode: serializer.fromJson<String>(json['imapTlsMode']),
      imapUsername: serializer.fromJson<String>(json['imapUsername']),
      imapCredentialRef: serializer.fromJson<String>(json['imapCredentialRef']),
      smtpHost: serializer.fromJson<String>(json['smtpHost']),
      smtpPort: serializer.fromJson<int>(json['smtpPort']),
      smtpTlsMode: serializer.fromJson<String>(json['smtpTlsMode']),
      smtpUsername: serializer.fromJson<String>(json['smtpUsername']),
      smtpCredentialRef: serializer.fromJson<String>(json['smtpCredentialRef']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'accountId': serializer.toJson<String>(accountId),
      'displayName': serializer.toJson<String>(displayName),
      'emailAddress': serializer.toJson<String>(emailAddress),
      'emailDisplayName': serializer.toJson<String?>(emailDisplayName),
      'imapHost': serializer.toJson<String>(imapHost),
      'imapPort': serializer.toJson<int>(imapPort),
      'imapTlsMode': serializer.toJson<String>(imapTlsMode),
      'imapUsername': serializer.toJson<String>(imapUsername),
      'imapCredentialRef': serializer.toJson<String>(imapCredentialRef),
      'smtpHost': serializer.toJson<String>(smtpHost),
      'smtpPort': serializer.toJson<int>(smtpPort),
      'smtpTlsMode': serializer.toJson<String>(smtpTlsMode),
      'smtpUsername': serializer.toJson<String>(smtpUsername),
      'smtpCredentialRef': serializer.toJson<String>(smtpCredentialRef),
    };
  }

  AccountConfig copyWith({
    String? accountId,
    String? displayName,
    String? emailAddress,
    Value<String?> emailDisplayName = const Value.absent(),
    String? imapHost,
    int? imapPort,
    String? imapTlsMode,
    String? imapUsername,
    String? imapCredentialRef,
    String? smtpHost,
    int? smtpPort,
    String? smtpTlsMode,
    String? smtpUsername,
    String? smtpCredentialRef,
  }) => AccountConfig(
    accountId: accountId ?? this.accountId,
    displayName: displayName ?? this.displayName,
    emailAddress: emailAddress ?? this.emailAddress,
    emailDisplayName: emailDisplayName.present
        ? emailDisplayName.value
        : this.emailDisplayName,
    imapHost: imapHost ?? this.imapHost,
    imapPort: imapPort ?? this.imapPort,
    imapTlsMode: imapTlsMode ?? this.imapTlsMode,
    imapUsername: imapUsername ?? this.imapUsername,
    imapCredentialRef: imapCredentialRef ?? this.imapCredentialRef,
    smtpHost: smtpHost ?? this.smtpHost,
    smtpPort: smtpPort ?? this.smtpPort,
    smtpTlsMode: smtpTlsMode ?? this.smtpTlsMode,
    smtpUsername: smtpUsername ?? this.smtpUsername,
    smtpCredentialRef: smtpCredentialRef ?? this.smtpCredentialRef,
  );
  AccountConfig copyWithCompanion(AccountConfigsCompanion data) {
    return AccountConfig(
      accountId: data.accountId.present ? data.accountId.value : this.accountId,
      displayName: data.displayName.present
          ? data.displayName.value
          : this.displayName,
      emailAddress: data.emailAddress.present
          ? data.emailAddress.value
          : this.emailAddress,
      emailDisplayName: data.emailDisplayName.present
          ? data.emailDisplayName.value
          : this.emailDisplayName,
      imapHost: data.imapHost.present ? data.imapHost.value : this.imapHost,
      imapPort: data.imapPort.present ? data.imapPort.value : this.imapPort,
      imapTlsMode: data.imapTlsMode.present
          ? data.imapTlsMode.value
          : this.imapTlsMode,
      imapUsername: data.imapUsername.present
          ? data.imapUsername.value
          : this.imapUsername,
      imapCredentialRef: data.imapCredentialRef.present
          ? data.imapCredentialRef.value
          : this.imapCredentialRef,
      smtpHost: data.smtpHost.present ? data.smtpHost.value : this.smtpHost,
      smtpPort: data.smtpPort.present ? data.smtpPort.value : this.smtpPort,
      smtpTlsMode: data.smtpTlsMode.present
          ? data.smtpTlsMode.value
          : this.smtpTlsMode,
      smtpUsername: data.smtpUsername.present
          ? data.smtpUsername.value
          : this.smtpUsername,
      smtpCredentialRef: data.smtpCredentialRef.present
          ? data.smtpCredentialRef.value
          : this.smtpCredentialRef,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AccountConfig(')
          ..write('accountId: $accountId, ')
          ..write('displayName: $displayName, ')
          ..write('emailAddress: $emailAddress, ')
          ..write('emailDisplayName: $emailDisplayName, ')
          ..write('imapHost: $imapHost, ')
          ..write('imapPort: $imapPort, ')
          ..write('imapTlsMode: $imapTlsMode, ')
          ..write('imapUsername: $imapUsername, ')
          ..write('imapCredentialRef: $imapCredentialRef, ')
          ..write('smtpHost: $smtpHost, ')
          ..write('smtpPort: $smtpPort, ')
          ..write('smtpTlsMode: $smtpTlsMode, ')
          ..write('smtpUsername: $smtpUsername, ')
          ..write('smtpCredentialRef: $smtpCredentialRef')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    accountId,
    displayName,
    emailAddress,
    emailDisplayName,
    imapHost,
    imapPort,
    imapTlsMode,
    imapUsername,
    imapCredentialRef,
    smtpHost,
    smtpPort,
    smtpTlsMode,
    smtpUsername,
    smtpCredentialRef,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AccountConfig &&
          other.accountId == this.accountId &&
          other.displayName == this.displayName &&
          other.emailAddress == this.emailAddress &&
          other.emailDisplayName == this.emailDisplayName &&
          other.imapHost == this.imapHost &&
          other.imapPort == this.imapPort &&
          other.imapTlsMode == this.imapTlsMode &&
          other.imapUsername == this.imapUsername &&
          other.imapCredentialRef == this.imapCredentialRef &&
          other.smtpHost == this.smtpHost &&
          other.smtpPort == this.smtpPort &&
          other.smtpTlsMode == this.smtpTlsMode &&
          other.smtpUsername == this.smtpUsername &&
          other.smtpCredentialRef == this.smtpCredentialRef);
}

class AccountConfigsCompanion extends UpdateCompanion<AccountConfig> {
  final Value<String> accountId;
  final Value<String> displayName;
  final Value<String> emailAddress;
  final Value<String?> emailDisplayName;
  final Value<String> imapHost;
  final Value<int> imapPort;
  final Value<String> imapTlsMode;
  final Value<String> imapUsername;
  final Value<String> imapCredentialRef;
  final Value<String> smtpHost;
  final Value<int> smtpPort;
  final Value<String> smtpTlsMode;
  final Value<String> smtpUsername;
  final Value<String> smtpCredentialRef;
  final Value<int> rowid;
  const AccountConfigsCompanion({
    this.accountId = const Value.absent(),
    this.displayName = const Value.absent(),
    this.emailAddress = const Value.absent(),
    this.emailDisplayName = const Value.absent(),
    this.imapHost = const Value.absent(),
    this.imapPort = const Value.absent(),
    this.imapTlsMode = const Value.absent(),
    this.imapUsername = const Value.absent(),
    this.imapCredentialRef = const Value.absent(),
    this.smtpHost = const Value.absent(),
    this.smtpPort = const Value.absent(),
    this.smtpTlsMode = const Value.absent(),
    this.smtpUsername = const Value.absent(),
    this.smtpCredentialRef = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AccountConfigsCompanion.insert({
    required String accountId,
    required String displayName,
    required String emailAddress,
    this.emailDisplayName = const Value.absent(),
    required String imapHost,
    required int imapPort,
    required String imapTlsMode,
    required String imapUsername,
    required String imapCredentialRef,
    required String smtpHost,
    required int smtpPort,
    required String smtpTlsMode,
    required String smtpUsername,
    required String smtpCredentialRef,
    this.rowid = const Value.absent(),
  }) : accountId = Value(accountId),
       displayName = Value(displayName),
       emailAddress = Value(emailAddress),
       imapHost = Value(imapHost),
       imapPort = Value(imapPort),
       imapTlsMode = Value(imapTlsMode),
       imapUsername = Value(imapUsername),
       imapCredentialRef = Value(imapCredentialRef),
       smtpHost = Value(smtpHost),
       smtpPort = Value(smtpPort),
       smtpTlsMode = Value(smtpTlsMode),
       smtpUsername = Value(smtpUsername),
       smtpCredentialRef = Value(smtpCredentialRef);
  static Insertable<AccountConfig> custom({
    Expression<String>? accountId,
    Expression<String>? displayName,
    Expression<String>? emailAddress,
    Expression<String>? emailDisplayName,
    Expression<String>? imapHost,
    Expression<int>? imapPort,
    Expression<String>? imapTlsMode,
    Expression<String>? imapUsername,
    Expression<String>? imapCredentialRef,
    Expression<String>? smtpHost,
    Expression<int>? smtpPort,
    Expression<String>? smtpTlsMode,
    Expression<String>? smtpUsername,
    Expression<String>? smtpCredentialRef,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (accountId != null) 'account_id': accountId,
      if (displayName != null) 'display_name': displayName,
      if (emailAddress != null) 'email_address': emailAddress,
      if (emailDisplayName != null) 'email_display_name': emailDisplayName,
      if (imapHost != null) 'imap_host': imapHost,
      if (imapPort != null) 'imap_port': imapPort,
      if (imapTlsMode != null) 'imap_tls_mode': imapTlsMode,
      if (imapUsername != null) 'imap_username': imapUsername,
      if (imapCredentialRef != null) 'imap_credential_ref': imapCredentialRef,
      if (smtpHost != null) 'smtp_host': smtpHost,
      if (smtpPort != null) 'smtp_port': smtpPort,
      if (smtpTlsMode != null) 'smtp_tls_mode': smtpTlsMode,
      if (smtpUsername != null) 'smtp_username': smtpUsername,
      if (smtpCredentialRef != null) 'smtp_credential_ref': smtpCredentialRef,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AccountConfigsCompanion copyWith({
    Value<String>? accountId,
    Value<String>? displayName,
    Value<String>? emailAddress,
    Value<String?>? emailDisplayName,
    Value<String>? imapHost,
    Value<int>? imapPort,
    Value<String>? imapTlsMode,
    Value<String>? imapUsername,
    Value<String>? imapCredentialRef,
    Value<String>? smtpHost,
    Value<int>? smtpPort,
    Value<String>? smtpTlsMode,
    Value<String>? smtpUsername,
    Value<String>? smtpCredentialRef,
    Value<int>? rowid,
  }) {
    return AccountConfigsCompanion(
      accountId: accountId ?? this.accountId,
      displayName: displayName ?? this.displayName,
      emailAddress: emailAddress ?? this.emailAddress,
      emailDisplayName: emailDisplayName ?? this.emailDisplayName,
      imapHost: imapHost ?? this.imapHost,
      imapPort: imapPort ?? this.imapPort,
      imapTlsMode: imapTlsMode ?? this.imapTlsMode,
      imapUsername: imapUsername ?? this.imapUsername,
      imapCredentialRef: imapCredentialRef ?? this.imapCredentialRef,
      smtpHost: smtpHost ?? this.smtpHost,
      smtpPort: smtpPort ?? this.smtpPort,
      smtpTlsMode: smtpTlsMode ?? this.smtpTlsMode,
      smtpUsername: smtpUsername ?? this.smtpUsername,
      smtpCredentialRef: smtpCredentialRef ?? this.smtpCredentialRef,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (accountId.present) {
      map['account_id'] = Variable<String>(accountId.value);
    }
    if (displayName.present) {
      map['display_name'] = Variable<String>(displayName.value);
    }
    if (emailAddress.present) {
      map['email_address'] = Variable<String>(emailAddress.value);
    }
    if (emailDisplayName.present) {
      map['email_display_name'] = Variable<String>(emailDisplayName.value);
    }
    if (imapHost.present) {
      map['imap_host'] = Variable<String>(imapHost.value);
    }
    if (imapPort.present) {
      map['imap_port'] = Variable<int>(imapPort.value);
    }
    if (imapTlsMode.present) {
      map['imap_tls_mode'] = Variable<String>(imapTlsMode.value);
    }
    if (imapUsername.present) {
      map['imap_username'] = Variable<String>(imapUsername.value);
    }
    if (imapCredentialRef.present) {
      map['imap_credential_ref'] = Variable<String>(imapCredentialRef.value);
    }
    if (smtpHost.present) {
      map['smtp_host'] = Variable<String>(smtpHost.value);
    }
    if (smtpPort.present) {
      map['smtp_port'] = Variable<int>(smtpPort.value);
    }
    if (smtpTlsMode.present) {
      map['smtp_tls_mode'] = Variable<String>(smtpTlsMode.value);
    }
    if (smtpUsername.present) {
      map['smtp_username'] = Variable<String>(smtpUsername.value);
    }
    if (smtpCredentialRef.present) {
      map['smtp_credential_ref'] = Variable<String>(smtpCredentialRef.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AccountConfigsCompanion(')
          ..write('accountId: $accountId, ')
          ..write('displayName: $displayName, ')
          ..write('emailAddress: $emailAddress, ')
          ..write('emailDisplayName: $emailDisplayName, ')
          ..write('imapHost: $imapHost, ')
          ..write('imapPort: $imapPort, ')
          ..write('imapTlsMode: $imapTlsMode, ')
          ..write('imapUsername: $imapUsername, ')
          ..write('imapCredentialRef: $imapCredentialRef, ')
          ..write('smtpHost: $smtpHost, ')
          ..write('smtpPort: $smtpPort, ')
          ..write('smtpTlsMode: $smtpTlsMode, ')
          ..write('smtpUsername: $smtpUsername, ')
          ..write('smtpCredentialRef: $smtpCredentialRef, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $FoldersTable extends Folders with TableInfo<$FoldersTable, Folder> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FoldersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _accountIdMeta = const VerificationMeta(
    'accountId',
  );
  @override
  late final GeneratedColumn<String> accountId = GeneratedColumn<String>(
    'account_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _displayNameMeta = const VerificationMeta(
    'displayName',
  );
  @override
  late final GeneratedColumn<String> displayName = GeneratedColumn<String>(
    'display_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _pathMeta = const VerificationMeta('path');
  @override
  late final GeneratedColumn<String> path = GeneratedColumn<String>(
    'path',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _roleMeta = const VerificationMeta('role');
  @override
  late final GeneratedColumn<String> role = GeneratedColumn<String>(
    'role',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _selectableMeta = const VerificationMeta(
    'selectable',
  );
  @override
  late final GeneratedColumn<bool> selectable = GeneratedColumn<bool>(
    'selectable',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("selectable" IN (0, 1))',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    accountId,
    displayName,
    path,
    role,
    selectable,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'folders';
  @override
  VerificationContext validateIntegrity(
    Insertable<Folder> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('account_id')) {
      context.handle(
        _accountIdMeta,
        accountId.isAcceptableOrUnknown(data['account_id']!, _accountIdMeta),
      );
    } else if (isInserting) {
      context.missing(_accountIdMeta);
    }
    if (data.containsKey('display_name')) {
      context.handle(
        _displayNameMeta,
        displayName.isAcceptableOrUnknown(
          data['display_name']!,
          _displayNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_displayNameMeta);
    }
    if (data.containsKey('path')) {
      context.handle(
        _pathMeta,
        path.isAcceptableOrUnknown(data['path']!, _pathMeta),
      );
    } else if (isInserting) {
      context.missing(_pathMeta);
    }
    if (data.containsKey('role')) {
      context.handle(
        _roleMeta,
        role.isAcceptableOrUnknown(data['role']!, _roleMeta),
      );
    } else if (isInserting) {
      context.missing(_roleMeta);
    }
    if (data.containsKey('selectable')) {
      context.handle(
        _selectableMeta,
        selectable.isAcceptableOrUnknown(data['selectable']!, _selectableMeta),
      );
    } else if (isInserting) {
      context.missing(_selectableMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Folder map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Folder(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      accountId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}account_id'],
      )!,
      displayName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}display_name'],
      )!,
      path: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}path'],
      )!,
      role: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}role'],
      )!,
      selectable: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}selectable'],
      )!,
    );
  }

  @override
  $FoldersTable createAlias(String alias) {
    return $FoldersTable(attachedDatabase, alias);
  }
}

class Folder extends DataClass implements Insertable<Folder> {
  final String id;
  final String accountId;
  final String displayName;
  final String path;
  final String role;
  final bool selectable;
  const Folder({
    required this.id,
    required this.accountId,
    required this.displayName,
    required this.path,
    required this.role,
    required this.selectable,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['account_id'] = Variable<String>(accountId);
    map['display_name'] = Variable<String>(displayName);
    map['path'] = Variable<String>(path);
    map['role'] = Variable<String>(role);
    map['selectable'] = Variable<bool>(selectable);
    return map;
  }

  FoldersCompanion toCompanion(bool nullToAbsent) {
    return FoldersCompanion(
      id: Value(id),
      accountId: Value(accountId),
      displayName: Value(displayName),
      path: Value(path),
      role: Value(role),
      selectable: Value(selectable),
    );
  }

  factory Folder.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Folder(
      id: serializer.fromJson<String>(json['id']),
      accountId: serializer.fromJson<String>(json['accountId']),
      displayName: serializer.fromJson<String>(json['displayName']),
      path: serializer.fromJson<String>(json['path']),
      role: serializer.fromJson<String>(json['role']),
      selectable: serializer.fromJson<bool>(json['selectable']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'accountId': serializer.toJson<String>(accountId),
      'displayName': serializer.toJson<String>(displayName),
      'path': serializer.toJson<String>(path),
      'role': serializer.toJson<String>(role),
      'selectable': serializer.toJson<bool>(selectable),
    };
  }

  Folder copyWith({
    String? id,
    String? accountId,
    String? displayName,
    String? path,
    String? role,
    bool? selectable,
  }) => Folder(
    id: id ?? this.id,
    accountId: accountId ?? this.accountId,
    displayName: displayName ?? this.displayName,
    path: path ?? this.path,
    role: role ?? this.role,
    selectable: selectable ?? this.selectable,
  );
  Folder copyWithCompanion(FoldersCompanion data) {
    return Folder(
      id: data.id.present ? data.id.value : this.id,
      accountId: data.accountId.present ? data.accountId.value : this.accountId,
      displayName: data.displayName.present
          ? data.displayName.value
          : this.displayName,
      path: data.path.present ? data.path.value : this.path,
      role: data.role.present ? data.role.value : this.role,
      selectable: data.selectable.present
          ? data.selectable.value
          : this.selectable,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Folder(')
          ..write('id: $id, ')
          ..write('accountId: $accountId, ')
          ..write('displayName: $displayName, ')
          ..write('path: $path, ')
          ..write('role: $role, ')
          ..write('selectable: $selectable')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, accountId, displayName, path, role, selectable);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Folder &&
          other.id == this.id &&
          other.accountId == this.accountId &&
          other.displayName == this.displayName &&
          other.path == this.path &&
          other.role == this.role &&
          other.selectable == this.selectable);
}

class FoldersCompanion extends UpdateCompanion<Folder> {
  final Value<String> id;
  final Value<String> accountId;
  final Value<String> displayName;
  final Value<String> path;
  final Value<String> role;
  final Value<bool> selectable;
  final Value<int> rowid;
  const FoldersCompanion({
    this.id = const Value.absent(),
    this.accountId = const Value.absent(),
    this.displayName = const Value.absent(),
    this.path = const Value.absent(),
    this.role = const Value.absent(),
    this.selectable = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  FoldersCompanion.insert({
    required String id,
    required String accountId,
    required String displayName,
    required String path,
    required String role,
    required bool selectable,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       accountId = Value(accountId),
       displayName = Value(displayName),
       path = Value(path),
       role = Value(role),
       selectable = Value(selectable);
  static Insertable<Folder> custom({
    Expression<String>? id,
    Expression<String>? accountId,
    Expression<String>? displayName,
    Expression<String>? path,
    Expression<String>? role,
    Expression<bool>? selectable,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (accountId != null) 'account_id': accountId,
      if (displayName != null) 'display_name': displayName,
      if (path != null) 'path': path,
      if (role != null) 'role': role,
      if (selectable != null) 'selectable': selectable,
      if (rowid != null) 'rowid': rowid,
    });
  }

  FoldersCompanion copyWith({
    Value<String>? id,
    Value<String>? accountId,
    Value<String>? displayName,
    Value<String>? path,
    Value<String>? role,
    Value<bool>? selectable,
    Value<int>? rowid,
  }) {
    return FoldersCompanion(
      id: id ?? this.id,
      accountId: accountId ?? this.accountId,
      displayName: displayName ?? this.displayName,
      path: path ?? this.path,
      role: role ?? this.role,
      selectable: selectable ?? this.selectable,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (accountId.present) {
      map['account_id'] = Variable<String>(accountId.value);
    }
    if (displayName.present) {
      map['display_name'] = Variable<String>(displayName.value);
    }
    if (path.present) {
      map['path'] = Variable<String>(path.value);
    }
    if (role.present) {
      map['role'] = Variable<String>(role.value);
    }
    if (selectable.present) {
      map['selectable'] = Variable<bool>(selectable.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FoldersCompanion(')
          ..write('id: $id, ')
          ..write('accountId: $accountId, ')
          ..write('displayName: $displayName, ')
          ..write('path: $path, ')
          ..write('role: $role, ')
          ..write('selectable: $selectable, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MessagesTable extends Messages with TableInfo<$MessagesTable, Message> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MessagesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _accountIdMeta = const VerificationMeta(
    'accountId',
  );
  @override
  late final GeneratedColumn<String> accountId = GeneratedColumn<String>(
    'account_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _folderIdMeta = const VerificationMeta(
    'folderId',
  );
  @override
  late final GeneratedColumn<String> folderId = GeneratedColumn<String>(
    'folder_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _uidMeta = const VerificationMeta('uid');
  @override
  late final GeneratedColumn<int> uid = GeneratedColumn<int>(
    'uid',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _uidValidityMeta = const VerificationMeta(
    'uidValidity',
  );
  @override
  late final GeneratedColumn<int> uidValidity = GeneratedColumn<int>(
    'uid_validity',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _threadIdMeta = const VerificationMeta(
    'threadId',
  );
  @override
  late final GeneratedColumn<String> threadId = GeneratedColumn<String>(
    'thread_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _internetMessageIdMeta = const VerificationMeta(
    'internetMessageId',
  );
  @override
  late final GeneratedColumn<String> internetMessageId =
      GeneratedColumn<String>(
        'internet_message_id',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _inReplyToMeta = const VerificationMeta(
    'inReplyTo',
  );
  @override
  late final GeneratedColumn<String> inReplyTo = GeneratedColumn<String>(
    'in_reply_to',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _subjectMeta = const VerificationMeta(
    'subject',
  );
  @override
  late final GeneratedColumn<String> subject = GeneratedColumn<String>(
    'subject',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fromAddressMeta = const VerificationMeta(
    'fromAddress',
  );
  @override
  late final GeneratedColumn<String> fromAddress = GeneratedColumn<String>(
    'from_address',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fromDisplayNameMeta = const VerificationMeta(
    'fromDisplayName',
  );
  @override
  late final GeneratedColumn<String> fromDisplayName = GeneratedColumn<String>(
    'from_display_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _toRecipientsJsonMeta = const VerificationMeta(
    'toRecipientsJson',
  );
  @override
  late final GeneratedColumn<String> toRecipientsJson = GeneratedColumn<String>(
    'to_recipients_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ccJsonMeta = const VerificationMeta('ccJson');
  @override
  late final GeneratedColumn<String> ccJson = GeneratedColumn<String>(
    'cc_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _replyToJsonMeta = const VerificationMeta(
    'replyToJson',
  );
  @override
  late final GeneratedColumn<String> replyToJson = GeneratedColumn<String>(
    'reply_to_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _referencesJsonMeta = const VerificationMeta(
    'referencesJson',
  );
  @override
  late final GeneratedColumn<String> referencesJson = GeneratedColumn<String>(
    'references_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _flagsJsonMeta = const VerificationMeta(
    'flagsJson',
  );
  @override
  late final GeneratedColumn<String> flagsJson = GeneratedColumn<String>(
    'flags_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sentAtMeta = const VerificationMeta('sentAt');
  @override
  late final GeneratedColumn<DateTime> sentAt = GeneratedColumn<DateTime>(
    'sent_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _receivedAtMeta = const VerificationMeta(
    'receivedAt',
  );
  @override
  late final GeneratedColumn<DateTime> receivedAt = GeneratedColumn<DateTime>(
    'received_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _hasAttachmentsMeta = const VerificationMeta(
    'hasAttachments',
  );
  @override
  late final GeneratedColumn<bool> hasAttachments = GeneratedColumn<bool>(
    'has_attachments',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("has_attachments" IN (0, 1))',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    accountId,
    folderId,
    uid,
    uidValidity,
    threadId,
    internetMessageId,
    inReplyTo,
    subject,
    fromAddress,
    fromDisplayName,
    toRecipientsJson,
    ccJson,
    replyToJson,
    referencesJson,
    flagsJson,
    sentAt,
    receivedAt,
    hasAttachments,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'messages';
  @override
  VerificationContext validateIntegrity(
    Insertable<Message> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('account_id')) {
      context.handle(
        _accountIdMeta,
        accountId.isAcceptableOrUnknown(data['account_id']!, _accountIdMeta),
      );
    } else if (isInserting) {
      context.missing(_accountIdMeta);
    }
    if (data.containsKey('folder_id')) {
      context.handle(
        _folderIdMeta,
        folderId.isAcceptableOrUnknown(data['folder_id']!, _folderIdMeta),
      );
    } else if (isInserting) {
      context.missing(_folderIdMeta);
    }
    if (data.containsKey('uid')) {
      context.handle(
        _uidMeta,
        uid.isAcceptableOrUnknown(data['uid']!, _uidMeta),
      );
    } else if (isInserting) {
      context.missing(_uidMeta);
    }
    if (data.containsKey('uid_validity')) {
      context.handle(
        _uidValidityMeta,
        uidValidity.isAcceptableOrUnknown(
          data['uid_validity']!,
          _uidValidityMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_uidValidityMeta);
    }
    if (data.containsKey('thread_id')) {
      context.handle(
        _threadIdMeta,
        threadId.isAcceptableOrUnknown(data['thread_id']!, _threadIdMeta),
      );
    }
    if (data.containsKey('internet_message_id')) {
      context.handle(
        _internetMessageIdMeta,
        internetMessageId.isAcceptableOrUnknown(
          data['internet_message_id']!,
          _internetMessageIdMeta,
        ),
      );
    }
    if (data.containsKey('in_reply_to')) {
      context.handle(
        _inReplyToMeta,
        inReplyTo.isAcceptableOrUnknown(data['in_reply_to']!, _inReplyToMeta),
      );
    }
    if (data.containsKey('subject')) {
      context.handle(
        _subjectMeta,
        subject.isAcceptableOrUnknown(data['subject']!, _subjectMeta),
      );
    } else if (isInserting) {
      context.missing(_subjectMeta);
    }
    if (data.containsKey('from_address')) {
      context.handle(
        _fromAddressMeta,
        fromAddress.isAcceptableOrUnknown(
          data['from_address']!,
          _fromAddressMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_fromAddressMeta);
    }
    if (data.containsKey('from_display_name')) {
      context.handle(
        _fromDisplayNameMeta,
        fromDisplayName.isAcceptableOrUnknown(
          data['from_display_name']!,
          _fromDisplayNameMeta,
        ),
      );
    }
    if (data.containsKey('to_recipients_json')) {
      context.handle(
        _toRecipientsJsonMeta,
        toRecipientsJson.isAcceptableOrUnknown(
          data['to_recipients_json']!,
          _toRecipientsJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_toRecipientsJsonMeta);
    }
    if (data.containsKey('cc_json')) {
      context.handle(
        _ccJsonMeta,
        ccJson.isAcceptableOrUnknown(data['cc_json']!, _ccJsonMeta),
      );
    } else if (isInserting) {
      context.missing(_ccJsonMeta);
    }
    if (data.containsKey('reply_to_json')) {
      context.handle(
        _replyToJsonMeta,
        replyToJson.isAcceptableOrUnknown(
          data['reply_to_json']!,
          _replyToJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_replyToJsonMeta);
    }
    if (data.containsKey('references_json')) {
      context.handle(
        _referencesJsonMeta,
        referencesJson.isAcceptableOrUnknown(
          data['references_json']!,
          _referencesJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_referencesJsonMeta);
    }
    if (data.containsKey('flags_json')) {
      context.handle(
        _flagsJsonMeta,
        flagsJson.isAcceptableOrUnknown(data['flags_json']!, _flagsJsonMeta),
      );
    } else if (isInserting) {
      context.missing(_flagsJsonMeta);
    }
    if (data.containsKey('sent_at')) {
      context.handle(
        _sentAtMeta,
        sentAt.isAcceptableOrUnknown(data['sent_at']!, _sentAtMeta),
      );
    } else if (isInserting) {
      context.missing(_sentAtMeta);
    }
    if (data.containsKey('received_at')) {
      context.handle(
        _receivedAtMeta,
        receivedAt.isAcceptableOrUnknown(data['received_at']!, _receivedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_receivedAtMeta);
    }
    if (data.containsKey('has_attachments')) {
      context.handle(
        _hasAttachmentsMeta,
        hasAttachments.isAcceptableOrUnknown(
          data['has_attachments']!,
          _hasAttachmentsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_hasAttachmentsMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Message map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Message(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      accountId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}account_id'],
      )!,
      folderId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}folder_id'],
      )!,
      uid: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}uid'],
      )!,
      uidValidity: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}uid_validity'],
      )!,
      threadId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}thread_id'],
      ),
      internetMessageId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}internet_message_id'],
      ),
      inReplyTo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}in_reply_to'],
      ),
      subject: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}subject'],
      )!,
      fromAddress: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}from_address'],
      )!,
      fromDisplayName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}from_display_name'],
      ),
      toRecipientsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}to_recipients_json'],
      )!,
      ccJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cc_json'],
      )!,
      replyToJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reply_to_json'],
      )!,
      referencesJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}references_json'],
      )!,
      flagsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}flags_json'],
      )!,
      sentAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}sent_at'],
      )!,
      receivedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}received_at'],
      )!,
      hasAttachments: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}has_attachments'],
      )!,
    );
  }

  @override
  $MessagesTable createAlias(String alias) {
    return $MessagesTable(attachedDatabase, alias);
  }
}

class Message extends DataClass implements Insertable<Message> {
  final String id;
  final String accountId;
  final String folderId;
  final int uid;
  final int uidValidity;
  final String? threadId;
  final String? internetMessageId;
  final String? inReplyTo;
  final String subject;
  final String fromAddress;
  final String? fromDisplayName;
  final String toRecipientsJson;
  final String ccJson;
  final String replyToJson;
  final String referencesJson;
  final String flagsJson;
  final DateTime sentAt;
  final DateTime receivedAt;
  final bool hasAttachments;
  const Message({
    required this.id,
    required this.accountId,
    required this.folderId,
    required this.uid,
    required this.uidValidity,
    this.threadId,
    this.internetMessageId,
    this.inReplyTo,
    required this.subject,
    required this.fromAddress,
    this.fromDisplayName,
    required this.toRecipientsJson,
    required this.ccJson,
    required this.replyToJson,
    required this.referencesJson,
    required this.flagsJson,
    required this.sentAt,
    required this.receivedAt,
    required this.hasAttachments,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['account_id'] = Variable<String>(accountId);
    map['folder_id'] = Variable<String>(folderId);
    map['uid'] = Variable<int>(uid);
    map['uid_validity'] = Variable<int>(uidValidity);
    if (!nullToAbsent || threadId != null) {
      map['thread_id'] = Variable<String>(threadId);
    }
    if (!nullToAbsent || internetMessageId != null) {
      map['internet_message_id'] = Variable<String>(internetMessageId);
    }
    if (!nullToAbsent || inReplyTo != null) {
      map['in_reply_to'] = Variable<String>(inReplyTo);
    }
    map['subject'] = Variable<String>(subject);
    map['from_address'] = Variable<String>(fromAddress);
    if (!nullToAbsent || fromDisplayName != null) {
      map['from_display_name'] = Variable<String>(fromDisplayName);
    }
    map['to_recipients_json'] = Variable<String>(toRecipientsJson);
    map['cc_json'] = Variable<String>(ccJson);
    map['reply_to_json'] = Variable<String>(replyToJson);
    map['references_json'] = Variable<String>(referencesJson);
    map['flags_json'] = Variable<String>(flagsJson);
    map['sent_at'] = Variable<DateTime>(sentAt);
    map['received_at'] = Variable<DateTime>(receivedAt);
    map['has_attachments'] = Variable<bool>(hasAttachments);
    return map;
  }

  MessagesCompanion toCompanion(bool nullToAbsent) {
    return MessagesCompanion(
      id: Value(id),
      accountId: Value(accountId),
      folderId: Value(folderId),
      uid: Value(uid),
      uidValidity: Value(uidValidity),
      threadId: threadId == null && nullToAbsent
          ? const Value.absent()
          : Value(threadId),
      internetMessageId: internetMessageId == null && nullToAbsent
          ? const Value.absent()
          : Value(internetMessageId),
      inReplyTo: inReplyTo == null && nullToAbsent
          ? const Value.absent()
          : Value(inReplyTo),
      subject: Value(subject),
      fromAddress: Value(fromAddress),
      fromDisplayName: fromDisplayName == null && nullToAbsent
          ? const Value.absent()
          : Value(fromDisplayName),
      toRecipientsJson: Value(toRecipientsJson),
      ccJson: Value(ccJson),
      replyToJson: Value(replyToJson),
      referencesJson: Value(referencesJson),
      flagsJson: Value(flagsJson),
      sentAt: Value(sentAt),
      receivedAt: Value(receivedAt),
      hasAttachments: Value(hasAttachments),
    );
  }

  factory Message.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Message(
      id: serializer.fromJson<String>(json['id']),
      accountId: serializer.fromJson<String>(json['accountId']),
      folderId: serializer.fromJson<String>(json['folderId']),
      uid: serializer.fromJson<int>(json['uid']),
      uidValidity: serializer.fromJson<int>(json['uidValidity']),
      threadId: serializer.fromJson<String?>(json['threadId']),
      internetMessageId: serializer.fromJson<String?>(
        json['internetMessageId'],
      ),
      inReplyTo: serializer.fromJson<String?>(json['inReplyTo']),
      subject: serializer.fromJson<String>(json['subject']),
      fromAddress: serializer.fromJson<String>(json['fromAddress']),
      fromDisplayName: serializer.fromJson<String?>(json['fromDisplayName']),
      toRecipientsJson: serializer.fromJson<String>(json['toRecipientsJson']),
      ccJson: serializer.fromJson<String>(json['ccJson']),
      replyToJson: serializer.fromJson<String>(json['replyToJson']),
      referencesJson: serializer.fromJson<String>(json['referencesJson']),
      flagsJson: serializer.fromJson<String>(json['flagsJson']),
      sentAt: serializer.fromJson<DateTime>(json['sentAt']),
      receivedAt: serializer.fromJson<DateTime>(json['receivedAt']),
      hasAttachments: serializer.fromJson<bool>(json['hasAttachments']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'accountId': serializer.toJson<String>(accountId),
      'folderId': serializer.toJson<String>(folderId),
      'uid': serializer.toJson<int>(uid),
      'uidValidity': serializer.toJson<int>(uidValidity),
      'threadId': serializer.toJson<String?>(threadId),
      'internetMessageId': serializer.toJson<String?>(internetMessageId),
      'inReplyTo': serializer.toJson<String?>(inReplyTo),
      'subject': serializer.toJson<String>(subject),
      'fromAddress': serializer.toJson<String>(fromAddress),
      'fromDisplayName': serializer.toJson<String?>(fromDisplayName),
      'toRecipientsJson': serializer.toJson<String>(toRecipientsJson),
      'ccJson': serializer.toJson<String>(ccJson),
      'replyToJson': serializer.toJson<String>(replyToJson),
      'referencesJson': serializer.toJson<String>(referencesJson),
      'flagsJson': serializer.toJson<String>(flagsJson),
      'sentAt': serializer.toJson<DateTime>(sentAt),
      'receivedAt': serializer.toJson<DateTime>(receivedAt),
      'hasAttachments': serializer.toJson<bool>(hasAttachments),
    };
  }

  Message copyWith({
    String? id,
    String? accountId,
    String? folderId,
    int? uid,
    int? uidValidity,
    Value<String?> threadId = const Value.absent(),
    Value<String?> internetMessageId = const Value.absent(),
    Value<String?> inReplyTo = const Value.absent(),
    String? subject,
    String? fromAddress,
    Value<String?> fromDisplayName = const Value.absent(),
    String? toRecipientsJson,
    String? ccJson,
    String? replyToJson,
    String? referencesJson,
    String? flagsJson,
    DateTime? sentAt,
    DateTime? receivedAt,
    bool? hasAttachments,
  }) => Message(
    id: id ?? this.id,
    accountId: accountId ?? this.accountId,
    folderId: folderId ?? this.folderId,
    uid: uid ?? this.uid,
    uidValidity: uidValidity ?? this.uidValidity,
    threadId: threadId.present ? threadId.value : this.threadId,
    internetMessageId: internetMessageId.present
        ? internetMessageId.value
        : this.internetMessageId,
    inReplyTo: inReplyTo.present ? inReplyTo.value : this.inReplyTo,
    subject: subject ?? this.subject,
    fromAddress: fromAddress ?? this.fromAddress,
    fromDisplayName: fromDisplayName.present
        ? fromDisplayName.value
        : this.fromDisplayName,
    toRecipientsJson: toRecipientsJson ?? this.toRecipientsJson,
    ccJson: ccJson ?? this.ccJson,
    replyToJson: replyToJson ?? this.replyToJson,
    referencesJson: referencesJson ?? this.referencesJson,
    flagsJson: flagsJson ?? this.flagsJson,
    sentAt: sentAt ?? this.sentAt,
    receivedAt: receivedAt ?? this.receivedAt,
    hasAttachments: hasAttachments ?? this.hasAttachments,
  );
  Message copyWithCompanion(MessagesCompanion data) {
    return Message(
      id: data.id.present ? data.id.value : this.id,
      accountId: data.accountId.present ? data.accountId.value : this.accountId,
      folderId: data.folderId.present ? data.folderId.value : this.folderId,
      uid: data.uid.present ? data.uid.value : this.uid,
      uidValidity: data.uidValidity.present
          ? data.uidValidity.value
          : this.uidValidity,
      threadId: data.threadId.present ? data.threadId.value : this.threadId,
      internetMessageId: data.internetMessageId.present
          ? data.internetMessageId.value
          : this.internetMessageId,
      inReplyTo: data.inReplyTo.present ? data.inReplyTo.value : this.inReplyTo,
      subject: data.subject.present ? data.subject.value : this.subject,
      fromAddress: data.fromAddress.present
          ? data.fromAddress.value
          : this.fromAddress,
      fromDisplayName: data.fromDisplayName.present
          ? data.fromDisplayName.value
          : this.fromDisplayName,
      toRecipientsJson: data.toRecipientsJson.present
          ? data.toRecipientsJson.value
          : this.toRecipientsJson,
      ccJson: data.ccJson.present ? data.ccJson.value : this.ccJson,
      replyToJson: data.replyToJson.present
          ? data.replyToJson.value
          : this.replyToJson,
      referencesJson: data.referencesJson.present
          ? data.referencesJson.value
          : this.referencesJson,
      flagsJson: data.flagsJson.present ? data.flagsJson.value : this.flagsJson,
      sentAt: data.sentAt.present ? data.sentAt.value : this.sentAt,
      receivedAt: data.receivedAt.present
          ? data.receivedAt.value
          : this.receivedAt,
      hasAttachments: data.hasAttachments.present
          ? data.hasAttachments.value
          : this.hasAttachments,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Message(')
          ..write('id: $id, ')
          ..write('accountId: $accountId, ')
          ..write('folderId: $folderId, ')
          ..write('uid: $uid, ')
          ..write('uidValidity: $uidValidity, ')
          ..write('threadId: $threadId, ')
          ..write('internetMessageId: $internetMessageId, ')
          ..write('inReplyTo: $inReplyTo, ')
          ..write('subject: $subject, ')
          ..write('fromAddress: $fromAddress, ')
          ..write('fromDisplayName: $fromDisplayName, ')
          ..write('toRecipientsJson: $toRecipientsJson, ')
          ..write('ccJson: $ccJson, ')
          ..write('replyToJson: $replyToJson, ')
          ..write('referencesJson: $referencesJson, ')
          ..write('flagsJson: $flagsJson, ')
          ..write('sentAt: $sentAt, ')
          ..write('receivedAt: $receivedAt, ')
          ..write('hasAttachments: $hasAttachments')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    accountId,
    folderId,
    uid,
    uidValidity,
    threadId,
    internetMessageId,
    inReplyTo,
    subject,
    fromAddress,
    fromDisplayName,
    toRecipientsJson,
    ccJson,
    replyToJson,
    referencesJson,
    flagsJson,
    sentAt,
    receivedAt,
    hasAttachments,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Message &&
          other.id == this.id &&
          other.accountId == this.accountId &&
          other.folderId == this.folderId &&
          other.uid == this.uid &&
          other.uidValidity == this.uidValidity &&
          other.threadId == this.threadId &&
          other.internetMessageId == this.internetMessageId &&
          other.inReplyTo == this.inReplyTo &&
          other.subject == this.subject &&
          other.fromAddress == this.fromAddress &&
          other.fromDisplayName == this.fromDisplayName &&
          other.toRecipientsJson == this.toRecipientsJson &&
          other.ccJson == this.ccJson &&
          other.replyToJson == this.replyToJson &&
          other.referencesJson == this.referencesJson &&
          other.flagsJson == this.flagsJson &&
          other.sentAt == this.sentAt &&
          other.receivedAt == this.receivedAt &&
          other.hasAttachments == this.hasAttachments);
}

class MessagesCompanion extends UpdateCompanion<Message> {
  final Value<String> id;
  final Value<String> accountId;
  final Value<String> folderId;
  final Value<int> uid;
  final Value<int> uidValidity;
  final Value<String?> threadId;
  final Value<String?> internetMessageId;
  final Value<String?> inReplyTo;
  final Value<String> subject;
  final Value<String> fromAddress;
  final Value<String?> fromDisplayName;
  final Value<String> toRecipientsJson;
  final Value<String> ccJson;
  final Value<String> replyToJson;
  final Value<String> referencesJson;
  final Value<String> flagsJson;
  final Value<DateTime> sentAt;
  final Value<DateTime> receivedAt;
  final Value<bool> hasAttachments;
  final Value<int> rowid;
  const MessagesCompanion({
    this.id = const Value.absent(),
    this.accountId = const Value.absent(),
    this.folderId = const Value.absent(),
    this.uid = const Value.absent(),
    this.uidValidity = const Value.absent(),
    this.threadId = const Value.absent(),
    this.internetMessageId = const Value.absent(),
    this.inReplyTo = const Value.absent(),
    this.subject = const Value.absent(),
    this.fromAddress = const Value.absent(),
    this.fromDisplayName = const Value.absent(),
    this.toRecipientsJson = const Value.absent(),
    this.ccJson = const Value.absent(),
    this.replyToJson = const Value.absent(),
    this.referencesJson = const Value.absent(),
    this.flagsJson = const Value.absent(),
    this.sentAt = const Value.absent(),
    this.receivedAt = const Value.absent(),
    this.hasAttachments = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MessagesCompanion.insert({
    required String id,
    required String accountId,
    required String folderId,
    required int uid,
    required int uidValidity,
    this.threadId = const Value.absent(),
    this.internetMessageId = const Value.absent(),
    this.inReplyTo = const Value.absent(),
    required String subject,
    required String fromAddress,
    this.fromDisplayName = const Value.absent(),
    required String toRecipientsJson,
    required String ccJson,
    required String replyToJson,
    required String referencesJson,
    required String flagsJson,
    required DateTime sentAt,
    required DateTime receivedAt,
    required bool hasAttachments,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       accountId = Value(accountId),
       folderId = Value(folderId),
       uid = Value(uid),
       uidValidity = Value(uidValidity),
       subject = Value(subject),
       fromAddress = Value(fromAddress),
       toRecipientsJson = Value(toRecipientsJson),
       ccJson = Value(ccJson),
       replyToJson = Value(replyToJson),
       referencesJson = Value(referencesJson),
       flagsJson = Value(flagsJson),
       sentAt = Value(sentAt),
       receivedAt = Value(receivedAt),
       hasAttachments = Value(hasAttachments);
  static Insertable<Message> custom({
    Expression<String>? id,
    Expression<String>? accountId,
    Expression<String>? folderId,
    Expression<int>? uid,
    Expression<int>? uidValidity,
    Expression<String>? threadId,
    Expression<String>? internetMessageId,
    Expression<String>? inReplyTo,
    Expression<String>? subject,
    Expression<String>? fromAddress,
    Expression<String>? fromDisplayName,
    Expression<String>? toRecipientsJson,
    Expression<String>? ccJson,
    Expression<String>? replyToJson,
    Expression<String>? referencesJson,
    Expression<String>? flagsJson,
    Expression<DateTime>? sentAt,
    Expression<DateTime>? receivedAt,
    Expression<bool>? hasAttachments,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (accountId != null) 'account_id': accountId,
      if (folderId != null) 'folder_id': folderId,
      if (uid != null) 'uid': uid,
      if (uidValidity != null) 'uid_validity': uidValidity,
      if (threadId != null) 'thread_id': threadId,
      if (internetMessageId != null) 'internet_message_id': internetMessageId,
      if (inReplyTo != null) 'in_reply_to': inReplyTo,
      if (subject != null) 'subject': subject,
      if (fromAddress != null) 'from_address': fromAddress,
      if (fromDisplayName != null) 'from_display_name': fromDisplayName,
      if (toRecipientsJson != null) 'to_recipients_json': toRecipientsJson,
      if (ccJson != null) 'cc_json': ccJson,
      if (replyToJson != null) 'reply_to_json': replyToJson,
      if (referencesJson != null) 'references_json': referencesJson,
      if (flagsJson != null) 'flags_json': flagsJson,
      if (sentAt != null) 'sent_at': sentAt,
      if (receivedAt != null) 'received_at': receivedAt,
      if (hasAttachments != null) 'has_attachments': hasAttachments,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MessagesCompanion copyWith({
    Value<String>? id,
    Value<String>? accountId,
    Value<String>? folderId,
    Value<int>? uid,
    Value<int>? uidValidity,
    Value<String?>? threadId,
    Value<String?>? internetMessageId,
    Value<String?>? inReplyTo,
    Value<String>? subject,
    Value<String>? fromAddress,
    Value<String?>? fromDisplayName,
    Value<String>? toRecipientsJson,
    Value<String>? ccJson,
    Value<String>? replyToJson,
    Value<String>? referencesJson,
    Value<String>? flagsJson,
    Value<DateTime>? sentAt,
    Value<DateTime>? receivedAt,
    Value<bool>? hasAttachments,
    Value<int>? rowid,
  }) {
    return MessagesCompanion(
      id: id ?? this.id,
      accountId: accountId ?? this.accountId,
      folderId: folderId ?? this.folderId,
      uid: uid ?? this.uid,
      uidValidity: uidValidity ?? this.uidValidity,
      threadId: threadId ?? this.threadId,
      internetMessageId: internetMessageId ?? this.internetMessageId,
      inReplyTo: inReplyTo ?? this.inReplyTo,
      subject: subject ?? this.subject,
      fromAddress: fromAddress ?? this.fromAddress,
      fromDisplayName: fromDisplayName ?? this.fromDisplayName,
      toRecipientsJson: toRecipientsJson ?? this.toRecipientsJson,
      ccJson: ccJson ?? this.ccJson,
      replyToJson: replyToJson ?? this.replyToJson,
      referencesJson: referencesJson ?? this.referencesJson,
      flagsJson: flagsJson ?? this.flagsJson,
      sentAt: sentAt ?? this.sentAt,
      receivedAt: receivedAt ?? this.receivedAt,
      hasAttachments: hasAttachments ?? this.hasAttachments,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (accountId.present) {
      map['account_id'] = Variable<String>(accountId.value);
    }
    if (folderId.present) {
      map['folder_id'] = Variable<String>(folderId.value);
    }
    if (uid.present) {
      map['uid'] = Variable<int>(uid.value);
    }
    if (uidValidity.present) {
      map['uid_validity'] = Variable<int>(uidValidity.value);
    }
    if (threadId.present) {
      map['thread_id'] = Variable<String>(threadId.value);
    }
    if (internetMessageId.present) {
      map['internet_message_id'] = Variable<String>(internetMessageId.value);
    }
    if (inReplyTo.present) {
      map['in_reply_to'] = Variable<String>(inReplyTo.value);
    }
    if (subject.present) {
      map['subject'] = Variable<String>(subject.value);
    }
    if (fromAddress.present) {
      map['from_address'] = Variable<String>(fromAddress.value);
    }
    if (fromDisplayName.present) {
      map['from_display_name'] = Variable<String>(fromDisplayName.value);
    }
    if (toRecipientsJson.present) {
      map['to_recipients_json'] = Variable<String>(toRecipientsJson.value);
    }
    if (ccJson.present) {
      map['cc_json'] = Variable<String>(ccJson.value);
    }
    if (replyToJson.present) {
      map['reply_to_json'] = Variable<String>(replyToJson.value);
    }
    if (referencesJson.present) {
      map['references_json'] = Variable<String>(referencesJson.value);
    }
    if (flagsJson.present) {
      map['flags_json'] = Variable<String>(flagsJson.value);
    }
    if (sentAt.present) {
      map['sent_at'] = Variable<DateTime>(sentAt.value);
    }
    if (receivedAt.present) {
      map['received_at'] = Variable<DateTime>(receivedAt.value);
    }
    if (hasAttachments.present) {
      map['has_attachments'] = Variable<bool>(hasAttachments.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MessagesCompanion(')
          ..write('id: $id, ')
          ..write('accountId: $accountId, ')
          ..write('folderId: $folderId, ')
          ..write('uid: $uid, ')
          ..write('uidValidity: $uidValidity, ')
          ..write('threadId: $threadId, ')
          ..write('internetMessageId: $internetMessageId, ')
          ..write('inReplyTo: $inReplyTo, ')
          ..write('subject: $subject, ')
          ..write('fromAddress: $fromAddress, ')
          ..write('fromDisplayName: $fromDisplayName, ')
          ..write('toRecipientsJson: $toRecipientsJson, ')
          ..write('ccJson: $ccJson, ')
          ..write('replyToJson: $replyToJson, ')
          ..write('referencesJson: $referencesJson, ')
          ..write('flagsJson: $flagsJson, ')
          ..write('sentAt: $sentAt, ')
          ..write('receivedAt: $receivedAt, ')
          ..write('hasAttachments: $hasAttachments, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MessageContentsTable extends MessageContents
    with TableInfo<$MessageContentsTable, MessageContent> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MessageContentsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _messageIdMeta = const VerificationMeta(
    'messageId',
  );
  @override
  late final GeneratedColumn<String> messageId = GeneratedColumn<String>(
    'message_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _normalizedPlainTextMeta =
      const VerificationMeta('normalizedPlainText');
  @override
  late final GeneratedColumn<String> normalizedPlainText =
      GeneratedColumn<String>(
        'normalized_plain_text',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _sanitizedDisplayTextMeta =
      const VerificationMeta('sanitizedDisplayText');
  @override
  late final GeneratedColumn<String> sanitizedDisplayText =
      GeneratedColumn<String>(
        'sanitized_display_text',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _attachmentsJsonMeta = const VerificationMeta(
    'attachmentsJson',
  );
  @override
  late final GeneratedColumn<String> attachmentsJson = GeneratedColumn<String>(
    'attachments_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    messageId,
    normalizedPlainText,
    sanitizedDisplayText,
    attachmentsJson,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'message_contents';
  @override
  VerificationContext validateIntegrity(
    Insertable<MessageContent> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('message_id')) {
      context.handle(
        _messageIdMeta,
        messageId.isAcceptableOrUnknown(data['message_id']!, _messageIdMeta),
      );
    } else if (isInserting) {
      context.missing(_messageIdMeta);
    }
    if (data.containsKey('normalized_plain_text')) {
      context.handle(
        _normalizedPlainTextMeta,
        normalizedPlainText.isAcceptableOrUnknown(
          data['normalized_plain_text']!,
          _normalizedPlainTextMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_normalizedPlainTextMeta);
    }
    if (data.containsKey('sanitized_display_text')) {
      context.handle(
        _sanitizedDisplayTextMeta,
        sanitizedDisplayText.isAcceptableOrUnknown(
          data['sanitized_display_text']!,
          _sanitizedDisplayTextMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_sanitizedDisplayTextMeta);
    }
    if (data.containsKey('attachments_json')) {
      context.handle(
        _attachmentsJsonMeta,
        attachmentsJson.isAcceptableOrUnknown(
          data['attachments_json']!,
          _attachmentsJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_attachmentsJsonMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {messageId};
  @override
  MessageContent map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MessageContent(
      messageId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}message_id'],
      )!,
      normalizedPlainText: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}normalized_plain_text'],
      )!,
      sanitizedDisplayText: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sanitized_display_text'],
      )!,
      attachmentsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}attachments_json'],
      )!,
    );
  }

  @override
  $MessageContentsTable createAlias(String alias) {
    return $MessageContentsTable(attachedDatabase, alias);
  }
}

class MessageContent extends DataClass implements Insertable<MessageContent> {
  final String messageId;
  final String normalizedPlainText;
  final String sanitizedDisplayText;
  final String attachmentsJson;
  const MessageContent({
    required this.messageId,
    required this.normalizedPlainText,
    required this.sanitizedDisplayText,
    required this.attachmentsJson,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['message_id'] = Variable<String>(messageId);
    map['normalized_plain_text'] = Variable<String>(normalizedPlainText);
    map['sanitized_display_text'] = Variable<String>(sanitizedDisplayText);
    map['attachments_json'] = Variable<String>(attachmentsJson);
    return map;
  }

  MessageContentsCompanion toCompanion(bool nullToAbsent) {
    return MessageContentsCompanion(
      messageId: Value(messageId),
      normalizedPlainText: Value(normalizedPlainText),
      sanitizedDisplayText: Value(sanitizedDisplayText),
      attachmentsJson: Value(attachmentsJson),
    );
  }

  factory MessageContent.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MessageContent(
      messageId: serializer.fromJson<String>(json['messageId']),
      normalizedPlainText: serializer.fromJson<String>(
        json['normalizedPlainText'],
      ),
      sanitizedDisplayText: serializer.fromJson<String>(
        json['sanitizedDisplayText'],
      ),
      attachmentsJson: serializer.fromJson<String>(json['attachmentsJson']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'messageId': serializer.toJson<String>(messageId),
      'normalizedPlainText': serializer.toJson<String>(normalizedPlainText),
      'sanitizedDisplayText': serializer.toJson<String>(sanitizedDisplayText),
      'attachmentsJson': serializer.toJson<String>(attachmentsJson),
    };
  }

  MessageContent copyWith({
    String? messageId,
    String? normalizedPlainText,
    String? sanitizedDisplayText,
    String? attachmentsJson,
  }) => MessageContent(
    messageId: messageId ?? this.messageId,
    normalizedPlainText: normalizedPlainText ?? this.normalizedPlainText,
    sanitizedDisplayText: sanitizedDisplayText ?? this.sanitizedDisplayText,
    attachmentsJson: attachmentsJson ?? this.attachmentsJson,
  );
  MessageContent copyWithCompanion(MessageContentsCompanion data) {
    return MessageContent(
      messageId: data.messageId.present ? data.messageId.value : this.messageId,
      normalizedPlainText: data.normalizedPlainText.present
          ? data.normalizedPlainText.value
          : this.normalizedPlainText,
      sanitizedDisplayText: data.sanitizedDisplayText.present
          ? data.sanitizedDisplayText.value
          : this.sanitizedDisplayText,
      attachmentsJson: data.attachmentsJson.present
          ? data.attachmentsJson.value
          : this.attachmentsJson,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MessageContent(')
          ..write('messageId: $messageId, ')
          ..write('normalizedPlainText: $normalizedPlainText, ')
          ..write('sanitizedDisplayText: $sanitizedDisplayText, ')
          ..write('attachmentsJson: $attachmentsJson')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    messageId,
    normalizedPlainText,
    sanitizedDisplayText,
    attachmentsJson,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MessageContent &&
          other.messageId == this.messageId &&
          other.normalizedPlainText == this.normalizedPlainText &&
          other.sanitizedDisplayText == this.sanitizedDisplayText &&
          other.attachmentsJson == this.attachmentsJson);
}

class MessageContentsCompanion extends UpdateCompanion<MessageContent> {
  final Value<String> messageId;
  final Value<String> normalizedPlainText;
  final Value<String> sanitizedDisplayText;
  final Value<String> attachmentsJson;
  final Value<int> rowid;
  const MessageContentsCompanion({
    this.messageId = const Value.absent(),
    this.normalizedPlainText = const Value.absent(),
    this.sanitizedDisplayText = const Value.absent(),
    this.attachmentsJson = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MessageContentsCompanion.insert({
    required String messageId,
    required String normalizedPlainText,
    required String sanitizedDisplayText,
    required String attachmentsJson,
    this.rowid = const Value.absent(),
  }) : messageId = Value(messageId),
       normalizedPlainText = Value(normalizedPlainText),
       sanitizedDisplayText = Value(sanitizedDisplayText),
       attachmentsJson = Value(attachmentsJson);
  static Insertable<MessageContent> custom({
    Expression<String>? messageId,
    Expression<String>? normalizedPlainText,
    Expression<String>? sanitizedDisplayText,
    Expression<String>? attachmentsJson,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (messageId != null) 'message_id': messageId,
      if (normalizedPlainText != null)
        'normalized_plain_text': normalizedPlainText,
      if (sanitizedDisplayText != null)
        'sanitized_display_text': sanitizedDisplayText,
      if (attachmentsJson != null) 'attachments_json': attachmentsJson,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MessageContentsCompanion copyWith({
    Value<String>? messageId,
    Value<String>? normalizedPlainText,
    Value<String>? sanitizedDisplayText,
    Value<String>? attachmentsJson,
    Value<int>? rowid,
  }) {
    return MessageContentsCompanion(
      messageId: messageId ?? this.messageId,
      normalizedPlainText: normalizedPlainText ?? this.normalizedPlainText,
      sanitizedDisplayText: sanitizedDisplayText ?? this.sanitizedDisplayText,
      attachmentsJson: attachmentsJson ?? this.attachmentsJson,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (messageId.present) {
      map['message_id'] = Variable<String>(messageId.value);
    }
    if (normalizedPlainText.present) {
      map['normalized_plain_text'] = Variable<String>(
        normalizedPlainText.value,
      );
    }
    if (sanitizedDisplayText.present) {
      map['sanitized_display_text'] = Variable<String>(
        sanitizedDisplayText.value,
      );
    }
    if (attachmentsJson.present) {
      map['attachments_json'] = Variable<String>(attachmentsJson.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MessageContentsCompanion(')
          ..write('messageId: $messageId, ')
          ..write('normalizedPlainText: $normalizedPlainText, ')
          ..write('sanitizedDisplayText: $sanitizedDisplayText, ')
          ..write('attachmentsJson: $attachmentsJson, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ThreadsTable extends Threads with TableInfo<$ThreadsTable, Thread> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ThreadsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _accountIdMeta = const VerificationMeta(
    'accountId',
  );
  @override
  late final GeneratedColumn<String> accountId = GeneratedColumn<String>(
    'account_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _normalizedSubjectMeta = const VerificationMeta(
    'normalizedSubject',
  );
  @override
  late final GeneratedColumn<String> normalizedSubject =
      GeneratedColumn<String>(
        'normalized_subject',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _isUncertainMeta = const VerificationMeta(
    'isUncertain',
  );
  @override
  late final GeneratedColumn<bool> isUncertain = GeneratedColumn<bool>(
    'is_uncertain',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_uncertain" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _messageCountMeta = const VerificationMeta(
    'messageCount',
  );
  @override
  late final GeneratedColumn<int> messageCount = GeneratedColumn<int>(
    'message_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    accountId,
    normalizedSubject,
    isUncertain,
    messageCount,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'threads';
  @override
  VerificationContext validateIntegrity(
    Insertable<Thread> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('account_id')) {
      context.handle(
        _accountIdMeta,
        accountId.isAcceptableOrUnknown(data['account_id']!, _accountIdMeta),
      );
    } else if (isInserting) {
      context.missing(_accountIdMeta);
    }
    if (data.containsKey('normalized_subject')) {
      context.handle(
        _normalizedSubjectMeta,
        normalizedSubject.isAcceptableOrUnknown(
          data['normalized_subject']!,
          _normalizedSubjectMeta,
        ),
      );
    }
    if (data.containsKey('is_uncertain')) {
      context.handle(
        _isUncertainMeta,
        isUncertain.isAcceptableOrUnknown(
          data['is_uncertain']!,
          _isUncertainMeta,
        ),
      );
    }
    if (data.containsKey('message_count')) {
      context.handle(
        _messageCountMeta,
        messageCount.isAcceptableOrUnknown(
          data['message_count']!,
          _messageCountMeta,
        ),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Thread map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Thread(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      accountId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}account_id'],
      )!,
      normalizedSubject: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}normalized_subject'],
      ),
      isUncertain: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_uncertain'],
      )!,
      messageCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}message_count'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $ThreadsTable createAlias(String alias) {
    return $ThreadsTable(attachedDatabase, alias);
  }
}

class Thread extends DataClass implements Insertable<Thread> {
  final String id;
  final String accountId;
  final String? normalizedSubject;
  final bool isUncertain;
  final int messageCount;
  final DateTime updatedAt;
  const Thread({
    required this.id,
    required this.accountId,
    this.normalizedSubject,
    required this.isUncertain,
    required this.messageCount,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['account_id'] = Variable<String>(accountId);
    if (!nullToAbsent || normalizedSubject != null) {
      map['normalized_subject'] = Variable<String>(normalizedSubject);
    }
    map['is_uncertain'] = Variable<bool>(isUncertain);
    map['message_count'] = Variable<int>(messageCount);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  ThreadsCompanion toCompanion(bool nullToAbsent) {
    return ThreadsCompanion(
      id: Value(id),
      accountId: Value(accountId),
      normalizedSubject: normalizedSubject == null && nullToAbsent
          ? const Value.absent()
          : Value(normalizedSubject),
      isUncertain: Value(isUncertain),
      messageCount: Value(messageCount),
      updatedAt: Value(updatedAt),
    );
  }

  factory Thread.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Thread(
      id: serializer.fromJson<String>(json['id']),
      accountId: serializer.fromJson<String>(json['accountId']),
      normalizedSubject: serializer.fromJson<String?>(
        json['normalizedSubject'],
      ),
      isUncertain: serializer.fromJson<bool>(json['isUncertain']),
      messageCount: serializer.fromJson<int>(json['messageCount']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'accountId': serializer.toJson<String>(accountId),
      'normalizedSubject': serializer.toJson<String?>(normalizedSubject),
      'isUncertain': serializer.toJson<bool>(isUncertain),
      'messageCount': serializer.toJson<int>(messageCount),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  Thread copyWith({
    String? id,
    String? accountId,
    Value<String?> normalizedSubject = const Value.absent(),
    bool? isUncertain,
    int? messageCount,
    DateTime? updatedAt,
  }) => Thread(
    id: id ?? this.id,
    accountId: accountId ?? this.accountId,
    normalizedSubject: normalizedSubject.present
        ? normalizedSubject.value
        : this.normalizedSubject,
    isUncertain: isUncertain ?? this.isUncertain,
    messageCount: messageCount ?? this.messageCount,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  Thread copyWithCompanion(ThreadsCompanion data) {
    return Thread(
      id: data.id.present ? data.id.value : this.id,
      accountId: data.accountId.present ? data.accountId.value : this.accountId,
      normalizedSubject: data.normalizedSubject.present
          ? data.normalizedSubject.value
          : this.normalizedSubject,
      isUncertain: data.isUncertain.present
          ? data.isUncertain.value
          : this.isUncertain,
      messageCount: data.messageCount.present
          ? data.messageCount.value
          : this.messageCount,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Thread(')
          ..write('id: $id, ')
          ..write('accountId: $accountId, ')
          ..write('normalizedSubject: $normalizedSubject, ')
          ..write('isUncertain: $isUncertain, ')
          ..write('messageCount: $messageCount, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    accountId,
    normalizedSubject,
    isUncertain,
    messageCount,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Thread &&
          other.id == this.id &&
          other.accountId == this.accountId &&
          other.normalizedSubject == this.normalizedSubject &&
          other.isUncertain == this.isUncertain &&
          other.messageCount == this.messageCount &&
          other.updatedAt == this.updatedAt);
}

class ThreadsCompanion extends UpdateCompanion<Thread> {
  final Value<String> id;
  final Value<String> accountId;
  final Value<String?> normalizedSubject;
  final Value<bool> isUncertain;
  final Value<int> messageCount;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const ThreadsCompanion({
    this.id = const Value.absent(),
    this.accountId = const Value.absent(),
    this.normalizedSubject = const Value.absent(),
    this.isUncertain = const Value.absent(),
    this.messageCount = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ThreadsCompanion.insert({
    required String id,
    required String accountId,
    this.normalizedSubject = const Value.absent(),
    this.isUncertain = const Value.absent(),
    this.messageCount = const Value.absent(),
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       accountId = Value(accountId),
       updatedAt = Value(updatedAt);
  static Insertable<Thread> custom({
    Expression<String>? id,
    Expression<String>? accountId,
    Expression<String>? normalizedSubject,
    Expression<bool>? isUncertain,
    Expression<int>? messageCount,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (accountId != null) 'account_id': accountId,
      if (normalizedSubject != null) 'normalized_subject': normalizedSubject,
      if (isUncertain != null) 'is_uncertain': isUncertain,
      if (messageCount != null) 'message_count': messageCount,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ThreadsCompanion copyWith({
    Value<String>? id,
    Value<String>? accountId,
    Value<String?>? normalizedSubject,
    Value<bool>? isUncertain,
    Value<int>? messageCount,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return ThreadsCompanion(
      id: id ?? this.id,
      accountId: accountId ?? this.accountId,
      normalizedSubject: normalizedSubject ?? this.normalizedSubject,
      isUncertain: isUncertain ?? this.isUncertain,
      messageCount: messageCount ?? this.messageCount,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (accountId.present) {
      map['account_id'] = Variable<String>(accountId.value);
    }
    if (normalizedSubject.present) {
      map['normalized_subject'] = Variable<String>(normalizedSubject.value);
    }
    if (isUncertain.present) {
      map['is_uncertain'] = Variable<bool>(isUncertain.value);
    }
    if (messageCount.present) {
      map['message_count'] = Variable<int>(messageCount.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ThreadsCompanion(')
          ..write('id: $id, ')
          ..write('accountId: $accountId, ')
          ..write('normalizedSubject: $normalizedSubject, ')
          ..write('isUncertain: $isUncertain, ')
          ..write('messageCount: $messageCount, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SyncCheckpointsTable extends SyncCheckpoints
    with TableInfo<$SyncCheckpointsTable, SyncCheckpoint> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SyncCheckpointsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _folderIdMeta = const VerificationMeta(
    'folderId',
  );
  @override
  late final GeneratedColumn<String> folderId = GeneratedColumn<String>(
    'folder_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _accountIdMeta = const VerificationMeta(
    'accountId',
  );
  @override
  late final GeneratedColumn<String> accountId = GeneratedColumn<String>(
    'account_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _opaqueCursorMeta = const VerificationMeta(
    'opaqueCursor',
  );
  @override
  late final GeneratedColumn<String> opaqueCursor = GeneratedColumn<String>(
    'opaque_cursor',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [folderId, accountId, opaqueCursor];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sync_checkpoints';
  @override
  VerificationContext validateIntegrity(
    Insertable<SyncCheckpoint> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('folder_id')) {
      context.handle(
        _folderIdMeta,
        folderId.isAcceptableOrUnknown(data['folder_id']!, _folderIdMeta),
      );
    } else if (isInserting) {
      context.missing(_folderIdMeta);
    }
    if (data.containsKey('account_id')) {
      context.handle(
        _accountIdMeta,
        accountId.isAcceptableOrUnknown(data['account_id']!, _accountIdMeta),
      );
    } else if (isInserting) {
      context.missing(_accountIdMeta);
    }
    if (data.containsKey('opaque_cursor')) {
      context.handle(
        _opaqueCursorMeta,
        opaqueCursor.isAcceptableOrUnknown(
          data['opaque_cursor']!,
          _opaqueCursorMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_opaqueCursorMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {folderId};
  @override
  SyncCheckpoint map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SyncCheckpoint(
      folderId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}folder_id'],
      )!,
      accountId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}account_id'],
      )!,
      opaqueCursor: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}opaque_cursor'],
      )!,
    );
  }

  @override
  $SyncCheckpointsTable createAlias(String alias) {
    return $SyncCheckpointsTable(attachedDatabase, alias);
  }
}

class SyncCheckpoint extends DataClass implements Insertable<SyncCheckpoint> {
  final String folderId;
  final String accountId;
  final String opaqueCursor;
  const SyncCheckpoint({
    required this.folderId,
    required this.accountId,
    required this.opaqueCursor,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['folder_id'] = Variable<String>(folderId);
    map['account_id'] = Variable<String>(accountId);
    map['opaque_cursor'] = Variable<String>(opaqueCursor);
    return map;
  }

  SyncCheckpointsCompanion toCompanion(bool nullToAbsent) {
    return SyncCheckpointsCompanion(
      folderId: Value(folderId),
      accountId: Value(accountId),
      opaqueCursor: Value(opaqueCursor),
    );
  }

  factory SyncCheckpoint.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SyncCheckpoint(
      folderId: serializer.fromJson<String>(json['folderId']),
      accountId: serializer.fromJson<String>(json['accountId']),
      opaqueCursor: serializer.fromJson<String>(json['opaqueCursor']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'folderId': serializer.toJson<String>(folderId),
      'accountId': serializer.toJson<String>(accountId),
      'opaqueCursor': serializer.toJson<String>(opaqueCursor),
    };
  }

  SyncCheckpoint copyWith({
    String? folderId,
    String? accountId,
    String? opaqueCursor,
  }) => SyncCheckpoint(
    folderId: folderId ?? this.folderId,
    accountId: accountId ?? this.accountId,
    opaqueCursor: opaqueCursor ?? this.opaqueCursor,
  );
  SyncCheckpoint copyWithCompanion(SyncCheckpointsCompanion data) {
    return SyncCheckpoint(
      folderId: data.folderId.present ? data.folderId.value : this.folderId,
      accountId: data.accountId.present ? data.accountId.value : this.accountId,
      opaqueCursor: data.opaqueCursor.present
          ? data.opaqueCursor.value
          : this.opaqueCursor,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SyncCheckpoint(')
          ..write('folderId: $folderId, ')
          ..write('accountId: $accountId, ')
          ..write('opaqueCursor: $opaqueCursor')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(folderId, accountId, opaqueCursor);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SyncCheckpoint &&
          other.folderId == this.folderId &&
          other.accountId == this.accountId &&
          other.opaqueCursor == this.opaqueCursor);
}

class SyncCheckpointsCompanion extends UpdateCompanion<SyncCheckpoint> {
  final Value<String> folderId;
  final Value<String> accountId;
  final Value<String> opaqueCursor;
  final Value<int> rowid;
  const SyncCheckpointsCompanion({
    this.folderId = const Value.absent(),
    this.accountId = const Value.absent(),
    this.opaqueCursor = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SyncCheckpointsCompanion.insert({
    required String folderId,
    required String accountId,
    required String opaqueCursor,
    this.rowid = const Value.absent(),
  }) : folderId = Value(folderId),
       accountId = Value(accountId),
       opaqueCursor = Value(opaqueCursor);
  static Insertable<SyncCheckpoint> custom({
    Expression<String>? folderId,
    Expression<String>? accountId,
    Expression<String>? opaqueCursor,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (folderId != null) 'folder_id': folderId,
      if (accountId != null) 'account_id': accountId,
      if (opaqueCursor != null) 'opaque_cursor': opaqueCursor,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SyncCheckpointsCompanion copyWith({
    Value<String>? folderId,
    Value<String>? accountId,
    Value<String>? opaqueCursor,
    Value<int>? rowid,
  }) {
    return SyncCheckpointsCompanion(
      folderId: folderId ?? this.folderId,
      accountId: accountId ?? this.accountId,
      opaqueCursor: opaqueCursor ?? this.opaqueCursor,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (folderId.present) {
      map['folder_id'] = Variable<String>(folderId.value);
    }
    if (accountId.present) {
      map['account_id'] = Variable<String>(accountId.value);
    }
    if (opaqueCursor.present) {
      map['opaque_cursor'] = Variable<String>(opaqueCursor.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SyncCheckpointsCompanion(')
          ..write('folderId: $folderId, ')
          ..write('accountId: $accountId, ')
          ..write('opaqueCursor: $opaqueCursor, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TriageResultsTable extends TriageResults
    with TableInfo<$TriageResultsTable, TriageResultRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TriageResultsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _accountIdMeta = const VerificationMeta(
    'accountId',
  );
  @override
  late final GeneratedColumn<String> accountId = GeneratedColumn<String>(
    'account_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _payloadJsonMeta = const VerificationMeta(
    'payloadJson',
  );
  @override
  late final GeneratedColumn<String> payloadJson = GeneratedColumn<String>(
    'payload_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [accountId, payloadJson, createdAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'triage_results';
  @override
  VerificationContext validateIntegrity(
    Insertable<TriageResultRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('account_id')) {
      context.handle(
        _accountIdMeta,
        accountId.isAcceptableOrUnknown(data['account_id']!, _accountIdMeta),
      );
    } else if (isInserting) {
      context.missing(_accountIdMeta);
    }
    if (data.containsKey('payload_json')) {
      context.handle(
        _payloadJsonMeta,
        payloadJson.isAcceptableOrUnknown(
          data['payload_json']!,
          _payloadJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_payloadJsonMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {accountId};
  @override
  TriageResultRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TriageResultRow(
      accountId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}account_id'],
      )!,
      payloadJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload_json'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $TriageResultsTable createAlias(String alias) {
    return $TriageResultsTable(attachedDatabase, alias);
  }
}

class TriageResultRow extends DataClass implements Insertable<TriageResultRow> {
  final String accountId;
  final String payloadJson;
  final DateTime createdAt;
  const TriageResultRow({
    required this.accountId,
    required this.payloadJson,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['account_id'] = Variable<String>(accountId);
    map['payload_json'] = Variable<String>(payloadJson);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  TriageResultsCompanion toCompanion(bool nullToAbsent) {
    return TriageResultsCompanion(
      accountId: Value(accountId),
      payloadJson: Value(payloadJson),
      createdAt: Value(createdAt),
    );
  }

  factory TriageResultRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TriageResultRow(
      accountId: serializer.fromJson<String>(json['accountId']),
      payloadJson: serializer.fromJson<String>(json['payloadJson']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'accountId': serializer.toJson<String>(accountId),
      'payloadJson': serializer.toJson<String>(payloadJson),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  TriageResultRow copyWith({
    String? accountId,
    String? payloadJson,
    DateTime? createdAt,
  }) => TriageResultRow(
    accountId: accountId ?? this.accountId,
    payloadJson: payloadJson ?? this.payloadJson,
    createdAt: createdAt ?? this.createdAt,
  );
  TriageResultRow copyWithCompanion(TriageResultsCompanion data) {
    return TriageResultRow(
      accountId: data.accountId.present ? data.accountId.value : this.accountId,
      payloadJson: data.payloadJson.present
          ? data.payloadJson.value
          : this.payloadJson,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TriageResultRow(')
          ..write('accountId: $accountId, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(accountId, payloadJson, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TriageResultRow &&
          other.accountId == this.accountId &&
          other.payloadJson == this.payloadJson &&
          other.createdAt == this.createdAt);
}

class TriageResultsCompanion extends UpdateCompanion<TriageResultRow> {
  final Value<String> accountId;
  final Value<String> payloadJson;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const TriageResultsCompanion({
    this.accountId = const Value.absent(),
    this.payloadJson = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TriageResultsCompanion.insert({
    required String accountId,
    required String payloadJson,
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  }) : accountId = Value(accountId),
       payloadJson = Value(payloadJson),
       createdAt = Value(createdAt);
  static Insertable<TriageResultRow> custom({
    Expression<String>? accountId,
    Expression<String>? payloadJson,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (accountId != null) 'account_id': accountId,
      if (payloadJson != null) 'payload_json': payloadJson,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TriageResultsCompanion copyWith({
    Value<String>? accountId,
    Value<String>? payloadJson,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return TriageResultsCompanion(
      accountId: accountId ?? this.accountId,
      payloadJson: payloadJson ?? this.payloadJson,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (accountId.present) {
      map['account_id'] = Variable<String>(accountId.value);
    }
    if (payloadJson.present) {
      map['payload_json'] = Variable<String>(payloadJson.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TriageResultsCompanion(')
          ..write('accountId: $accountId, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ThreadAnalysesTable extends ThreadAnalyses
    with TableInfo<$ThreadAnalysesTable, ThreadAnalyse> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ThreadAnalysesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _threadIdMeta = const VerificationMeta(
    'threadId',
  );
  @override
  late final GeneratedColumn<String> threadId = GeneratedColumn<String>(
    'thread_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _payloadJsonMeta = const VerificationMeta(
    'payloadJson',
  );
  @override
  late final GeneratedColumn<String> payloadJson = GeneratedColumn<String>(
    'payload_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [threadId, payloadJson, createdAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'thread_analyses';
  @override
  VerificationContext validateIntegrity(
    Insertable<ThreadAnalyse> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('thread_id')) {
      context.handle(
        _threadIdMeta,
        threadId.isAcceptableOrUnknown(data['thread_id']!, _threadIdMeta),
      );
    } else if (isInserting) {
      context.missing(_threadIdMeta);
    }
    if (data.containsKey('payload_json')) {
      context.handle(
        _payloadJsonMeta,
        payloadJson.isAcceptableOrUnknown(
          data['payload_json']!,
          _payloadJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_payloadJsonMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {threadId};
  @override
  ThreadAnalyse map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ThreadAnalyse(
      threadId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}thread_id'],
      )!,
      payloadJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload_json'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $ThreadAnalysesTable createAlias(String alias) {
    return $ThreadAnalysesTable(attachedDatabase, alias);
  }
}

class ThreadAnalyse extends DataClass implements Insertable<ThreadAnalyse> {
  final String threadId;
  final String payloadJson;
  final DateTime createdAt;
  const ThreadAnalyse({
    required this.threadId,
    required this.payloadJson,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['thread_id'] = Variable<String>(threadId);
    map['payload_json'] = Variable<String>(payloadJson);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  ThreadAnalysesCompanion toCompanion(bool nullToAbsent) {
    return ThreadAnalysesCompanion(
      threadId: Value(threadId),
      payloadJson: Value(payloadJson),
      createdAt: Value(createdAt),
    );
  }

  factory ThreadAnalyse.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ThreadAnalyse(
      threadId: serializer.fromJson<String>(json['threadId']),
      payloadJson: serializer.fromJson<String>(json['payloadJson']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'threadId': serializer.toJson<String>(threadId),
      'payloadJson': serializer.toJson<String>(payloadJson),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  ThreadAnalyse copyWith({
    String? threadId,
    String? payloadJson,
    DateTime? createdAt,
  }) => ThreadAnalyse(
    threadId: threadId ?? this.threadId,
    payloadJson: payloadJson ?? this.payloadJson,
    createdAt: createdAt ?? this.createdAt,
  );
  ThreadAnalyse copyWithCompanion(ThreadAnalysesCompanion data) {
    return ThreadAnalyse(
      threadId: data.threadId.present ? data.threadId.value : this.threadId,
      payloadJson: data.payloadJson.present
          ? data.payloadJson.value
          : this.payloadJson,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ThreadAnalyse(')
          ..write('threadId: $threadId, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(threadId, payloadJson, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ThreadAnalyse &&
          other.threadId == this.threadId &&
          other.payloadJson == this.payloadJson &&
          other.createdAt == this.createdAt);
}

class ThreadAnalysesCompanion extends UpdateCompanion<ThreadAnalyse> {
  final Value<String> threadId;
  final Value<String> payloadJson;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const ThreadAnalysesCompanion({
    this.threadId = const Value.absent(),
    this.payloadJson = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ThreadAnalysesCompanion.insert({
    required String threadId,
    required String payloadJson,
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  }) : threadId = Value(threadId),
       payloadJson = Value(payloadJson),
       createdAt = Value(createdAt);
  static Insertable<ThreadAnalyse> custom({
    Expression<String>? threadId,
    Expression<String>? payloadJson,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (threadId != null) 'thread_id': threadId,
      if (payloadJson != null) 'payload_json': payloadJson,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ThreadAnalysesCompanion copyWith({
    Value<String>? threadId,
    Value<String>? payloadJson,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return ThreadAnalysesCompanion(
      threadId: threadId ?? this.threadId,
      payloadJson: payloadJson ?? this.payloadJson,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (threadId.present) {
      map['thread_id'] = Variable<String>(threadId.value);
    }
    if (payloadJson.present) {
      map['payload_json'] = Variable<String>(payloadJson.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ThreadAnalysesCompanion(')
          ..write('threadId: $threadId, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LocalDraftsTable extends LocalDrafts
    with TableInfo<$LocalDraftsTable, LocalDraft> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalDraftsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _threadIdMeta = const VerificationMeta(
    'threadId',
  );
  @override
  late final GeneratedColumn<String> threadId = GeneratedColumn<String>(
    'thread_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _payloadJsonMeta = const VerificationMeta(
    'payloadJson',
  );
  @override
  late final GeneratedColumn<String> payloadJson = GeneratedColumn<String>(
    'payload_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, threadId, payloadJson, updatedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_drafts';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalDraft> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('thread_id')) {
      context.handle(
        _threadIdMeta,
        threadId.isAcceptableOrUnknown(data['thread_id']!, _threadIdMeta),
      );
    } else if (isInserting) {
      context.missing(_threadIdMeta);
    }
    if (data.containsKey('payload_json')) {
      context.handle(
        _payloadJsonMeta,
        payloadJson.isAcceptableOrUnknown(
          data['payload_json']!,
          _payloadJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_payloadJsonMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LocalDraft map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalDraft(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      threadId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}thread_id'],
      )!,
      payloadJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload_json'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $LocalDraftsTable createAlias(String alias) {
    return $LocalDraftsTable(attachedDatabase, alias);
  }
}

class LocalDraft extends DataClass implements Insertable<LocalDraft> {
  final String id;
  final String threadId;
  final String payloadJson;
  final DateTime updatedAt;
  const LocalDraft({
    required this.id,
    required this.threadId,
    required this.payloadJson,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['thread_id'] = Variable<String>(threadId);
    map['payload_json'] = Variable<String>(payloadJson);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  LocalDraftsCompanion toCompanion(bool nullToAbsent) {
    return LocalDraftsCompanion(
      id: Value(id),
      threadId: Value(threadId),
      payloadJson: Value(payloadJson),
      updatedAt: Value(updatedAt),
    );
  }

  factory LocalDraft.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalDraft(
      id: serializer.fromJson<String>(json['id']),
      threadId: serializer.fromJson<String>(json['threadId']),
      payloadJson: serializer.fromJson<String>(json['payloadJson']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'threadId': serializer.toJson<String>(threadId),
      'payloadJson': serializer.toJson<String>(payloadJson),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  LocalDraft copyWith({
    String? id,
    String? threadId,
    String? payloadJson,
    DateTime? updatedAt,
  }) => LocalDraft(
    id: id ?? this.id,
    threadId: threadId ?? this.threadId,
    payloadJson: payloadJson ?? this.payloadJson,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  LocalDraft copyWithCompanion(LocalDraftsCompanion data) {
    return LocalDraft(
      id: data.id.present ? data.id.value : this.id,
      threadId: data.threadId.present ? data.threadId.value : this.threadId,
      payloadJson: data.payloadJson.present
          ? data.payloadJson.value
          : this.payloadJson,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalDraft(')
          ..write('id: $id, ')
          ..write('threadId: $threadId, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, threadId, payloadJson, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalDraft &&
          other.id == this.id &&
          other.threadId == this.threadId &&
          other.payloadJson == this.payloadJson &&
          other.updatedAt == this.updatedAt);
}

class LocalDraftsCompanion extends UpdateCompanion<LocalDraft> {
  final Value<String> id;
  final Value<String> threadId;
  final Value<String> payloadJson;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const LocalDraftsCompanion({
    this.id = const Value.absent(),
    this.threadId = const Value.absent(),
    this.payloadJson = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LocalDraftsCompanion.insert({
    required String id,
    required String threadId,
    required String payloadJson,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       threadId = Value(threadId),
       payloadJson = Value(payloadJson),
       updatedAt = Value(updatedAt);
  static Insertable<LocalDraft> custom({
    Expression<String>? id,
    Expression<String>? threadId,
    Expression<String>? payloadJson,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (threadId != null) 'thread_id': threadId,
      if (payloadJson != null) 'payload_json': payloadJson,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LocalDraftsCompanion copyWith({
    Value<String>? id,
    Value<String>? threadId,
    Value<String>? payloadJson,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return LocalDraftsCompanion(
      id: id ?? this.id,
      threadId: threadId ?? this.threadId,
      payloadJson: payloadJson ?? this.payloadJson,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (threadId.present) {
      map['thread_id'] = Variable<String>(threadId.value);
    }
    if (payloadJson.present) {
      map['payload_json'] = Variable<String>(payloadJson.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalDraftsCompanion(')
          ..write('id: $id, ')
          ..write('threadId: $threadId, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $FeedbackEntriesTable extends FeedbackEntries
    with TableInfo<$FeedbackEntriesTable, FeedbackEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FeedbackEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _rowIdMeta = const VerificationMeta('rowId');
  @override
  late final GeneratedColumn<int> rowId = GeneratedColumn<int>(
    'row_id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _payloadJsonMeta = const VerificationMeta(
    'payloadJson',
  );
  @override
  late final GeneratedColumn<String> payloadJson = GeneratedColumn<String>(
    'payload_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [rowId, payloadJson, createdAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'feedback_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<FeedbackEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('row_id')) {
      context.handle(
        _rowIdMeta,
        rowId.isAcceptableOrUnknown(data['row_id']!, _rowIdMeta),
      );
    }
    if (data.containsKey('payload_json')) {
      context.handle(
        _payloadJsonMeta,
        payloadJson.isAcceptableOrUnknown(
          data['payload_json']!,
          _payloadJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_payloadJsonMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {rowId};
  @override
  FeedbackEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FeedbackEntry(
      rowId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}row_id'],
      )!,
      payloadJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload_json'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $FeedbackEntriesTable createAlias(String alias) {
    return $FeedbackEntriesTable(attachedDatabase, alias);
  }
}

class FeedbackEntry extends DataClass implements Insertable<FeedbackEntry> {
  final int rowId;
  final String payloadJson;
  final DateTime createdAt;
  const FeedbackEntry({
    required this.rowId,
    required this.payloadJson,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['row_id'] = Variable<int>(rowId);
    map['payload_json'] = Variable<String>(payloadJson);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  FeedbackEntriesCompanion toCompanion(bool nullToAbsent) {
    return FeedbackEntriesCompanion(
      rowId: Value(rowId),
      payloadJson: Value(payloadJson),
      createdAt: Value(createdAt),
    );
  }

  factory FeedbackEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FeedbackEntry(
      rowId: serializer.fromJson<int>(json['rowId']),
      payloadJson: serializer.fromJson<String>(json['payloadJson']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'rowId': serializer.toJson<int>(rowId),
      'payloadJson': serializer.toJson<String>(payloadJson),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  FeedbackEntry copyWith({
    int? rowId,
    String? payloadJson,
    DateTime? createdAt,
  }) => FeedbackEntry(
    rowId: rowId ?? this.rowId,
    payloadJson: payloadJson ?? this.payloadJson,
    createdAt: createdAt ?? this.createdAt,
  );
  FeedbackEntry copyWithCompanion(FeedbackEntriesCompanion data) {
    return FeedbackEntry(
      rowId: data.rowId.present ? data.rowId.value : this.rowId,
      payloadJson: data.payloadJson.present
          ? data.payloadJson.value
          : this.payloadJson,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FeedbackEntry(')
          ..write('rowId: $rowId, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(rowId, payloadJson, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FeedbackEntry &&
          other.rowId == this.rowId &&
          other.payloadJson == this.payloadJson &&
          other.createdAt == this.createdAt);
}

class FeedbackEntriesCompanion extends UpdateCompanion<FeedbackEntry> {
  final Value<int> rowId;
  final Value<String> payloadJson;
  final Value<DateTime> createdAt;
  const FeedbackEntriesCompanion({
    this.rowId = const Value.absent(),
    this.payloadJson = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  FeedbackEntriesCompanion.insert({
    this.rowId = const Value.absent(),
    required String payloadJson,
    required DateTime createdAt,
  }) : payloadJson = Value(payloadJson),
       createdAt = Value(createdAt);
  static Insertable<FeedbackEntry> custom({
    Expression<int>? rowId,
    Expression<String>? payloadJson,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (rowId != null) 'row_id': rowId,
      if (payloadJson != null) 'payload_json': payloadJson,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  FeedbackEntriesCompanion copyWith({
    Value<int>? rowId,
    Value<String>? payloadJson,
    Value<DateTime>? createdAt,
  }) {
    return FeedbackEntriesCompanion(
      rowId: rowId ?? this.rowId,
      payloadJson: payloadJson ?? this.payloadJson,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (rowId.present) {
      map['row_id'] = Variable<int>(rowId.value);
    }
    if (payloadJson.present) {
      map['payload_json'] = Variable<String>(payloadJson.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FeedbackEntriesCompanion(')
          ..write('rowId: $rowId, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $AccountsTable accounts = $AccountsTable(this);
  late final $AccountConfigsTable accountConfigs = $AccountConfigsTable(this);
  late final $FoldersTable folders = $FoldersTable(this);
  late final $MessagesTable messages = $MessagesTable(this);
  late final $MessageContentsTable messageContents = $MessageContentsTable(
    this,
  );
  late final $ThreadsTable threads = $ThreadsTable(this);
  late final $SyncCheckpointsTable syncCheckpoints = $SyncCheckpointsTable(
    this,
  );
  late final $TriageResultsTable triageResults = $TriageResultsTable(this);
  late final $ThreadAnalysesTable threadAnalyses = $ThreadAnalysesTable(this);
  late final $LocalDraftsTable localDrafts = $LocalDraftsTable(this);
  late final $FeedbackEntriesTable feedbackEntries = $FeedbackEntriesTable(
    this,
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    accounts,
    accountConfigs,
    folders,
    messages,
    messageContents,
    threads,
    syncCheckpoints,
    triageResults,
    threadAnalyses,
    localDrafts,
    feedbackEntries,
  ];
}

typedef $$AccountsTableCreateCompanionBuilder =
    AccountsCompanion Function({
      required String id,
      required String displayName,
      required String emailAddress,
      Value<String?> emailDisplayName,
      required DateTime createdAt,
      Value<int> rowid,
    });
typedef $$AccountsTableUpdateCompanionBuilder =
    AccountsCompanion Function({
      Value<String> id,
      Value<String> displayName,
      Value<String> emailAddress,
      Value<String?> emailDisplayName,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

class $$AccountsTableFilterComposer
    extends Composer<_$AppDatabase, $AccountsTable> {
  $$AccountsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get emailAddress => $composableBuilder(
    column: $table.emailAddress,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get emailDisplayName => $composableBuilder(
    column: $table.emailDisplayName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AccountsTableOrderingComposer
    extends Composer<_$AppDatabase, $AccountsTable> {
  $$AccountsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get emailAddress => $composableBuilder(
    column: $table.emailAddress,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get emailDisplayName => $composableBuilder(
    column: $table.emailDisplayName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AccountsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AccountsTable> {
  $$AccountsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get emailAddress => $composableBuilder(
    column: $table.emailAddress,
    builder: (column) => column,
  );

  GeneratedColumn<String> get emailDisplayName => $composableBuilder(
    column: $table.emailDisplayName,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$AccountsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AccountsTable,
          Account,
          $$AccountsTableFilterComposer,
          $$AccountsTableOrderingComposer,
          $$AccountsTableAnnotationComposer,
          $$AccountsTableCreateCompanionBuilder,
          $$AccountsTableUpdateCompanionBuilder,
          (Account, BaseReferences<_$AppDatabase, $AccountsTable, Account>),
          Account,
          PrefetchHooks Function()
        > {
  $$AccountsTableTableManager(_$AppDatabase db, $AccountsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AccountsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AccountsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AccountsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> displayName = const Value.absent(),
                Value<String> emailAddress = const Value.absent(),
                Value<String?> emailDisplayName = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AccountsCompanion(
                id: id,
                displayName: displayName,
                emailAddress: emailAddress,
                emailDisplayName: emailDisplayName,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String displayName,
                required String emailAddress,
                Value<String?> emailDisplayName = const Value.absent(),
                required DateTime createdAt,
                Value<int> rowid = const Value.absent(),
              }) => AccountsCompanion.insert(
                id: id,
                displayName: displayName,
                emailAddress: emailAddress,
                emailDisplayName: emailDisplayName,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AccountsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AccountsTable,
      Account,
      $$AccountsTableFilterComposer,
      $$AccountsTableOrderingComposer,
      $$AccountsTableAnnotationComposer,
      $$AccountsTableCreateCompanionBuilder,
      $$AccountsTableUpdateCompanionBuilder,
      (Account, BaseReferences<_$AppDatabase, $AccountsTable, Account>),
      Account,
      PrefetchHooks Function()
    >;
typedef $$AccountConfigsTableCreateCompanionBuilder =
    AccountConfigsCompanion Function({
      required String accountId,
      required String displayName,
      required String emailAddress,
      Value<String?> emailDisplayName,
      required String imapHost,
      required int imapPort,
      required String imapTlsMode,
      required String imapUsername,
      required String imapCredentialRef,
      required String smtpHost,
      required int smtpPort,
      required String smtpTlsMode,
      required String smtpUsername,
      required String smtpCredentialRef,
      Value<int> rowid,
    });
typedef $$AccountConfigsTableUpdateCompanionBuilder =
    AccountConfigsCompanion Function({
      Value<String> accountId,
      Value<String> displayName,
      Value<String> emailAddress,
      Value<String?> emailDisplayName,
      Value<String> imapHost,
      Value<int> imapPort,
      Value<String> imapTlsMode,
      Value<String> imapUsername,
      Value<String> imapCredentialRef,
      Value<String> smtpHost,
      Value<int> smtpPort,
      Value<String> smtpTlsMode,
      Value<String> smtpUsername,
      Value<String> smtpCredentialRef,
      Value<int> rowid,
    });

class $$AccountConfigsTableFilterComposer
    extends Composer<_$AppDatabase, $AccountConfigsTable> {
  $$AccountConfigsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get accountId => $composableBuilder(
    column: $table.accountId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get emailAddress => $composableBuilder(
    column: $table.emailAddress,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get emailDisplayName => $composableBuilder(
    column: $table.emailDisplayName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get imapHost => $composableBuilder(
    column: $table.imapHost,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get imapPort => $composableBuilder(
    column: $table.imapPort,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get imapTlsMode => $composableBuilder(
    column: $table.imapTlsMode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get imapUsername => $composableBuilder(
    column: $table.imapUsername,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get imapCredentialRef => $composableBuilder(
    column: $table.imapCredentialRef,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get smtpHost => $composableBuilder(
    column: $table.smtpHost,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get smtpPort => $composableBuilder(
    column: $table.smtpPort,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get smtpTlsMode => $composableBuilder(
    column: $table.smtpTlsMode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get smtpUsername => $composableBuilder(
    column: $table.smtpUsername,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get smtpCredentialRef => $composableBuilder(
    column: $table.smtpCredentialRef,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AccountConfigsTableOrderingComposer
    extends Composer<_$AppDatabase, $AccountConfigsTable> {
  $$AccountConfigsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get accountId => $composableBuilder(
    column: $table.accountId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get emailAddress => $composableBuilder(
    column: $table.emailAddress,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get emailDisplayName => $composableBuilder(
    column: $table.emailDisplayName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get imapHost => $composableBuilder(
    column: $table.imapHost,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get imapPort => $composableBuilder(
    column: $table.imapPort,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get imapTlsMode => $composableBuilder(
    column: $table.imapTlsMode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get imapUsername => $composableBuilder(
    column: $table.imapUsername,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get imapCredentialRef => $composableBuilder(
    column: $table.imapCredentialRef,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get smtpHost => $composableBuilder(
    column: $table.smtpHost,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get smtpPort => $composableBuilder(
    column: $table.smtpPort,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get smtpTlsMode => $composableBuilder(
    column: $table.smtpTlsMode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get smtpUsername => $composableBuilder(
    column: $table.smtpUsername,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get smtpCredentialRef => $composableBuilder(
    column: $table.smtpCredentialRef,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AccountConfigsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AccountConfigsTable> {
  $$AccountConfigsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get accountId =>
      $composableBuilder(column: $table.accountId, builder: (column) => column);

  GeneratedColumn<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get emailAddress => $composableBuilder(
    column: $table.emailAddress,
    builder: (column) => column,
  );

  GeneratedColumn<String> get emailDisplayName => $composableBuilder(
    column: $table.emailDisplayName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get imapHost =>
      $composableBuilder(column: $table.imapHost, builder: (column) => column);

  GeneratedColumn<int> get imapPort =>
      $composableBuilder(column: $table.imapPort, builder: (column) => column);

  GeneratedColumn<String> get imapTlsMode => $composableBuilder(
    column: $table.imapTlsMode,
    builder: (column) => column,
  );

  GeneratedColumn<String> get imapUsername => $composableBuilder(
    column: $table.imapUsername,
    builder: (column) => column,
  );

  GeneratedColumn<String> get imapCredentialRef => $composableBuilder(
    column: $table.imapCredentialRef,
    builder: (column) => column,
  );

  GeneratedColumn<String> get smtpHost =>
      $composableBuilder(column: $table.smtpHost, builder: (column) => column);

  GeneratedColumn<int> get smtpPort =>
      $composableBuilder(column: $table.smtpPort, builder: (column) => column);

  GeneratedColumn<String> get smtpTlsMode => $composableBuilder(
    column: $table.smtpTlsMode,
    builder: (column) => column,
  );

  GeneratedColumn<String> get smtpUsername => $composableBuilder(
    column: $table.smtpUsername,
    builder: (column) => column,
  );

  GeneratedColumn<String> get smtpCredentialRef => $composableBuilder(
    column: $table.smtpCredentialRef,
    builder: (column) => column,
  );
}

class $$AccountConfigsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AccountConfigsTable,
          AccountConfig,
          $$AccountConfigsTableFilterComposer,
          $$AccountConfigsTableOrderingComposer,
          $$AccountConfigsTableAnnotationComposer,
          $$AccountConfigsTableCreateCompanionBuilder,
          $$AccountConfigsTableUpdateCompanionBuilder,
          (
            AccountConfig,
            BaseReferences<_$AppDatabase, $AccountConfigsTable, AccountConfig>,
          ),
          AccountConfig,
          PrefetchHooks Function()
        > {
  $$AccountConfigsTableTableManager(
    _$AppDatabase db,
    $AccountConfigsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AccountConfigsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AccountConfigsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AccountConfigsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> accountId = const Value.absent(),
                Value<String> displayName = const Value.absent(),
                Value<String> emailAddress = const Value.absent(),
                Value<String?> emailDisplayName = const Value.absent(),
                Value<String> imapHost = const Value.absent(),
                Value<int> imapPort = const Value.absent(),
                Value<String> imapTlsMode = const Value.absent(),
                Value<String> imapUsername = const Value.absent(),
                Value<String> imapCredentialRef = const Value.absent(),
                Value<String> smtpHost = const Value.absent(),
                Value<int> smtpPort = const Value.absent(),
                Value<String> smtpTlsMode = const Value.absent(),
                Value<String> smtpUsername = const Value.absent(),
                Value<String> smtpCredentialRef = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AccountConfigsCompanion(
                accountId: accountId,
                displayName: displayName,
                emailAddress: emailAddress,
                emailDisplayName: emailDisplayName,
                imapHost: imapHost,
                imapPort: imapPort,
                imapTlsMode: imapTlsMode,
                imapUsername: imapUsername,
                imapCredentialRef: imapCredentialRef,
                smtpHost: smtpHost,
                smtpPort: smtpPort,
                smtpTlsMode: smtpTlsMode,
                smtpUsername: smtpUsername,
                smtpCredentialRef: smtpCredentialRef,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String accountId,
                required String displayName,
                required String emailAddress,
                Value<String?> emailDisplayName = const Value.absent(),
                required String imapHost,
                required int imapPort,
                required String imapTlsMode,
                required String imapUsername,
                required String imapCredentialRef,
                required String smtpHost,
                required int smtpPort,
                required String smtpTlsMode,
                required String smtpUsername,
                required String smtpCredentialRef,
                Value<int> rowid = const Value.absent(),
              }) => AccountConfigsCompanion.insert(
                accountId: accountId,
                displayName: displayName,
                emailAddress: emailAddress,
                emailDisplayName: emailDisplayName,
                imapHost: imapHost,
                imapPort: imapPort,
                imapTlsMode: imapTlsMode,
                imapUsername: imapUsername,
                imapCredentialRef: imapCredentialRef,
                smtpHost: smtpHost,
                smtpPort: smtpPort,
                smtpTlsMode: smtpTlsMode,
                smtpUsername: smtpUsername,
                smtpCredentialRef: smtpCredentialRef,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AccountConfigsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AccountConfigsTable,
      AccountConfig,
      $$AccountConfigsTableFilterComposer,
      $$AccountConfigsTableOrderingComposer,
      $$AccountConfigsTableAnnotationComposer,
      $$AccountConfigsTableCreateCompanionBuilder,
      $$AccountConfigsTableUpdateCompanionBuilder,
      (
        AccountConfig,
        BaseReferences<_$AppDatabase, $AccountConfigsTable, AccountConfig>,
      ),
      AccountConfig,
      PrefetchHooks Function()
    >;
typedef $$FoldersTableCreateCompanionBuilder =
    FoldersCompanion Function({
      required String id,
      required String accountId,
      required String displayName,
      required String path,
      required String role,
      required bool selectable,
      Value<int> rowid,
    });
typedef $$FoldersTableUpdateCompanionBuilder =
    FoldersCompanion Function({
      Value<String> id,
      Value<String> accountId,
      Value<String> displayName,
      Value<String> path,
      Value<String> role,
      Value<bool> selectable,
      Value<int> rowid,
    });

class $$FoldersTableFilterComposer
    extends Composer<_$AppDatabase, $FoldersTable> {
  $$FoldersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get accountId => $composableBuilder(
    column: $table.accountId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get path => $composableBuilder(
    column: $table.path,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get role => $composableBuilder(
    column: $table.role,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get selectable => $composableBuilder(
    column: $table.selectable,
    builder: (column) => ColumnFilters(column),
  );
}

class $$FoldersTableOrderingComposer
    extends Composer<_$AppDatabase, $FoldersTable> {
  $$FoldersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get accountId => $composableBuilder(
    column: $table.accountId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get path => $composableBuilder(
    column: $table.path,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get role => $composableBuilder(
    column: $table.role,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get selectable => $composableBuilder(
    column: $table.selectable,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$FoldersTableAnnotationComposer
    extends Composer<_$AppDatabase, $FoldersTable> {
  $$FoldersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get accountId =>
      $composableBuilder(column: $table.accountId, builder: (column) => column);

  GeneratedColumn<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get path =>
      $composableBuilder(column: $table.path, builder: (column) => column);

  GeneratedColumn<String> get role =>
      $composableBuilder(column: $table.role, builder: (column) => column);

  GeneratedColumn<bool> get selectable => $composableBuilder(
    column: $table.selectable,
    builder: (column) => column,
  );
}

class $$FoldersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $FoldersTable,
          Folder,
          $$FoldersTableFilterComposer,
          $$FoldersTableOrderingComposer,
          $$FoldersTableAnnotationComposer,
          $$FoldersTableCreateCompanionBuilder,
          $$FoldersTableUpdateCompanionBuilder,
          (Folder, BaseReferences<_$AppDatabase, $FoldersTable, Folder>),
          Folder,
          PrefetchHooks Function()
        > {
  $$FoldersTableTableManager(_$AppDatabase db, $FoldersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FoldersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FoldersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FoldersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> accountId = const Value.absent(),
                Value<String> displayName = const Value.absent(),
                Value<String> path = const Value.absent(),
                Value<String> role = const Value.absent(),
                Value<bool> selectable = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FoldersCompanion(
                id: id,
                accountId: accountId,
                displayName: displayName,
                path: path,
                role: role,
                selectable: selectable,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String accountId,
                required String displayName,
                required String path,
                required String role,
                required bool selectable,
                Value<int> rowid = const Value.absent(),
              }) => FoldersCompanion.insert(
                id: id,
                accountId: accountId,
                displayName: displayName,
                path: path,
                role: role,
                selectable: selectable,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$FoldersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $FoldersTable,
      Folder,
      $$FoldersTableFilterComposer,
      $$FoldersTableOrderingComposer,
      $$FoldersTableAnnotationComposer,
      $$FoldersTableCreateCompanionBuilder,
      $$FoldersTableUpdateCompanionBuilder,
      (Folder, BaseReferences<_$AppDatabase, $FoldersTable, Folder>),
      Folder,
      PrefetchHooks Function()
    >;
typedef $$MessagesTableCreateCompanionBuilder =
    MessagesCompanion Function({
      required String id,
      required String accountId,
      required String folderId,
      required int uid,
      required int uidValidity,
      Value<String?> threadId,
      Value<String?> internetMessageId,
      Value<String?> inReplyTo,
      required String subject,
      required String fromAddress,
      Value<String?> fromDisplayName,
      required String toRecipientsJson,
      required String ccJson,
      required String replyToJson,
      required String referencesJson,
      required String flagsJson,
      required DateTime sentAt,
      required DateTime receivedAt,
      required bool hasAttachments,
      Value<int> rowid,
    });
typedef $$MessagesTableUpdateCompanionBuilder =
    MessagesCompanion Function({
      Value<String> id,
      Value<String> accountId,
      Value<String> folderId,
      Value<int> uid,
      Value<int> uidValidity,
      Value<String?> threadId,
      Value<String?> internetMessageId,
      Value<String?> inReplyTo,
      Value<String> subject,
      Value<String> fromAddress,
      Value<String?> fromDisplayName,
      Value<String> toRecipientsJson,
      Value<String> ccJson,
      Value<String> replyToJson,
      Value<String> referencesJson,
      Value<String> flagsJson,
      Value<DateTime> sentAt,
      Value<DateTime> receivedAt,
      Value<bool> hasAttachments,
      Value<int> rowid,
    });

class $$MessagesTableFilterComposer
    extends Composer<_$AppDatabase, $MessagesTable> {
  $$MessagesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get accountId => $composableBuilder(
    column: $table.accountId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get folderId => $composableBuilder(
    column: $table.folderId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get uid => $composableBuilder(
    column: $table.uid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get uidValidity => $composableBuilder(
    column: $table.uidValidity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get threadId => $composableBuilder(
    column: $table.threadId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get internetMessageId => $composableBuilder(
    column: $table.internetMessageId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get inReplyTo => $composableBuilder(
    column: $table.inReplyTo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get subject => $composableBuilder(
    column: $table.subject,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fromAddress => $composableBuilder(
    column: $table.fromAddress,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fromDisplayName => $composableBuilder(
    column: $table.fromDisplayName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get toRecipientsJson => $composableBuilder(
    column: $table.toRecipientsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ccJson => $composableBuilder(
    column: $table.ccJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get replyToJson => $composableBuilder(
    column: $table.replyToJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get referencesJson => $composableBuilder(
    column: $table.referencesJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get flagsJson => $composableBuilder(
    column: $table.flagsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get sentAt => $composableBuilder(
    column: $table.sentAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get receivedAt => $composableBuilder(
    column: $table.receivedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get hasAttachments => $composableBuilder(
    column: $table.hasAttachments,
    builder: (column) => ColumnFilters(column),
  );
}

class $$MessagesTableOrderingComposer
    extends Composer<_$AppDatabase, $MessagesTable> {
  $$MessagesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get accountId => $composableBuilder(
    column: $table.accountId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get folderId => $composableBuilder(
    column: $table.folderId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get uid => $composableBuilder(
    column: $table.uid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get uidValidity => $composableBuilder(
    column: $table.uidValidity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get threadId => $composableBuilder(
    column: $table.threadId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get internetMessageId => $composableBuilder(
    column: $table.internetMessageId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get inReplyTo => $composableBuilder(
    column: $table.inReplyTo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get subject => $composableBuilder(
    column: $table.subject,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fromAddress => $composableBuilder(
    column: $table.fromAddress,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fromDisplayName => $composableBuilder(
    column: $table.fromDisplayName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get toRecipientsJson => $composableBuilder(
    column: $table.toRecipientsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ccJson => $composableBuilder(
    column: $table.ccJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get replyToJson => $composableBuilder(
    column: $table.replyToJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get referencesJson => $composableBuilder(
    column: $table.referencesJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get flagsJson => $composableBuilder(
    column: $table.flagsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get sentAt => $composableBuilder(
    column: $table.sentAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get receivedAt => $composableBuilder(
    column: $table.receivedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get hasAttachments => $composableBuilder(
    column: $table.hasAttachments,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$MessagesTableAnnotationComposer
    extends Composer<_$AppDatabase, $MessagesTable> {
  $$MessagesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get accountId =>
      $composableBuilder(column: $table.accountId, builder: (column) => column);

  GeneratedColumn<String> get folderId =>
      $composableBuilder(column: $table.folderId, builder: (column) => column);

  GeneratedColumn<int> get uid =>
      $composableBuilder(column: $table.uid, builder: (column) => column);

  GeneratedColumn<int> get uidValidity => $composableBuilder(
    column: $table.uidValidity,
    builder: (column) => column,
  );

  GeneratedColumn<String> get threadId =>
      $composableBuilder(column: $table.threadId, builder: (column) => column);

  GeneratedColumn<String> get internetMessageId => $composableBuilder(
    column: $table.internetMessageId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get inReplyTo =>
      $composableBuilder(column: $table.inReplyTo, builder: (column) => column);

  GeneratedColumn<String> get subject =>
      $composableBuilder(column: $table.subject, builder: (column) => column);

  GeneratedColumn<String> get fromAddress => $composableBuilder(
    column: $table.fromAddress,
    builder: (column) => column,
  );

  GeneratedColumn<String> get fromDisplayName => $composableBuilder(
    column: $table.fromDisplayName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get toRecipientsJson => $composableBuilder(
    column: $table.toRecipientsJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get ccJson =>
      $composableBuilder(column: $table.ccJson, builder: (column) => column);

  GeneratedColumn<String> get replyToJson => $composableBuilder(
    column: $table.replyToJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get referencesJson => $composableBuilder(
    column: $table.referencesJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get flagsJson =>
      $composableBuilder(column: $table.flagsJson, builder: (column) => column);

  GeneratedColumn<DateTime> get sentAt =>
      $composableBuilder(column: $table.sentAt, builder: (column) => column);

  GeneratedColumn<DateTime> get receivedAt => $composableBuilder(
    column: $table.receivedAt,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get hasAttachments => $composableBuilder(
    column: $table.hasAttachments,
    builder: (column) => column,
  );
}

class $$MessagesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MessagesTable,
          Message,
          $$MessagesTableFilterComposer,
          $$MessagesTableOrderingComposer,
          $$MessagesTableAnnotationComposer,
          $$MessagesTableCreateCompanionBuilder,
          $$MessagesTableUpdateCompanionBuilder,
          (Message, BaseReferences<_$AppDatabase, $MessagesTable, Message>),
          Message,
          PrefetchHooks Function()
        > {
  $$MessagesTableTableManager(_$AppDatabase db, $MessagesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MessagesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MessagesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MessagesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> accountId = const Value.absent(),
                Value<String> folderId = const Value.absent(),
                Value<int> uid = const Value.absent(),
                Value<int> uidValidity = const Value.absent(),
                Value<String?> threadId = const Value.absent(),
                Value<String?> internetMessageId = const Value.absent(),
                Value<String?> inReplyTo = const Value.absent(),
                Value<String> subject = const Value.absent(),
                Value<String> fromAddress = const Value.absent(),
                Value<String?> fromDisplayName = const Value.absent(),
                Value<String> toRecipientsJson = const Value.absent(),
                Value<String> ccJson = const Value.absent(),
                Value<String> replyToJson = const Value.absent(),
                Value<String> referencesJson = const Value.absent(),
                Value<String> flagsJson = const Value.absent(),
                Value<DateTime> sentAt = const Value.absent(),
                Value<DateTime> receivedAt = const Value.absent(),
                Value<bool> hasAttachments = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MessagesCompanion(
                id: id,
                accountId: accountId,
                folderId: folderId,
                uid: uid,
                uidValidity: uidValidity,
                threadId: threadId,
                internetMessageId: internetMessageId,
                inReplyTo: inReplyTo,
                subject: subject,
                fromAddress: fromAddress,
                fromDisplayName: fromDisplayName,
                toRecipientsJson: toRecipientsJson,
                ccJson: ccJson,
                replyToJson: replyToJson,
                referencesJson: referencesJson,
                flagsJson: flagsJson,
                sentAt: sentAt,
                receivedAt: receivedAt,
                hasAttachments: hasAttachments,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String accountId,
                required String folderId,
                required int uid,
                required int uidValidity,
                Value<String?> threadId = const Value.absent(),
                Value<String?> internetMessageId = const Value.absent(),
                Value<String?> inReplyTo = const Value.absent(),
                required String subject,
                required String fromAddress,
                Value<String?> fromDisplayName = const Value.absent(),
                required String toRecipientsJson,
                required String ccJson,
                required String replyToJson,
                required String referencesJson,
                required String flagsJson,
                required DateTime sentAt,
                required DateTime receivedAt,
                required bool hasAttachments,
                Value<int> rowid = const Value.absent(),
              }) => MessagesCompanion.insert(
                id: id,
                accountId: accountId,
                folderId: folderId,
                uid: uid,
                uidValidity: uidValidity,
                threadId: threadId,
                internetMessageId: internetMessageId,
                inReplyTo: inReplyTo,
                subject: subject,
                fromAddress: fromAddress,
                fromDisplayName: fromDisplayName,
                toRecipientsJson: toRecipientsJson,
                ccJson: ccJson,
                replyToJson: replyToJson,
                referencesJson: referencesJson,
                flagsJson: flagsJson,
                sentAt: sentAt,
                receivedAt: receivedAt,
                hasAttachments: hasAttachments,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$MessagesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MessagesTable,
      Message,
      $$MessagesTableFilterComposer,
      $$MessagesTableOrderingComposer,
      $$MessagesTableAnnotationComposer,
      $$MessagesTableCreateCompanionBuilder,
      $$MessagesTableUpdateCompanionBuilder,
      (Message, BaseReferences<_$AppDatabase, $MessagesTable, Message>),
      Message,
      PrefetchHooks Function()
    >;
typedef $$MessageContentsTableCreateCompanionBuilder =
    MessageContentsCompanion Function({
      required String messageId,
      required String normalizedPlainText,
      required String sanitizedDisplayText,
      required String attachmentsJson,
      Value<int> rowid,
    });
typedef $$MessageContentsTableUpdateCompanionBuilder =
    MessageContentsCompanion Function({
      Value<String> messageId,
      Value<String> normalizedPlainText,
      Value<String> sanitizedDisplayText,
      Value<String> attachmentsJson,
      Value<int> rowid,
    });

class $$MessageContentsTableFilterComposer
    extends Composer<_$AppDatabase, $MessageContentsTable> {
  $$MessageContentsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get messageId => $composableBuilder(
    column: $table.messageId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get normalizedPlainText => $composableBuilder(
    column: $table.normalizedPlainText,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sanitizedDisplayText => $composableBuilder(
    column: $table.sanitizedDisplayText,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get attachmentsJson => $composableBuilder(
    column: $table.attachmentsJson,
    builder: (column) => ColumnFilters(column),
  );
}

class $$MessageContentsTableOrderingComposer
    extends Composer<_$AppDatabase, $MessageContentsTable> {
  $$MessageContentsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get messageId => $composableBuilder(
    column: $table.messageId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get normalizedPlainText => $composableBuilder(
    column: $table.normalizedPlainText,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sanitizedDisplayText => $composableBuilder(
    column: $table.sanitizedDisplayText,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get attachmentsJson => $composableBuilder(
    column: $table.attachmentsJson,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$MessageContentsTableAnnotationComposer
    extends Composer<_$AppDatabase, $MessageContentsTable> {
  $$MessageContentsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get messageId =>
      $composableBuilder(column: $table.messageId, builder: (column) => column);

  GeneratedColumn<String> get normalizedPlainText => $composableBuilder(
    column: $table.normalizedPlainText,
    builder: (column) => column,
  );

  GeneratedColumn<String> get sanitizedDisplayText => $composableBuilder(
    column: $table.sanitizedDisplayText,
    builder: (column) => column,
  );

  GeneratedColumn<String> get attachmentsJson => $composableBuilder(
    column: $table.attachmentsJson,
    builder: (column) => column,
  );
}

class $$MessageContentsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MessageContentsTable,
          MessageContent,
          $$MessageContentsTableFilterComposer,
          $$MessageContentsTableOrderingComposer,
          $$MessageContentsTableAnnotationComposer,
          $$MessageContentsTableCreateCompanionBuilder,
          $$MessageContentsTableUpdateCompanionBuilder,
          (
            MessageContent,
            BaseReferences<
              _$AppDatabase,
              $MessageContentsTable,
              MessageContent
            >,
          ),
          MessageContent,
          PrefetchHooks Function()
        > {
  $$MessageContentsTableTableManager(
    _$AppDatabase db,
    $MessageContentsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MessageContentsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MessageContentsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MessageContentsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> messageId = const Value.absent(),
                Value<String> normalizedPlainText = const Value.absent(),
                Value<String> sanitizedDisplayText = const Value.absent(),
                Value<String> attachmentsJson = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MessageContentsCompanion(
                messageId: messageId,
                normalizedPlainText: normalizedPlainText,
                sanitizedDisplayText: sanitizedDisplayText,
                attachmentsJson: attachmentsJson,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String messageId,
                required String normalizedPlainText,
                required String sanitizedDisplayText,
                required String attachmentsJson,
                Value<int> rowid = const Value.absent(),
              }) => MessageContentsCompanion.insert(
                messageId: messageId,
                normalizedPlainText: normalizedPlainText,
                sanitizedDisplayText: sanitizedDisplayText,
                attachmentsJson: attachmentsJson,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$MessageContentsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MessageContentsTable,
      MessageContent,
      $$MessageContentsTableFilterComposer,
      $$MessageContentsTableOrderingComposer,
      $$MessageContentsTableAnnotationComposer,
      $$MessageContentsTableCreateCompanionBuilder,
      $$MessageContentsTableUpdateCompanionBuilder,
      (
        MessageContent,
        BaseReferences<_$AppDatabase, $MessageContentsTable, MessageContent>,
      ),
      MessageContent,
      PrefetchHooks Function()
    >;
typedef $$ThreadsTableCreateCompanionBuilder =
    ThreadsCompanion Function({
      required String id,
      required String accountId,
      Value<String?> normalizedSubject,
      Value<bool> isUncertain,
      Value<int> messageCount,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$ThreadsTableUpdateCompanionBuilder =
    ThreadsCompanion Function({
      Value<String> id,
      Value<String> accountId,
      Value<String?> normalizedSubject,
      Value<bool> isUncertain,
      Value<int> messageCount,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$ThreadsTableFilterComposer
    extends Composer<_$AppDatabase, $ThreadsTable> {
  $$ThreadsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get accountId => $composableBuilder(
    column: $table.accountId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get normalizedSubject => $composableBuilder(
    column: $table.normalizedSubject,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isUncertain => $composableBuilder(
    column: $table.isUncertain,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get messageCount => $composableBuilder(
    column: $table.messageCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ThreadsTableOrderingComposer
    extends Composer<_$AppDatabase, $ThreadsTable> {
  $$ThreadsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get accountId => $composableBuilder(
    column: $table.accountId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get normalizedSubject => $composableBuilder(
    column: $table.normalizedSubject,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isUncertain => $composableBuilder(
    column: $table.isUncertain,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get messageCount => $composableBuilder(
    column: $table.messageCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ThreadsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ThreadsTable> {
  $$ThreadsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get accountId =>
      $composableBuilder(column: $table.accountId, builder: (column) => column);

  GeneratedColumn<String> get normalizedSubject => $composableBuilder(
    column: $table.normalizedSubject,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isUncertain => $composableBuilder(
    column: $table.isUncertain,
    builder: (column) => column,
  );

  GeneratedColumn<int> get messageCount => $composableBuilder(
    column: $table.messageCount,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$ThreadsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ThreadsTable,
          Thread,
          $$ThreadsTableFilterComposer,
          $$ThreadsTableOrderingComposer,
          $$ThreadsTableAnnotationComposer,
          $$ThreadsTableCreateCompanionBuilder,
          $$ThreadsTableUpdateCompanionBuilder,
          (Thread, BaseReferences<_$AppDatabase, $ThreadsTable, Thread>),
          Thread,
          PrefetchHooks Function()
        > {
  $$ThreadsTableTableManager(_$AppDatabase db, $ThreadsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ThreadsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ThreadsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ThreadsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> accountId = const Value.absent(),
                Value<String?> normalizedSubject = const Value.absent(),
                Value<bool> isUncertain = const Value.absent(),
                Value<int> messageCount = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ThreadsCompanion(
                id: id,
                accountId: accountId,
                normalizedSubject: normalizedSubject,
                isUncertain: isUncertain,
                messageCount: messageCount,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String accountId,
                Value<String?> normalizedSubject = const Value.absent(),
                Value<bool> isUncertain = const Value.absent(),
                Value<int> messageCount = const Value.absent(),
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => ThreadsCompanion.insert(
                id: id,
                accountId: accountId,
                normalizedSubject: normalizedSubject,
                isUncertain: isUncertain,
                messageCount: messageCount,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ThreadsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ThreadsTable,
      Thread,
      $$ThreadsTableFilterComposer,
      $$ThreadsTableOrderingComposer,
      $$ThreadsTableAnnotationComposer,
      $$ThreadsTableCreateCompanionBuilder,
      $$ThreadsTableUpdateCompanionBuilder,
      (Thread, BaseReferences<_$AppDatabase, $ThreadsTable, Thread>),
      Thread,
      PrefetchHooks Function()
    >;
typedef $$SyncCheckpointsTableCreateCompanionBuilder =
    SyncCheckpointsCompanion Function({
      required String folderId,
      required String accountId,
      required String opaqueCursor,
      Value<int> rowid,
    });
typedef $$SyncCheckpointsTableUpdateCompanionBuilder =
    SyncCheckpointsCompanion Function({
      Value<String> folderId,
      Value<String> accountId,
      Value<String> opaqueCursor,
      Value<int> rowid,
    });

class $$SyncCheckpointsTableFilterComposer
    extends Composer<_$AppDatabase, $SyncCheckpointsTable> {
  $$SyncCheckpointsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get folderId => $composableBuilder(
    column: $table.folderId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get accountId => $composableBuilder(
    column: $table.accountId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get opaqueCursor => $composableBuilder(
    column: $table.opaqueCursor,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SyncCheckpointsTableOrderingComposer
    extends Composer<_$AppDatabase, $SyncCheckpointsTable> {
  $$SyncCheckpointsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get folderId => $composableBuilder(
    column: $table.folderId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get accountId => $composableBuilder(
    column: $table.accountId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get opaqueCursor => $composableBuilder(
    column: $table.opaqueCursor,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SyncCheckpointsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SyncCheckpointsTable> {
  $$SyncCheckpointsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get folderId =>
      $composableBuilder(column: $table.folderId, builder: (column) => column);

  GeneratedColumn<String> get accountId =>
      $composableBuilder(column: $table.accountId, builder: (column) => column);

  GeneratedColumn<String> get opaqueCursor => $composableBuilder(
    column: $table.opaqueCursor,
    builder: (column) => column,
  );
}

class $$SyncCheckpointsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SyncCheckpointsTable,
          SyncCheckpoint,
          $$SyncCheckpointsTableFilterComposer,
          $$SyncCheckpointsTableOrderingComposer,
          $$SyncCheckpointsTableAnnotationComposer,
          $$SyncCheckpointsTableCreateCompanionBuilder,
          $$SyncCheckpointsTableUpdateCompanionBuilder,
          (
            SyncCheckpoint,
            BaseReferences<
              _$AppDatabase,
              $SyncCheckpointsTable,
              SyncCheckpoint
            >,
          ),
          SyncCheckpoint,
          PrefetchHooks Function()
        > {
  $$SyncCheckpointsTableTableManager(
    _$AppDatabase db,
    $SyncCheckpointsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SyncCheckpointsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SyncCheckpointsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SyncCheckpointsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> folderId = const Value.absent(),
                Value<String> accountId = const Value.absent(),
                Value<String> opaqueCursor = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SyncCheckpointsCompanion(
                folderId: folderId,
                accountId: accountId,
                opaqueCursor: opaqueCursor,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String folderId,
                required String accountId,
                required String opaqueCursor,
                Value<int> rowid = const Value.absent(),
              }) => SyncCheckpointsCompanion.insert(
                folderId: folderId,
                accountId: accountId,
                opaqueCursor: opaqueCursor,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SyncCheckpointsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SyncCheckpointsTable,
      SyncCheckpoint,
      $$SyncCheckpointsTableFilterComposer,
      $$SyncCheckpointsTableOrderingComposer,
      $$SyncCheckpointsTableAnnotationComposer,
      $$SyncCheckpointsTableCreateCompanionBuilder,
      $$SyncCheckpointsTableUpdateCompanionBuilder,
      (
        SyncCheckpoint,
        BaseReferences<_$AppDatabase, $SyncCheckpointsTable, SyncCheckpoint>,
      ),
      SyncCheckpoint,
      PrefetchHooks Function()
    >;
typedef $$TriageResultsTableCreateCompanionBuilder =
    TriageResultsCompanion Function({
      required String accountId,
      required String payloadJson,
      required DateTime createdAt,
      Value<int> rowid,
    });
typedef $$TriageResultsTableUpdateCompanionBuilder =
    TriageResultsCompanion Function({
      Value<String> accountId,
      Value<String> payloadJson,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

class $$TriageResultsTableFilterComposer
    extends Composer<_$AppDatabase, $TriageResultsTable> {
  $$TriageResultsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get accountId => $composableBuilder(
    column: $table.accountId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$TriageResultsTableOrderingComposer
    extends Composer<_$AppDatabase, $TriageResultsTable> {
  $$TriageResultsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get accountId => $composableBuilder(
    column: $table.accountId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TriageResultsTableAnnotationComposer
    extends Composer<_$AppDatabase, $TriageResultsTable> {
  $$TriageResultsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get accountId =>
      $composableBuilder(column: $table.accountId, builder: (column) => column);

  GeneratedColumn<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$TriageResultsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TriageResultsTable,
          TriageResultRow,
          $$TriageResultsTableFilterComposer,
          $$TriageResultsTableOrderingComposer,
          $$TriageResultsTableAnnotationComposer,
          $$TriageResultsTableCreateCompanionBuilder,
          $$TriageResultsTableUpdateCompanionBuilder,
          (
            TriageResultRow,
            BaseReferences<_$AppDatabase, $TriageResultsTable, TriageResultRow>,
          ),
          TriageResultRow,
          PrefetchHooks Function()
        > {
  $$TriageResultsTableTableManager(_$AppDatabase db, $TriageResultsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TriageResultsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TriageResultsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TriageResultsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> accountId = const Value.absent(),
                Value<String> payloadJson = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TriageResultsCompanion(
                accountId: accountId,
                payloadJson: payloadJson,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String accountId,
                required String payloadJson,
                required DateTime createdAt,
                Value<int> rowid = const Value.absent(),
              }) => TriageResultsCompanion.insert(
                accountId: accountId,
                payloadJson: payloadJson,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$TriageResultsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TriageResultsTable,
      TriageResultRow,
      $$TriageResultsTableFilterComposer,
      $$TriageResultsTableOrderingComposer,
      $$TriageResultsTableAnnotationComposer,
      $$TriageResultsTableCreateCompanionBuilder,
      $$TriageResultsTableUpdateCompanionBuilder,
      (
        TriageResultRow,
        BaseReferences<_$AppDatabase, $TriageResultsTable, TriageResultRow>,
      ),
      TriageResultRow,
      PrefetchHooks Function()
    >;
typedef $$ThreadAnalysesTableCreateCompanionBuilder =
    ThreadAnalysesCompanion Function({
      required String threadId,
      required String payloadJson,
      required DateTime createdAt,
      Value<int> rowid,
    });
typedef $$ThreadAnalysesTableUpdateCompanionBuilder =
    ThreadAnalysesCompanion Function({
      Value<String> threadId,
      Value<String> payloadJson,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

class $$ThreadAnalysesTableFilterComposer
    extends Composer<_$AppDatabase, $ThreadAnalysesTable> {
  $$ThreadAnalysesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get threadId => $composableBuilder(
    column: $table.threadId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ThreadAnalysesTableOrderingComposer
    extends Composer<_$AppDatabase, $ThreadAnalysesTable> {
  $$ThreadAnalysesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get threadId => $composableBuilder(
    column: $table.threadId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ThreadAnalysesTableAnnotationComposer
    extends Composer<_$AppDatabase, $ThreadAnalysesTable> {
  $$ThreadAnalysesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get threadId =>
      $composableBuilder(column: $table.threadId, builder: (column) => column);

  GeneratedColumn<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$ThreadAnalysesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ThreadAnalysesTable,
          ThreadAnalyse,
          $$ThreadAnalysesTableFilterComposer,
          $$ThreadAnalysesTableOrderingComposer,
          $$ThreadAnalysesTableAnnotationComposer,
          $$ThreadAnalysesTableCreateCompanionBuilder,
          $$ThreadAnalysesTableUpdateCompanionBuilder,
          (
            ThreadAnalyse,
            BaseReferences<_$AppDatabase, $ThreadAnalysesTable, ThreadAnalyse>,
          ),
          ThreadAnalyse,
          PrefetchHooks Function()
        > {
  $$ThreadAnalysesTableTableManager(
    _$AppDatabase db,
    $ThreadAnalysesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ThreadAnalysesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ThreadAnalysesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ThreadAnalysesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> threadId = const Value.absent(),
                Value<String> payloadJson = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ThreadAnalysesCompanion(
                threadId: threadId,
                payloadJson: payloadJson,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String threadId,
                required String payloadJson,
                required DateTime createdAt,
                Value<int> rowid = const Value.absent(),
              }) => ThreadAnalysesCompanion.insert(
                threadId: threadId,
                payloadJson: payloadJson,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ThreadAnalysesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ThreadAnalysesTable,
      ThreadAnalyse,
      $$ThreadAnalysesTableFilterComposer,
      $$ThreadAnalysesTableOrderingComposer,
      $$ThreadAnalysesTableAnnotationComposer,
      $$ThreadAnalysesTableCreateCompanionBuilder,
      $$ThreadAnalysesTableUpdateCompanionBuilder,
      (
        ThreadAnalyse,
        BaseReferences<_$AppDatabase, $ThreadAnalysesTable, ThreadAnalyse>,
      ),
      ThreadAnalyse,
      PrefetchHooks Function()
    >;
typedef $$LocalDraftsTableCreateCompanionBuilder =
    LocalDraftsCompanion Function({
      required String id,
      required String threadId,
      required String payloadJson,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$LocalDraftsTableUpdateCompanionBuilder =
    LocalDraftsCompanion Function({
      Value<String> id,
      Value<String> threadId,
      Value<String> payloadJson,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$LocalDraftsTableFilterComposer
    extends Composer<_$AppDatabase, $LocalDraftsTable> {
  $$LocalDraftsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get threadId => $composableBuilder(
    column: $table.threadId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LocalDraftsTableOrderingComposer
    extends Composer<_$AppDatabase, $LocalDraftsTable> {
  $$LocalDraftsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get threadId => $composableBuilder(
    column: $table.threadId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LocalDraftsTableAnnotationComposer
    extends Composer<_$AppDatabase, $LocalDraftsTable> {
  $$LocalDraftsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get threadId =>
      $composableBuilder(column: $table.threadId, builder: (column) => column);

  GeneratedColumn<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$LocalDraftsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LocalDraftsTable,
          LocalDraft,
          $$LocalDraftsTableFilterComposer,
          $$LocalDraftsTableOrderingComposer,
          $$LocalDraftsTableAnnotationComposer,
          $$LocalDraftsTableCreateCompanionBuilder,
          $$LocalDraftsTableUpdateCompanionBuilder,
          (
            LocalDraft,
            BaseReferences<_$AppDatabase, $LocalDraftsTable, LocalDraft>,
          ),
          LocalDraft,
          PrefetchHooks Function()
        > {
  $$LocalDraftsTableTableManager(_$AppDatabase db, $LocalDraftsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalDraftsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LocalDraftsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LocalDraftsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> threadId = const Value.absent(),
                Value<String> payloadJson = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalDraftsCompanion(
                id: id,
                threadId: threadId,
                payloadJson: payloadJson,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String threadId,
                required String payloadJson,
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => LocalDraftsCompanion.insert(
                id: id,
                threadId: threadId,
                payloadJson: payloadJson,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LocalDraftsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LocalDraftsTable,
      LocalDraft,
      $$LocalDraftsTableFilterComposer,
      $$LocalDraftsTableOrderingComposer,
      $$LocalDraftsTableAnnotationComposer,
      $$LocalDraftsTableCreateCompanionBuilder,
      $$LocalDraftsTableUpdateCompanionBuilder,
      (
        LocalDraft,
        BaseReferences<_$AppDatabase, $LocalDraftsTable, LocalDraft>,
      ),
      LocalDraft,
      PrefetchHooks Function()
    >;
typedef $$FeedbackEntriesTableCreateCompanionBuilder =
    FeedbackEntriesCompanion Function({
      Value<int> rowId,
      required String payloadJson,
      required DateTime createdAt,
    });
typedef $$FeedbackEntriesTableUpdateCompanionBuilder =
    FeedbackEntriesCompanion Function({
      Value<int> rowId,
      Value<String> payloadJson,
      Value<DateTime> createdAt,
    });

class $$FeedbackEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $FeedbackEntriesTable> {
  $$FeedbackEntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get rowId => $composableBuilder(
    column: $table.rowId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$FeedbackEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $FeedbackEntriesTable> {
  $$FeedbackEntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get rowId => $composableBuilder(
    column: $table.rowId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$FeedbackEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $FeedbackEntriesTable> {
  $$FeedbackEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get rowId =>
      $composableBuilder(column: $table.rowId, builder: (column) => column);

  GeneratedColumn<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$FeedbackEntriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $FeedbackEntriesTable,
          FeedbackEntry,
          $$FeedbackEntriesTableFilterComposer,
          $$FeedbackEntriesTableOrderingComposer,
          $$FeedbackEntriesTableAnnotationComposer,
          $$FeedbackEntriesTableCreateCompanionBuilder,
          $$FeedbackEntriesTableUpdateCompanionBuilder,
          (
            FeedbackEntry,
            BaseReferences<_$AppDatabase, $FeedbackEntriesTable, FeedbackEntry>,
          ),
          FeedbackEntry,
          PrefetchHooks Function()
        > {
  $$FeedbackEntriesTableTableManager(
    _$AppDatabase db,
    $FeedbackEntriesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FeedbackEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FeedbackEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FeedbackEntriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> rowId = const Value.absent(),
                Value<String> payloadJson = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => FeedbackEntriesCompanion(
                rowId: rowId,
                payloadJson: payloadJson,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> rowId = const Value.absent(),
                required String payloadJson,
                required DateTime createdAt,
              }) => FeedbackEntriesCompanion.insert(
                rowId: rowId,
                payloadJson: payloadJson,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$FeedbackEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $FeedbackEntriesTable,
      FeedbackEntry,
      $$FeedbackEntriesTableFilterComposer,
      $$FeedbackEntriesTableOrderingComposer,
      $$FeedbackEntriesTableAnnotationComposer,
      $$FeedbackEntriesTableCreateCompanionBuilder,
      $$FeedbackEntriesTableUpdateCompanionBuilder,
      (
        FeedbackEntry,
        BaseReferences<_$AppDatabase, $FeedbackEntriesTable, FeedbackEntry>,
      ),
      FeedbackEntry,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$AccountsTableTableManager get accounts =>
      $$AccountsTableTableManager(_db, _db.accounts);
  $$AccountConfigsTableTableManager get accountConfigs =>
      $$AccountConfigsTableTableManager(_db, _db.accountConfigs);
  $$FoldersTableTableManager get folders =>
      $$FoldersTableTableManager(_db, _db.folders);
  $$MessagesTableTableManager get messages =>
      $$MessagesTableTableManager(_db, _db.messages);
  $$MessageContentsTableTableManager get messageContents =>
      $$MessageContentsTableTableManager(_db, _db.messageContents);
  $$ThreadsTableTableManager get threads =>
      $$ThreadsTableTableManager(_db, _db.threads);
  $$SyncCheckpointsTableTableManager get syncCheckpoints =>
      $$SyncCheckpointsTableTableManager(_db, _db.syncCheckpoints);
  $$TriageResultsTableTableManager get triageResults =>
      $$TriageResultsTableTableManager(_db, _db.triageResults);
  $$ThreadAnalysesTableTableManager get threadAnalyses =>
      $$ThreadAnalysesTableTableManager(_db, _db.threadAnalyses);
  $$LocalDraftsTableTableManager get localDrafts =>
      $$LocalDraftsTableTableManager(_db, _db.localDrafts);
  $$FeedbackEntriesTableTableManager get feedbackEntries =>
      $$FeedbackEntriesTableTableManager(_db, _db.feedbackEntries);
}

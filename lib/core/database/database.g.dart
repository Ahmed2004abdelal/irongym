// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// ignore_for_file: type=lint
class $MembersTable extends Members with TableInfo<$MembersTable, Member> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MembersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _cardUidMeta =
      const VerificationMeta('cardUid');
  @override
  late final GeneratedColumn<String> cardUid = GeneratedColumn<String>(
      'card_uid', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'));
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
      'name', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _ageMeta = const VerificationMeta('age');
  @override
  late final GeneratedColumn<int> age = GeneratedColumn<int>(
      'age', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _phoneMeta = const VerificationMeta('phone');
  @override
  late final GeneratedColumn<String> phone = GeneratedColumn<String>(
      'phone', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  @override
  List<GeneratedColumn> get $columns =>
      [id, cardUid, name, age, phone, createdAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'members';
  @override
  VerificationContext validateIntegrity(Insertable<Member> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('card_uid')) {
      context.handle(_cardUidMeta,
          cardUid.isAcceptableOrUnknown(data['card_uid']!, _cardUidMeta));
    } else if (isInserting) {
      context.missing(_cardUidMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
          _nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('age')) {
      context.handle(
          _ageMeta, age.isAcceptableOrUnknown(data['age']!, _ageMeta));
    } else if (isInserting) {
      context.missing(_ageMeta);
    }
    if (data.containsKey('phone')) {
      context.handle(
          _phoneMeta, phone.isAcceptableOrUnknown(data['phone']!, _phoneMeta));
    } else if (isInserting) {
      context.missing(_phoneMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Member map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Member(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      cardUid: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}card_uid'])!,
      name: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      age: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}age'])!,
      phone: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}phone'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
    );
  }

  @override
  $MembersTable createAlias(String alias) {
    return $MembersTable(attachedDatabase, alias);
  }
}

class Member extends DataClass implements Insertable<Member> {
  final int id;
  final String cardUid;
  final String name;
  final int age;
  final String phone;
  final DateTime createdAt;
  const Member(
      {required this.id,
      required this.cardUid,
      required this.name,
      required this.age,
      required this.phone,
      required this.createdAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['card_uid'] = Variable<String>(cardUid);
    map['name'] = Variable<String>(name);
    map['age'] = Variable<int>(age);
    map['phone'] = Variable<String>(phone);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  MembersCompanion toCompanion(bool nullToAbsent) {
    return MembersCompanion(
      id: Value(id),
      cardUid: Value(cardUid),
      name: Value(name),
      age: Value(age),
      phone: Value(phone),
      createdAt: Value(createdAt),
    );
  }

  factory Member.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Member(
      id: serializer.fromJson<int>(json['id']),
      cardUid: serializer.fromJson<String>(json['cardUid']),
      name: serializer.fromJson<String>(json['name']),
      age: serializer.fromJson<int>(json['age']),
      phone: serializer.fromJson<String>(json['phone']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'cardUid': serializer.toJson<String>(cardUid),
      'name': serializer.toJson<String>(name),
      'age': serializer.toJson<int>(age),
      'phone': serializer.toJson<String>(phone),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  Member copyWith(
          {int? id,
          String? cardUid,
          String? name,
          int? age,
          String? phone,
          DateTime? createdAt}) =>
      Member(
        id: id ?? this.id,
        cardUid: cardUid ?? this.cardUid,
        name: name ?? this.name,
        age: age ?? this.age,
        phone: phone ?? this.phone,
        createdAt: createdAt ?? this.createdAt,
      );
  @override
  String toString() {
    return (StringBuffer('Member(')
          ..write('id: $id, ')
          ..write('cardUid: $cardUid, ')
          ..write('name: $name, ')
          ..write('age: $age, ')
          ..write('phone: $phone, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, cardUid, name, age, phone, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Member &&
          other.id == this.id &&
          other.cardUid == this.cardUid &&
          other.name == this.name &&
          other.age == this.age &&
          other.phone == this.phone &&
          other.createdAt == this.createdAt);
}

class MembersCompanion extends UpdateCompanion<Member> {
  final Value<int> id;
  final Value<String> cardUid;
  final Value<String> name;
  final Value<int> age;
  final Value<String> phone;
  final Value<DateTime> createdAt;
  const MembersCompanion({
    this.id = const Value.absent(),
    this.cardUid = const Value.absent(),
    this.name = const Value.absent(),
    this.age = const Value.absent(),
    this.phone = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  MembersCompanion.insert({
    this.id = const Value.absent(),
    required String cardUid,
    required String name,
    required int age,
    required String phone,
    this.createdAt = const Value.absent(),
  })  : cardUid = Value(cardUid),
        name = Value(name),
        age = Value(age),
        phone = Value(phone);
  static Insertable<Member> custom({
    Expression<int>? id,
    Expression<String>? cardUid,
    Expression<String>? name,
    Expression<int>? age,
    Expression<String>? phone,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (cardUid != null) 'card_uid': cardUid,
      if (name != null) 'name': name,
      if (age != null) 'age': age,
      if (phone != null) 'phone': phone,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  MembersCompanion copyWith(
      {Value<int>? id,
      Value<String>? cardUid,
      Value<String>? name,
      Value<int>? age,
      Value<String>? phone,
      Value<DateTime>? createdAt}) {
    return MembersCompanion(
      id: id ?? this.id,
      cardUid: cardUid ?? this.cardUid,
      name: name ?? this.name,
      age: age ?? this.age,
      phone: phone ?? this.phone,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (cardUid.present) {
      map['card_uid'] = Variable<String>(cardUid.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (age.present) {
      map['age'] = Variable<int>(age.value);
    }
    if (phone.present) {
      map['phone'] = Variable<String>(phone.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MembersCompanion(')
          ..write('id: $id, ')
          ..write('cardUid: $cardUid, ')
          ..write('name: $name, ')
          ..write('age: $age, ')
          ..write('phone: $phone, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $SubscriptionsTable extends Subscriptions
    with TableInfo<$SubscriptionsTable, Subscription> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SubscriptionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _memberIdMeta =
      const VerificationMeta('memberId');
  @override
  late final GeneratedColumn<int> memberId = GeneratedColumn<int>(
      'member_id', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: true,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('REFERENCES members (id)'));
  static const VerificationMeta _paidPiastersMeta =
      const VerificationMeta('paidPiasters');
  @override
  late final GeneratedColumn<int> paidPiasters = GeneratedColumn<int>(
      'paid_piasters', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _totalSessionsMeta =
      const VerificationMeta('totalSessions');
  @override
  late final GeneratedColumn<int> totalSessions = GeneratedColumn<int>(
      'total_sessions', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _remainingSessionsMeta =
      const VerificationMeta('remainingSessions');
  @override
  late final GeneratedColumn<int> remainingSessions = GeneratedColumn<int>(
      'remaining_sessions', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _startDateMeta =
      const VerificationMeta('startDate');
  @override
  late final GeneratedColumn<DateTime> startDate = GeneratedColumn<DateTime>(
      'start_date', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _endDateMeta =
      const VerificationMeta('endDate');
  @override
  late final GeneratedColumn<DateTime> endDate = GeneratedColumn<DateTime>(
      'end_date', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        memberId,
        paidPiasters,
        totalSessions,
        remainingSessions,
        startDate,
        endDate,
        createdAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'subscriptions';
  @override
  VerificationContext validateIntegrity(Insertable<Subscription> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('member_id')) {
      context.handle(_memberIdMeta,
          memberId.isAcceptableOrUnknown(data['member_id']!, _memberIdMeta));
    } else if (isInserting) {
      context.missing(_memberIdMeta);
    }
    if (data.containsKey('paid_piasters')) {
      context.handle(
          _paidPiastersMeta,
          paidPiasters.isAcceptableOrUnknown(
              data['paid_piasters']!, _paidPiastersMeta));
    } else if (isInserting) {
      context.missing(_paidPiastersMeta);
    }
    if (data.containsKey('total_sessions')) {
      context.handle(
          _totalSessionsMeta,
          totalSessions.isAcceptableOrUnknown(
              data['total_sessions']!, _totalSessionsMeta));
    } else if (isInserting) {
      context.missing(_totalSessionsMeta);
    }
    if (data.containsKey('remaining_sessions')) {
      context.handle(
          _remainingSessionsMeta,
          remainingSessions.isAcceptableOrUnknown(
              data['remaining_sessions']!, _remainingSessionsMeta));
    } else if (isInserting) {
      context.missing(_remainingSessionsMeta);
    }
    if (data.containsKey('start_date')) {
      context.handle(_startDateMeta,
          startDate.isAcceptableOrUnknown(data['start_date']!, _startDateMeta));
    } else if (isInserting) {
      context.missing(_startDateMeta);
    }
    if (data.containsKey('end_date')) {
      context.handle(_endDateMeta,
          endDate.isAcceptableOrUnknown(data['end_date']!, _endDateMeta));
    } else if (isInserting) {
      context.missing(_endDateMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Subscription map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Subscription(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      memberId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}member_id'])!,
      paidPiasters: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}paid_piasters'])!,
      totalSessions: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}total_sessions'])!,
      remainingSessions: attachedDatabase.typeMapping.read(
          DriftSqlType.int, data['${effectivePrefix}remaining_sessions'])!,
      startDate: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}start_date'])!,
      endDate: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}end_date'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
    );
  }

  @override
  $SubscriptionsTable createAlias(String alias) {
    return $SubscriptionsTable(attachedDatabase, alias);
  }
}

class Subscription extends DataClass implements Insertable<Subscription> {
  final int id;
  final int memberId;
  final int paidPiasters;
  final int totalSessions;
  final int remainingSessions;
  final DateTime startDate;
  final DateTime endDate;
  final DateTime createdAt;
  const Subscription(
      {required this.id,
      required this.memberId,
      required this.paidPiasters,
      required this.totalSessions,
      required this.remainingSessions,
      required this.startDate,
      required this.endDate,
      required this.createdAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['member_id'] = Variable<int>(memberId);
    map['paid_piasters'] = Variable<int>(paidPiasters);
    map['total_sessions'] = Variable<int>(totalSessions);
    map['remaining_sessions'] = Variable<int>(remainingSessions);
    map['start_date'] = Variable<DateTime>(startDate);
    map['end_date'] = Variable<DateTime>(endDate);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  SubscriptionsCompanion toCompanion(bool nullToAbsent) {
    return SubscriptionsCompanion(
      id: Value(id),
      memberId: Value(memberId),
      paidPiasters: Value(paidPiasters),
      totalSessions: Value(totalSessions),
      remainingSessions: Value(remainingSessions),
      startDate: Value(startDate),
      endDate: Value(endDate),
      createdAt: Value(createdAt),
    );
  }

  factory Subscription.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Subscription(
      id: serializer.fromJson<int>(json['id']),
      memberId: serializer.fromJson<int>(json['memberId']),
      paidPiasters: serializer.fromJson<int>(json['paidPiasters']),
      totalSessions: serializer.fromJson<int>(json['totalSessions']),
      remainingSessions: serializer.fromJson<int>(json['remainingSessions']),
      startDate: serializer.fromJson<DateTime>(json['startDate']),
      endDate: serializer.fromJson<DateTime>(json['endDate']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'memberId': serializer.toJson<int>(memberId),
      'paidPiasters': serializer.toJson<int>(paidPiasters),
      'totalSessions': serializer.toJson<int>(totalSessions),
      'remainingSessions': serializer.toJson<int>(remainingSessions),
      'startDate': serializer.toJson<DateTime>(startDate),
      'endDate': serializer.toJson<DateTime>(endDate),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  Subscription copyWith(
          {int? id,
          int? memberId,
          int? paidPiasters,
          int? totalSessions,
          int? remainingSessions,
          DateTime? startDate,
          DateTime? endDate,
          DateTime? createdAt}) =>
      Subscription(
        id: id ?? this.id,
        memberId: memberId ?? this.memberId,
        paidPiasters: paidPiasters ?? this.paidPiasters,
        totalSessions: totalSessions ?? this.totalSessions,
        remainingSessions: remainingSessions ?? this.remainingSessions,
        startDate: startDate ?? this.startDate,
        endDate: endDate ?? this.endDate,
        createdAt: createdAt ?? this.createdAt,
      );
  @override
  String toString() {
    return (StringBuffer('Subscription(')
          ..write('id: $id, ')
          ..write('memberId: $memberId, ')
          ..write('paidPiasters: $paidPiasters, ')
          ..write('totalSessions: $totalSessions, ')
          ..write('remainingSessions: $remainingSessions, ')
          ..write('startDate: $startDate, ')
          ..write('endDate: $endDate, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, memberId, paidPiasters, totalSessions,
      remainingSessions, startDate, endDate, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Subscription &&
          other.id == this.id &&
          other.memberId == this.memberId &&
          other.paidPiasters == this.paidPiasters &&
          other.totalSessions == this.totalSessions &&
          other.remainingSessions == this.remainingSessions &&
          other.startDate == this.startDate &&
          other.endDate == this.endDate &&
          other.createdAt == this.createdAt);
}

class SubscriptionsCompanion extends UpdateCompanion<Subscription> {
  final Value<int> id;
  final Value<int> memberId;
  final Value<int> paidPiasters;
  final Value<int> totalSessions;
  final Value<int> remainingSessions;
  final Value<DateTime> startDate;
  final Value<DateTime> endDate;
  final Value<DateTime> createdAt;
  const SubscriptionsCompanion({
    this.id = const Value.absent(),
    this.memberId = const Value.absent(),
    this.paidPiasters = const Value.absent(),
    this.totalSessions = const Value.absent(),
    this.remainingSessions = const Value.absent(),
    this.startDate = const Value.absent(),
    this.endDate = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  SubscriptionsCompanion.insert({
    this.id = const Value.absent(),
    required int memberId,
    required int paidPiasters,
    required int totalSessions,
    required int remainingSessions,
    required DateTime startDate,
    required DateTime endDate,
    this.createdAt = const Value.absent(),
  })  : memberId = Value(memberId),
        paidPiasters = Value(paidPiasters),
        totalSessions = Value(totalSessions),
        remainingSessions = Value(remainingSessions),
        startDate = Value(startDate),
        endDate = Value(endDate);
  static Insertable<Subscription> custom({
    Expression<int>? id,
    Expression<int>? memberId,
    Expression<int>? paidPiasters,
    Expression<int>? totalSessions,
    Expression<int>? remainingSessions,
    Expression<DateTime>? startDate,
    Expression<DateTime>? endDate,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (memberId != null) 'member_id': memberId,
      if (paidPiasters != null) 'paid_piasters': paidPiasters,
      if (totalSessions != null) 'total_sessions': totalSessions,
      if (remainingSessions != null) 'remaining_sessions': remainingSessions,
      if (startDate != null) 'start_date': startDate,
      if (endDate != null) 'end_date': endDate,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  SubscriptionsCompanion copyWith(
      {Value<int>? id,
      Value<int>? memberId,
      Value<int>? paidPiasters,
      Value<int>? totalSessions,
      Value<int>? remainingSessions,
      Value<DateTime>? startDate,
      Value<DateTime>? endDate,
      Value<DateTime>? createdAt}) {
    return SubscriptionsCompanion(
      id: id ?? this.id,
      memberId: memberId ?? this.memberId,
      paidPiasters: paidPiasters ?? this.paidPiasters,
      totalSessions: totalSessions ?? this.totalSessions,
      remainingSessions: remainingSessions ?? this.remainingSessions,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (memberId.present) {
      map['member_id'] = Variable<int>(memberId.value);
    }
    if (paidPiasters.present) {
      map['paid_piasters'] = Variable<int>(paidPiasters.value);
    }
    if (totalSessions.present) {
      map['total_sessions'] = Variable<int>(totalSessions.value);
    }
    if (remainingSessions.present) {
      map['remaining_sessions'] = Variable<int>(remainingSessions.value);
    }
    if (startDate.present) {
      map['start_date'] = Variable<DateTime>(startDate.value);
    }
    if (endDate.present) {
      map['end_date'] = Variable<DateTime>(endDate.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SubscriptionsCompanion(')
          ..write('id: $id, ')
          ..write('memberId: $memberId, ')
          ..write('paidPiasters: $paidPiasters, ')
          ..write('totalSessions: $totalSessions, ')
          ..write('remainingSessions: $remainingSessions, ')
          ..write('startDate: $startDate, ')
          ..write('endDate: $endDate, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $AttendanceTable extends Attendance
    with TableInfo<$AttendanceTable, AttendanceRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AttendanceTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _memberIdMeta =
      const VerificationMeta('memberId');
  @override
  late final GeneratedColumn<int> memberId = GeneratedColumn<int>(
      'member_id', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: true,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('REFERENCES members (id)'));
  static const VerificationMeta _subscriptionIdMeta =
      const VerificationMeta('subscriptionId');
  @override
  late final GeneratedColumn<int> subscriptionId = GeneratedColumn<int>(
      'subscription_id', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: true,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('REFERENCES subscriptions (id)'));
  static const VerificationMeta _attendedAtMeta =
      const VerificationMeta('attendedAt');
  @override
  late final GeneratedColumn<DateTime> attendedAt = GeneratedColumn<DateTime>(
      'attended_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns =>
      [id, memberId, subscriptionId, attendedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'attendance';
  @override
  VerificationContext validateIntegrity(Insertable<AttendanceRecord> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('member_id')) {
      context.handle(_memberIdMeta,
          memberId.isAcceptableOrUnknown(data['member_id']!, _memberIdMeta));
    } else if (isInserting) {
      context.missing(_memberIdMeta);
    }
    if (data.containsKey('subscription_id')) {
      context.handle(
          _subscriptionIdMeta,
          subscriptionId.isAcceptableOrUnknown(
              data['subscription_id']!, _subscriptionIdMeta));
    } else if (isInserting) {
      context.missing(_subscriptionIdMeta);
    }
    if (data.containsKey('attended_at')) {
      context.handle(
          _attendedAtMeta,
          attendedAt.isAcceptableOrUnknown(
              data['attended_at']!, _attendedAtMeta));
    } else if (isInserting) {
      context.missing(_attendedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AttendanceRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AttendanceRecord(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      memberId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}member_id'])!,
      subscriptionId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}subscription_id'])!,
      attendedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}attended_at'])!,
    );
  }

  @override
  $AttendanceTable createAlias(String alias) {
    return $AttendanceTable(attachedDatabase, alias);
  }
}

class AttendanceRecord extends DataClass
    implements Insertable<AttendanceRecord> {
  final int id;
  final int memberId;
  final int subscriptionId;
  final DateTime attendedAt;
  const AttendanceRecord(
      {required this.id,
      required this.memberId,
      required this.subscriptionId,
      required this.attendedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['member_id'] = Variable<int>(memberId);
    map['subscription_id'] = Variable<int>(subscriptionId);
    map['attended_at'] = Variable<DateTime>(attendedAt);
    return map;
  }

  AttendanceCompanion toCompanion(bool nullToAbsent) {
    return AttendanceCompanion(
      id: Value(id),
      memberId: Value(memberId),
      subscriptionId: Value(subscriptionId),
      attendedAt: Value(attendedAt),
    );
  }

  factory AttendanceRecord.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AttendanceRecord(
      id: serializer.fromJson<int>(json['id']),
      memberId: serializer.fromJson<int>(json['memberId']),
      subscriptionId: serializer.fromJson<int>(json['subscriptionId']),
      attendedAt: serializer.fromJson<DateTime>(json['attendedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'memberId': serializer.toJson<int>(memberId),
      'subscriptionId': serializer.toJson<int>(subscriptionId),
      'attendedAt': serializer.toJson<DateTime>(attendedAt),
    };
  }

  AttendanceRecord copyWith(
          {int? id,
          int? memberId,
          int? subscriptionId,
          DateTime? attendedAt}) =>
      AttendanceRecord(
        id: id ?? this.id,
        memberId: memberId ?? this.memberId,
        subscriptionId: subscriptionId ?? this.subscriptionId,
        attendedAt: attendedAt ?? this.attendedAt,
      );
  @override
  String toString() {
    return (StringBuffer('AttendanceRecord(')
          ..write('id: $id, ')
          ..write('memberId: $memberId, ')
          ..write('subscriptionId: $subscriptionId, ')
          ..write('attendedAt: $attendedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, memberId, subscriptionId, attendedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AttendanceRecord &&
          other.id == this.id &&
          other.memberId == this.memberId &&
          other.subscriptionId == this.subscriptionId &&
          other.attendedAt == this.attendedAt);
}

class AttendanceCompanion extends UpdateCompanion<AttendanceRecord> {
  final Value<int> id;
  final Value<int> memberId;
  final Value<int> subscriptionId;
  final Value<DateTime> attendedAt;
  const AttendanceCompanion({
    this.id = const Value.absent(),
    this.memberId = const Value.absent(),
    this.subscriptionId = const Value.absent(),
    this.attendedAt = const Value.absent(),
  });
  AttendanceCompanion.insert({
    this.id = const Value.absent(),
    required int memberId,
    required int subscriptionId,
    required DateTime attendedAt,
  })  : memberId = Value(memberId),
        subscriptionId = Value(subscriptionId),
        attendedAt = Value(attendedAt);
  static Insertable<AttendanceRecord> custom({
    Expression<int>? id,
    Expression<int>? memberId,
    Expression<int>? subscriptionId,
    Expression<DateTime>? attendedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (memberId != null) 'member_id': memberId,
      if (subscriptionId != null) 'subscription_id': subscriptionId,
      if (attendedAt != null) 'attended_at': attendedAt,
    });
  }

  AttendanceCompanion copyWith(
      {Value<int>? id,
      Value<int>? memberId,
      Value<int>? subscriptionId,
      Value<DateTime>? attendedAt}) {
    return AttendanceCompanion(
      id: id ?? this.id,
      memberId: memberId ?? this.memberId,
      subscriptionId: subscriptionId ?? this.subscriptionId,
      attendedAt: attendedAt ?? this.attendedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (memberId.present) {
      map['member_id'] = Variable<int>(memberId.value);
    }
    if (subscriptionId.present) {
      map['subscription_id'] = Variable<int>(subscriptionId.value);
    }
    if (attendedAt.present) {
      map['attended_at'] = Variable<DateTime>(attendedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AttendanceCompanion(')
          ..write('id: $id, ')
          ..write('memberId: $memberId, ')
          ..write('subscriptionId: $subscriptionId, ')
          ..write('attendedAt: $attendedAt')
          ..write(')'))
        .toString();
  }
}

class $SingleSessionsTable extends SingleSessions
    with TableInfo<$SingleSessionsTable, SingleSession> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SingleSessionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _paidPiastersMeta =
      const VerificationMeta('paidPiasters');
  @override
  late final GeneratedColumn<int> paidPiasters = GeneratedColumn<int>(
      'paid_piasters', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  @override
  List<GeneratedColumn> get $columns => [id, paidPiasters, createdAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'single_sessions';
  @override
  VerificationContext validateIntegrity(Insertable<SingleSession> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('paid_piasters')) {
      context.handle(
          _paidPiastersMeta,
          paidPiasters.isAcceptableOrUnknown(
              data['paid_piasters']!, _paidPiastersMeta));
    } else if (isInserting) {
      context.missing(_paidPiastersMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SingleSession map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SingleSession(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      paidPiasters: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}paid_piasters'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
    );
  }

  @override
  $SingleSessionsTable createAlias(String alias) {
    return $SingleSessionsTable(attachedDatabase, alias);
  }
}

class SingleSession extends DataClass implements Insertable<SingleSession> {
  final int id;
  final int paidPiasters;
  final DateTime createdAt;
  const SingleSession(
      {required this.id, required this.paidPiasters, required this.createdAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['paid_piasters'] = Variable<int>(paidPiasters);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  SingleSessionsCompanion toCompanion(bool nullToAbsent) {
    return SingleSessionsCompanion(
      id: Value(id),
      paidPiasters: Value(paidPiasters),
      createdAt: Value(createdAt),
    );
  }

  factory SingleSession.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SingleSession(
      id: serializer.fromJson<int>(json['id']),
      paidPiasters: serializer.fromJson<int>(json['paidPiasters']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'paidPiasters': serializer.toJson<int>(paidPiasters),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  SingleSession copyWith({int? id, int? paidPiasters, DateTime? createdAt}) =>
      SingleSession(
        id: id ?? this.id,
        paidPiasters: paidPiasters ?? this.paidPiasters,
        createdAt: createdAt ?? this.createdAt,
      );
  @override
  String toString() {
    return (StringBuffer('SingleSession(')
          ..write('id: $id, ')
          ..write('paidPiasters: $paidPiasters, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, paidPiasters, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SingleSession &&
          other.id == this.id &&
          other.paidPiasters == this.paidPiasters &&
          other.createdAt == this.createdAt);
}

class SingleSessionsCompanion extends UpdateCompanion<SingleSession> {
  final Value<int> id;
  final Value<int> paidPiasters;
  final Value<DateTime> createdAt;
  const SingleSessionsCompanion({
    this.id = const Value.absent(),
    this.paidPiasters = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  SingleSessionsCompanion.insert({
    this.id = const Value.absent(),
    required int paidPiasters,
    this.createdAt = const Value.absent(),
  }) : paidPiasters = Value(paidPiasters);
  static Insertable<SingleSession> custom({
    Expression<int>? id,
    Expression<int>? paidPiasters,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (paidPiasters != null) 'paid_piasters': paidPiasters,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  SingleSessionsCompanion copyWith(
      {Value<int>? id, Value<int>? paidPiasters, Value<DateTime>? createdAt}) {
    return SingleSessionsCompanion(
      id: id ?? this.id,
      paidPiasters: paidPiasters ?? this.paidPiasters,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (paidPiasters.present) {
      map['paid_piasters'] = Variable<int>(paidPiasters.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SingleSessionsCompanion(')
          ..write('id: $id, ')
          ..write('paidPiasters: $paidPiasters, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $PricesTable extends Prices with TableInfo<$PricesTable, Price> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PricesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _itemMeta = const VerificationMeta('item');
  @override
  late final GeneratedColumn<String> item = GeneratedColumn<String>(
      'item', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _piastersMeta =
      const VerificationMeta('piasters');
  @override
  late final GeneratedColumn<int> piasters = GeneratedColumn<int>(
      'piasters', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [item, piasters];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'prices';
  @override
  VerificationContext validateIntegrity(Insertable<Price> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('item')) {
      context.handle(
          _itemMeta, item.isAcceptableOrUnknown(data['item']!, _itemMeta));
    } else if (isInserting) {
      context.missing(_itemMeta);
    }
    if (data.containsKey('piasters')) {
      context.handle(_piastersMeta,
          piasters.isAcceptableOrUnknown(data['piasters']!, _piastersMeta));
    } else if (isInserting) {
      context.missing(_piastersMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {item};
  @override
  Price map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Price(
      item: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}item'])!,
      piasters: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}piasters'])!,
    );
  }

  @override
  $PricesTable createAlias(String alias) {
    return $PricesTable(attachedDatabase, alias);
  }
}

class Price extends DataClass implements Insertable<Price> {
  final String item;
  final int piasters;
  const Price({required this.item, required this.piasters});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['item'] = Variable<String>(item);
    map['piasters'] = Variable<int>(piasters);
    return map;
  }

  PricesCompanion toCompanion(bool nullToAbsent) {
    return PricesCompanion(
      item: Value(item),
      piasters: Value(piasters),
    );
  }

  factory Price.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Price(
      item: serializer.fromJson<String>(json['item']),
      piasters: serializer.fromJson<int>(json['piasters']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'item': serializer.toJson<String>(item),
      'piasters': serializer.toJson<int>(piasters),
    };
  }

  Price copyWith({String? item, int? piasters}) => Price(
        item: item ?? this.item,
        piasters: piasters ?? this.piasters,
      );
  @override
  String toString() {
    return (StringBuffer('Price(')
          ..write('item: $item, ')
          ..write('piasters: $piasters')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(item, piasters);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Price &&
          other.item == this.item &&
          other.piasters == this.piasters);
}

class PricesCompanion extends UpdateCompanion<Price> {
  final Value<String> item;
  final Value<int> piasters;
  final Value<int> rowid;
  const PricesCompanion({
    this.item = const Value.absent(),
    this.piasters = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PricesCompanion.insert({
    required String item,
    required int piasters,
    this.rowid = const Value.absent(),
  })  : item = Value(item),
        piasters = Value(piasters);
  static Insertable<Price> custom({
    Expression<String>? item,
    Expression<int>? piasters,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (item != null) 'item': item,
      if (piasters != null) 'piasters': piasters,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PricesCompanion copyWith(
      {Value<String>? item, Value<int>? piasters, Value<int>? rowid}) {
    return PricesCompanion(
      item: item ?? this.item,
      piasters: piasters ?? this.piasters,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (item.present) {
      map['item'] = Variable<String>(item.value);
    }
    if (piasters.present) {
      map['piasters'] = Variable<int>(piasters.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PricesCompanion(')
          ..write('item: $item, ')
          ..write('piasters: $piasters, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AttendanceTotalsTable extends AttendanceTotals
    with TableInfo<$AttendanceTotalsTable, AttendanceTotal> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AttendanceTotalsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _dayMeta = const VerificationMeta('day');
  @override
  late final GeneratedColumn<DateTime> day = GeneratedColumn<DateTime>(
      'day', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _visitsMeta = const VerificationMeta('visits');
  @override
  late final GeneratedColumn<int> visits = GeneratedColumn<int>(
      'visits', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [day, visits];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'attendance_totals';
  @override
  VerificationContext validateIntegrity(Insertable<AttendanceTotal> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('day')) {
      context.handle(
          _dayMeta, day.isAcceptableOrUnknown(data['day']!, _dayMeta));
    } else if (isInserting) {
      context.missing(_dayMeta);
    }
    if (data.containsKey('visits')) {
      context.handle(_visitsMeta,
          visits.isAcceptableOrUnknown(data['visits']!, _visitsMeta));
    } else if (isInserting) {
      context.missing(_visitsMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {day};
  @override
  AttendanceTotal map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AttendanceTotal(
      day: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}day'])!,
      visits: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}visits'])!,
    );
  }

  @override
  $AttendanceTotalsTable createAlias(String alias) {
    return $AttendanceTotalsTable(attachedDatabase, alias);
  }
}

class AttendanceTotal extends DataClass implements Insertable<AttendanceTotal> {
  final DateTime day;
  final int visits;
  const AttendanceTotal({required this.day, required this.visits});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['day'] = Variable<DateTime>(day);
    map['visits'] = Variable<int>(visits);
    return map;
  }

  AttendanceTotalsCompanion toCompanion(bool nullToAbsent) {
    return AttendanceTotalsCompanion(
      day: Value(day),
      visits: Value(visits),
    );
  }

  factory AttendanceTotal.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AttendanceTotal(
      day: serializer.fromJson<DateTime>(json['day']),
      visits: serializer.fromJson<int>(json['visits']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'day': serializer.toJson<DateTime>(day),
      'visits': serializer.toJson<int>(visits),
    };
  }

  AttendanceTotal copyWith({DateTime? day, int? visits}) => AttendanceTotal(
        day: day ?? this.day,
        visits: visits ?? this.visits,
      );
  @override
  String toString() {
    return (StringBuffer('AttendanceTotal(')
          ..write('day: $day, ')
          ..write('visits: $visits')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(day, visits);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AttendanceTotal &&
          other.day == this.day &&
          other.visits == this.visits);
}

class AttendanceTotalsCompanion extends UpdateCompanion<AttendanceTotal> {
  final Value<DateTime> day;
  final Value<int> visits;
  final Value<int> rowid;
  const AttendanceTotalsCompanion({
    this.day = const Value.absent(),
    this.visits = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AttendanceTotalsCompanion.insert({
    required DateTime day,
    required int visits,
    this.rowid = const Value.absent(),
  })  : day = Value(day),
        visits = Value(visits);
  static Insertable<AttendanceTotal> custom({
    Expression<DateTime>? day,
    Expression<int>? visits,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (day != null) 'day': day,
      if (visits != null) 'visits': visits,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AttendanceTotalsCompanion copyWith(
      {Value<DateTime>? day, Value<int>? visits, Value<int>? rowid}) {
    return AttendanceTotalsCompanion(
      day: day ?? this.day,
      visits: visits ?? this.visits,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (day.present) {
      map['day'] = Variable<DateTime>(day.value);
    }
    if (visits.present) {
      map['visits'] = Variable<int>(visits.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AttendanceTotalsCompanion(')
          ..write('day: $day, ')
          ..write('visits: $visits, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  late final $MembersTable members = $MembersTable(this);
  late final $SubscriptionsTable subscriptions = $SubscriptionsTable(this);
  late final $AttendanceTable attendance = $AttendanceTable(this);
  late final $SingleSessionsTable singleSessions = $SingleSessionsTable(this);
  late final $PricesTable prices = $PricesTable(this);
  late final $AttendanceTotalsTable attendanceTotals =
      $AttendanceTotalsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
        members,
        subscriptions,
        attendance,
        singleSessions,
        prices,
        attendanceTotals
      ];
}

import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:house_mira_core/auth/auth_service.dart';
import 'package:house_mira_people/data/repository/people_repository_impl.dart';
import 'package:house_mira_people/domain/entities/family_entity.dart';
import 'package:mocktail/mocktail.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class _MockSupabaseClient extends Mock implements SupabaseClient {}

class _MockGoTrueClient extends Mock implements GoTrueClient {}

class _MockSession extends Mock implements Session {}

class _MockAuthService extends Mock implements AuthService {}

class _MockQueryBuilder extends Mock implements SupabaseQueryBuilder {}

/// Awaitable fake for PostgREST chains (`select().eq().limit()` or
/// `delete().eq().eq()`). Records the filters so tests can assert the
/// exact table scope, and can resolve a value or throw a configured error.
class _FakeFilter<T> extends Fake implements PostgrestFilterBuilder<T> {
  _FakeFilter.value(this._value) : _error = null;
  _FakeFilter.error(this._error) : _value = null;

  final T? _value;
  final Object? _error;
  final List<(String, Object)> eqCalls = [];
  final List<(String, List<dynamic>)> inFilterCalls = [];
  final List<int> limitCalls = [];

  Future<T> get _future {
    final error = _error;
    if (error != null) return Future<T>.error(error);
    return Future<T>.value(_value as T);
  }

  @override
  PostgrestFilterBuilder<T> eq(String column, Object value) {
    eqCalls.add((column, value));
    return this;
  }

  @override
  PostgrestFilterBuilder<T> inFilter(String column, List<dynamic> values) {
    inFilterCalls.add((column, values));
    return this;
  }

  @override
  PostgrestTransformBuilder<T> limit(int count, {String? referencedTable}) {
    limitCalls.add(count);
    return this;
  }

  @override
  Future<R> then<R>(
    FutureOr<R> Function(T value) onValue, {
    Function? onError,
  }) => _future.then(onValue, onError: onError);

  @override
  Future<T> catchError(
    Function onError, {
    bool Function(Object error)? test,
  }) => _future.catchError(onError, test: test);

  @override
  Future<T> whenComplete(FutureOr<void> Function() action) =>
      _future.whenComplete(action);

  @override
  Future<T> timeout(
    Duration timeLimit, {
    FutureOr<T> Function()? onTimeout,
  }) => _future.timeout(timeLimit, onTimeout: onTimeout);

  @override
  Stream<T> asStream() => _future.asStream();
}

_FakeFilter<PostgrestList> _rows(PostgrestList rows) =>
    _FakeFilter<PostgrestList>.value(rows);

_FakeFilter<PostgrestList> _selectError(Object error) =>
    _FakeFilter<PostgrestList>.error(error);

_FakeFilter<dynamic> _write() =>
    _FakeFilter<dynamic>.value(<String, dynamic>{});

_FakeFilter<dynamic> _writeError(Object error) =>
    _FakeFilter<dynamic>.error(error);

/// Stubs both `select()` (default columns) and `select(<columns>)` because the
/// repository uses both forms depending on the call site.
void _stubSelect(_MockQueryBuilder query, _FakeFilter<PostgrestList> result) {
  when(() => query.select()).thenAnswer((_) => result);
  when(() => query.select(any())).thenAnswer((_) => result);
}

void _stubInsert(_MockQueryBuilder query, _FakeFilter<dynamic> result) {
  when(() => query.insert(any())).thenAnswer((_) => result);
}

void _stubDelete(_MockQueryBuilder query, _FakeFilter<dynamic> result) {
  when(() => query.delete()).thenAnswer((_) => result);
}

String _leftMessage(Object? result) => result.toString();

void main() {
  setUpAll(() {
    registerFallbackValue(<String, dynamic>{});
    registerFallbackValue(<dynamic, dynamic>{});
  });

  late _MockSupabaseClient client;
  late _MockGoTrueClient authClient;
  late _MockSession session;
  late _MockAuthService authService;
  late _MockQueryBuilder familiesQuery;
  late _MockQueryBuilder membershipsQuery;
  late _MockQueryBuilder peopleQuery;
  late _MockQueryBuilder notesQuery;
  late _MockQueryBuilder remindersQuery;
  late _MockQueryBuilder profilesQuery;
  late PeopleRepositoryImpl repository;

  setUp(() {
    client = _MockSupabaseClient();
    authClient = _MockGoTrueClient();
    session = _MockSession();
    authService = _MockAuthService();
    familiesQuery = _MockQueryBuilder();
    membershipsQuery = _MockQueryBuilder();
    peopleQuery = _MockQueryBuilder();
    notesQuery = _MockQueryBuilder();
    remindersQuery = _MockQueryBuilder();
    profilesQuery = _MockQueryBuilder();

    when(() => client.auth).thenReturn(authClient);
    when(() => authClient.currentSession).thenReturn(session);
    when(() => session.accessToken).thenReturn('access-token');
    when(() => client.from('families')).thenAnswer((_) => familiesQuery);
    when(
      () => client.from('family_memberships'),
    ).thenAnswer((_) => membershipsQuery);
    when(() => client.from('people')).thenAnswer((_) => peopleQuery);
    when(() => client.from('notes')).thenAnswer((_) => notesQuery);
    when(() => client.from('reminders')).thenAnswer((_) => remindersQuery);
    when(() => client.from('profiles')).thenAnswer((_) => profilesQuery);

    repository = PeopleRepositoryImpl(client: client, authService: authService);
  });

  group('PeopleRepositoryImpl.getFamilyBy', () {
    test('maps a family row to a FamilyEntity', () async {
      final filter = _rows([
        {'name': 'Silva', 'invite_code': 'ABC123'},
      ]);
      _stubSelect(familiesQuery, filter);

      final family = await repository.getFamilyBy('f1');

      expect(family, isNotNull);
      expect(family!.name, 'Silva');
      expect(family.inviteCode, 'ABC123');
      expect(filter.eqCalls, [('id', 'f1')]);
    });

    test('returns null when the family does not exist', () async {
      _stubSelect(familiesQuery, _rows(const []));

      expect(await repository.getFamilyBy('missing'), isNull);
    });

    test('returns null instead of leaking a query error', () async {
      _stubSelect(familiesQuery, _selectError(Exception('db down')));

      expect(await repository.getFamilyBy('f1'), isNull);
    });
  });

  group('PeopleRepositoryImpl.getMyFamily', () {
    test('returns the family linked to the current membership', () async {
      when(() => authService.currentUserId).thenReturn('u1');
      final memberships = _rows([
        {'family_id': 'f1'},
      ]);
      final family = _rows([
        {'name': 'Silva', 'invite_code': 'ABC123'},
      ]);
      _stubSelect(membershipsQuery, memberships);
      _stubSelect(familiesQuery, family);

      final result = await repository.getMyFamily();

      expect(result.isRight(), isTrue);
      final entity = result.getRight().toNullable();
      expect(entity, isA<FamilyEntity>());
      expect(entity!.name, 'Silva');
      expect(entity.inviteCode, 'ABC123');
      expect(memberships.eqCalls, [('user_id', 'u1')]);
      expect(family.eqCalls, [('id', 'f1')]);
    });

    test('returns Left when the user is not signed in', () async {
      when(() => authService.currentUserId).thenReturn(null);

      final result = await repository.getMyFamily();

      expect(result.isLeft(), isTrue);
      expect(
        _leftMessage(result.getLeft().toNullable()),
        'Exception: Not signed in.',
      );
      verifyNever(() => client.from('family_memberships'));
      verifyNever(() => client.from('families'));
    });

    test('returns Left when the user has no membership', () async {
      when(() => authService.currentUserId).thenReturn('u1');
      _stubSelect(membershipsQuery, _rows(const []));

      final result = await repository.getMyFamily();

      expect(result.isLeft(), isTrue);
      expect(
        _leftMessage(result.getLeft().toNullable()),
        'Exception: No families found',
      );
      verifyNever(() => client.from('families'));
    });

    test('returns Left when the linked family row is missing', () async {
      when(() => authService.currentUserId).thenReturn('u1');
      _stubSelect(
        membershipsQuery,
        _rows([
          {'family_id': 'f1'},
        ]),
      );
      _stubSelect(familiesQuery, _rows(const []));

      final result = await repository.getMyFamily();

      expect(result.isLeft(), isTrue);
      expect(
        _leftMessage(result.getLeft().toNullable()),
        'Exception: No families found',
      );
    });

    test('maps query errors to Left with the original message', () async {
      when(() => authService.currentUserId).thenReturn('u1');
      _stubSelect(membershipsQuery, _selectError(Exception('db down')));

      final result = await repository.getMyFamily();

      expect(result.isLeft(), isTrue);
      expect(
        _leftMessage(result.getLeft().toNullable()),
        'Exception: Exception: db down',
      );
    });
  });

  group('PeopleRepositoryImpl.createFamily', () {
    test('inserts the family stamped with the current user', () async {
      when(() => authService.currentUserId).thenReturn('u1');
      final insert = _write();
      _stubInsert(familiesQuery, insert);

      final result = await repository.createFamily(
        name: 'Silva',
        inviteCode: 'ABC123',
      );

      expect(result.getRight().toNullable(), isTrue);
      final payload =
          verify(() => familiesQuery.insert(captureAny())).captured.single
              as Map<String, dynamic>;
      expect(payload, {
        'name': 'Silva',
        'created_by': 'u1',
        'country_code': 'PT',
        'invite_code': 'ABC123',
      });
    });

    test('returns Left when the user is not signed in', () async {
      when(() => authService.currentUserId).thenReturn(null);

      final result = await repository.createFamily(
        name: 'Silva',
        inviteCode: 'ABC123',
      );

      expect(result.isLeft(), isTrue);
      expect(
        _leftMessage(result.getLeft().toNullable()),
        'Exception: Not signed in.',
      );
      verifyNever(() => familiesQuery.insert(any()));
    });

    test('maps insert errors to Left', () async {
      when(() => authService.currentUserId).thenReturn('u1');
      _stubInsert(familiesQuery, _writeError(Exception('duplicate key')));

      final result = await repository.createFamily(
        name: 'Silva',
        inviteCode: 'ABC123',
      );

      expect(result.isLeft(), isTrue);
      expect(
        _leftMessage(result.getLeft().toNullable()),
        'Exception: Exception: duplicate key',
      );
    });
  });

  group('PeopleRepositoryImpl.joinFamily', () {
    test('joins the family and adds the best-effort people row', () async {
      when(() => authService.currentUserId).thenReturn('u1');
      when(() => authService.getProfileName()).thenAnswer((_) async => 'Ana');
      _stubSelect(
        familiesQuery,
        _rows([
          {'id': 'f1'},
        ]),
      );
      final memberCheck = _rows(const []);
      _stubSelect(membershipsQuery, memberCheck);
      _stubInsert(membershipsQuery, _write());
      final peopleInsert = _write();
      _stubInsert(peopleQuery, peopleInsert);

      final result = await repository.joinFamily(inviteCode: 'ab-1234');

      expect(result.getRight().toNullable(), isTrue);
      expect(memberCheck.eqCalls, [('user_id', 'u1')]);
      final membership =
          verify(() => membershipsQuery.insert(captureAny())).captured.single
              as Map<String, dynamic>;
      expect(membership, {
        'family_id': 'f1',
        'user_id': 'u1',
        'role': 'member',
      });
      final person =
          verify(() => peopleQuery.insert(captureAny())).captured.single
              as Map<String, dynamic>;
      expect(person, {'family_id': 'f1', 'full_name': 'Ana'});
    });

    test('skips the membership insert when already a member', () async {
      when(() => authService.currentUserId).thenReturn('u1');
      when(() => authService.getProfileName()).thenAnswer((_) async => 'Ana');
      _stubSelect(
        familiesQuery,
        _rows([
          {'id': 'f1'},
        ]),
      );
      _stubSelect(
        membershipsQuery,
        _rows([
          {'family_id': 'f1'},
        ]),
      );
      final peopleInsert = _write();
      _stubInsert(peopleQuery, peopleInsert);

      final result = await repository.joinFamily(inviteCode: 'ABC123');

      expect(result.getRight().toNullable(), isTrue);
      verifyNever(() => membershipsQuery.insert(any()));
      verify(() => peopleQuery.insert(any())).called(1);
    });

    test(
      'rejects an invalid invite code before touching the backend',
      () async {
        final result = await repository.joinFamily(inviteCode: 'nope');

        expect(result.isLeft(), isTrue);
        expect(
          _leftMessage(result.getLeft().toNullable()),
          'Exception: Invalid family code',
        );
        verifyNever(() => client.from(any()));
        verifyNever(() => authClient.currentSession);
      },
    );

    test('returns Left when there is no session', () async {
      when(() => authClient.currentSession).thenReturn(null);

      final result = await repository.joinFamily(inviteCode: 'ABC123');

      expect(result.isLeft(), isTrue);
      expect(
        _leftMessage(result.getLeft().toNullable()),
        'Exception: Exception: Not signed in (no session).',
      );
      verifyNever(() => client.from(any()));
    });

    test('returns Left when no family matches the invite code', () async {
      _stubSelect(familiesQuery, _rows(const []));

      final result = await repository.joinFamily(inviteCode: 'ABC123');

      expect(result.isLeft(), isTrue);
      expect(
        _leftMessage(result.getLeft().toNullable()),
        'Exception: Family not found with this invite code',
      );
      verifyNever(() => membershipsQuery.insert(any()));
    });

    test(
      'returns Left when the user id disappeared after the lookup',
      () async {
        when(() => authService.currentUserId).thenReturn(null);
        _stubSelect(
          familiesQuery,
          _rows([
            {'id': 'f1'},
          ]),
        );

        final result = await repository.joinFamily(inviteCode: 'ABC123');

        expect(result.isLeft(), isTrue);
        expect(
          _leftMessage(result.getLeft().toNullable()),
          'Exception: Exception: Not signed in (no user id).',
        );
      },
    );

    test('succeeds when a lost race was actually persisted', () async {
      when(() => authService.currentUserId).thenReturn('u1');
      when(() => authService.getProfileName()).thenAnswer((_) async => 'Ana');
      _stubSelect(
        familiesQuery,
        _rows([
          {'id': 'f1'},
        ]),
      );
      // First membership check says "not a member"; the insert fails like a
      // duplicate-key race, and the re-check now finds the row.
      var checks = 0;
      when(() => membershipsQuery.select(any())).thenAnswer((_) {
        checks++;
        return _rows(
          checks == 1
              ? const []
              : [
                  {'family_id': 'f1'},
                ],
        );
      });
      _stubInsert(
        membershipsQuery,
        _writeError(Exception('duplicate key value')),
      );
      _stubInsert(peopleQuery, _write());

      final result = await repository.joinFamily(inviteCode: 'ABC123');

      expect(result.getRight().toNullable(), isTrue);
      expect(checks, 2);
    });

    test('rethrows when the membership was genuinely not written', () async {
      when(() => authService.currentUserId).thenReturn('u1');
      _stubSelect(
        familiesQuery,
        _rows([
          {'id': 'f1'},
        ]),
      );
      _stubSelect(membershipsQuery, _rows(const []));
      _stubInsert(membershipsQuery, _writeError(Exception('insert failed')));

      final result = await repository.joinFamily(inviteCode: 'ABC123');

      expect(result.isLeft(), isTrue);
      expect(
        _leftMessage(result.getLeft().toNullable()),
        'Exception: Exception: insert failed',
      );
      verifyNever(() => peopleQuery.insert(any()));
    });

    test('keeps the join successful when the people row fails', () async {
      when(() => authService.currentUserId).thenReturn('u1');
      when(() => authService.getProfileName()).thenAnswer((_) async => null);
      _stubSelect(
        familiesQuery,
        _rows([
          {'id': 'f1'},
        ]),
      );
      _stubSelect(membershipsQuery, _rows(const []));
      _stubInsert(membershipsQuery, _write());
      _stubInsert(peopleQuery, _writeError(Exception('people insert failed')));

      final result = await repository.joinFamily(inviteCode: 'ABC123');

      expect(result.getRight().toNullable(), isTrue);
      final person =
          verify(() => peopleQuery.insert(captureAny())).captured.single
              as Map<String, dynamic>;
      expect(person['full_name'], '');
    });

    test('maps invite-code lookup errors to Left', () async {
      _stubSelect(familiesQuery, _selectError(Exception('db down')));

      final result = await repository.joinFamily(inviteCode: 'ABC123');

      expect(result.isLeft(), isTrue);
      expect(
        _leftMessage(result.getLeft().toNullable()),
        'Exception: Exception: db down',
      );
    });
  });

  group('PeopleRepositoryImpl.getPeople', () {
    test('reads the first family and merges member roles', () async {
      when(() => authService.currentUserId).thenReturn('u1');
      when(() => membershipsQuery.select(any())).thenAnswer((invocation) {
        final columns = invocation.positionalArguments.first as String;
        if (columns == 'family_id') {
          return _rows([
            {'family_id': 'f1'},
          ]);
        }
        return _rows([
          {'user_id': 'u2', 'role': 'admin'},
        ]);
      });
      _stubSelect(
        profilesQuery,
        _rows([
          {'id': 'u2', 'full_name': 'Ana', 'email': 'ana@example.com'},
        ]),
      );

      final result = await repository.getPeople();

      expect(result.isRight(), isTrue);
      final people = result.getRight().toNullable()!;
      expect(people, hasLength(1));
      expect(people.single.name, 'Ana');
      expect(people.single.role, 'admin');
    });

    test('returns Left when the user is not signed in', () async {
      when(() => authService.currentUserId).thenReturn(null);

      final result = await repository.getPeople();

      expect(result.isLeft(), isTrue);
      expect(
        _leftMessage(result.getLeft().toNullable()),
        'Exception: Not signed in.',
      );
      verifyNever(() => client.from(any()));
    });

    test('returns Left when the user belongs to no family', () async {
      when(() => authService.currentUserId).thenReturn('u1');
      _stubSelect(membershipsQuery, _rows(const []));

      final result = await repository.getPeople();

      expect(result.isLeft(), isTrue);
      expect(
        _leftMessage(result.getLeft().toNullable()),
        'Exception: No families found',
      );
    });

    test('maps errors to Left', () async {
      when(() => authService.currentUserId).thenReturn('u1');
      _stubSelect(membershipsQuery, _selectError(Exception('db down')));

      final result = await repository.getPeople();

      expect(result.isLeft(), isTrue);
      expect(
        _leftMessage(result.getLeft().toNullable()),
        'Exception: Exception: db down',
      );
    });
  });

  group('PeopleRepositoryImpl.getFamilyIdsForUser', () {
    test('returns every family id for the user', () async {
      final filter = _rows([
        {'family_id': 'f1'},
        {'family_id': 'f2'},
      ]);
      _stubSelect(membershipsQuery, filter);

      final ids = await repository.getFamilyIdsForUser('u1');

      expect(ids, ['f1', 'f2']);
      expect(filter.eqCalls, [('user_id', 'u1')]);
    });

    test('propagates query errors', () async {
      _stubSelect(membershipsQuery, _selectError(Exception('db down')));

      await expectLater(
        repository.getFamilyIdsForUser('u1'),
        throwsA(isA<Exception>()),
      );
    });
  });

  group('PeopleRepositoryImpl.getMyFamilyRole', () {
    test('returns the role rows for the user', () async {
      when(() => authService.currentUserId).thenReturn('u1');
      final filter = _rows([
        {'role': 'owner'},
        {'role': 'member'},
      ]);
      _stubSelect(membershipsQuery, filter);

      final roles = await repository.getMyFamilyRole();

      expect(roles, ['owner', 'member']);
      expect(filter.eqCalls, [('user_id', 'u1')]);
    });

    test('returns an empty list when signed out', () async {
      when(() => authService.currentUserId).thenReturn(null);

      expect(await repository.getMyFamilyRole(), isEmpty);
      verifyNever(() => client.from(any()));
    });

    test('propagates query errors', () async {
      when(() => authService.currentUserId).thenReturn('u1');
      _stubSelect(membershipsQuery, _selectError(Exception('db down')));

      await expectLater(
        repository.getMyFamilyRole(),
        throwsA(isA<Exception>()),
      );
    });
  });

  group('PeopleRepositoryImpl.getProfilesWithRoleForFamily', () {
    test('returns an empty list when the family has no memberships', () async {
      _stubSelect(membershipsQuery, _rows(const []));

      final people = await repository.getProfilesWithRoleForFamily('f1');

      expect(people, isEmpty);
      verifyNever(() => profilesQuery.select());
    });

    test('merges roles onto the matching profiles', () async {
      final memberships = _rows([
        {'user_id': 'u1', 'role': 'admin'},
        {'user_id': 'u2', 'role': 'member'},
      ]);
      _stubSelect(membershipsQuery, memberships);
      final profiles = _rows([
        {'id': 'u1', 'full_name': 'Ana'},
        {'id': 'u2', 'full_name': 'Bia'},
      ]);
      _stubSelect(profilesQuery, profiles);

      final people = await repository.getProfilesWithRoleForFamily('f1');

      expect(people, hasLength(2));
      expect(people.first.id, 'u1');
      expect(people.first.role, 'admin');
      expect(people.last.id, 'u2');
      expect(people.last.role, 'member');
      expect(memberships.eqCalls, [('family_id', 'f1')]);
      expect(profiles.inFilterCalls, hasLength(1));
      expect(profiles.inFilterCalls.single.$1, 'id');
      expect(profiles.inFilterCalls.single.$2, ['u1', 'u2']);
    });
  });

  group('PeopleRepositoryImpl.updateFamilyName', () {
    test('updates the family name', () async {
      final filter = _write();
      when(
        () => familiesQuery.update(any()),
      ).thenAnswer((_) => filter);

      final result = await repository.updateFamilyName(
        familyId: 'f1',
        name: 'New name',
      );

      expect(result.getRight().toNullable(), isTrue);
      verify(
        () => familiesQuery.update({'name': 'New name'}),
      ).called(1);
      expect(filter.eqCalls, [('id', 'f1')]);
    });

    test('maps update errors to Left', () async {
      when(
        () => familiesQuery.update(any()),
      ).thenAnswer((_) => _writeError(Exception('db down')));

      final result = await repository.updateFamilyName(
        familyId: 'f1',
        name: 'New name',
      );

      expect(result.isLeft(), isTrue);
      expect(
        _leftMessage(result.getLeft().toNullable()),
        'Exception: Exception: db down',
      );
    });
  });

  group('PeopleRepositoryImpl.removeMember', () {
    test('cleans up notes and reminders before the membership', () async {
      final notes = _write();
      final reminders = _write();
      final memberships = _write();
      _stubDelete(notesQuery, notes);
      _stubDelete(remindersQuery, reminders);
      _stubDelete(membershipsQuery, memberships);

      final result = await repository.removeMember(
        familyId: 'f1',
        userId: 'u1',
      );

      expect(result.getRight().toNullable(), isTrue);
      expect(notes.eqCalls, [
        ('family_id', 'f1'),
        ('created_by', 'u1'),
      ]);
      expect(reminders.eqCalls, [
        ('family_id', 'f1'),
        ('created_by', 'u1'),
      ]);
      expect(memberships.eqCalls, [
        ('family_id', 'f1'),
        ('user_id', 'u1'),
      ]);
    });

    test('removes the membership even when notes cleanup fails', () async {
      _stubDelete(notesQuery, _writeError(Exception('notes blocked')));
      final reminders = _write();
      _stubDelete(remindersQuery, reminders);
      final memberships = _write();
      _stubDelete(membershipsQuery, memberships);

      final result = await repository.removeMember(
        familyId: 'f1',
        userId: 'u1',
      );

      expect(result.getRight().toNullable(), isTrue);
      expect(reminders.eqCalls, hasLength(2));
      expect(memberships.eqCalls, hasLength(2));
    });

    test('removes the membership even when reminders cleanup fails', () async {
      final notes = _write();
      _stubDelete(notesQuery, notes);
      _stubDelete(remindersQuery, _writeError(Exception('reminders blocked')));
      final memberships = _write();
      _stubDelete(membershipsQuery, memberships);

      final result = await repository.removeMember(
        familyId: 'f1',
        userId: 'u1',
      );

      expect(result.getRight().toNullable(), isTrue);
      expect(notes.eqCalls, hasLength(2));
      expect(memberships.eqCalls, hasLength(2));
    });

    test('maps membership delete errors to Left', () async {
      _stubDelete(notesQuery, _write());
      _stubDelete(remindersQuery, _write());
      _stubDelete(
        membershipsQuery,
        _writeError(Exception('membership delete failed')),
      );

      final result = await repository.removeMember(
        familyId: 'f1',
        userId: 'u1',
      );

      expect(result.isLeft(), isTrue);
      expect(
        _leftMessage(result.getLeft().toNullable()),
        'Exception: Exception: membership delete failed',
      );
    });
  });

  group('PeopleRepositoryImpl.deleteFamily', () {
    test('deletes memberships, people and the family', () async {
      final memberships = _write();
      final people = _write();
      final families = _write();
      _stubDelete(membershipsQuery, memberships);
      _stubDelete(peopleQuery, people);
      _stubDelete(familiesQuery, families);

      final result = await repository.deleteFamily(familyId: 'f1');

      expect(result.getRight().toNullable(), isTrue);
      expect(memberships.eqCalls, [('family_id', 'f1')]);
      expect(people.eqCalls, [('family_id', 'f1')]);
      expect(families.eqCalls, [('id', 'f1')]);
    });

    test('maps membership delete errors to Left', () async {
      _stubDelete(
        membershipsQuery,
        _writeError(Exception('membership delete failed')),
      );

      final result = await repository.deleteFamily(familyId: 'f1');

      expect(result.isLeft(), isTrue);
      expect(
        _leftMessage(result.getLeft().toNullable()),
        'Exception: Exception: membership delete failed',
      );
      verifyNever(() => peopleQuery.delete());
      verifyNever(() => familiesQuery.delete());
    });

    test('maps people delete errors to Left', () async {
      _stubDelete(membershipsQuery, _write());
      _stubDelete(peopleQuery, _writeError(Exception('people delete failed')));

      final result = await repository.deleteFamily(familyId: 'f1');

      expect(result.isLeft(), isTrue);
      expect(
        _leftMessage(result.getLeft().toNullable()),
        'Exception: Exception: people delete failed',
      );
      verifyNever(() => familiesQuery.delete());
    });

    test('maps family delete errors to Left', () async {
      _stubDelete(membershipsQuery, _write());
      _stubDelete(peopleQuery, _write());
      _stubDelete(
        familiesQuery,
        _writeError(Exception('family delete failed')),
      );

      final result = await repository.deleteFamily(familyId: 'f1');

      expect(result.isLeft(), isTrue);
      expect(
        _leftMessage(result.getLeft().toNullable()),
        'Exception: Exception: family delete failed',
      );
    });
  });

  group('PeopleRepositoryImpl.getMyFamilyId', () {
    test('returns the first family id', () async {
      when(() => authService.currentUserId).thenReturn('u1');
      final filter = _rows([
        {'family_id': 'f1'},
        {'family_id': 'f2'},
      ]);
      _stubSelect(membershipsQuery, filter);

      final result = await repository.getMyFamilyId();

      expect(result.getRight().toNullable(), 'f1');
      expect(filter.eqCalls, [('user_id', 'u1')]);
      expect(filter.limitCalls, [1]);
    });

    test('returns Right(null) when the user has no membership', () async {
      when(() => authService.currentUserId).thenReturn('u1');
      _stubSelect(membershipsQuery, _rows(const []));

      final result = await repository.getMyFamilyId();

      expect(result.isRight(), isTrue);
      expect(result.getRight().toNullable(), isNull);
    });

    test('returns Left when the user is not signed in', () async {
      when(() => authService.currentUserId).thenReturn(null);

      final result = await repository.getMyFamilyId();

      expect(result.isLeft(), isTrue);
      expect(
        _leftMessage(result.getLeft().toNullable()),
        'Exception: Not signed in.',
      );
      verifyNever(() => client.from(any()));
    });

    test('maps query errors to Left', () async {
      when(() => authService.currentUserId).thenReturn('u1');
      _stubSelect(membershipsQuery, _selectError(Exception('db down')));

      final result = await repository.getMyFamilyId();

      expect(result.isLeft(), isTrue);
      expect(
        _leftMessage(result.getLeft().toNullable()),
        'Exception: Exception: db down',
      );
    });
  });
}

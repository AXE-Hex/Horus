import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:horus/core/auth/roles.dart';
import 'package:horus/core/auth/auth_refresh_policy.dart';
import 'package:horus/core/auth/rbac_records.dart';
import 'package:horus/core/models/profile_model.dart';
import 'package:horus/core/config/supabase_client.dart';
import 'package:horus/core/error/app_error_mapper.dart';
import 'package:horus/core/error/app_exception.dart';
export 'package:horus/core/auth/roles.dart'
    show
        UserRole,
        RoleCategory,
        RolePermission,
        UserRoleX,
        RolePermissionX,
        RoleCategoryX;

part 'auth_provider.g.dart';

enum AuthPhase {
  initializing,
  signedOut,
  loadingIdentity,
  ready,
  noRole,
  inactive,
  banned,
  missingProfile,
  failed,
}

class AuthState {
  final User? user;
  final ProfileModel? profile;
  final bool isLoading;
  final String? error;
  final Set<String> permissionCodes;

  AuthState({
    this.user,
    this.profile,
    this.isLoading = false,
    this.error,
    Set<String> permissionCodes = const {},
  }) : permissionCodes = Set.unmodifiable(permissionCodes);

  bool get isAuthenticated => user != null;
  AuthPhase get phase {
    if (isLoading) {
      return isAuthenticated
          ? AuthPhase.loadingIdentity
          : AuthPhase.initializing;
    }
    if (!isAuthenticated) return AuthPhase.signedOut;
    if (error != null) {
      return error == 'profile_missing'
          ? AuthPhase.missingProfile
          : AuthPhase.failed;
    }
    final loadedProfile = profile;
    if (loadedProfile == null || loadedProfile.id != user!.id) {
      return AuthPhase.missingProfile;
    }
    if (loadedProfile.isBanned) return AuthPhase.banned;
    if (!loadedProfile.isActive) return AuthPhase.inactive;
    if (loadedProfile.roles.isEmpty) return AuthPhase.noRole;
    return AuthPhase.ready;
  }

  bool get isReady => phase == AuthPhase.ready;
  bool get profileLoaded =>
      !isLoading && profile != null && profile!.id == user?.id;
  bool get rolesLoaded => profileLoaded;
  bool get permissionsLoaded => profileLoaded;
  bool get isActiveAccount =>
      profileLoaded && profile!.isActive && !profile!.isBanned;
  UserRole get role => profile?.primaryRole ?? UserRole.guest;
  bool get isStudent => role.isStudent;
  bool get isProfessor => role == UserRole.professor;
  bool get isGuestOnly =>
      hasRole && profile!.roles.every((role) => role == UserRole.guest);

  bool hasPermission(RolePermission permission) =>
      hasRole && !isGuestOnly && permissionCodes.contains(permission.code);
  bool get hasRole => phase == AuthPhase.ready;

  AuthState copyWith({
    User? user,
    ProfileModel? profile,
    bool? isLoading,
    String? error,
    Set<String>? permissionCodes,
    bool clearIdentity = false,
  }) {
    return AuthState(
      user: clearIdentity ? null : user ?? this.user,
      profile: clearIdentity ? null : profile ?? this.profile,
      isLoading: isLoading ?? this.isLoading,
      error: error,
      permissionCodes: clearIdentity
          ? const {}
          : permissionCodes ?? this.permissionCodes,
    );
  }
}

String normalizeUniversityEmail(String value) {
  final input = value.trim().toLowerCase();
  if (input.contains('@')) return input;
  return '$input@horus.edu.eg';
}

bool isUniversityEmail(String value) {
  final email = normalizeUniversityEmail(value);

  final isOfficialUniversityEmail = RegExp(
    r'^[a-z0-9._%+-]+@horus\.edu\.eg$',
  ).hasMatch(email);

  if (isOfficialUniversityEmail) {
    return true;
  }

  // Development/test accounts only.
  if (kDebugMode) {
    return RegExp(r'^[a-z0-9._%+-]+@horus\.local$').hasMatch(email);
  }

  return false;
}

@Riverpod(keepAlive: true)
class AuthController extends _$AuthController {
  SupabaseClient? _cachedClient;
  SupabaseClient get _client =>
      (_cachedClient ??= ref.read(supabaseClientProvider))!;
  RealtimeChannel? _profileChannel;
  StreamSubscription? _authSub;
  Timer? _roleExpiryTimer;
  AppLifecycleListener? _lifecycleListener;
  int _loadGeneration = 0;
  bool _signedOutLocally = false;
  Future<void>? _profileLoadInFlight;
  String? _profileLoadUserId;
  bool _profileReloadRequested = false;
  DateTime? _lastAuthorizationCheck;
  DateTime? _nextRoleExpiryAt;
  String? _authorizationChannelUserId;

  @override
  AuthState build() {
    ref.onDispose(() {
      _authSub?.cancel();
      _roleExpiryTimer?.cancel();
      _lifecycleListener?.dispose();
      _loadGeneration++;
      _unsubscribeFromProfile();
    });

    _lifecycleListener = AppLifecycleListener(
      // Authorization may have changed while the app was backgrounded.
      onResume: _refreshAuthorization,
    );

    final currentUser = _client.auth.currentUser;
    if (currentUser != null) {
      _loadProfile(currentUser);
    }

    _authSub = _client.auth.onAuthStateChange.listen((data) {
      if (!ref.mounted) return;
      final event = data.event;
      final session = data.session;
      if (session?.user != null &&
          _client.auth.currentUser?.id != session!.user.id) {
        return;
      }

      if ((event == AuthChangeEvent.signedIn ||
              event == AuthChangeEvent.initialSession) &&
          session?.user != null) {
        _signedOutLocally = false;
        if (state.user?.id != session!.user.id) {
          _lastAuthorizationCheck = null;
          _nextRoleExpiryAt = null;
          _roleExpiryTimer?.cancel();
          _unsubscribeFromProfile();
          state = AuthState(user: session.user, isLoading: true);
          _loadProfile(session.user);
        } else if (state.isReady) {
          _refreshAuthorization(user: session.user, background: true);
        } else {
          _loadProfile(session.user);
        }
      } else if (event == AuthChangeEvent.signedOut) {
        _signedOutLocally = true;
        _loadGeneration++;
        _profileLoadInFlight = null;
        _profileLoadUserId = null;
        _profileReloadRequested = false;
        _lastAuthorizationCheck = null;
        _nextRoleExpiryAt = null;
        _roleExpiryTimer?.cancel();
        _unsubscribeFromProfile();
        state = AuthState();
      } else if ((event == AuthChangeEvent.tokenRefreshed ||
              event == AuthChangeEvent.userUpdated) &&
          session?.user != null) {
        _refreshAuthorization(user: session!.user);
      }
    });

    return AuthState(user: currentUser, isLoading: currentUser != null);
  }

  Future<void> signIn(String email, String password) async {
    if (!isUniversityEmail(email)) {
      state = AuthState(error: 'invalid_university_email');
      return;
    }
    // Never leave a prior account's identity or grants usable during sign-in.
    state = AuthState(isLoading: true);

    try {
      final response = await _client.auth.signInWithPassword(
        email: normalizeUniversityEmail(email),
        password: password,
      );
      if (response.user != null && response.session != null) {
        await _loadProfile(response.user!);
      } else {
        state = AuthState(error: 'session_missing');
      }
    } on AuthException catch (error) {
      state = AuthState(error: signInFailureCode(error.code, error.statusCode));
    } on TimeoutException {
      state = AuthState(error: 'network_error');
    } catch (error) {
      state = AuthState(error: _authFailureCode(error));
    }
  }

  /// New profiles and the default role are created by the Auth database trigger.
  Future<void> signUp({
    required String email,
    required String password,
    required String fullName,
  }) async {
    final normalizedEmail = normalizeUniversityEmail(email);
    if (!isUniversityEmail(normalizedEmail)) {
      state = AuthState(error: 'invalid_university_email');
      return;
    }
    state = AuthState(isLoading: true);
    try {
      final response = await _client.auth.signUp(
        email: normalizedEmail,
        password: password,
        data: {'full_name': fullName},
      );
      if (response.user != null && response.session != null) {
        await _loadProfile(response.user!);
      } else {
        state = AuthState(error: 'confirmation_required');
      }
    } catch (error) {
      state = AuthState(
        error: _authFailureCode(error, fallback: 'sign_up_failed'),
      );
    }
  }

  Future<void> signOut() async {
    _signedOutLocally = true;
    _loadGeneration++;
    _profileLoadInFlight = null;
    _profileLoadUserId = null;
    _profileReloadRequested = false;
    _lastAuthorizationCheck = null;
    _nextRoleExpiryAt = null;
    _roleExpiryTimer?.cancel();
    _unsubscribeFromProfile();
    state = AuthState();
    try {
      await _client.auth.signOut();
    } catch (_) {
      // GoTrue clears the local session before attempting remote revocation.
      // Keep the UI signed out if that remote request fails.
      state = AuthState(error: 'sign_out_failed');
    }
  }

  Future<void> resetPassword(String email) async {
    state = AuthState(
      user: state.user,
      profile: state.profile,
      permissionCodes: state.permissionCodes,
      isLoading: true,
    );
    try {
      if (!isUniversityEmail(email)) {
        state = state.copyWith(
          isLoading: false,
          error: 'invalid_university_email',
        );
        return;
      }
      await _client.auth.resetPasswordForEmail(normalizeUniversityEmail(email));
      state = state.copyWith(isLoading: false);
    } catch (error) {
      state = state.copyWith(
        isLoading: false,
        error: _authFailureCode(error, fallback: 'password_reset_failed'),
      );
    }
  }

  Future<void> updatePassword(String password) async {
    try {
      await _client.auth.updateUser(UserAttributes(password: password));
    } catch (error) {
      throw AppErrorMapper.map(error);
    }
  }

  Future<void> _loadProfile(User user, {bool force = false}) {
    final inFlight = _profileLoadInFlight;
    if (inFlight != null && _profileLoadUserId == user.id) {
      // A security event fences an in-flight response and queues one fresh read.
      if (force) {
        _loadGeneration++;
        _profileReloadRequested = true;
      }
      return inFlight;
    }

    _profileReloadRequested = false;
    _profileLoadUserId = user.id;
    final initialGeneration = ++_loadGeneration;
    late final Future<void> request;
    request =
        Future<void>.microtask(() async {
          var generation = initialGeneration;
          while (ref.mounted &&
              !_signedOutLocally &&
              _profileLoadUserId == user.id &&
              identical(_profileLoadInFlight, request)) {
            final current = _client.auth.currentUser;
            if (current == null || current.id != user.id) return;
            if (_profileReloadRequested) {
              _profileReloadRequested = false;
              generation = ++_loadGeneration;
            }
            await _fetchProfile(current, generation);
            if (!_profileReloadRequested) return;
          }
        }).whenComplete(() {
          if (identical(_profileLoadInFlight, request)) {
            _profileLoadInFlight = null;
            _profileLoadUserId = null;
            _profileReloadRequested = false;
          }
        });
    _profileLoadInFlight = request;
    return request;
  }

  Future<bool> _messagingAccess() async {
    try {
      return await _client.rpc<bool>('can_access_messaging');
    } on PostgrestException catch (error) {
      // Before the compatible migration, chat is unavailable; identity still loads.
      if (error.code == 'PGRST202') return false;
      rethrow;
    }
  }

  Future<void> _fetchProfile(User user, int generation) async {
    try {
      final data = await _client
          .from('profiles')
          .select(
            'id, full_name, full_name_ar, avatar_url, college_id, department_id, created_at, updated_at',
          )
          .eq('id', user.id)
          .single();
      final privateRows = await _client.rpc('get_my_profile_private');
      final profileData = {
        ...data,
        ...((privateRows as List).single as Map<String, dynamic>),
      };

      final roleRows = await _client
          .from('user_roles')
          .select(
            'role_id, expires_at, role_definitions!inner(id, code, priority)',
          )
          .eq('user_id', user.id)
          .lte('granted_at', DateTime.now().toUtc().toIso8601String())
          .eq('role_definitions.is_active', true)
          .or(
            'expires_at.is.null,expires_at.gt.${DateTime.now().toUtc().toIso8601String()}',
          );
      final assignments =
          roleRows.map((row) => UserRoleAssignmentRecord.fromJson(row)).toList()
            ..sort((left, right) {
              final priorityComparison = left.role.priority.compareTo(
                right.role.priority,
              );
              return priorityComparison != 0
                  ? priorityComparison
                  : left.role.code.compareTo(right.role.code);
            });
      final roleCodes = assignments.map((row) => row.role.code).toList();
      final roleIds = assignments.map((row) => row.roleId).toList();
      final permissionRows = roleIds.isEmpty
          ? <dynamic>[]
          : await _client
                .from('role_permissions')
                .select('role_id, permissions!inner(id, code)')
                .inFilter('role_id', roleIds);
      final permissionCodes = permissionRows
          .map((row) => RolePermissionAssignmentRecord.fromJson(row))
          .map((row) => row.permission.code)
          .toSet();

      // Dedicated RPC keeps older clients' closed permission catalog compatible.
      if (roleCodes.isNotEmpty && await _messagingAccess()) {
        permissionCodes.add(RolePermission.accessMessaging.code);
      }

      final profile = ProfileModel.fromJson(profileData, roleCodes: roleCodes);
      if (profile.id != user.id) throw const _MissingProfileException();
      if (!ref.mounted ||
          generation != _loadGeneration ||
          _client.auth.currentUser?.id != user.id) {
        return;
      }

      final effectivePermissions = profile.isActive && !profile.isBanned
          ? permissionCodes
          : <String>{};
      _roleExpiryTimer?.cancel();
      final expirations =
          assignments.map((row) => row.expiresAt).whereType<DateTime>().toList()
            ..sort();
      _nextRoleExpiryAt = expirations.isEmpty ? null : expirations.first;
      final now = DateTime.now().toUtc();
      final expiry = _nextRoleExpiryAt;
      if (expiry != null && !now.isBefore(expiry)) {
        _refreshAuthorization();
        return;
      }
      _lastAuthorizationCheck = now;
      if (expiry != null) {
        _roleExpiryTimer = Timer(expiry.difference(now), () {
          _refreshAuthorization();
        });
      }

      final previous = state;
      final unchanged =
          previous.isReady &&
          previous.user?.id == user.id &&
          previous.user?.email == user.email &&
          previous.user?.phone == user.phone &&
          previous.profile != null &&
          sameProfileContent(previous.profile!, profile) &&
          setEquals(previous.permissionCodes, effectivePermissions);
      if (!unchanged) {
        state = AuthState(
          user: user,
          profile: profile,
          permissionCodes: effectivePermissions,
        );
      }

      _subscribeToAuthorizationChanges(user.id);
    } catch (e) {
      if (!ref.mounted ||
          generation != _loadGeneration ||
          _client.auth.currentUser?.id != user.id) {
        return;
      }
      _lastAuthorizationCheck = null;
      _nextRoleExpiryAt = null;
      _roleExpiryTimer?.cancel();
      final isMissingProfile =
          e is _MissingProfileException ||
          (e is PostgrestException && e.code == 'PGRST116');

      state = AuthState(
        user: user,
        isLoading: false,
        error: isMissingProfile
            ? 'profile_missing'
            : _authFailureCode(e, fallback: 'profile_load_failed'),
      );
    }
  }

  void _subscribeToAuthorizationChanges(String userId) {
    if (_profileChannel != null && _authorizationChannelUserId == userId) {
      return;
    }
    _unsubscribeFromProfile();
    _authorizationChannelUserId = userId;

    _profileChannel = _client
        .channel('authorization_changes_$userId')
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'profiles',
          filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'id',
            value: userId,
          ),
          callback: (_) {
            if (_authorizationChannelUserId == userId) {
              _refreshAuthorization();
            }
          },
        )
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'user_roles',
          filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'user_id',
            value: userId,
          ),
          callback: (_) {
            if (_authorizationChannelUserId == userId) {
              _refreshAuthorization();
            }
          },
        )
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'role_permissions',
          callback: (_) {
            if (_authorizationChannelUserId == userId) {
              _refreshAuthorization();
            }
          },
        )
        .subscribe((status, _) {
          if (_authorizationChannelUserId != userId) return;
          if (status == RealtimeSubscribeStatus.subscribed) {
            if (_authorizationChannelSubscribed) {
              _refreshAuthorization(background: true);
            } else {
              _authorizationChannelSubscribed = true;
            }
          }
        });
  }

  bool _authorizationChannelSubscribed = false;

  void _refreshAuthorization({User? user, bool background = false}) {
    if (_signedOutLocally || !ref.mounted) return;
    if (user != null && _client.auth.currentUser?.id != user.id) return;
    final currentUser = user ?? _client.auth.currentUser;
    if (currentUser == null) {
      _loadGeneration++;
      _profileLoadInFlight = null;
      _profileLoadUserId = null;
      _profileReloadRequested = false;
      _lastAuthorizationCheck = null;
      _nextRoleExpiryAt = null;
      _roleExpiryTimer?.cancel();
      _unsubscribeFromProfile();
      state = AuthState();
      return;
    }
    final session = _client.auth.currentSession;
    final silent =
        background &&
        canRefreshAuthorizationSilently(
          now: DateTime.now().toUtc(),
          verifiedAt: _lastAuthorizationCheck,
          roleExpiresAt: _nextRoleExpiryAt,
          sameReadyIdentity:
              state.isReady &&
              state.user?.id == currentUser.id &&
              state.profile?.id == currentUser.id,
          sessionValid:
              session != null &&
              session.user.id == currentUser.id &&
              !session.isExpired,
        );
    if (silent) {
      unawaited(_loadProfile(currentUser));
      return;
    }
    if (background &&
        state.isLoading &&
        _profileLoadUserId == currentUser.id &&
        _profileLoadInFlight != null) {
      return;
    }
    _roleExpiryTimer?.cancel();
    if (!state.isLoading || state.user?.id != currentUser.id) {
      state = AuthState(user: currentUser, isLoading: true);
    }
    unawaited(_loadProfile(currentUser, force: true));
  }

  void _unsubscribeFromProfile() {
    final channel = _profileChannel;
    _profileChannel = null;
    _authorizationChannelUserId = null;
    _authorizationChannelSubscribed = false;
    if (channel != null) {
      _client.removeChannel(channel);
    }
  }
}

class _MissingProfileException implements Exception {
  const _MissingProfileException();
}

String _authFailureCode(Object error, {String fallback = 'sign_in_failed'}) {
  final mapped = AppErrorMapper.map(error);
  return switch (mapped.kind) {
    AppErrorKind.unauthorized => 'sign_in_failed',
    AppErrorKind.forbidden => 'account_unavailable',
    AppErrorKind.notFound => 'profile_missing',
    AppErrorKind.network => 'network_error',
    AppErrorKind.rateLimited => 'too_many_attempts',
    _ => fallback,
  };
}

String signInFailureCode(String? code, String? statusCode) {
  if (code == 'request_timeout' ||
      statusCode == '0' ||
      (code == null && statusCode == null)) {
    return 'network_error';
  }
  final error = AuthException(
    'Authentication request failed',
    code: code,
    statusCode: statusCode,
  );
  if (code == 'email_not_confirmed') return 'email_not_confirmed';
  if (code == 'user_banned') return 'account_unavailable';
  return _authFailureCode(error);
}

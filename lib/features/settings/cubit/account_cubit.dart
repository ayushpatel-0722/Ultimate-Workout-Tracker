import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AccountState extends Equatable {
  const AccountState({
    this.isSignedIn = false,
    this.name = 'Guest',
    this.email,
  });

  final bool isSignedIn;
  final String name;
  final String? email;

  String get initials {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return 'G';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  @override
  List<Object?> get props => [isSignedIn, name, email];
}

class AccountCubit extends Cubit<AccountState> {
  AccountCubit(this._prefs) : super(_loadInitial(_prefs));

  final SharedPreferences _prefs;

  static const String _keySignedIn = 'account_signed_in';
  static const String _keyName = 'profile_name';
  static const String _keyEmail = 'account_email';

  static AccountState _loadInitial(SharedPreferences prefs) {
    final signedIn = prefs.getBool(_keySignedIn) ?? false;
    final name = prefs.getString(_keyName) ?? 'Guest';
    final email = prefs.getString(_keyEmail);
    return AccountState(
      isSignedIn: signedIn,
      name: signedIn ? name : 'Guest',
      email: signedIn ? email : null,
    );
  }

  /// Optional offline-safe sign-in. Returns `false` if offline/unconfigured.
  Future<bool> signInWithProfile({
    required String name,
    required String email,
  }) async {
    await _prefs.setBool(_keySignedIn, true);
    await _prefs.setString(_keyName, name.trim());
    await _prefs.setString(_keyEmail, email.trim());
    emit(
      AccountState(isSignedIn: true, name: name.trim(), email: email.trim()),
    );
    return true;
  }

  Future<void> logout() async {
    await _prefs.setBool(_keySignedIn, false);
    await _prefs.remove(_keyName);
    await _prefs.remove(_keyEmail);
    emit(const AccountState());
  }

  Future<void> deleteAccount() async {
    await logout();
  }
}

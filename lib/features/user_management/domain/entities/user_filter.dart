import 'package:equatable/equatable.dart';

import '../../../../core/constants/app_role.dart';

/// Kullanıcı listesinin araması ve rol filtresi (USR-R6).
class UserFilter extends Equatable {
  const UserFilter({this.emailPrefix = '', this.role});

  /// E-postanın başı; kayıtlı e-postalar gibi küçük harflidir.
  final String emailPrefix;

  /// null ise bütün roller.
  final AppRole? role;

  bool get isEmpty => emailPrefix.isEmpty && role == null;

  UserFilter withEmailPrefix(String text) => UserFilter(emailPrefix: text.trim().toLowerCase(), role: role);

  UserFilter withRole(AppRole? role) => UserFilter(emailPrefix: emailPrefix, role: role);

  @override
  List<Object?> get props => [emailPrefix, role];
}

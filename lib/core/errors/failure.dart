import 'package:equatable/equatable.dart';

/// Domain-level error. Data layer exceptions are mapped to a [Failure]
/// so presentation never depends on Firebase-specific exception types.
sealed class Failure extends Equatable {
  const Failure(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}

class ServerFailure extends Failure {
  const ServerFailure([super.message = 'Sunucu hatası oluştu.']);
}

class NetworkFailure extends Failure {
  const NetworkFailure([super.message = 'İnternet bağlantısı yok.']);
}

class AuthFailure extends Failure {
  const AuthFailure([super.message = 'Kimlik doğrulama hatası.']);
}

class PermissionFailure extends Failure {
  const PermissionFailure([super.message = 'Bu işlem için yetkiniz yok.']);
}

class NotFoundFailure extends Failure {
  const NotFoundFailure([super.message = 'Kayıt bulunamadı.']);
}

class ValidationFailure extends Failure {
  const ValidationFailure(super.message);
}

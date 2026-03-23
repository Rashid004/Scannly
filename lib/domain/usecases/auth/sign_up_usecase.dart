import '../../../data/repositories/auth_repository.dart';

class SignUpUseCase {
  final AuthRepository _repository;

  SignUpUseCase(this._repository);

  Future<void> call({
    required String email,
    required String password,
    required String name,
  }) =>
      _repository.signUp(email: email, password: password, name: name);
}

import '../repositories/pos_repository.dart';

final class StartPosSession {
  const StartPosSession(this._repository);

  final PosRepository _repository;

  PosRepository get repository => _repository;

  // TODO: Add cashier session lifecycle once shifts are introduced.
}

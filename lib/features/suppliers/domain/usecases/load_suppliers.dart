import '../repositories/suppliers_repository.dart';

final class LoadSuppliers {
  const LoadSuppliers(this._repository);

  final SuppliersRepository _repository;

  SuppliersRepository get repository => _repository;

  // TODO: Add paginated supplier loading with search normalization.
}

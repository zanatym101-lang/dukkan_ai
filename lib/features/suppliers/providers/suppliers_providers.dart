import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/repositories/suppliers_repository_impl.dart';
import '../domain/repositories/suppliers_repository.dart';
import '../domain/usecases/load_suppliers.dart';

final suppliersRepositoryProvider = Provider<SuppliersRepository>((ref) {
  return const SuppliersRepositoryImpl();
});

final loadSuppliersProvider = Provider<LoadSuppliers>((ref) {
  return LoadSuppliers(ref.watch(suppliersRepositoryProvider));
});

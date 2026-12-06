import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/data/providers.dart';
import '../../data/repositories/access_control_repository_impl.dart';
import '../../domain/entities/access_entities.dart';
import '../../domain/repositories/access_control_repository.dart';

final accessControlRepositoryProvider = Provider<AccessControlRepository>(
  (ref) => AccessControlRepositoryImpl(ref.watch(apiClientProvider)),
);

final rolesProvider = FutureProvider.autoDispose<List<AccessRole>>(
  (ref) => ref.watch(accessControlRepositoryProvider).roles(),
);

final permissionsProvider = FutureProvider.autoDispose<List<AccessPermission>>(
  (ref) => ref.watch(accessControlRepositoryProvider).permissions(),
);

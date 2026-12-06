import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/data/providers.dart';
import '../../data/repositories/user_repository_impl.dart';
import '../../domain/entities/managed_user.dart';
import '../../domain/repositories/user_repository.dart';

final userRepositoryProvider = Provider<UserRepository>(
  (ref) => UserRepositoryImpl(ref.watch(apiClientProvider)),
);

final usersProvider = FutureProvider.autoDispose<List<ManagedUser>>(
  (ref) => ref.watch(userRepositoryProvider).list(),
);

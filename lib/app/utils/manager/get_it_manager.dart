import 'package:get_it/get_it.dart';
import 'api_controller.dart';
import 'storage_manager.dart';
import '../../modules/watchlist/model/watchlist_repository.dart';
import '../../modules/watchlist/view_model/watchlist_bloc.dart';

final getIt = GetIt.instance;

Future<void> setupGetIt() async {
  // Services
  final storageManager = StorageManager();
  await storageManager.init();
  getIt.registerSingleton<StorageManager>(storageManager);
  
  getIt.registerSingleton<APIController>(APIController());

  // Repositories
  getIt.registerLazySingleton<WatchlistRepository>(() => WatchlistRepository());

  // BLoCs
  getIt.registerLazySingleton<WatchlistBloc>(
    () => WatchlistBloc(repository: getIt<WatchlistRepository>()),
  );
}

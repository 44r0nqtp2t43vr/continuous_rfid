import 'package:continuous_rfid/core/controllers/nfc_controller.dart';
import 'package:get/get.dart';
import 'package:get_it/get_it.dart';

final sl = GetIt.instance;

Future<void> initializeDependencies() async {
  // Dependencies

  // sl.registerSingleton<SharedPreferencesAsync>(SharedPreferencesAsync());

  // sl.registerSingleton<DatabaseRepository>(DatabaseRepositoryImpl());

  // sl.registerSingleton<SetupController>(SetupController());

  // Get.put<SetupController>(sl());

  sl.registerSingleton<NfcController>(NfcController());

  Get.put<NfcController>(sl());

  // UseCases

  // sl.registerSingleton<GetUserCompanyUseCase>(GetUserCompanyUseCase(sl()));

  // Blocs

  // sl.registerFactory<UserCompanyBloc>(() => UserCompanyBloc(sl(), sl()));
}

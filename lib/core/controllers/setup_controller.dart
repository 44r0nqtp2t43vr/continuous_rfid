// import 'package:get/get.dart';
// import 'package:greenship_app/config/sensitives/sensitives.dart';
// import 'package:greenship_app/injection_container.dart';
// import 'package:shared_preferences/shared_preferences.dart';

// class SetupController extends GetxController {
//   final asyncPrefs = sl<SharedPreferencesAsync>();

//   RxString serverIP = defaultServerIP.obs;

//   Future<void> loadInitialValues() async {
//     final savedServerIP = await asyncPrefs.getString('serverIP');

//     if (savedServerIP != null) {
//       serverIP.value = savedServerIP;
//     }
//   }

//   String getServerIP() {
//     return serverIP.value;
//   }

//   Future<void> setServerIP(String newServerIP) async {
//     serverIP.value = newServerIP;
//     await asyncPrefs.setString('serverIP', newServerIP);
//   }
// }

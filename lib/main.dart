import 'package:continuous_rfid/config/routes/routes.dart';
import 'package:continuous_rfid/config/theme/app_themes.dart';
import 'package:continuous_rfid/features/continuous_read/continuous_read_screen.dart';
import 'package:continuous_rfid/injection_container.dart';
import 'package:flutter/material.dart';
import 'package:nfc_manager/nfc_manager.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDependencies();
  // await sl<SetupController>().loadInitialValues();
  try {
    await NfcManager.instance.startSession(onDiscovered: (_) async {});
  } catch (e) {
    //
  } finally {
    runApp(const MainApp());
  }
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: AppThemes.lightTheme,
      debugShowCheckedModeBanner: false,
      onGenerateRoute: AppRoutes.onGenerateRoutes,
      // navigatorKey: navigatorKey,
      home: ContinuousReadScreen(),
    );
  }
}

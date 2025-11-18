import 'package:calling_app/authGateway/auth_gateway.dart';
import 'package:calling_app/controller/auth_controller.dart';
import 'package:calling_app/firebase_options.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:firebase_core/firebase_core.dart';

// Zego imports
import 'package:zego_uikit/zego_uikit.dart';
import 'package:zego_uikit_prebuilt_call/zego_uikit_prebuilt_call.dart';
import 'package:zego_uikit_signaling_plugin/zego_uikit_signaling_plugin.dart';

// Define a global navigator key so Zego can navigate to incoming call pages
final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  FirebaseDatabase.instance.setPersistenceEnabled(true);

  // Set navigator key for Zego invitation service
  ZegoUIKitPrebuiltCallInvitationService().setNavigatorKey(navigatorKey); // required for incoming call UI [web:95]

  // Enable system calling UI (important: await this to register offline call events)
  await ZegoUIKit().initLog(); // optional but recommended to init logs first [web:94]
  await ZegoUIKitPrebuiltCallInvitationService()
      .useSystemCallingUI([ZegoUIKitSignalingPlugin()]); // await per changelog [web:106]

  // Register core controllers
  Get.put(AuthController(), permanent: true);

  runApp(MyApp(navigatorKey: navigatorKey));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key, required this.navigatorKey});
  final GlobalKey<NavigatorState> navigatorKey;

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'Calling App',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      navigatorKey: navigatorKey, // register navigatorKey on MaterialApp [web:94][web:95]
      home: const AuthGateway(),
      debugShowCheckedModeBanner: false,
    );
  }
}

import 'dart:ui';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:get/get.dart';
import 'package:gwc_customer_web/controllers/providers/consultation_provider.dart';
import 'package:gwc_customer_web/controllers/providers/mpg_form_provider.dart';
import 'package:gwc_customer_web/controllers/providers/orientation_call_provider.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:html' as html;
import 'package:flutter/foundation.dart' show kIsWeb, kReleaseMode;

import 'providers/auth_provider.dart';
import 'providers/dashboard_provider.dart';
import 'controllers/providers/eval_provider.dart';
import 'controllers/providers/explanation_call_provider.dart';
import 'controllers/providers/home_remedies_provider.dart';
import 'controllers/providers/notification_provider.dart';
import 'controllers/providers/profile_provider.dart';
import 'controllers/providers/shipment_providers.dart';
import 'providers/evaluation_provider.dart';
import 'controllers/providers/meal_plan_providers.dart';
import 'services/consultation_service/consultation_service.dart';
import 'services/vlc_service/check_state.dart';
import 'splash_screen.dart';
import 'utils/app_config.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  FlutterError.onError = (FlutterErrorDetails details) {
    FlutterError.presentError(details);

    debugPrint("Flutter Error");
    debugPrint(details.exceptionAsString());
    debugPrint(details.stack.toString());
  };

  PlatformDispatcher.instance.onError = (error, stack) {
    debugPrint("Platform Error");
    debugPrint(error.toString());
    debugPrint(stack.toString());
    return true;
  };

  // ✅ disable right click only in release mode
  if (kIsWeb && kReleaseMode) {
    // ignore: undefined_prefixed_name
    html.document.onContextMenu.listen(
          (event) => event.preventDefault(),
    );
  }

  AppConfig().preferences = await SharedPreferences.getInstance();
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  @override
  Widget build(BuildContext context) {
    return FlutterSizer(builder: (context, orientation, screenType) {
      return MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => CheckState()),
          ChangeNotifierProvider(create: (_) => AuthProvider()),
          ChangeNotifierProvider(create: (_) => EvalProvider()..loadUser()),
          ChangeNotifierProvider(create: (_) => EvaluationProvider()),
          ChangeNotifierProvider(create: (_) => HomeRemediesProvider()),
          ChangeNotifierProvider(create: (_) => ConsultationProvider()),
          ChangeNotifierProvider(create: (_) => NotificationProvider()),
          ChangeNotifierProvider(create: (_) => DashboardProvider()),
          ChangeNotifierProvider(create: (_) => ProfileProvider()),
          ChangeNotifierProvider(create: (_) => ConsultationService()),
          ChangeNotifierProvider(create: (_) => ShipmentProviders()),
          ChangeNotifierProvider(create: (_) => OrientationCallProvider()),
          ChangeNotifierProvider(create: (_) => MealPlanProvider()),
          ChangeNotifierProvider(create: (_) => ExplanationCallProvider()),
          ChangeNotifierProvider(create: (_) => MpgFormProvider()),
        ],
        child: GetMaterialApp(
          supportedLocales: const [Locale("en")],
          scrollBehavior: MyCustomScrollBehavior(),
          debugShowCheckedModeBanner: false,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: const TextScaler.linear(0.9)),
            child: child ?? const SizedBox.shrink(),
          ),
          home: const SplashScreen(),
        ),
      );
    });
  }
}

class MyCustomScrollBehavior extends MaterialScrollBehavior {
  @override
  Set<PointerDeviceKind> get dragDevices => {
    PointerDeviceKind.touch,
    PointerDeviceKind.mouse,
    PointerDeviceKind.trackpad,
  };
}


/*
In main.dart we are storing DeviceId to local storage

AppConfig() will be Singleton class so than we can use this as local storage
*/

// import 'dart:io';
// import 'package:firebase_core/firebase_core.dart';
// import 'package:flutter/gestures.dart';
// import 'package:gwc_customer_web/providers/meal_plan_providers.dart';
// import 'package:url_launcher/url_launcher.dart';
// import 'package:flutter/material.dart' hide ModalBottomSheetRoute;
// import 'package:flutter/services.dart';
// import 'package:flutter_sizer/flutter_sizer.dart';
// import 'package:gwc_customer_web/splash_screen.dart';
// import 'package:provider/provider.dart';
// import 'package:shared_preferences/shared_preferences.dart';
// import 'package:get/get.dart';
// import 'services/analytics_service.dart';
// import 'services/consultation_service/consultation_service.dart';
// import 'services/vlc_service/check_state.dart';
// import 'utils/app_config.dart';
// import 'utils/http_override.dart';
//
// cacheManager() {
//   // CatcherOptions debugOptions =
//   // CatcherOptions(DialogReportMode(), [ConsoleHandler()]);
//   //
//   // /// Release configuration. Same as above, but once user accepts dialog, user will be prompted to send email with crash to support.
//   // CatcherOptions releaseOptions = CatcherOptions(DialogReportMode(), [
//   //   EmailManualHandler(["support@email.com"])
//   // ]);
//   //
//   // /// STEP 2. Pass your root widget (MyApp) along with Catcher configuration:
//   // Catcher(rootWidget: MyApp(), debugConfig: debugOptions, releaseConfig: releaseOptions);
// }
//
// void main() async {
//   WidgetsFlutterBinding.ensureInitialized();
//   // AssetsAudioPlayer.addNotificationOpenAction((notification) {
//   //   //custom action
//   //   return true; //true : handled, does not notify others listeners
//   //   //false : enable others listeners to handle it
//   // });
//
//   HttpOverrides.global = MyHttpOverrides();
//   AppConfig().preferences = await SharedPreferences.getInstance();
//   // cacheManager();
//
//   SystemChrome.setEnabledSystemUIMode(SystemUiMode.manual,
//       overlays: [SystemUiOverlay.bottom]);
//   SystemChrome.setSystemUIOverlayStyle(
//     const SystemUiOverlayStyle(statusBarColor: Colors.white10),
//   );
//   SystemChrome.setPreferredOrientations([
//     DeviceOrientation.portraitUp,
//   ]);
//
//   //***** firebase notification ******
//   await Firebase.initializeApp(
//     options: const FirebaseOptions(
//       apiKey: "AIzaSyBgy_4Mvwz8liIXN4Oyj-fgptglL1hjBYI",
//       appId: "1:40324540760:web:88eb0644c3fabf708a9d2d",
//       messagingSenderId: "40324540760",
//       projectId: "gwc-web-2a25b",
//     ),
//   ).then((value) {
//     print("firebase initialized");
//   }).onError((error, stackTrace) {
//     print("firebase initialize error: ${error}");
//   });
//
//   // await Alarm.init();
//
//   // FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);
//   // //
//   // LocalNotificationService.initialize();
//   //
//   // DependencyInjection.init();
//
//   // *****  end *************
//
//   runApp(
//   //   DevicePreview(
//   //     enabled: !kReleaseMode,
//   //     builder: (context) => const MyApp(), // Wrap your app
//   //   ),
//     const MyApp(),
//   );
// }
//
// // Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
// //   print('Handling a background message ${message.messageId}');
// //   // await Firebase.initializeApp();
// //
// //   print("message bg: ${message.data.toString()}");
// //
// //   if (message.notification != null) {
// //     print(message.notification!.title);
// //     print(message.notification!.body);
// //     print("message.data bg ${message.data}");
// //     //message.data11 {notification_type: shopping, tag_id: ,
// //     // body: Your shopping list has been uploaded. Enjoy!, title: Shopping List, user: user}
// //     // W/dy.gwc_custome(31771): Reducing the number of considered missed Gc histogram windows from 150 to 100
// //     // I/flutter (31771): message recieved: {senderId: null, category: null, collapseKey: com.fembuddy.gwc_customer, contentAvailable: false, data: {notification_type: shopping, tag_id: , body: Your shopping list has been uploaded. Enjoy!, title: Shopping List, user: user}, from: 223001521272, messageId: 0:1677744200702793%021842b3021842b3, messageType: null, mutableContent: false, notification: {title: Shopping List, titleLocArgs: [], titleLocKey: null, body: Your shopping list has been uploaded. Enjoy!, bodyLocArgs: [], bodyLocKey: null, android: {channelId: null, clickAction: null, color: null, count: null, imageUrl: null, link: null, priority: 0, smallIcon: null, sound: default, ticker: null, tag: null, visibility: 0}, apple: null, web: null}, sentTime: 1677744200683, threadId: null, ttl: 2419200}
// //     // I/flutter (31771): Notification Message: {senderId: null, category: null, collapseKey: com.fembuddy.gwc_customer, contentAvailable: false, data: {notification_type: shopping, tag_id: , body: Your shopping list has been uploaded. Enjoy!, title: Shopping List, user: user}, from: 223001521272, messageId: 0:1677744200702793%021842b3021842b3, messageType: null, mutableContent: false, notification: {title: Shopping List, titleLocArgs: [], titleLocKey: null, body: Your shopping list has been uploaded. Enjoy!, bodyLocArgs: [], bodyLocKey: null, android: {channelId: null, clickAction: null, color: null, count: null, imageUrl: null, link: null, priority: 0, smallIcon: null, sound: default, ticker: null, tag: null, visibility: 0}, apple: null, web: null}, sentTime: 1677744200683, threadId: null, ttl: 2419200}
// //
// //     LocalNotificationService.createanddisplaynotification(message);
// //   } else {
// //     LocalNotificationService().showQBNotification(message);
// //   }
// // }
//
// // void main() async{
// //   WidgetsFlutterBinding.ensureInitialized();
// //   HttpOverrides.global = new MyHttpOverrides();
// //   AppConfig().preferences = await SharedPreferences.getInstance();
// //
// //   // CatcherOptions debugOptions =
// //   // CatcherOptions(DialogReportMode(), [ConsoleHandler()]);
// //   //
// //   // /// Release configuration. Same as above, but once user accepts dialog, user will be prompted to send email with crash to support.
// //   // CatcherOptions releaseOptions = CatcherOptions(DialogReportMode(), [
// //   //   EmailManualHandler(["support@email.com"])
// //   // ]);
// //   //
// //   // /// STEP 2. Pass your root widget (MyApp) along with Catcher configuration:
// //   // Catcher(rootWidget: MyApp(), debugConfig: debugOptions, releaseConfig: releaseOptions);
// //
// //   SystemChrome.setEnabledSystemUIMode(SystemUiMode.manual, overlays: [SystemUiOverlay.bottom]);
// //   SystemChrome.setSystemUIOverlayStyle(
// //     const SystemUiOverlayStyle(statusBarColor: Colors.black26),
// //   );
// //   await SystemChrome.setPreferredOrientations(
// //     [DeviceOrientation.portraitUp],
// //   );
// //   //***** firebase notification ******
// //   await Firebase.initializeApp();
// //
// //   // await FirebaseMessaging.instance.setForegroundNotificationPresentationOptions(
// //   //   alert: true,
// //   //   badge: true,
// //   //   sound: true,
// //   // );
// //   //
// //   // await FirebaseMessaging.instance.getToken();
// //   //
// //   // FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);
// //   // final fcmToken = await FirebaseMessaging.instance.getToken();
// //
// //   // LocalNotificationService.initialize();
// //
// //
// //   // print("fcmToken: $fcmToken");
// //   runApp(
// //     DevicePreview(
// //       enabled: !kReleaseMode,
// //       builder: (context) => const MyApp(), // Wrap your app
// //     ),
// //   );
// // }
//
// class MyApp extends StatefulWidget {
//   const MyApp({Key? key}) : super(key: key);
//
//   @override
//   State<MyApp> createState() => _MyAppState();
// }
//
// class _MyAppState extends State<MyApp> {
//   final _pref = AppConfig().preferences;
//
//   @override
//   void initState() {
//     _pref!.setInt("started", DateTime.now().millisecondsSinceEpoch);
//     super.initState();
//     storeLastLogin();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return FlutterSizer(builder: (context, orientation, screenType) {
//       return MultiProvider(
//         providers: [
//           ChangeNotifierProvider(create: (_) => CheckState()),
//           ChangeNotifierProvider(create: (_) => ConsultationService()),
//           ChangeNotifierProvider(create: (_) => MealPlanProvider()),
//           // ChangeNotifierProvider(create: (_) => DrinkWaterController()),
//           // ChangeNotifierProvider(create: (_) => UvDeskService()),
//         ],
//         child: GetMaterialApp(
//           supportedLocales: const [
//             Locale("en"),
//           ],
//           // localizationsDelegates: [
//
//           //   CountryLocalizations.delegate, /// THIS IS FOR COUNTRY CODE PICKER
//           // ],
//           scrollBehavior: MyCustomScrollBehavior(),
//           debugShowCheckedModeBanner: false,
//           builder: (BuildContext context, Widget? child) => MediaQuery(
//             data: MediaQuery.of(context)
//                 .copyWith(textScaler: const TextScaler.linear(0.9)),
//             child: child ?? const SizedBox.shrink(),
//           ),
//           navigatorObservers: [
//             AnalyticsService().getAnalyticsObserver(),
//           ],
//           // routes: {
//           //   '/splash': (_) => const SplashScreen(),
//           //   '/login': (_) => const ExistingUser(),
//           // },
//           // onGenerateRoute: router.generateRoute,
//           // initialRoute: '/',
//           // routes: <String, WidgetBuilder>{
//           //   '/': (BuildContext context) => const SplashScreen(),
//           // },
//           // onUnknownRoute: (settings) {
//           //   return MaterialPageRoute(
//           //       builder: (BuildContext context) => const SplashScreen(),);
//           // },
//           home: const SplashScreen(),
//           // shortcuts: {
//           //   LogicalKeySet(LogicalKeyboardKey.control, LogicalKeyboardKey.keyD):
//           //       const SaveIntent(),
//           // },
//           // actions: {
//           //   SaveIntent:
//           //       CallbackAction(onInvoke: (Intent intent) => _saveData()),
//           //   // CustomButtonTapIntent: CallbackAction(
//           //   //     onInvoke: (Intent intent) => _handleCustomButtonTap()),
//           // },
//         ),
//       );
//     });
//   }
//
//   void _saveData() async {
//     print('Data saved');
//     String url = "https://m.gutandhealth.com/";
//
//     if (await canLaunchUrl(Uri.parse(url ?? ''))) {
//       launch(url ?? '');
//       Navigator.pop(context);
//     } else {
//       // can't launch url, there is some error
//       throw "Could not launch $url";
//     }
//   }
//
//   void _handleCustomButtonTap() async {
//     String url = "https://m.gutandhealth.com/";
//
//     if (await canLaunchUrl(Uri.parse(url ?? ''))) {
//       launch(url ?? '');
//       Navigator.pop(context);
//     } else {
//       // can't launch url, there is some error
//       throw "Could not launch $url";
//     }
//   }
//
//   /// if user has loggedIn than making auto logout after 7 days
//   void storeLastLogin() {
//     if (_pref!.getInt(AppConfig.last_login) == null) {
//       _pref!
//           .setInt(AppConfig.last_login, DateTime.now().millisecondsSinceEpoch);
//     } else {
//       int date = _pref!.getInt(AppConfig.last_login)!;
//       print(date);
//       DateTime prev = DateTime.fromMillisecondsSinceEpoch(date);
//       print(prev);
//       print('difference time: ${calculateDifference(prev)}');
//       if (calculateDifference(prev) == -7) {
//         _pref!.setBool(AppConfig.isLogin, false);
//       }
//     }
//   }
//
//   int calculateDifference(DateTime date) {
//     DateTime now = DateTime.now();
//     return DateTime(date.year, date.month, date.day)
//         .difference(DateTime(now.year, now.month, now.day))
//         .inDays;
//   }
// }
//
// class SaveIntent extends Intent {
//   const SaveIntent();
// }
//
// class CustomButtonTapIntent extends Intent {
//   const CustomButtonTapIntent();
// }
//
// class MyCustomScrollBehavior extends MaterialScrollBehavior {
//   // Override behavior methods and getters like dragDevices
//   @override
//   Set<PointerDeviceKind> get dragDevices => {
//         PointerDeviceKind.touch,
//         PointerDeviceKind.mouse,
//       };
// }

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:receive_sharing_intent/receive_sharing_intent.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'services/notification_service.dart';
import 'app/app_theme.dart';
import 'core/network/api_client.dart';
import 'core/storage/storage_manager.dart';
import 'core/utils/navigation_service.dart';
import 'services/auth_service.dart';
import 'services/history_service.dart';
import 'services/qr_service.dart';
import 'services/order_service.dart';
import 'services/product_service.dart';
import 'viewmodels/login_view_model.dart';
import 'viewmodels/register_view_model.dart';
import 'viewmodels/home_view_model.dart';
import 'viewmodels/history_view_model.dart';
import 'viewmodels/update_password_view_model.dart';
import 'viewmodels/profile_view_model.dart';
import 'viewmodels/qr_view_model.dart';
import 'viewmodels/order_view_model.dart';
import 'viewmodels/product_view_model.dart';
import 'viewmodels/address_view_model.dart';
import 'viewmodels/splash_view_model.dart';
import 'services/address_service.dart';
import 'services/notification_api_service.dart';
import 'services/mobile_log_service.dart';
import 'viewmodels/notifications_view_model.dart';
import 'viewmodels/support_view_model.dart';
import 'services/support_service.dart';
import 'services/banner_service.dart';
import 'services/game_service.dart';
import 'viewmodels/banner_view_model.dart';
import 'viewmodels/forgot_password_view_model.dart';
import 'viewmodels/reset_password_view_model.dart';
import 'services/welcome_bonus_service.dart';
import 'viewmodels/welcome_bonus_view_model.dart';
import 'viewmodels/game_view_model.dart';
import 'package:upgrader/upgrader.dart';
import 'views/login/login_view.dart';
import 'views/home/home_view.dart';
import 'views/qr_scanner/qr_share_process_view.dart';
import 'services/referral_service.dart';
import 'viewmodels/referral_view_model.dart';
import 'services/badge_service.dart';
import 'viewmodels/badge_view_model.dart';
import 'services/campaign_service.dart';
import 'viewmodels/campaigns_view_model.dart';
import 'services/gift_service.dart';
import 'viewmodels/gift_view_model.dart';
import 'views/splash/splash_view.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Storage initialize
  await StorageManager.init();

  // Firebase initialize
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    await NotificationService().init();
  } catch (e) {
    debugPrint("Firebase initialization failed: $e");
  }

  // App de dönme olmasın (Lock orientation to portrait)
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Dependency Injection setup for initial check
  final apiClient = ApiClient();
  final authService = AuthService(apiClient);

  // Check shared files (Intent)
  List<SharedMediaFile> sharedFiles = [];
  try {
    sharedFiles = await ReceiveSharingIntent.instance.getInitialMedia();
  } catch (e) {
    debugPrint("Shared intent error: $e");
  }

  Widget initialView = const LoginView();

  // Check token
  final token = StorageManager.getToken();
  if (token != null) {
    apiClient.setToken(token);
    final result = await authService.fetchMe();
    if (result.isSuccess) {
      initialView = const HomeView();
    } else {
      // Token invalid or expired
      await StorageManager.deleteToken();
      apiClient.clearToken();
    }
  }

  // Eğer paylaşım ile gelindiyse, initialView'ı override et
  if (sharedFiles.isNotEmpty) {
    initialView = QrShareProcessView(sharedFiles: sharedFiles);
  }

  runApp(
    MyApp(
      apiClient: apiClient,
      authService: authService,
      initialView: initialView,
    ),
  );
}

class MyApp extends StatefulWidget {
  final ApiClient apiClient;
  final AuthService authService;
  final Widget initialView;

  const MyApp({
    super.key,
    required this.apiClient,
    required this.authService,
    required this.initialView,
  });

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late StreamSubscription _intentDataStreamSubscription;

  @override
  void initState() {
    super.initState();
    // Uygulama hafıdayken (background/active) gelen paylaşımları dinle
    _intentDataStreamSubscription = ReceiveSharingIntent.instance
        .getMediaStream()
        .listen(
          (List<SharedMediaFile> value) {
            if (value.isNotEmpty) {
              // NavigationService ile yönlendir
              NavigationService.navigatorKey.currentState?.push(
                MaterialPageRoute(
                  builder: (_) => QrShareProcessView(sharedFiles: value),
                ),
              );
            }
          },
          onError: (err) {
            debugPrint("getIntentDataStream error: $err");
          },
        );
  }

  @override
  void dispose() {
    _intentDataStreamSubscription.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final historyService = HistoryService(widget.apiClient);
    final qrService = QrService(widget.apiClient);
    final orderService = OrderService(widget.apiClient);
    final productService = ProductService(widget.apiClient);
    final addressService = AddressService(widget.apiClient);
    final notificationApiService = NotificationApiService(widget.apiClient);
    final mobileLogService = MobileLogService(widget.apiClient);
    final supportService = SupportService(widget.apiClient);
    final bannerService = BannerService(widget.apiClient);
    final welcomeBonusService = WelcomeBonusService(widget.apiClient);
    final gameService = GameService(widget.apiClient);
    final referralService = ReferralService(widget.apiClient);
    final badgeService = BadgeService(widget.apiClient);
    final campaignService = CampaignService(widget.apiClient);
    final giftService = GiftService(widget.apiClient);

    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => LoginViewModel(widget.authService),
        ),
        ChangeNotifierProvider(
          create: (_) =>
              RegisterViewModel(widget.authService, mobileLogService),
        ),
        ChangeNotifierProvider(
          create: (_) => HomeViewModel(widget.authService),
        ),
        ChangeNotifierProvider(create: (_) => HistoryViewModel(historyService)),
        ChangeNotifierProvider(
          create: (_) => UpdatePasswordViewModel(widget.authService),
        ),
        ChangeNotifierProvider(
          create: (_) => ProfileViewModel(widget.authService),
        ),
        ChangeNotifierProvider(
          create: (_) => QrViewModel(qrService, mobileLogService),
        ),
        ChangeNotifierProvider(create: (_) => OrderViewModel(orderService)),
        ChangeNotifierProvider(
          create: (_) => ProductViewModel(productService, orderService),
        ),
        ChangeNotifierProvider(create: (_) => AddressViewModel(addressService)),
        ChangeNotifierProvider(
          create: (_) => NotificationsViewModel(notificationApiService),
        ),
        ChangeNotifierProvider(create: (_) => SupportViewModel(supportService)),
        ChangeNotifierProvider(
          create: (_) => BannerViewModel(bannerService, productService),
        ),
        ChangeNotifierProvider(create: (_) => SplashViewModel()),
        ChangeNotifierProvider(
          create: (_) => ForgotPasswordViewModel(widget.authService),
        ),
        ChangeNotifierProvider(
          create: (_) => ResetPasswordViewModel(widget.authService),
        ),
        ChangeNotifierProvider(
          create: (_) => WelcomeBonusViewModel(welcomeBonusService),
        ),
        ChangeNotifierProvider(
          create: (_) => GameViewModel(widget.authService, gameService),
        ),
        ChangeNotifierProvider(
          create: (_) => ReferralViewModel(referralService),
        ),
        ChangeNotifierProvider(create: (_) => BadgeViewModel(badgeService)),
        ChangeNotifierProvider(
          create: (_) => CampaignsViewModel(campaignService),
        ),
        ChangeNotifierProvider(create: (_) => GiftViewModel(giftService)),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        navigatorKey: NavigationService.navigatorKey,
        title: 'DryUsta',
        theme: AppTheme.lightTheme,
        locale: const Locale('tr', 'TR'),
        supportedLocales: const [Locale('tr', 'TR'), Locale('en', 'US')],
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        builder: (context, child) {
          return GestureDetector(
            // Klavye kapanma kolaylığı (Dismiss keyboard on tap)
            onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
            child: MediaQuery(
              // Sistem ayarlarında yazı boyutu ve kalın metin olanları varsayılana döndür (Ignore system font and bold settings)
              data: MediaQuery.of(
                context,
              ).copyWith(textScaler: TextScaler.noScaling, boldText: false),
              child: child!,
            ),
          );
        },
        home: UpgradeAlert(
          navigatorKey: NavigationService.navigatorKey,
          upgrader: Upgrader(
            languageCode: 'tr',
            messages: UpgraderMessages(code: 'tr'),
            countryCode: 'tr',
            durationUntilAlertAgain: const Duration(days: 1),
          ),
          dialogStyle: UpgradeDialogStyle.material,
          showIgnore: false,
          showLater: true,
          barrierDismissible: false,
          child: SplashView(destination: widget.initialView),
        ),
      ),
    );
  }
}

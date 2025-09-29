import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:maidmate/Family_member/signUp.dart';
import 'package:provider/provider.dart';
import 'Controller/auth_provider.dart';
import 'Resetpassword_screens/EnterEmailScreen.dart';
import 'Resetpassword_screens/new_password_screen.dart';
import 'Payment Gateway/book_pay.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:app_links/app_links.dart';
import 'package:flutter_stripe/flutter_stripe.dart';
import 'Screens/selection.dart';
import 'config/api_keys.dart';

Future<void> main() async {
  await _setup();
  await Supabase.initialize(
    url: ApiKeys.supabaseUrl,
    anonKey: ApiKeys.supabaseAnonKey,
  );
  runApp(MyApp());
}

Future<void> _setup() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Only initialize Stripe on mobile platforms
  if (!kIsWeb) {
    try {
      Stripe.publishableKey = ApiKeys.stripePublishKey;
      print(
        'Stripe initialized with key: ${ApiKeys.stripePublishKey.substring(0, 20)}...',
      );
    } catch (e) {
      print('Error initializing Stripe: $e');
    }
  }
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  StreamSubscription? _sub;
  final _appLinks = AppLinks();

  @override
  void initState() {
    super.initState();
    _handleIncomingLinks();
  }

  void _handleIncomingLinks() {
    // Only handle app links on mobile platforms
    if (!kIsWeb) {
      _sub = _appLinks.uriLinkStream.listen(
        (Uri? uri) {
          if (uri != null && uri.host == 'reset' && mounted) {
            Navigator.pushNamed(context, '/new-password');
          }
        },
        onError: (err) {
          print('Error handling link: $err');
        },
      );
    }
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => AuthProvider(),
      child: MaterialApp(
        title: 'Maidmate Flutter',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(primarySwatch: Colors.deepPurple),
        home: SignUp(),
        // home: Selections(),
        routes: {
          '/enter-email': (context) => EnterEmailScreen(),
          '/new-password': (context) => NewPasswordScreen(),
          '/payment': (context) => const PaymentGateway(),
        },
      ),
    );
  }
}

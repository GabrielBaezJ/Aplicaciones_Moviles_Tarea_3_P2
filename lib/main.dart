import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'models/user_model.dart';
import 'routes/app_routes.dart';
import 'services/auth_service.dart';
import 'services/notification_services.dart';
import 'services/order_service.dart';
import 'services/product_service.dart';
import 'viewmodels/auth_viewmodel.dart';
import 'viewmodels/cart_viewmodel.dart';
import 'viewmodels/order_viewmodel.dart';
import 'viewmodels/product_viewmodel.dart';
import 'views/cart_view.dart';
import 'views/home_view.dart';
import 'views/login_view.dart';
import 'views/orders_view.dart';
import 'views/profile_view.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(
    MultiProvider(
      providers: [
        Provider(create: (_) => AuthViewModel(AuthService())),
        Provider(create: (_) => ProductViewModel(ProductService())),
        ChangeNotifierProvider(create: (_) => CartViewModel()),
        Provider<NotificationService>(
          create: (_) => NotificationServiceUnavailable(),
        ),
        Provider(
          create: (context) => OrderViewModel(
            OrderService(),
            context.read<NotificationService>(),
          ),
        ),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) => StreamBuilder<UserModel?>(
    stream: context.read<AuthViewModel>().session,
    builder: (context, snapshot) {
      final user = snapshot.data;
      return MaterialApp(
        key: ValueKey(user?.uid),
        title: 'Cafetería',
        home: snapshot.hasError
            ? const Scaffold(
                body: Center(child: Text('No se pudo verificar la sesión.')),
              )
            : snapshot.connectionState == ConnectionState.waiting
            ? const Scaffold(body: Center(child: CircularProgressIndicator()))
            : user == null
            ? const LoginView()
            : HomeView(user: user),
        routes: {
          if (user != null) ...{
            AppRoutes.profile: (_) => ProfileView(user),
            AppRoutes.cart: (_) => CartView(userId: user.uid),
            AppRoutes.orders: (_) => OrdersView(userId: user.uid),
          },
        },
      );
    },
  );
}

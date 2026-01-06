import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';

// Import Providers
import 'booking_provider.dart';
import 'user_provider.dart';
import 'hall_provider.dart';

// Import Screens
import 'screens/login_screen.dart';
import 'screens/guest_page.dart';
import 'screens/register_screen.dart';
import 'screens/hall_selection_screen.dart';
import 'screens/admin_dashboard.dart';
import 'screens/event_hall_manager.dart';
import 'screens/admin_hall_editor.dart';
import 'screens/admin_manage_booking.dart';
import 'screens/booking_flow.dart';
import 'screens/summary_screen.dart';
import 'screens/booking_success.dart';
import 'screens/booking_history.dart';

void main() async {
  // Ensures Flutter engine is ready before Firebase starts
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase with your newly fixed web options
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => BookingProvider()),
        ChangeNotifierProvider(create: (_) => UserProvider()),
        ChangeNotifierProvider(create: (_) => HallProvider()),
      ],
      child: const EventApp(),
    ),
  );
}

// --- ROUTER CONFIGURATION (Original Routes Retained) ---
final GoRouter _router = GoRouter(
  initialLocation: '/',
  routes: [
    // --- PUBLIC ROUTES ---
    GoRoute(path: '/', builder: (context, state) => const GuestPage()),
    GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
    GoRoute(path: '/register', builder: (context, state) => const RegisterScreen()),

    // --- USER ROUTES ---
    GoRoute(path: '/user-home', builder: (context, state) => const HallSelectionScreen(isGuest: false)),
    GoRoute(path: '/history', builder: (context, state) => const BookingHistoryScreen()),

    // Booking Flow
    GoRoute(
      path: '/details/:hallName',
      builder: (context, state) {
        final name = state.pathParameters['hallName'] ?? "Hall";
        return BookingFlow(hallName: name);
      },
    ),
    GoRoute(path: '/summary', builder: (context, state) => const SummaryScreen()),
    GoRoute(path: '/booking-success', builder: (context, state) => const BookingSuccessScreen()),

    // --- ADMIN ROUTES ---
    GoRoute(path: '/admin', builder: (context, state) => const AdminDashboard()),
    GoRoute(path: '/admin/hall-manager', builder: (context, state) => const EventHallManager()),
    GoRoute(path: '/admin/bookings', builder: (context, state) => const AdminBookingManager()),

    // Editing Specific Hall Details
    GoRoute(
      path: '/admin/edit-hall/:hallTitle',
      builder: (context, state) {
        final hallTitle = state.pathParameters['hallTitle'] ?? "";
        return AdminHallEditor(hallTitle: hallTitle);
      },
    ),
  ],
);

class EventApp extends StatelessWidget {
  const EventApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      routerConfig: _router,
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        fontFamily: 'Serif',
        useMaterial3: true,
      ),
    );
  }
}
import 'dart:async'; // For TimeoutException
import 'package:ecommerce_app/providers/cart_provider.dart';
import 'package:ecommerce_app/screens/auth_wrapper.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:provider/provider.dart';
import 'firebase_options.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_fonts/google_fonts.dart'; // 1. ADD THIS IMPORT (Module 19)

// 2. --- PROFESSIONAL E-COMMERCE COLOR PALETTE ---
// Primary: Modern Teal/Blue (Trust, Professional, Modern)
const Color kPrimaryBlue = Color(0xFF2563EB);      // Modern blue (trust & security)
const Color kPrimaryDark = Color(0xFF1E40AF);      // Darker blue for hover states
const Color kPrimaryLight = Color(0xFF3B82F6);     // Lighter blue for accents

// Secondary: Complementary colors
const Color kSecondaryTeal = Color(0xFF14B8A6);    // Teal accent (fresh, modern)
const Color kAccentOrange = Color(0xFFF97316);     // Orange for CTAs (urgency, action)

// Neutral colors
const Color kDarkGray = Color(0xFF1F2937);        // Dark text
const Color kMediumGray = Color(0xFF6B7280);      // Secondary text
const Color kLightGray = Color(0xFFF3F4F6);       // Light backgrounds
const Color kWhite = Color(0xFFFFFFFF);           // Pure white
const Color kOffWhite = Color(0xFFFAFAFA);        // Slightly off-white background

// Status colors
const Color kSuccessGreen = Color(0xFF10B981);     // Success messages
const Color kErrorRed = Color(0xFFEF4444);        // Error messages
const Color kWarningYellow = Color(0xFFF59E0B);    // Warning messages
// --- END OF COLOR PALETTE ---

void main() async {
  // 1. Preserve splash screen
  WidgetsBinding widgetsBinding = WidgetsFlutterBinding.ensureInitialized();
  FlutterNativeSplash.preserve(widgetsBinding: widgetsBinding);
  
  // 2. Initialize Firebase with error handling and timeout
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform, 
    ).timeout(
      const Duration(seconds: 10),
      onTimeout: () {
        print('Firebase initialization timeout - continuing anyway');
        throw TimeoutException('Firebase init timeout');
      },
    );
  } catch (e) {
    print('Firebase initialization error: $e');
    // Continue anyway - the app will show error in AuthWrapper
  }

  // 3. Set web persistence (non-blocking, can fail silently)
  try {
    await FirebaseAuth.instance.setPersistence(Persistence.LOCAL);
  } catch (e) {
    print('Persistence setting error: $e');
    // Continue anyway
  }

  // 4. Create CartProvider instance
  final cartProvider = CartProvider();
  
  // 5. Initialize auth listener (non-blocking)
  cartProvider.initializeAuthListener();

  // 6. Run the app
  runApp(
    ChangeNotifierProvider.value(
      value: cartProvider,
      child: const MyApp(),
    ),
  );
  
  // 7. Remove splash screen after first frame is rendered
  // This ensures the app UI is ready before removing splash
  WidgetsBinding.instance.addPostFrameCallback((_) {
    FlutterNativeSplash.remove();
  });
}

// Part 2: MyApp Widget
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'eCommerce App',
      
      // 1. --- PROFESSIONAL E-COMMERCE THEME ---
      theme: ThemeData(
        // 2. Set the main color scheme
        colorScheme: ColorScheme(
          brightness: Brightness.light,
          primary: kPrimaryBlue,           // Main brand color
          onPrimary: kWhite,                // Text on primary
          secondary: kSecondaryTeal,        // Secondary accent
          onSecondary: kWhite,              // Text on secondary
          tertiary: kAccentOrange,          // CTA/action color
          onTertiary: kWhite,                // Text on tertiary
          error: kErrorRed,                  // Error color
          onError: kWhite,                   // Text on error
          surface: kWhite,                   // Card/surface color
          onSurface: kDarkGray,              // Main text color
          background: kOffWhite,             // App background
          onBackground: kDarkGray,           // Text on background
          surfaceVariant: kLightGray,        // Light surfaces
          onSurfaceVariant: kMediumGray,     // Secondary text
        ),
        useMaterial3: true,
        
        // 3. Set the background color for all screens
        scaffoldBackgroundColor: kOffWhite,

        // 4. --- APPLY THE GOOGLE FONT ---
        // Using Inter for modern, clean look (great for e-commerce)
        textTheme: GoogleFonts.interTextTheme(
          Theme.of(context).textTheme.copyWith(
            displayLarge: GoogleFonts.inter(
              color: kDarkGray,
              fontWeight: FontWeight.bold,
            ),
            displayMedium: GoogleFonts.inter(
              color: kDarkGray,
              fontWeight: FontWeight.bold,
            ),
            displaySmall: GoogleFonts.inter(
              color: kDarkGray,
              fontWeight: FontWeight.w600,
            ),
            headlineMedium: GoogleFonts.inter(
              color: kDarkGray,
              fontWeight: FontWeight.w600,
            ),
            bodyLarge: GoogleFonts.inter(
              color: kDarkGray,
            ),
            bodyMedium: GoogleFonts.inter(
              color: kMediumGray,
            ),
          ),
        ),

        // 5. --- GLOBAL BUTTON STYLE ---
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: kPrimaryBlue,      // Trust-building blue
            foregroundColor: kWhite,            // White text
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            elevation: 2,
          ),
        ),
        
        // Primary button style (for important actions)
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            backgroundColor: kAccentOrange,     // Orange for CTAs (urgency)
            foregroundColor: kWhite,
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),

        // 6. --- GLOBAL TEXT FIELD STYLE ---
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: kWhite,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.grey[300]!),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.grey[300]!),
          ),
          labelStyle: TextStyle(color: kMediumGray),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: kPrimaryBlue, width: 2.0),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: kErrorRed, width: 1.5),
          ),
        ),

        // 7. --- GLOBAL CARD STYLE ---
        cardTheme: CardThemeData(
          elevation: 2,                        // Subtle shadow for depth
          color: kWhite,                        // White cards
          shadowColor: Colors.black.withOpacity(0.1),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16), // More rounded for modern look
          ),
          clipBehavior: Clip.antiAlias,
          margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        ),
        
        // 8. --- GLOBAL APPBAR STYLE ---
        appBarTheme: AppBarTheme(
          backgroundColor: kWhite,              // Clean white AppBar
          foregroundColor: kDarkGray,           // Dark text/icons
          elevation: 1,                         // Subtle shadow
          centerTitle: true,
          shadowColor: Colors.black.withOpacity(0.05),
          titleTextStyle: GoogleFonts.inter(
            color: kDarkGray,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        
        // 9. --- CHIP THEME (for category filters) ---
        chipTheme: ChipThemeData(
          backgroundColor: kLightGray,
          selectedColor: kPrimaryBlue,
          labelStyle: GoogleFonts.inter(
            color: kDarkGray,
            fontWeight: FontWeight.w500,
          ),
          secondaryLabelStyle: GoogleFonts.inter(
            color: kWhite,
            fontWeight: FontWeight.w600,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
        ),
        
        // 10. --- BADGE THEME ---
        badgeTheme: const BadgeThemeData(
          backgroundColor: kAccentOrange,       // Orange for notifications
          textColor: kWhite,
        ),
      ),
      // --- END OF NEW THEME ---

      home: const AuthWrapper(), 
    );
  }
}
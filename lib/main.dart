import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'providers/app_provider.dart';
import 'screens/add_edit_screens.dart';
import 'screens/home_screen.dart';
import 'screens/installments_screen.dart';
import 'screens/shared_screen.dart';
import 'screens/subscriptions_screen.dart';

void main() {
  runApp(const SuscripcionesApp());
}

class SuscripcionesApp extends StatelessWidget {
  const SuscripcionesApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => AppProvider()..cargar(),
      child: MaterialApp(
        title: 'Control de Suscripciones',
        debugShowCheckedModeBanner: false,
        themeMode: ThemeMode.dark,
        darkTheme: ThemeData(
          useMaterial3: true,
          brightness: Brightness.dark,
          colorScheme: const ColorScheme.dark(
            primary: Color(0xFF2ECC71),
            secondary: Color(0xFF3498DB),
            surface: Color(0xFF1E1E2E),
          ),
          scaffoldBackgroundColor: const Color(0xFF12121A),
          cardTheme: const CardThemeData(
            color: Color(0xFF1E1E2E),
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.all(Radius.circular(16)),
            ),
          ),
          appBarTheme: const AppBarTheme(
            backgroundColor: Color(0xFF12121A),
            elevation: 0,
            centerTitle: false,
          ),
          floatingActionButtonTheme: const FloatingActionButtonThemeData(
            backgroundColor: Color(0xFF2ECC71),
            foregroundColor: Colors.white,
          ),
          inputDecorationTheme: InputDecorationTheme(
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            filled: true,
          ),
        ),
        home: const PantallaPrincipal(),
        routes: {
          AddSubscriptionScreen.ruta: (_) => const AddSubscriptionScreen(),
          AddInstallmentScreen.ruta: (_) => const AddInstallmentScreen(),
          AddSharedExpenseScreen.ruta: (_) =>
              const AddSharedExpenseScreen(),
        },
      ),
    );
  }
}

class PantallaPrincipal extends StatefulWidget {
  const PantallaPrincipal({super.key});

  @override
  State<PantallaPrincipal> createState() => _PantallaPrincipalState();
}

class _PantallaPrincipalState extends State<PantallaPrincipal> {
  int _indice = 0;

  static const List<Widget> _pantallas = [
    HomeScreen(),
    SubscriptionsScreen(),
    InstallmentsScreen(),
    SharedScreen(),
  ];

  static const List<String> _titulos = [
    'Inicio',
    'Suscripciones',
    'Plazos',
    'Compartidos',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_titulos[_indice])),
      body: _pantallas[_indice],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _indice,
        onTap: (i) => setState(() => _indice = i),
        type: BottomNavigationBarType.fixed,
        selectedItemColor: const Color(0xFF2ECC71),
        unselectedItemColor: Colors.grey,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Inicio',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.subscriptions),
            label: 'Suscripciones',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.credit_card),
            label: 'Plazos',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.group),
            label: 'Compartidos',
          ),
        ],
      ),
    );
  }
}

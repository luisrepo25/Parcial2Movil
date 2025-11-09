import 'package:flutter/material.dart';
import 'package:smartsales_app/screen/client/carrito/carritoScreen.dart';
import 'package:smartsales_app/screen/client/catalogo/catalogoScreen.dart';
import 'package:smartsales_app/screen/client/notificaciones/notificationScreen.dart';
import 'package:smartsales_app/screen/client/perfil/perfilScreen.dart';

class HomeClientScreen extends StatefulWidget {
  @override
  State<HomeClientScreen> createState() => _HomeClientScreenState();
}

class _HomeClientScreenState extends State<HomeClientScreen> {
  int _currentIndex = 0;

  final List<Widget> _pages = [
    CatalogoScreen(),
    CarritoScreen(),
    NotificationScreen(),
    PerfilScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pages[_currentIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) {
          setState(() => _currentIndex = index);
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Catalogo',
          ),
          NavigationDestination(
            icon: Icon(Icons.shopping_bag_outlined),
            selectedIcon: Icon(Icons.shopping_bag),
            label: 'Carrito',
          ),
          NavigationDestination(
            icon: Icon(Icons.notifications_active_outlined),
            selectedIcon: Icon(Icons.notifications_active),
            label: 'Notificaciones',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Perfil',
          ),
        ],
      ),
    );
  }
}

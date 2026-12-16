import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../widgets/bottom_nav.dart';
import '../cart/cart_screen.dart';
import '../favoritos/favoritos_screen.dart';
import '../historial/historial_screen.dart';
import '../perfil/perfil_screen.dart';
import 'home_screen.dart';
import 'tab_provider.dart';

/// Bottom navigation shell: Inicio · Historial · Carrito · Favoritos · Perfil.
class MainShell extends ConsumerWidget {
  const MainShell({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final int index = ref.watch(selectedTabProvider);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        body: IndexedStack(
          index: index,
          children: const [
            HomeScreen(),
            HistorialScreen(),
            CartScreen(),
            FavoritosScreen(),
            PerfilScreen(),
          ],
        ),
        bottomNavigationBar: const BottomNav(),
      ),
    );
  }
}

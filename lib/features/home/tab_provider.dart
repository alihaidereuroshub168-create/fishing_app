import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Selected bottom navigation tab: 0 Inicio, 1 Historial, 2 Carrito,
/// 3 Favoritos, 4 Perfil.
final selectedTabProvider = NotifierProvider<TabNotifier, int>(TabNotifier.new);

class TabNotifier extends Notifier<int> {
  @override
  int build() => 0;

  void select(int index) => state = index;
}

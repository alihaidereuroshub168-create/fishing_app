import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/api/api_client.dart';
import '../features/favoritos/favoritos_provider.dart';
import '../features/historial/orders_provider.dart';

enum AppLanguage { en, fr }

/// App language (en / fr), saved in shared_preferences.
final languageProvider = NotifierProvider<LanguageNotifier, AppLanguage>(
  LanguageNotifier.new,
);

class LanguageNotifier extends Notifier<AppLanguage> {
  static const String _key = 'app_language';

  @override
  AppLanguage build() {
    _restore();
    return AppLanguage.en;
  }

  Future<void> _restore() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String? saved = prefs.getString(_key);
    if (saved == AppLanguage.fr.name) {
      state = AppLanguage.fr;
      ApiClient.instance.language = 'fr';
    }
  }

  Future<void> setLanguage(AppLanguage lang) async {
    state = lang;
    ApiClient.instance.language = lang.name;
    // Reload API data so names come in the new language.
    ref.invalidate(favoritosProvider);
    ref.invalidate(ordersProvider);
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, lang.name);
  }
}

/// UI strings. `_t('English', 'Français')` picks by current language.
class L10n {
  const L10n(this.lang);

  final AppLanguage lang;

  String _t(String en, String fr) => lang == AppLanguage.en ? en : fr;

  // Common
  String get retry => _t('Retry', 'Réessayer');
  String get cancel => _t('Cancel', 'Annuler');
  String get save => _t('Save', 'Enregistrer');
  String get language => _t('Language', 'Langue');

  // Welcome
  String get welcomeButton => _t('LOG IN', 'SE CONNECTER');

  // Login
  String get email => _t('Email', 'E-mail');
  String get password => _t('Password', 'Mot de passe');
  String get loginButton => _t('LOG IN', 'SE CONNECTER');
  String get loggingIn => _t('LOGGING IN...', 'CONNEXION...');
  String get forgotPassword =>
      _t('Forgot your password?', 'Mot de passe oublié ?');
  String get noAccount =>
      _t("Don't have an account? Sign up", 'Pas de compte ? Créer un compte');
  String get enterEmail => _t('Enter your email', 'Entre ton e-mail');
  String get invalidEmail =>
      _t('Enter a valid email', 'Entre un e-mail valide');
  String get enterPassword =>
      _t('Enter your password', 'Entre ton mot de passe');

  // Register
  String get registerTitle => _t('Create account', 'Créer un compte');
  String get registerSubtitle => _t(
    'Register your restaurant to place orders.',
    'Enregistre ton restaurant pour passer des commandes.',
  );
  String get name => _t('Name', 'Nom');
  String get restaurant => _t('Restaurant', 'Restaurant');
  String get address => _t('Address', 'Adresse');
  String get registerButton => _t('SIGN UP', "S'INSCRIRE");
  String get registering => _t('CREATING...', 'CRÉATION...');
  String get completeAllFields =>
      _t('Complete all fields', 'Remplis tous les champs');
  String get passwordMin6 => _t(
    'Password must be at least 6 characters',
    'Le mot de passe doit contenir au moins 6 caractères',
  );

  // Forgot password
  String get forgotTitle => _t('Recover password', 'Récupérer le mot de passe');
  String get forgotSubtitle => _t(
    "We'll send a 6-digit code to your email.",
    'Nous enverrons un code à 6 chiffres à ton e-mail.',
  );
  String get codeLabel => _t('6-digit code', 'Code à 6 chiffres');
  String get newPassword => _t('New password', 'Nouveau mot de passe');
  String get sendCode => _t('SEND CODE', 'ENVOYER LE CODE');
  String get sending => _t('SENDING...', 'ENVOI...');
  String get changePassword => _t('CHANGE PASSWORD', 'CHANGER LE MOT DE PASSE');
  String get saving => _t('SAVING...', 'ENREGISTREMENT...');
  String get useAnotherEmail =>
      _t('Use another email', 'Utiliser un autre e-mail');
  String recoveryCodeDemo(String code) =>
      _t('Recovery code (demo): $code', 'Code de récupération (démo) : $code');
  String get codeSentGeneric => _t(
    'If the email exists, you will receive a code',
    "Si l'e-mail existe, tu recevras un code",
  );
  String get enter6DigitCode =>
      _t('Enter the 6-digit code', 'Entre le code à 6 chiffres');
  String get passwordUpdated =>
      _t('Password updated', 'Mot de passe mis à jour');

  // Home
  String get orderTitle => _t('Place your order', 'Passe ta commande');
  String get search => _t('Search', 'Rechercher');
  String get frescos => _t('Fresh', 'Frais');
  String get congelados => _t('Frozen', 'Congelés');
  String get pescados => _t('Fish', 'Poissons');
  String get mariscos => _t('Seafood', 'Fruits de mer');
  String get sectionFrescos => _t('FRESH', 'FRAIS');
  String get sectionCongelados => _t('FROZEN', 'CONGELÉS');

  // Bottom nav + screen titles
  String get navHome => _t('Home', 'Accueil');
  String get navHistory => _t('History', 'Historique');
  String get navCart => _t('Cart', 'Panier');
  String get navFavorites => _t('Favorites', 'Favoris');
  String get navProfile => _t('Profile', 'Profil');
  String get historyTitle => _t('HISTORY', 'HISTORIQUE');
  String get cartTitle => _t('CART', 'PANIER');
  String get favoritesTitle => _t('FAVORITES', 'FAVORIS');
  String get profileTitle => _t('PROFILE', 'PROFIL');

  // Cart
  String get deliveryDetails => _t('DELIVERY DETAILS', 'DÉTAILS DE LIVRAISON');
  String get date => _t('Date', 'Date');
  String get today => _t("Today", "Aujourd'hui");
  String get tomorrow => _t('Tomorrow', 'Demain');
  String get local => _t('Branch', 'Agence');
  String get timeSlot => _t('Time slot', 'Créneau horaire');
  String get comment => _t('Comment', 'Commentaire');
  String get commentHint =>
      _t('Add a note for your order', 'Ajoute une note pour ta commande');
  String get placeOrder => _t('Place order', 'Passer la commande');
  String get placing => _t('SENDING...', 'ENVOI...');
  String get cartEmpty => _t('Your cart is empty', 'Ton panier est vide');
  String get addProducts => _t('Add products', 'Ajouter des produits');
  String get addNote => _t('Add note', 'Ajouter une note');
  String get editNote => _t('Edit note', 'Modifier la note');
  String get noteDialogTitle => _t('Product note', 'Note du produit');
  String get noteHint =>
      _t('e.g. without head, well cleaned', 'ex. : sans tête, bien nettoyé');
  String get orderPlaced => _t('Order placed', 'Commande enregistrée');
  String get deliveryLoadError => _t(
    'Could not load delivery data',
    'Impossible de charger les données de livraison',
  );
  String summary(int products, int units) {
    final String p = products == 1
        ? _t('1 product', '1 produit')
        : _t('$products products', '$products produits');
    final String u = units == 1
        ? _t('1 unit', '1 unité')
        : _t('$units units', '$units unités');
    return '$p · $u';
  }

  // History
  String statusLabel(String status) {
    if (status == 'registrado') return _t('Registered', 'Enregistré');
    return status;
  }

  String get noOrders => _t('No orders yet', 'Aucune commande pour l’instant');
  String orderLine(String date) => _t('Order: $date', 'Commande : $date');
  String deliveryLine(String text) =>
      _t('Delivery: $text', 'Livraison : $text');
  String noteLine(String note) => _t('Note: $note', 'Note : $note');

  // Favorites
  String get addToCart => _t('Add to cart', 'Ajouter au panier');
  String get favoriteRemoved => _t('Favorite removed', 'Favori supprimé');

  // Profile
  String get restaurantLabel => _t('Restaurant', 'Restaurant');
  String get myOrders => _t('My orders', 'Mes commandes');
  String get editProfile => _t('Edit profile', 'Modifier le profil');
  String get logout => _t('Log out', 'Se déconnecter');
  String roleLabel(String role) {
    if (role == 'cliente') return _t('Client', 'Client');
    return role.isEmpty ? role : role[0].toUpperCase() + role.substring(1);
  }
}

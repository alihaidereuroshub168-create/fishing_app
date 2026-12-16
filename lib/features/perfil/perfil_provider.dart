import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/user.dart';
import '../auth/session_provider.dart';

/// Logged-in user from the current session.
final userProvider = Provider<User?>((ref) => ref.watch(sessionProvider).user);

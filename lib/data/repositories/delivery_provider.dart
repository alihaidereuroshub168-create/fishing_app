import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../api/api_client.dart';
import '../models/delivery_slot.dart';

/// Delivery locals from GET /api/locals.
final localsProvider = FutureProvider<List<Local>>((ref) async {
  final dynamic data = await ApiClient.instance.get('/api/locals');
  final List<dynamic> raw = (data['locals'] as List?) ?? const [];
  return raw.map((e) => Local.fromJson(e as Map<String, dynamic>)).toList();
});

/// Delivery time slots from GET /api/time-slots.
final timeSlotsProvider = FutureProvider<List<TimeSlot>>((ref) async {
  final dynamic data = await ApiClient.instance.get('/api/time-slots');
  final List<dynamic> raw = (data['timeSlots'] as List?) ?? const [];
  return raw.map((e) => TimeSlot.fromJson(e as Map<String, dynamic>)).toList();
});

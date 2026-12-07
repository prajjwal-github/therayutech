import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:therayu_user/models/notification_model.dart';
import 'package:therayu_user/services/api_service.dart';
import 'package:therayu_user/services/appointment_service.dart';

class NotificationsNotifier extends StateNotifier<AsyncValue<List<NotificationModel>>> {
  NotificationsNotifier() : super(const AsyncValue.loading()) {
    _load();
    _timer = Timer.periodic(const Duration(seconds: 30), (_) => _load());
  }

  Timer? _timer;
  final _api = ApiService();

  Future<void> _load() async {
    try {
      final userId = await AppointmentService().getUserId();
      final raw = await _api.getNotifications(userId);
      if (mounted) {
        state = AsyncValue.data(raw.map(NotificationModel.fromJson).toList());
      }
    } catch (e, st) {
      if (mounted) state = AsyncValue.error(e, st);
    }
  }

  Future<void> markRead(int userId, int notifId) async {
    await _api.markNotificationRead(userId, notifId);
    state = state.whenData(
      (list) => list.map((n) => n.id == notifId ? n.copyWith(isRead: true) : n).toList(),
    );
  }

  Future<void> refresh() => _load();

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}

final notificationsProvider =
    StateNotifierProvider<NotificationsNotifier, AsyncValue<List<NotificationModel>>>(
  (ref) => NotificationsNotifier(),
);

final unreadCountProvider = Provider<int>((ref) {
  return ref.watch(notificationsProvider).maybeWhen(
        data: (list) => list.where((n) => !n.isRead).length,
        orElse: () => 0,
      );
});

/// Controls which bottom nav tab is active. Update this from anywhere to switch tabs.
final selectedTabProvider = StateProvider<int>((ref) => 0);

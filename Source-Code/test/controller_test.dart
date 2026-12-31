import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:helpria/models/help_request.dart';
import 'package:helpria/providers/helpria_controller.dart';
import 'package:helpria/services/local_storage_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('initializes with seeded requests and supports create, offer, withdraw, resolve', () async {
    final prefs = await SharedPreferences.getInstance();
    final controller = HelpriaController(
      storage: LocalStorageService(preferences: prefs),
    );
    await controller.initialize();

    expect(controller.isLoading, isFalse);
    expect(controller.requests, isNotEmpty);

    // Create request
    final created = await controller.createRequest(
      title: 'Need jump-start cable',
      description: 'Car battery died near Block C parking lot this morning.',
      category: HelpCategory.transport,
      urgency: HelpUrgency.high,
      neighborhood: 'Greenview Heights',
      timeframe: 'Today, 11 AM',
    );
    expect(controller.myRequests.any((r) => r.id == created.id), isTrue);

    // Bookmark toggle
    await controller.toggleBookmark(created.id);
    expect(controller.isBookmarked(created.id), isTrue);
    await controller.toggleBookmark(created.id);
    expect(controller.isBookmarked(created.id), isFalse);

    // Offer help on another neighbor's open request
    final target = controller.requests.firstWhere(
      (r) => r.requesterId != controller.profile.id && r.status == RequestStatus.open,
    );
    await controller.submitOffer(
      requestId: target.id,
      message: 'I can help within 20 minutes.',
    );
    expect(controller.hasActiveOfferFromMe(target.id), isTrue);
    expect(controller.findRequestById(target.id)?.status, RequestStatus.inProgress);

    // Withdraw restores status to open when no other active offers exist
    await controller.withdrawMyOffer(target.id);
    expect(controller.hasActiveOfferFromMe(target.id), isFalse);
    expect(controller.findRequestById(target.id)?.status, RequestStatus.open);

    // Resolve own request
    await controller.updateRequestStatus(created.id, RequestStatus.completed);
    expect(controller.findRequestById(created.id)?.status, RequestStatus.completed);

    // Flag a request
    await controller.flagRequest(
      requestId: target.id,
      reason: 'Duplicate request',
    );
    expect(controller.isFlagged(target.id), isTrue);

    // Settings update persists
    await controller.updateSettings(
      controller.settings.copyWith(themeMode: ThemeMode.dark),
    );
    expect(controller.settings.themeMode, ThemeMode.dark);
  });

  test('filters by search, category, urgency, and openOnly', () async {
    final prefs = await SharedPreferences.getInstance();
    final controller = HelpriaController(
      storage: LocalStorageService(preferences: prefs),
    );
    await controller.initialize();

    controller.setCategoryFilter(HelpCategory.medical);
    expect(
      controller.filteredRequests.every((r) => r.category == HelpCategory.medical),
      isTrue,
    );

    controller.clearFilters();
    controller.setSearchQuery('tarpaulin');
    expect(controller.filteredRequests.length, 1);

    controller.clearFilters();
    controller.setOpenOnly(true);
    expect(
      controller.filteredRequests.every((r) => r.status == RequestStatus.open),
      isTrue,
    );
  });
}

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:helpria/models/app_settings.dart';
import 'package:helpria/models/help_offer.dart';
import 'package:helpria/models/help_request.dart';
import 'package:helpria/models/user_profile.dart';

void main() {
  group('HelpRequest serialization', () {
    test('round-trips toJson and fromJson accurately', () {
      final now = DateTime.utc(2026, 12, 31, 10, 30);
      final original = HelpRequest(
        id: 'req-1',
        title: 'Pick up medicine',
        description: 'Need pickup from pharmacy before evening.',
        category: HelpCategory.medical,
        urgency: HelpUrgency.urgent,
        status: RequestStatus.open,
        neighborhood: 'Greenview Heights',
        timeframe: 'Today 6 PM',
        requesterId: 'u-1',
        requesterName: 'Meena R.',
        createdAt: now,
        contactNote: 'Leave at lobby',
      );

      final decoded = HelpRequest.fromJson(original.toJson());
      expect(decoded.id, original.id);
      expect(decoded.title, original.title);
      expect(decoded.category, HelpCategory.medical);
      expect(decoded.urgency, HelpUrgency.urgent);
      expect(decoded.status, RequestStatus.open);
      expect(decoded.contactNote, 'Leave at lobby');
      expect(decoded.createdAt, now);
    });

    test('exposes exactly three workflow statuses and migrates legacy resolved', () {
      expect(
        RequestStatus.workflowStatuses.map((s) => s.label).toList(),
        ['Open', 'In Progress', 'Completed'],
      );
      expect(RequestStatus.fromName('resolved'), RequestStatus.completed);
    });

    test('throws FormatException when id or title missing', () {
      expect(
        () => HelpRequest.fromJson({'title': 'Only title'}),
        throwsFormatException,
      );
      expect(
        () => HelpRequest.fromJson({'id': 'req-1', 'title': '  '}),
        throwsFormatException,
      );
    });
  });

  group('HelpOffer serialization', () {
    test('round-trips correctly', () {
      final offer = HelpOffer(
        id: 'off-1',
        requestId: 'req-1',
        helperId: 'h-1',
        helperName: 'Karthik',
        message: 'Happy to help after 5 PM.',
        status: OfferStatus.accepted,
        createdAt: DateTime.utc(2026, 12, 31, 9),
      );
      final decoded = HelpOffer.fromJson(offer.toJson());
      expect(decoded.id, 'off-1');
      expect(decoded.requestId, 'req-1');
      expect(decoded.status, OfferStatus.accepted);
    });
  });

  group('UserProfile and AppSettings', () {
    test('falls back safely on invalid JSON fields', () {
      final profile = UserProfile.fromJson({'displayName': '', 'skills': 'bad'});
      expect(profile.displayName, UserProfile.defaultProfile.displayName);
      expect(profile.skills, UserProfile.defaultProfile.skills);

      final settings = AppSettings.fromJson({'themeMode': 'invalid_mode'});
      expect(settings.themeMode, ThemeMode.system);
      expect(settings.urgentAlertsEnabled, isTrue);
    });
  });
}

import '../models/help_offer.dart';
import '../models/help_request.dart';

abstract final class SeedData {
  static List<HelpRequest> initialRequests({DateTime? now}) {
    final base = now ?? DateTime.now();
    return [
      HelpRequest(
        id: 'req-101',
        title: 'Pick up prescription from Apollo Pharmacy',
        description:
            'Recovering from a sprained ankle and unable to drive today. '
            'Need a neighbor to pick up a paid prescription slip from Apollo '
            'Pharmacy near the main bus stop and drop it at Block B lobby.',
        category: HelpCategory.medical,
        urgency: HelpUrgency.urgent,
        status: RequestStatus.open,
        neighborhood: 'Greenview Heights',
        timeframe: 'Today, before 7:00 PM',
        requesterId: 'neighbor-meena',
        requesterName: 'Meena R.',
        createdAt: base.subtract(const Duration(minutes: 28)),
        contactNote: 'Leave at Block B reception; call via intercom 204.',
      ),
      HelpRequest(
        id: 'req-102',
        title: 'Weekly grocery drop for senior couple',
        description:
            'Looking for someone visiting the Sunday farmers market who can '
            'pick up fresh vegetables, milk, and rice (list ready, prepaid cash '
            'on delivery at the gate).',
        category: HelpCategory.groceries,
        urgency: HelpUrgency.medium,
        status: RequestStatus.inProgress,
        neighborhood: 'Greenview Heights',
        timeframe: 'This weekend',
        requesterId: 'neighbor-rajan',
        requesterName: 'Rajan & Lakshmi',
        createdAt: base.subtract(const Duration(hours: 3)),
        contactNote: 'Gate 2, Sunrise Apartments.',
      ),
      HelpRequest(
        id: 'req-103',
        title: 'Quick ride to railway station early morning',
        description:
            'My usual cab cancelled for a 6:15 AM train. Need a carpool ride '
            'from Oak Park Junction to Central Station with one medium suitcase. '
            'Happy to share fuel costs.',
        category: HelpCategory.transport,
        urgency: HelpUrgency.high,
        status: RequestStatus.open,
        neighborhood: 'Oak Park',
        timeframe: 'Tomorrow, 5:30 AM',
        requesterId: 'neighbor-arjun',
        requesterName: 'Arjun K.',
        createdAt: base.subtract(const Duration(hours: 5)),
        contactNote: 'Meet outside Oak Park Coffee Roasters.',
      ),
      HelpRequest(
        id: 'req-104',
        title: 'Fix loose kitchen tap washer',
        description:
            'Our sink tap has a slow drip and I do not have a wrench set. '
            'If a handy neighbor can spare 20 minutes to tighten or swap the '
            'washer, tea and snacks are on me.',
        category: HelpCategory.repairs,
        urgency: HelpUrgency.low,
        status: RequestStatus.open,
        neighborhood: 'Lakeview Colony',
        timeframe: 'Any evening this week',
        requesterId: 'neighbor-priya',
        requesterName: 'Priya S.',
        createdAt: base.subtract(const Duration(hours: 14)),
      ),
      HelpRequest(
        id: 'req-105',
        title: 'Evening math homework help (Class 8)',
        description:
            'Looking for a college student or volunteer who can walk through '
            'linear equations and basic geometry for one hour twice a week at '
            'the community library.',
        category: HelpCategory.tutoring,
        urgency: HelpUrgency.medium,
        status: RequestStatus.open,
        neighborhood: 'Cedar Street',
        timeframe: 'Tue & Thu, 5:00 PM',
        requesterId: 'neighbor-kavita',
        requesterName: 'Kavita M.',
        createdAt: base.subtract(const Duration(days: 1, hours: 2)),
        contactNote: 'Public reading room, Ground Floor.',
      ),
      HelpRequest(
        id: 'req-106',
        title: 'Check-in & tea visit for elderly neighbor',
        description:
            'My father stays alone while I travel for work. Looking for a kind '
            'neighbor nearby to drop by for 30 minutes to chat and help check '
            'his phone charger.',
        category: HelpCategory.elderlyCare,
        urgency: HelpUrgency.high,
        status: RequestStatus.completed,
        neighborhood: 'Greenview Heights',
        timeframe: 'Completed yesterday',
        requesterId: 'neighbor-divya',
        requesterName: 'Divya N.',
        createdAt: base.subtract(const Duration(days: 2)),
        updatedAt: base.subtract(const Duration(hours: 18)),
      ),
      HelpRequest(
        id: 'req-107',
        title: 'Temporary dry shelter tarpaulin needed',
        description:
            'Heavy wind tore the shed sheet near our backyard water pump. '
            'Looking to borrow a spare tarpaulin sheet for two days until '
            'replacement arrives.',
        category: HelpCategory.emergency,
        urgency: HelpUrgency.urgent,
        status: RequestStatus.open,
        neighborhood: 'Maple Avenue',
        timeframe: 'As soon as possible',
        requesterId: 'neighbor-suresh',
        requesterName: 'Suresh P.',
        createdAt: base.subtract(const Duration(minutes: 55)),
        contactNote: 'Near Maple Park East Gate.',
      ),
    ];
  }

  static List<HelpOffer> initialOffers({DateTime? now}) {
    final base = now ?? DateTime.now();
    return [
      HelpOffer(
        id: 'off-201',
        requestId: 'req-102',
        helperId: 'neighbor-karthik',
        helperName: 'Karthik V.',
        message: 'Heading to the market around 9 AM Sunday and happy to bring everything on your list.',
        status: OfferStatus.accepted,
        createdAt: base.subtract(const Duration(hours: 2)),
      ),
      HelpOffer(
        id: 'off-202',
        requestId: 'req-106',
        helperId: 'neighbor-anita',
        helperName: 'Anita D.',
        message: 'I dropped by this evening — he is doing great and his charger is working now.',
        status: OfferStatus.completed,
        createdAt: base.subtract(const Duration(days: 1)),
      ),
    ];
  }
}

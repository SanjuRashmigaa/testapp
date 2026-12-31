import 'package:flutter_test/flutter_test.dart';
import 'package:helpria/utils/validators.dart';

void main() {
  group('Validators', () {
    test('validates request title length', () {
      expect(Validators.validateTitle(''), isNotNull);
      expect(Validators.validateTitle('Hi'), isNotNull);
      expect(Validators.validateTitle('Grocery pickup needed'), isNull);
    });

    test('validates description length', () {
      expect(Validators.validateDescription('Too short'), isNotNull);
      expect(
        Validators.validateDescription('Need help carrying two grocery bags upstairs.'),
        isNull,
      );
    });

    test('validates neighborhood and timeframe', () {
      expect(Validators.validateNeighborhood('  '), isNotNull);
      expect(Validators.validateNeighborhood('Oak Park'), isNull);
      expect(Validators.validateTimeframe(''), isNotNull);
      expect(Validators.validateTimeframe('Tomorrow morning'), isNull);
    });

    test('validates offer message', () {
      expect(Validators.validateOfferMessage('ok'), isNotNull);
      expect(Validators.validateOfferMessage('I can stop by at 6 PM!'), isNull);
    });

    test('allows empty optional contact note', () {
      expect(Validators.validateContactNote(''), isNull);
      expect(Validators.validateContactNote('Meet at gate 2'), isNull);
    });

    test('validates profile name', () {
      expect(Validators.validateDisplayName('A'), isNotNull);
      expect(Validators.validateDisplayName('Sanju'), isNull);
    });
  });
}

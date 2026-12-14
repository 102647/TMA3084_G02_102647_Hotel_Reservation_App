
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hotel_reservation_app/main.dart';

void main() {
  Future<void> openBookingForm(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1400, 1600);
    tester.view.devicePixelRatio = 1;

    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const HotelReservationApp());
  }

  testWidgets('AC1 - Empty form displays validation errors',
      (WidgetTester tester) async {
    await openBookingForm(tester);

    await tester.ensureVisible(find.byKey(const Key('reserveButton')));
    await tester.tap(find.byKey(const Key('reserveButton')));
    await tester.pumpAndSettle();

    expect(find.text('Please enter your name'), findsOneWidget);
    expect(find.text('Please enter your email'), findsOneWidget);
    expect(find.text('Please enter your phone number'), findsOneWidget);
    expect(find.text('Choose a check-in date'), findsOneWidget);
    expect(find.text('Please accept the hotel policy'), findsOneWidget);
  });

  testWidgets('AC2 - Invalid phone number displays an error',
      (WidgetTester tester) async {
    await openBookingForm(tester);

    await tester.enterText(
      find.byKey(const Key('guestNameField')),
      'Alex Tan',
    );

    await tester.enterText(
      find.byKey(const Key('emailField')),
      'alex@example.com',
    );

    await tester.enterText(
      find.byKey(const Key('phoneField')),
      '12345',
    );

    await tester.ensureVisible(find.byKey(const Key('reserveButton')));
    await tester.tap(find.byKey(const Key('reserveButton')));
    await tester.pumpAndSettle();

    expect(
      find.text('Use 10 or 11 digits, numbers only'),
      findsOneWidget,
    );
  });

  testWidgets('AC3 - Short name displays an error',
      (WidgetTester tester) async {
    await openBookingForm(tester);

    await tester.enterText(
      find.byKey(const Key('guestNameField')),
      'Al',
    );

    await tester.enterText(
      find.byKey(const Key('emailField')),
      'alex@example.com',
    );

    await tester.enterText(
      find.byKey(const Key('phoneField')),
      '0123456789',
    );

    await tester.ensureVisible(find.byKey(const Key('reserveButton')));
    await tester.tap(find.byKey(const Key('reserveButton')));
    await tester.pumpAndSettle();

    expect(
      find.text('Name must have at least 3 characters'),
      findsOneWidget,
    );
  });

  testWidgets('AC4 - Valid booking opens the room list',
      (WidgetTester tester) async {
    await openBookingForm(tester);

    await tester.enterText(
      find.byKey(const Key('guestNameField')),
      'Alex Tan',
    );

    await tester.enterText(
      find.byKey(const Key('emailField')),
      'alex@example.com',
    );

    await tester.enterText(
      find.byKey(const Key('phoneField')),
      '0123456789',
    );

    await tester.tap(find.byKey(const Key('checkInButton')));
    await tester.pumpAndSettle();

    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('policyCheckbox')));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.byKey(const Key('reserveButton')));
    await tester.tap(find.byKey(const Key('reserveButton')));
    await tester.pumpAndSettle();

    expect(find.text('Choose Your Room'), findsOneWidget);
    expect(find.text('Available Rooms'), findsOneWidget);
  });

  testWidgets('AC5 - Name error disappears after entering valid name',
      (WidgetTester tester) async {
    await openBookingForm(tester);

    await tester.ensureVisible(find.byKey(const Key('reserveButton')));
    await tester.tap(find.byKey(const Key('reserveButton')));
    await tester.pumpAndSettle();

    expect(find.text('Please enter your name'), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('guestNameField')),
      'Alex Tan',
    );

    await tester.pumpAndSettle();

    expect(find.text('Please enter your name'), findsNothing);
  });

   testWidgets('AC6 - Guest and room preferences can be changed',
      (WidgetTester tester) async {
    await openBookingForm(tester);

    // Change number of guests
    await tester.ensureVisible(find.byKey(const Key('guestSlider')));

    final sliderBefore = tester.widget<Slider>(
      find.byKey(const Key('guestSlider')),
    );

    await tester.drag(
      find.byKey(const Key('guestSlider')),
      const Offset(100, 0),
    );
    await tester.pumpAndSettle();

    final sliderAfter = tester.widget<Slider>(
      find.byKey(const Key('guestSlider')),
    );

    expect(sliderAfter.value, isNot(sliderBefore.value));

    // Change room preference
    await tester.ensureVisible(find.byKey(const Key('roomDropdown')));
    await tester.tap(find.byKey(const Key('roomDropdown')));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Family Room').last);
    await tester.pumpAndSettle();

    expect(find.text('Family Room'), findsOneWidget);

    // Toggle breakfast
    await tester.ensureVisible(find.byKey(const Key('breakfastSwitch')));
    await tester.tap(find.byKey(const Key('breakfastSwitch')));
    await tester.pumpAndSettle();

    expect(
      tester.widget<SwitchListTile>(
        find.byKey(const Key('breakfastSwitch')),
      ).value,
      true,
    );
  });
}

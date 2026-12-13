import 'package:flutter_test/flutter_test.dart';
import 'package:sixam_mart/helper/chat_trip_helper.dart';

void main() {
  test('splits the trip line from the reason and the custom message', () {
    final parsed = ChatTripHelper.parse('Trip ID: #100571\nNeed to change the phone number for delivery.\nJcjcjcj', 'Trip ID');
    expect(parsed?.tripId, 100571);
    expect(parsed?.text, 'Need to change the phone number for delivery.\nJcjcjcj');
  });

  test('a trip with a reason and an empty custom message leaves just the reason', () {
    final parsed = ChatTripHelper.parse('Trip ID: #100571\nDelivery address need to change\n', 'Trip ID');
    expect(parsed?.tripId, 100571);
    expect(parsed?.text, 'Delivery address need to change');
  });

  test('a message that is only the trip line has no text', () {
    final parsed = ChatTripHelper.parse('Trip ID: #7', 'Trip ID');
    expect(parsed?.tripId, 7);
    expect(parsed?.text, '');
  });

  test('other messages are left alone', () {
    expect(ChatTripHelper.parse(null, 'Trip ID'), isNull);
    expect(ChatTripHelper.parse('Need to change the phone number for delivery.', 'Trip ID'), isNull);
    expect(ChatTripHelper.parse('Please check Trip ID: #55 for me', 'Trip ID'), isNull);
    expect(ChatTripHelper.parse('Trip ID: #abc\nhello', 'Trip ID'), isNull);
  });

  test('matches the label of the current language', () {
    expect(ChatTripHelper.parse('رحلة: #12\nمرحبا', 'رحلة')?.tripId, 12);
    expect(ChatTripHelper.parse('Trip ID: #12\nhello', 'رحلة'), isNull);
  });

  test('a label with special characters is matched literally', () {
    expect(ChatTripHelper.parse('Trip (ID): #3\nhi', 'Trip (ID)')?.tripId, 3);
  });
}

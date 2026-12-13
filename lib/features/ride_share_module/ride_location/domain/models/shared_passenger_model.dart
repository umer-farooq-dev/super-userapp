class SharedPassenger {
  String? rideRequestId;
  String? customerId;
  String name = '';
  String image = '';
  String pickupAddress = '';

  SharedPassenger.fromJson(Map<String, dynamic> json) {
    rideRequestId = json['ride_request_id']?.toString();
    final Map<String, dynamic>? customer = json['customer'];
    customerId = customer?['id']?.toString();
    name = '${customer?['f_name'] ?? ''} ${customer?['l_name'] ?? ''}'.trim();
    image = customer?['image_full_url']?.toString() ?? '';
    pickupAddress = json['pickup_address']?.toString() ?? '';
  }
}

// SUMMARY
// One passenger of a shared ride, parsed from the ride's passengers list. Holds the passenger's
// own ride id, customer id, name, profile image and pickup address.

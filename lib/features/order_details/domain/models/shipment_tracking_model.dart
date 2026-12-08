/// Shiprocket shipment tracking of an order (GET /api/v1/customer/order/shipment-tracking).
class ShipmentTrackingModel {
  final bool hasShipment;
  final String? courierName;
  final String? awb;
  final String statusKey;
  final String? statusLabel;
  final String? expectedDelivery; // yyyy-MM-dd
  final String? trackingUrl;
  final List<ShipmentTrackingEvent> events;

  ShipmentTrackingModel({
    required this.hasShipment,
    this.courierName,
    this.awb,
    this.statusKey = 'other',
    this.statusLabel,
    this.expectedDelivery,
    this.trackingUrl,
    this.events = const [],
  });

  factory ShipmentTrackingModel.fromJson(Map<String, dynamic> json) {
    return ShipmentTrackingModel(
      hasShipment: json['has_shipment'] == true,
      courierName: json['courier_name']?.toString(),
      awb: json['awb']?.toString(),
      statusKey: json['status_key']?.toString() ?? 'other',
      statusLabel: json['status_label']?.toString(),
      expectedDelivery: json['expected_delivery']?.toString(),
      trackingUrl: json['tracking_url']?.toString(),
      events: (json['events'] as List? ?? [])
          .whereType<Map>()
          .map((e) => ShipmentTrackingEvent.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
    );
  }
}

class ShipmentTrackingEvent {
  final String statusKey;
  final String? statusLabel;
  final String? location;
  final String? time; // yyyy-MM-dd HH:mm:ss

  ShipmentTrackingEvent({this.statusKey = 'other', this.statusLabel, this.location, this.time});

  factory ShipmentTrackingEvent.fromJson(Map<String, dynamic> json) {
    return ShipmentTrackingEvent(
      statusKey: json['status_key']?.toString() ?? 'other',
      statusLabel: json['status_label']?.toString(),
      location: json['location']?.toString(),
      time: json['time']?.toString(),
    );
  }
}

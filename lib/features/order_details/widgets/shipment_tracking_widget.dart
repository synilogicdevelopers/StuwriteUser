import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:stuwrite_user/data/datasource/remote/dio/dio_client.dart';
import 'package:stuwrite_user/di_container.dart' as di;
import 'package:stuwrite_user/features/auth/controllers/auth_controller.dart';
import 'package:stuwrite_user/features/order_details/domain/models/shipment_tracking_model.dart';
import 'package:stuwrite_user/localization/language_constrants.dart';
import 'package:stuwrite_user/utill/app_constants.dart';
import 'package:stuwrite_user/utill/custom_themes.dart';
import 'package:stuwrite_user/utill/dimensions.dart';
import 'package:url_launcher/url_launcher.dart';

/// Shiprocket shipment card on the order details screen: courier, AWB, status, expected delivery,
/// the status updates so far and a "Track Shipment" button (opens the courier tracking page).
/// Loads its own data and shows nothing until the order has a shipment with an AWB.
class ShipmentTrackingWidget extends StatefulWidget {
  final int orderId;
  final String? phone; // given on the guest "Track order" screen
  const ShipmentTrackingWidget({super.key, required this.orderId, this.phone});

  @override
  State<ShipmentTrackingWidget> createState() => _ShipmentTrackingWidgetState();
}

class _ShipmentTrackingWidgetState extends State<ShipmentTrackingWidget> {
  ShipmentTrackingModel? _tracking;
  bool _showAll = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final guestId = Provider.of<AuthController>(context, listen: false).getGuestToken() ?? '';
      final phone = Uri.encodeQueryComponent(widget.phone ?? '');
      final response = await di.sl<DioClient>().get(
          '${AppConstants.shipmentTrackingUri}${widget.orderId}&guest_id=$guestId&phone_number=$phone');
      if (!mounted) return;
      if (response.statusCode == 200 && response.data is Map) {
        setState(() => _tracking = ShipmentTrackingModel.fromJson(Map<String, dynamic>.from(response.data)));
      }
    } catch (_) {
      // no shipment card when tracking can't be loaded
    }
  }

  /// Translated text for a status key, or the English label from the server.
  String _status(String key, String? label) {
    final translated = getTranslated('shipment_status_$key', context);
    return (translated == null || translated == 'shipment_status_$key') ? (label ?? key) : translated;
  }

  String _date(String? value, String pattern) {
    if (value == null || value.isEmpty) return '';
    try {
      return DateFormat(pattern).format(DateTime.parse(value));
    } catch (_) {
      return value;
    }
  }

  @override
  Widget build(BuildContext context) {
    final tracking = _tracking;
    if (tracking == null || !tracking.hasShipment) return const SizedBox.shrink();

    final theme = Theme.of(context);
    final textColor = theme.textTheme.bodyLarge?.color;
    final isDone = tracking.statusKey == 'delivered';
    final isBad = const ['returning', 'returned', 'cancelled', 'delivery_attempted'].contains(tracking.statusKey);
    final chipColor = isDone ? const Color(0xFF15803D) : isBad ? const Color(0xFFB45309) : theme.primaryColor;
    final events = _showAll ? tracking.events : tracking.events.take(4).toList();

    return Container(
      margin: const EdgeInsets.only(bottom: Dimensions.paddingSizeSmall),
      padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
      decoration: BoxDecoration(
        color: theme.cardColor,
        boxShadow: [BoxShadow(color: theme.hintColor.withValues(alpha: 0.12), spreadRadius: 1, blurRadius: 8)],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Container(
            width: 38, height: 38,
            decoration: BoxDecoration(color: theme.primaryColor.withValues(alpha: 0.08), shape: BoxShape.circle),
            child: Icon(Icons.local_shipping_outlined, color: theme.primaryColor, size: 20),
          ),
          const SizedBox(width: Dimensions.paddingSizeSmall),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(getTranslated('shipment_tracking', context) ?? 'Shipment tracking',
                  style: robotoBold.copyWith(fontSize: Dimensions.fontSizeLarge, color: textColor)),
              const SizedBox(height: 2),
              Text('${tracking.courierName ?? ''} · ${getTranslated('awb', context) ?? 'AWB'}: ${tracking.awb ?? ''}',
                  style: titilliumRegular.copyWith(fontSize: Dimensions.fontSizeSmall, color: theme.hintColor)),
            ]),
          ),
        ]),
        const SizedBox(height: Dimensions.paddingSizeSmall),

        Row(children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(color: chipColor.withValues(alpha: 0.10), borderRadius: BorderRadius.circular(20)),
            child: Text(_status(tracking.statusKey, tracking.statusLabel),
                style: titilliumSemiBold.copyWith(fontSize: Dimensions.fontSizeSmall, color: chipColor)),
          ),
          const SizedBox(width: Dimensions.paddingSizeSmall),
          if (tracking.expectedDelivery != null)
            Expanded(
              child: Text('${getTranslated('expected_delivery', context) ?? 'Expected delivery'}: ${_date(tracking.expectedDelivery, 'd MMM yyyy')}',
                  style: titilliumRegular.copyWith(fontSize: Dimensions.fontSizeSmall, color: textColor),
                  overflow: TextOverflow.ellipsis),
            ),
        ]),

        if (events.isNotEmpty) ...[
          const SizedBox(height: Dimensions.paddingSizeDefault),
          for (int i = 0; i < events.length; i++)
            IntrinsicHeight(
              child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                SizedBox(
                  width: 18,
                  child: Column(children: [
                    Container(
                      margin: const EdgeInsets.only(top: 4),
                      width: 10, height: 10,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: i == 0 ? theme.primaryColor : theme.hintColor.withValues(alpha: 0.35),
                      ),
                    ),
                    if (i != events.length - 1)
                      Expanded(child: Container(width: 2, color: theme.hintColor.withValues(alpha: 0.2))),
                  ]),
                ),
                const SizedBox(width: Dimensions.paddingSizeSmall),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: Dimensions.paddingSizeSmall),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Row(children: [
                        Expanded(
                          child: Text(_status(events[i].statusKey, events[i].statusLabel),
                              style: (i == 0 ? titilliumSemiBold : titilliumRegular)
                                  .copyWith(fontSize: Dimensions.fontSizeDefault, color: textColor)),
                        ),
                        Text(_date(events[i].time, 'd MMM, h:mm a'),
                            style: titilliumRegular.copyWith(fontSize: Dimensions.fontSizeExtraSmall, color: theme.hintColor)),
                      ]),
                      if ((events[i].location ?? '').isNotEmpty)
                        Text(events[i].location!,
                            style: titilliumRegular.copyWith(fontSize: Dimensions.fontSizeSmall, color: theme.hintColor)),
                    ]),
                  ),
                ),
              ]),
            ),
          if (tracking.events.length > 4)
            GestureDetector(
              onTap: () => setState(() => _showAll = !_showAll),
              child: Padding(
                padding: const EdgeInsets.only(left: 28, bottom: Dimensions.paddingSizeSmall),
                child: Text(
                  _showAll ? (getTranslated('show_less', context) ?? 'Show less') : (getTranslated('see_all_updates', context) ?? 'See all updates'),
                  style: titilliumSemiBold.copyWith(fontSize: Dimensions.fontSizeSmall, color: theme.primaryColor),
                ),
              ),
            ),
        ],

        if ((tracking.trackingUrl ?? '').isNotEmpty) ...[
          const SizedBox(height: Dimensions.paddingSizeExtraSmall),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: theme.primaryColor,
                foregroundColor: Colors.white,
                elevation: 0,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Dimensions.paddingSizeExtraSmall)),
              ),
              onPressed: () => launchUrl(Uri.parse(tracking.trackingUrl!), mode: LaunchMode.externalApplication),
              icon: const Icon(Icons.open_in_new, size: 18),
              label: Text(getTranslated('track_shipment', context) ?? 'Track Shipment',
                  style: titilliumSemiBold.copyWith(fontSize: Dimensions.fontSizeDefault, color: Colors.white)),
            ),
          ),
        ],
      ]),
    );
  }
}

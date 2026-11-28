/// GST contained in the (GST-inclusive) cart, as returned by `GET /api/v1/cart/gst-summary`.
/// All amounts are in the base currency, like every other price from the API.
double _d(dynamic v) => v == null ? 0.0 : (double.tryParse('$v') ?? 0.0);

class GstRateLine {
  final double rate;
  final double taxableValue;
  final double cgst;
  final double sgst;
  final double igst;

  GstRateLine({required this.rate, required this.taxableValue, required this.cgst, required this.sgst, required this.igst});

  factory GstRateLine.fromJson(Map<String, dynamic> json) => GstRateLine(
        rate: _d(json['rate']),
        taxableValue: _d(json['taxable_value']),
        cgst: _d(json['cgst']),
        sgst: _d(json['sgst']),
        igst: _d(json['igst']),
      );
}

class GstSummaryModel {
  final bool gstActive;
  final bool addressKnown;
  final String? placeOfSupply;
  final double taxableValue;
  final double cgst;
  final double sgst;
  final double igst;
  final double totalGst;
  final List<GstRateLine> rates;

  GstSummaryModel({
    required this.gstActive,
    required this.addressKnown,
    this.placeOfSupply,
    required this.taxableValue,
    required this.cgst,
    required this.sgst,
    required this.igst,
    required this.totalGst,
    required this.rates,
  });

  bool get isInterState => igst > 0;

  factory GstSummaryModel.fromJson(Map<String, dynamic> json) => GstSummaryModel(
        gstActive: json['gst_active'] == true,
        addressKnown: json['address_known'] == true,
        placeOfSupply: json['place_of_supply'],
        taxableValue: _d(json['taxable_value']),
        cgst: _d(json['cgst']),
        sgst: _d(json['sgst']),
        igst: _d(json['igst']),
        totalGst: _d(json['total_gst']),
        rates: ((json['rates'] as List?) ?? []).map((e) => GstRateLine.fromJson(Map<String, dynamic>.from(e))).toList(),
      );
}

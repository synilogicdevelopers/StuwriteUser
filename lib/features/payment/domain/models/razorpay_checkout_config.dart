class RazorpayCheckoutConfig {
  final String paymentRequestId;
  final String paymentAmount;
  final String currencyCode;
  final String razorpayKey;
  final String businessName;
  final String description;
  final String? imageUrl;
  final String? customerName;
  final String? customerEmail;
  final String? customerContact;
  final String callbackUrl;
  final String verifyPaymentBaseUrl;
  /// '', 'upi', 'credit_card' or 'debit_card' (chosen at checkout; restricts the Razorpay sheet).
  final String paymentOption;

  const RazorpayCheckoutConfig({
    required this.paymentRequestId,
    required this.paymentAmount,
    required this.currencyCode,
    required this.razorpayKey,
    required this.businessName,
    required this.description,
    this.imageUrl,
    this.customerName,
    this.customerEmail,
    this.customerContact,
    required this.callbackUrl,
    required this.verifyPaymentBaseUrl,
    this.paymentOption = '',
  });

  bool get isCardOption => paymentOption == 'credit_card' || paymentOption == 'debit_card';

  /// Extra Razorpay options that limit the sheet to the chosen instrument (empty when no option was chosen).
  Map<String, dynamic> get restrictionOptions {
    if (paymentOption == 'upi') {
      return {
        'method': {'netbanking': false, 'card': false, 'upi': true, 'wallet': false, 'emi': false, 'paylater': false},
        'config': {'display': {'blocks': {'upi': {'name': 'Pay using UPI', 'instruments': [{'method': 'upi'}]}},
          'sequence': ['block.upi'], 'preferences': {'show_default_blocks': false}}},
      };
    }
    if (isCardOption) {
      final String type = paymentOption == 'credit_card' ? 'credit' : 'debit';
      return {
        'method': {'netbanking': false, 'card': true, 'upi': false, 'wallet': false, 'emi': false, 'paylater': false},
        'config': {'display': {'blocks': {'card': {'name': type == 'credit' ? 'Pay with Credit Card' : 'Pay with Debit Card',
          'instruments': [{'method': 'card', 'types': [type]}]}},
          'sequence': ['block.card'], 'preferences': {'show_default_blocks': false}}},
      };
    }
    return const {};
  }
}

class RazorpayCreateOrderResponse {
  final String orderId;
  final int amount;
  final String currency;

  const RazorpayCreateOrderResponse({
    required this.orderId,
    required this.amount,
    required this.currency,
  });

  factory RazorpayCreateOrderResponse.fromJson(Map<String, dynamic> json) {
    return RazorpayCreateOrderResponse(
      orderId: json['order_id'].toString(),
      amount: int.parse(json['amount'].toString()),
      currency: json['currency'].toString(),
    );
  }
}

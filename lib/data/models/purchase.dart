class PurchaseRequest {
  final int coachProfileId;
  final String planType;

  const PurchaseRequest({required this.coachProfileId, required this.planType});

  Map<String, dynamic> toJson() {
    return {'coach_profile_id': coachProfileId, 'plan_type': planType};
  }
}

class PurchaseResponse {
  final String checkoutUrl;
  final String chargeId;

  const PurchaseResponse({required this.checkoutUrl, required this.chargeId});

  factory PurchaseResponse.fromJson(Map<String, dynamic> json) {
    return PurchaseResponse(
      checkoutUrl: json['checkout_url'] as String,
      chargeId: json['charge_id'] as String,
    );
  }
}

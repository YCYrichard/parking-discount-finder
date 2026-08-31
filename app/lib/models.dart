// Plain data holders for the API responses. Parsing only — no behaviour.

class Payment {
  final String provider;
  final String url;
  const Payment(this.provider, this.url);

  static Payment? fromJson(Map<String, dynamic>? j) =>
      j == null ? null : Payment(j['provider'] as String, j['url'] as String);
}

class Mall {
  final int id;
  final String name;
  final String? address;
  final double lat;
  final double lng;
  final String? city;
  final String category;
  final Payment? payment;
  final double? distanceMeters;

  const Mall({
    required this.id,
    required this.name,
    required this.lat,
    required this.lng,
    required this.category,
    this.address,
    this.city,
    this.payment,
    this.distanceMeters,
  });

  factory Mall.fromJson(Map<String, dynamic> j) {
    final provider = j['online_payment_provider'] as String?;
    final url = j['online_payment_url'] as String?;
    return Mall(
      id: j['id'] as int,
      name: j['name'] as String,
      address: j['address'] as String?,
      lat: (j['lat'] as num).toDouble(),
      lng: (j['lng'] as num).toDouble(),
      city: j['city'] as String?,
      category: j['category'] as String,
      payment: (provider != null && url != null) ? Payment(provider, url) : null,
      distanceMeters: (j['distance_meters'] as num?)?.toDouble(),
    );
  }
}

class Policy {
  final String policyType;
  final int? spendThreshold;
  final int? minutesGranted;
  final int? maxFreeMinutes;
  final String? notes;
  final DateTime? lastVerifiedAt;

  const Policy({
    required this.policyType,
    this.spendThreshold,
    this.minutesGranted,
    this.maxFreeMinutes,
    this.notes,
    this.lastVerifiedAt,
  });

  factory Policy.fromJson(Map<String, dynamic> j) => Policy(
        policyType: j['policy_type'] as String,
        spendThreshold: j['spend_threshold'] as int?,
        minutesGranted: j['minutes_granted'] as int?,
        maxFreeMinutes: j['max_free_minutes'] as int?,
        notes: j['notes'] as String?,
        lastVerifiedAt: DateTime.tryParse(j['last_verified_at'] as String? ?? ''),
      );
}

/// GET /malls/:id/policy
class MallPolicy {
  final Mall mall;
  final Policy? policy;
  final Payment? payment;
  const MallPolicy(this.mall, this.policy, this.payment);
}

/// GET /malls/:id/calculate
class CalcResult {
  final bool computable;
  final int? minutesFree;
  final num? nextThresholdAmount;
  final int? maxMinutes;
  final int? minutesPerTier;
  final String? notes;

  const CalcResult({
    required this.computable,
    this.minutesFree,
    this.nextThresholdAmount,
    this.maxMinutes,
    this.minutesPerTier,
    this.notes,
  });

  factory CalcResult.fromJson(Map<String, dynamic> j) => CalcResult(
        computable: j['computable'] as bool,
        minutesFree: j['minutes_free'] as int?,
        nextThresholdAmount: j['next_threshold_amount'] as num?,
        maxMinutes: j['max_minutes'] as int?,
        minutesPerTier: j['minutes_per_tier'] as int?,
        notes: j['notes'] as String?,
      );
}

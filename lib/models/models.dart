class Donor {
  final String name, bloodGroup, location, lastDonation, phone;
  final bool available, verified;
  const Donor(this.name, this.bloodGroup, this.location, this.lastDonation,
      this.available,
      {this.phone = '', this.verified = false});
}

class BloodRequest {
  final String patient, bloodGroup, hospital, location, urgency, status;
  final int units;
  final bool mine;
  const BloodRequest(this.patient, this.bloodGroup, this.hospital,
      this.location, this.urgency, this.units, this.status,
      {this.mine = false});
}

/// A user report about a donor or a request, reviewed by the admin.
class Report {
  final String targetType, targetName, reason;
  final DateTime at;
  bool resolved;
  Report(this.targetType, this.targetName, this.reason, this.at,
      {this.resolved = false});
}

/// 01712345678 -> 017*****678
String maskPhone(String phone) {
  final p = phone.trim();
  if (p.length < 7) return p;
  return p.substring(0, 3) +
      '*' * (p.length - 6) +
      p.substring(p.length - 3);
}

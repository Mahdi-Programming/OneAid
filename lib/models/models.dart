class Donor {
  final String name, bloodGroup, location, lastDonation, phone;
  final bool available;
  const Donor(this.name, this.bloodGroup, this.location, this.lastDonation,
      this.available,
      {this.phone = ''});
}

class BloodRequest {
  final String patient, bloodGroup, hospital, location, urgency, status;
  final int units;
  final bool mine;
  const BloodRequest(this.patient, this.bloodGroup, this.hospital,
      this.location, this.urgency, this.units, this.status,
      {this.mine = false});
}

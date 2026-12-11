import 'package:flutter/foundation.dart';
import '../models/models.dart';
import 'mock_data.dart';

/// Shared in-memory store used by both the user screens and the admin panel.
class AppData extends ChangeNotifier {
  AppData._();
  static final AppData instance = AppData._();

  final List<Donor> donors = [...mockDonors];
  final List<BloodRequest> requests = [...mockRequests];
  final List<Report> reports = [];

  void addDonor(Donor d) {
    donors.insert(0, d);
    notifyListeners();
  }

  void updateDonor(Donor old, Donor updated) {
    final i = donors.indexOf(old);
    if (i >= 0) donors[i] = updated;
    notifyListeners();
  }

  void removeDonor(Donor d) {
    donors.remove(d);
    notifyListeners();
  }

  void addRequest(BloodRequest r) {
    requests.insert(0, r);
    notifyListeners();
  }

  void updateRequest(BloodRequest old, BloodRequest updated) {
    final i = requests.indexOf(old);
    if (i >= 0) requests[i] = updated;
    notifyListeners();
  }

  void removeRequest(BloodRequest r) {
    requests.remove(r);
    notifyListeners();
  }

  void addReport(Report r) {
    reports.insert(0, r);
    notifyListeners();
  }

  void resolveReport(Report r) {
    r.resolved = true;
    notifyListeners();
  }
}

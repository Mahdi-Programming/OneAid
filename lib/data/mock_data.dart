import '../models/models.dart';

const mockDonors = [
  Donor('Rahim Uddin', 'O+', 'Dhanmondi, Dhaka', '12 Jun 2026', true,
      phone: '01711000001', verified: true),
  Donor('Nusrat Jahan', 'A+', 'Mirpur, Dhaka', '2 Apr 2026', true,
      phone: '01811000002'),
  Donor('Tanvir Hasan', 'B+', 'Uttara, Dhaka', '28 Aug 2026', false,
      phone: '01911000003'),
  Donor('Sadia Islam', 'AB+', 'Gulshan, Dhaka', '15 Mar 2026', true,
      phone: '01611000004', verified: true),
  Donor('Imran Khan', 'O-', 'Mohakhali, Dhaka', '1 Feb 2026', true,
      phone: '01511000005'),
  Donor('Farhana Akter', 'A-', 'Banani, Dhaka', '9 Sep 2026', false,
      phone: '01311000006'),
];

const mockRequests = [
  BloodRequest('Abdul Karim', 'B+', 'Dhaka Medical College Hospital',
      'Dhaka', 'Urgent', 2, 'Pending', mine: true),
  BloodRequest('Salma Begum', 'O-', 'Square Hospital', 'Panthapath',
      'Normal', 1, 'Accepted', mine: true),
  BloodRequest('Mahmud Hasan', 'A+', 'United Hospital', 'Gulshan',
      'Urgent', 3, 'Pending'),
  BloodRequest('Ayesha Siddika', 'AB+', 'Labaid Hospital', 'Dhanmondi',
      'Normal', 1, 'Pending'),
];

enum UserRole {
  customer('CUSTOMER'),
  workshopOwner('WORKSHOP_OWNER'),
  admin('ADMIN');

  final String value;
  const UserRole(this.value);

  static UserRole fromString(String value) =>
      UserRole.values.firstWhere((e) => e.value == value);
}

enum BookingStatus {
  pending('PENDING'),
  confirmed('CONFIRMED'),
  cancelled('CANCELLED'),
  rejected('REJECTED'),
  completed('COMPLETED');

  final String value;
  const BookingStatus(this.value);

  static BookingStatus fromString(String value) =>
      BookingStatus.values.firstWhere((e) => e.value == value);
}

enum JobStatus {
  waiting('WAITING'),
  inProgress('IN_PROGRESS'),
  completed('COMPLETED'),
  cancelled('CANCELLED');

  final String value;
  const JobStatus(this.value);

  static JobStatus fromString(String value) =>
      JobStatus.values.firstWhere((e) => e.value == value);
}

enum NotificationType {
  booking('BOOKING'),
  reminder('REMINDER'),
  promotion('PROMOTION'),
  review('REVIEW'),
  system('SYSTEM');

  final String value;
  const NotificationType(this.value);

  static NotificationType fromString(String value) =>
      NotificationType.values.firstWhere((e) => e.value == value);
}

enum ApprovalStatus {
  pending('PENDING'),
  approved('APPROVED'),
  rejected('REJECTED'),
  suspended('SUSPENDED');

  final String value;
  const ApprovalStatus(this.value);

  static ApprovalStatus fromString(String value) =>
      ApprovalStatus.values.firstWhere((e) => e.value == value);
}

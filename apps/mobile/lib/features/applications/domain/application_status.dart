enum ApplicationStatus {
  wishlist('Wishlist'),
  applied('Applied'),
  screening('Screening'),
  interviewing('Interviewing'),
  offer('Offer'),
  accepted('Accepted'),
  rejected('Rejected'),
  withdrawn('Withdrawn'),
  ghosted('Ghosted');

  final String label;

  const ApplicationStatus(this.label);

  static ApplicationStatus fromJson(String value) =>
      ApplicationStatus.values.firstWhere(
        (status) => status.name == value,
        orElse: () => ApplicationStatus.wishlist,
      );
}

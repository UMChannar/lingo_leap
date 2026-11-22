enum StartLevel {
  scratch(isAvailable: true),
  placement(isAvailable: false);

  const StartLevel({required this.isAvailable});

  final bool isAvailable;
}

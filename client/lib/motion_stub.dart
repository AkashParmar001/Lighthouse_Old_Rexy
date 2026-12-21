void stopMotion() {}
void centerMotion() {}
void startMotion(
  void Function(double, double) aim,
  void Function(String) fail,
) => fail('Drag to aim on this device.');

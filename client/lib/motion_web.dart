import 'dart:js_interop';

@JS('startTorch')
external void _start(JSFunction send, JSFunction fail);
@JS('stopTorch')
external void stopMotion();
@JS('centerTorch')
external void centerMotion();
void startMotion(
  void Function(double, double) aim,
  void Function(String) fail,
) {
  _start(
    ((JSNumber x, JSNumber y) => aim(x.toDartDouble, y.toDartDouble)).toJS,
    ((JSString reason) => fail(reason.toDart)).toJS,
  );
}

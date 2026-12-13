import 'package:desktop_multi_window/desktop_multi_window.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

const _channel = MethodChannel('mixin.one/desktop_multi_window');
const _definition = {'windowId': 'child', 'windowArgument': 'note'};
const _address = 0x100000001;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  tearDown(() => messenger.setMockMethodCallHandler(_channel, null));

  test('when a handle is returned then only the current engine exposes it',
      () async {
    const data = {..._definition, 'nativeHandle': _address};
    messenger.setMockMethodCallHandler(_channel, (call) async {
      if (call.method == 'getWindowDefinition') return data;
      if (call.method == 'getAllWindows') return [data];
      throw MissingPluginException();
    });

    final current = await WindowController.fromCurrentEngine();
    expect(current.nativeHandle, _address);
    expect(
        WindowController.fromWindowId(current.windowId).nativeHandle, isNull);
    expect((await WindowController.getAll()).single.nativeHandle, isNull);
  });

  test('when an older host omits the handle then the controller still loads',
      () async {
    messenger.setMockMethodCallHandler(_channel, (_) async => _definition);
    final current = await WindowController.fromCurrentEngine();
    expect(current.nativeHandle, isNull);
    expect(current.arguments, _definition['windowArgument']);
  });
}

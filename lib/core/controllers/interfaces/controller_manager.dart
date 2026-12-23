part of 'i_controller.dart';

class ControllerManager {
  static final Map<Type, IController> _controllers = {};

  static void register<T extends IController>(T controller) {
    final type = T;

    if (_controllers.containsKey(type)) {
      throw FlutterError('$T ကို Register လုပ်ပြီးသားဖြစ်ပါတယ်။');
    }

    _controllers[type] = controller;

    controller.init();
  }

  static Future<void> initAll() async {
    for (var con in _controllers.values) {
      await con.init();
    }
  }

  static T read<T extends IController>() {
    final controller = readOrNull<T>();

    if (controller == null) {
      throw FlutterError('$T ကို Register မလုပ်ရသေးပါ။');
    }

    return controller;
  }

  static T? readOrNull<T extends IController>() {
    final controller = _controllers[T];

    if (controller != null) {
      return controller as T;
    }
    return null;
  }

  static bool has<T extends IController>() {
    return _controllers.containsKey(T);
  }
}

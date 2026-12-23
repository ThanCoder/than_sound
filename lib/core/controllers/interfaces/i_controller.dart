import 'dart:async';

import 'package:material_ui/material_ui.dart';

part 'controller_manager.dart';

abstract class IControllerEvent {
  const new();
}

abstract class IController {
  final _eventController = StreamController<IControllerEvent>.broadcast();

  /// `ControllerAddEvent`,`ControllerRemoveEvent`
  Stream<IControllerEvent> get event => _eventController.stream;
  Future<void> init();

  void addEvent(IControllerEvent event) {
    _eventController.add(event);
  }

  T read<T extends IController>() => ControllerManager.read<T>();
  T? readOrNull<T extends IController>() => ControllerManager.readOrNull<T>();
}

extension IControllerExt on Stream<IControllerEvent> {
  Stream<T> whereType<T extends IControllerEvent>() {
    return where((e) => e is T).cast<T>();
  }
}

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'debug_switches.freezed.dart';
part 'debug_switches.g.dart';

/// One-shot switches for showing the error, empty and rollback states.
/// There are no random errors: a switch fails only the next call.
@freezed
abstract class DebugSwitches with _$DebugSwitches {
  const factory DebugSwitches({
    @Default(false) bool failNextLoad,
    @Default(false) bool failNextSave,
    @Default(false) bool emptyNextLoad,
  }) = _DebugSwitches;
}

@Riverpod(keepAlive: true)
class DebugSwitchesController extends _$DebugSwitchesController {
  @override
  DebugSwitches build() => const DebugSwitches();

  void setFailNextLoad(bool value) =>
      state = state.copyWith(failNextLoad: value);

  void setFailNextSave(bool value) =>
      state = state.copyWith(failNextSave: value);

  void setEmptyNextLoad(bool value) =>
      state = state.copyWith(emptyNextLoad: value);

  /// Returns true once if "fail next load" was on, and turns it off.
  bool consumeFailNextLoad() {
    if (!state.failNextLoad) return false;
    state = state.copyWith(failNextLoad: false);
    return true;
  }

  bool consumeFailNextSave() {
    if (!state.failNextSave) return false;
    state = state.copyWith(failNextSave: false);
    return true;
  }

  bool consumeEmptyNextLoad() {
    if (!state.emptyNextLoad) return false;
    state = state.copyWith(emptyNextLoad: false);
    return true;
  }
}

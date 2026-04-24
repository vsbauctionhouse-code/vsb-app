import 'package:flutter/scheduler.dart';

/// Call this in [initState] to run a callback after the first frame is built.
/// Use instead of WidgetsBinding.instance.addPostFrameCallback directly.
///
/// Example:
/// ```dart
/// @override
/// void initState() {
///   super.initState();
///   runAfterBuild(() => context.read<FeatureProvider>().fetchItems());
/// }
/// ```
void runAfterBuild(void Function() callback) {
  SchedulerBinding.instance.addPostFrameCallback((_) => callback());
}

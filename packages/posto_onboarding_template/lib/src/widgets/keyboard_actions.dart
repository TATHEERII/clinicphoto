import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class OnboardingKeyboardActions extends StatelessWidget {
  final VoidCallback? onSubmit;
  final VoidCallback? onBack;
  final Widget child;

  const OnboardingKeyboardActions({
    super.key,
    this.onSubmit,
    this.onBack,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Shortcuts(
      shortcuts: <LogicalKeySet, Intent>{
        LogicalKeySet(LogicalKeyboardKey.enter): const ActivateIntent(),
        LogicalKeySet(LogicalKeyboardKey.escape): const ActivateIntent(),
      },
      child: Actions(
        actions: <Type, Action<Intent>>{
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (intent) {
              final key =
                  HardwareKeyboard.instance.physicalKeysPressed.isEmpty
                      ? null
                      : HardwareKeyboard.instance.physicalKeysPressed.first;

              if (key == LogicalKeyboardKey.escape && onBack != null) {
                onBack!();
              } else if (onSubmit != null) {
                onSubmit!();
              }
              return null;
            },
          ),
        },
        child: FocusTraversalGroup(child: child),
      ),
    );
  }
}

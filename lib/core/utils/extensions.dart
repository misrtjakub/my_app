import 'package:flutter/widgets.dart';

extension ContextX on BuildContext {
  Size get screenSize => MediaQuery.sizeOf(this);
}

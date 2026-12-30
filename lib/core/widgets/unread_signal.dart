import 'package:flutter/foundation.dart';

/// إشارة لتحديث عدد الرسائل غير المقروءة بالشريط السفلي
/// فور الدخول لمحادثة أو الخروج منها
final ValueNotifier<int> unreadSignal = ValueNotifier(0);

void refreshUnreadBadge() => unreadSignal.value++;

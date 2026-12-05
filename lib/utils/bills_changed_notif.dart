import 'package:flutter/foundation.dart';

class BillsChangedNotifier extends ChangeNotifier {
  DateTime? monthToShow;

  void notify({DateTime? month}) {
    monthToShow = month;
    notifyListeners();
  }
}

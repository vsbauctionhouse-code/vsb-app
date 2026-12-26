import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/common/toaster.dart';


class BottomTabsProvider with ChangeNotifier {
  int _currentIndex = 0;

  int get currentIndex => _currentIndex;

  void updateIndex(int newIndex) {
    _currentIndex = newIndex;
    notifyListeners();
  }

  set currentIndex(index) {
    _currentIndex = index;
    notifyListeners();
  }


  DateTime lastBackPressed = DateTime.now();
  bool exitPop = false;
  void canPopScreen(BuildContext context) {
    if (_currentIndex==0){
      if (DateTime.now().difference(lastBackPressed) >
          const Duration(milliseconds: 1200)) {
        lastBackPressed = DateTime.now();
        ToastUtil.showErrorToast('Press back again to exit');
        exitPop = false;
        notifyListeners();
      } else {
        exitPop = true;
        notifyListeners();
        if (exitPop) {
          SystemNavigator.pop();
        }
      }}else{
      _currentIndex=0;
    }
    notifyListeners();
  }

}
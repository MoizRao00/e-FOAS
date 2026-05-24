import 'package:flutter/widgets.dart';

class Decrementmodel extends ChangeNotifier{

  int number = 0;
  int get count => number;

void decrement() {
  number--;
  notifyListeners();
}
}
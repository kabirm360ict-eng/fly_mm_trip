import 'package:flutter/material.dart';

class AppDecoration {
  static const List<BoxShadow> activeShadow = [
    BoxShadow(
      color: Color.fromRGBO(0, 0, 0, 0.1),
      blurRadius: 6,
      spreadRadius: -1,
      offset: Offset(0, 4),
    ),
    BoxShadow(
      color: Color.fromRGBO(0, 0, 0, 0.06),
      blurRadius: 4,
      spreadRadius: -1,
      offset: Offset(0, 2),
    ),
  ];

  static const List<BoxShadow> inactiveShadow = [
    BoxShadow(
      color: Color.fromRGBO(204, 219, 232, 1),
      blurRadius: 6,
      spreadRadius: 0,
      offset: Offset(3, 3),
    ),
    BoxShadow(
      color: Color.fromRGBO(255, 255, 255, 0.5),
      blurRadius: 6,
      spreadRadius: 1,
      offset: Offset(-3, -3),
    ),
    BoxShadow(
      color: Color.fromRGBO(0, 0, 0, 1.0),
      blurRadius: 0,
      spreadRadius: 0,
      offset: Offset(0, 0),
    ),
  ];
}

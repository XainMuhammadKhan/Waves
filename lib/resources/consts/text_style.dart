import 'package:flutter/material.dart';
import 'package:waves/resources/assets/fonts/fonts.dart';
import 'package:waves/resources/consts/colors.dart';

const bold = FontAssets.Bold;
const regular = FontAssets.Regular;

TextStyle ourStyle({
  String family = FontAssets.Regular,
  double size = 14,
  Color color = whiteColor,
}) {
  return TextStyle(fontSize: size, color: color, fontFamily: family);
}

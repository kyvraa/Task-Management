import 'package:flutter/material.dart';
import 'package:task_management/common/style/colors/colors.dart';
import 'package:task_management/common/style/font/font.dart';

/// Builds the shared Material theme.
ThemeData themeData() => ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(seedColor: ColorsApp.kPrimary),
      scaffoldBackgroundColor: ColorsApp.body,
      fontFamily: 'Lexend',
      textTheme: textTheme(),
      appBarTheme: const AppBarTheme(
          backgroundColor: ColorsApp.body, centerTitle: false, elevation: 0),
      inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide.none)),
    );

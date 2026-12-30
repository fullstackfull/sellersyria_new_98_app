import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_snackbar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_toast_widget.dart';

class CustomToast extends StatelessWidget {
  final String text;
  final SnackBarType sanckBarType;

  const CustomToast({super.key, required this.text, required this.sanckBarType});

  @override
  Widget build(BuildContext context) => AuraToastWidget(
        text: text,
        kind: switch (sanckBarType) {
          SnackBarType.success => AuraToastKind.done,
          SnackBarType.warning => AuraToastKind.warning,
          SnackBarType.error => AuraToastKind.refused,
        },
      );
}

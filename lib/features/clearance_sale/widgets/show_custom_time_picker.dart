import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/pick_aura_days.dart';
import 'package:syriacosmeticsmanger/core/app_context.dart';

Future<TimeOfDay?> showCustomTimePicker({DateTime? dateTime}) =>
    pickAuraHour(Get.context!,
        hour: TimeOfDay.fromDateTime(dateTime ?? DateTime.now()));

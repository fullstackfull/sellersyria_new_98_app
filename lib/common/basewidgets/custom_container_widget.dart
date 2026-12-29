import 'package:syriacosmeticsmanger/common/basewidgets/dropdown_decorator_widget.dart';
import 'package:syriacosmeticsmanger/theme/aura_look.dart';
import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/utill/dimensions.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';

class CustomContainerWidget extends StatelessWidget {
  final String title;
  final Function()? onTap;
  const CustomContainerWidget({super.key, required this.title, this.onTap});

  @override
  Widget build(BuildContext context) {
    final AuraPalette palette = AuraPalette.of(context);

    return Padding(
      padding: const EdgeInsets.fromLTRB(Dimensions.paddingSizeDefault, 0, Dimensions.paddingSizeDefault, Dimensions.paddingSizeExtraLarge),
      child: DropdownDecoratorWidget(
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: AuraShape.touch),
            child: Row(children: [
              Expanded(child: Text(title, style: robotoRegular.copyWith(fontSize: 14, color: palette.text))),
              Icon(Icons.expand_more_rounded, color: palette.mutedText),
            ]),
          ),
        ),
      ),
    );
  }
}

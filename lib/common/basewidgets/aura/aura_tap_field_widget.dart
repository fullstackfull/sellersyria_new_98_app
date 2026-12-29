import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_field_widget.dart';
import 'package:syriacosmeticsmanger/theme/aura_look.dart';

/// A field of a form that is answered elsewhere: touching it opens a calendar, a list or a page.
class AuraTapFieldWidget extends StatelessWidget {
  const AuraTapFieldWidget({
    super.key,
    required this.label,
    required this.value,
    required this.onTap,
    this.placeholder,
    this.icon = Icons.keyboard_arrow_down_rounded,
    this.isRequired = false,
    this.isNamedAbove = false,
    this.fault,
  });

  /// Already in the words of the reader, as are [value] and [placeholder].
  final String label;
  final String? value;
  final String? placeholder;
  final VoidCallback? onTap;
  final IconData icon;
  final bool isRequired;

  /// Under its name like a [AuraFieldWidget], for a form that holds both.
  final bool isNamedAbove;

  /// What is wrong with the answer.
  final String? fault;

  @override
  Widget build(BuildContext context) {
    final AuraPalette palette = AuraPalette.of(context);
    final bool isEmpty = value == null || value!.isEmpty;

    if (isNamedAbove) {
      return AuraFieldWidget(
          name: label,
          isRequired: isRequired,
          fault: fault,
          child: _field(palette, isEmpty));
    }

    return fault == null
        ? _field(palette, isEmpty)
        : Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              _field(palette, isEmpty),
              AuraFaultWidget(fault!),
            ],
          );
  }

  Widget _field(AuraPalette palette, bool isEmpty) {
    return Semantics(
      button: true,
      label: isNamedAbove ? label : null,
      child: InkWell(
        borderRadius: BorderRadius.circular(AuraShape.input),
        onTap: onTap,
        child: InputDecorator(
          isEmpty: isEmpty && placeholder == null,
          decoration: InputDecoration(
            isDense: true,
            enabledBorder:
                fault == null ? null : AuraShape.field(palette.error),
            contentPadding: const EdgeInsetsDirectional.fromSTEB(14, 13, 0, 13),
            suffixIconConstraints:
                const BoxConstraints(minWidth: 44, minHeight: 24),
            suffixIcon: Icon(icon, size: 22, color: palette.mutedText),
            label: isNamedAbove
                ? null
                : Text.rich(TextSpan(children: <InlineSpan>[
                    TextSpan(text: label),
                    if (isRequired)
                      TextSpan(
                          text: ' *', style: TextStyle(color: palette.warning)),
                  ])),
          ),
          child: Text(isEmpty ? placeholder ?? '' : value!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AuraType.words(14.5, FontWeight.w600,
                      isEmpty ? palette.mutedText : palette.text)
                  .copyWith(height: 1.4)),
        ),
      ),
    );
  }
}

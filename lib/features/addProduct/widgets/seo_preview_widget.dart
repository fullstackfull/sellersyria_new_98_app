import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_bubble_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_grow_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_name_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_paper_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_segments_widget.dart';
import 'package:syriacosmeticsmanger/features/addProduct/controllers/product_draft.dart';
import 'package:syriacosmeticsmanger/features/addProduct/widgets/product_picture_widget.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/aura_look.dart';

/// How the product will be met outside the shop, as it is being written: among the answers of a search, and in a message in
/// which somebody passes it on.
class SeoPreviewWidget extends StatefulWidget {
  const SeoPreviewWidget({super.key, required this.draft});

  final ProductDraft draft;

  @override
  State<SeoPreviewWidget> createState() => _SeoPreviewWidgetState();
}

class _SeoPreviewWidgetState extends State<SeoPreviewWidget> {
  bool _isInAMessage = false;

  ProductDraft get _draft => widget.draft;

  /// Until a title is written, the name of the product stands there, as it does in the shop.
  String get _title =>
      _firstOf(_draft.seoTitle.text, _draft.nameFor(context), 'meta_title');
  String get _description => _firstOf(_draft.seoDescription.text,
      _draft.descriptionFor(context), 'meta_description_hint');

  String _firstOf(String own, String ofTheProduct, String otherwise) =>
      <String>[own.trim(), ofTheProduct, getTranslated(otherwise, context)!]
          .firstWhere((String words) => words.isNotEmpty);

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            AuraSegmentsWidget<bool>(
              segments: <bool, String>{
                false: getTranslated('in_a_search', context)!,
                true: getTranslated('in_a_message', context)!,
              },
              chosen: _isInAMessage,
              onChosen: (bool isInAMessage) =>
                  setState(() => _isInAMessage = isInAMessage),
            ),
            const SizedBox(height: 14),
            Semantics(
              container: true,
              label: getTranslated('as_others_see_it', context),
              child: AuraGrowWidget(
                child: _isInAMessage ? _message(context) : _found(context),
              ),
            ),
          ],
        ),
      );

  /// Something a customer may write who is looking for such a product.
  String get _searched =>
      _draft.tags.firstOrNull ?? _draft.category?.name ?? '';

  bool get _isHidden => _draft.form.metaSeoInfo?.metaIndex == 'noindex';

  Widget _found(BuildContext context) {
    final AuraPalette palette = AuraPalette.of(context);

    return AuraPaperWidget(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(children: <Widget>[
            Icon(Icons.search_rounded, size: 18, color: palette.mutedText),
            const SizedBox(width: 8),
            Expanded(
              child: AuraNameText(_searched,
                  maxLines: 1,
                  style: AuraType.note.copyWith(color: palette.mutedText)),
            ),
          ]),
          const SizedBox(height: 14),
          if (_isHidden)
            Text(getTranslated('not_found_in_a_search', context)!,
                style: AuraType.label
                    .copyWith(height: 1.5, color: palette.warning))
          else ...<Widget>[
            AuraNameText(_title,
                maxLines: 2,
                style: AuraType.words(18, FontWeight.w700, palette.primary)
                    .copyWith(height: 1.35)),
            const SizedBox(height: 5),
            AuraNameText(_description,
                maxLines: 3,
                style: AuraType.note
                    .copyWith(height: 1.5, color: palette.secondText)),
          ],
        ],
      ),
    );
  }

  Widget _message(BuildContext context) {
    final AuraPalette palette = AuraPalette.of(context);
    final PictureSource? picture = _draft.sharingPicture ?? _draft.mainPicture;

    return AuraBubbleWidget(
      isMine: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          if (picture != null) ...<Widget>[
            ProductPictureWidget(picture,
                width: 236,
                height: 124,
                corners: BorderRadius.circular(AuraShape.inner)),
            const SizedBox(height: 10),
          ],
          AuraNameText(_title,
              maxLines: 2,
              style: AuraType.words(15, FontWeight.w800, palette.text)
                  .copyWith(height: 1.35)),
          const SizedBox(height: 3),
          AuraNameText(_description,
              maxLines: 3,
              style: AuraType.note
                  .copyWith(height: 1.45, color: palette.secondText)),
        ],
      ),
    );
  }
}

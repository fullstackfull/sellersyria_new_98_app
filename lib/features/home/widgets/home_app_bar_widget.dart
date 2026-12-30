import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_head_shade_widget.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/aura_look.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura_logo_widget.dart';
import 'package:syriacosmeticsmanger/features/notification/controllers/notification_controller.dart';
import 'package:syriacosmeticsmanger/features/notification/screens/notification_screen.dart';
import 'package:syriacosmeticsmanger/features/storefront/widgets/market_labeled_action.dart';
import 'package:syriacosmeticsmanger/utill/dimensions.dart';

/// The title area of the dashboard: the logo, and the bell of the notifications with the market in front of it while storefronts are on.
class HomeAppBarWidget extends StatelessWidget {
  const HomeAppBarWidget({super.key, this.storefrontsEnabled});

  /// Whether the market label is part of the title area: as the shop says when nothing is given.
  final bool? storefrontsEnabled;

  /// The room of the logo, and how high the bar is with some air above and under it.
  static const Size _logo = Size(120, 80);
  static const double _air = 6;
  static const double _least = 60;

  @override
  Widget build(BuildContext context) {
    final AuraPalette palette = AuraPalette.of(context);
    final double logo = AuraLogoWidget.fitted(
      height: _logo.height,
      width: _logo.width,
      onDark: Theme.of(context).brightness == Brightness.dark,
    ).size.height;

    return SliverAppBar(
      pinned: true,
      floating: true,
      snap: true,
      centerTitle: false,
      automaticallyImplyLeading: false,
      toolbarHeight: math.max(_least, logo + 2 * _air),
      titleSpacing: 20,
      flexibleSpace: const AuraHeadShadeWidget(),
      title: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints room) => AuraLogoWidget(
            height: _logo.height, width: math.min(_logo.width, room.maxWidth)),
      ),
      actions: [
        MarketLabeledAction(
          enabled: storefrontsEnabled,
          action: Consumer<NotificationController>(
              builder: (context, notificationController, _) {
            final int unread =
                notificationController.notificationModel?.newNotificationItem ??
                    0;

            return Padding(
              padding: const EdgeInsetsDirectional.only(
                  end: Dimensions.paddingSizeSmall),
              child: IconButton(
                constraints: const BoxConstraints(
                    minWidth: AuraShape.touch, minHeight: AuraShape.touch),
                style: IconButton.styleFrom(backgroundColor: palette.fill),
                tooltip: getTranslated('notification', context),
                onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => const NotificationScreen())),
                icon: Badge(
                  isLabelVisible: unread > 0,
                  label: Text('$unread'),
                  child: Icon(Icons.notifications_none_rounded,
                      color: palette.text),
                ),
              ),
            );
          }),
        ),
      ],
    );
  }
}

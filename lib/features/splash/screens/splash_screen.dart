import 'dart:async';
import 'dart:io';
import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_rings_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura/aura_scene_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/aura_logo_widget.dart';
import 'package:syriacosmeticsmanger/core/app_context.dart';
import 'package:syriacosmeticsmanger/features/auth/controllers/auth_controller.dart';
import 'package:syriacosmeticsmanger/features/auth/screens/auth_screen.dart';
import 'package:syriacosmeticsmanger/features/dashboard/screens/dashboard_screen.dart';
import 'package:syriacosmeticsmanger/features/maintenance/maintenance_screen.dart';
import 'package:syriacosmeticsmanger/features/member/domain/repositories/member_session.dart';
import 'package:syriacosmeticsmanger/features/member/screens/member_shell_screen.dart';
import 'package:syriacosmeticsmanger/features/notification/screens/notification_screen.dart';
import 'package:syriacosmeticsmanger/features/splash/controllers/splash_controller.dart';
import 'package:syriacosmeticsmanger/features/splash/domain/models/config_model.dart';
import 'package:syriacosmeticsmanger/features/update/screen/update_screen.dart';
import 'package:syriacosmeticsmanger/helper/network_info.dart';
import 'package:syriacosmeticsmanger/helper/version_helper.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/notification/models/notification_body.dart';
import 'package:syriacosmeticsmanger/notification/my_notification.dart';
import 'package:syriacosmeticsmanger/notification/notification_screens.dart';
import 'package:syriacosmeticsmanger/theme/aura_light.dart';
import 'package:syriacosmeticsmanger/theme/aura_look.dart';
import 'package:syriacosmeticsmanger/theme/aura_motion.dart';
import 'package:syriacosmeticsmanger/theme/aura_theme.dart';

/// The first moment of the app: the shop by night with its logo, which takes over from the phone's own launch screen
/// (`tool/generate_launch_assets.py`) in the middle of the page. Under it a light runs round a ring until the shop answers and its door
/// opens; if nobody answers its candle is out, and the page says what to do.
class SplashScreen extends StatefulWidget {
  final NotificationBody? body;
  const SplashScreen({super.key, this.body});
  @override
  SplashScreenState createState() => SplashScreenState();
}

/// How far the first question to the shop has come.
enum _Answer { awaited, given, missing }

class SplashScreenState extends State<SplashScreen> {
  _Answer _answer = _Answer.awaited;

  /// Whoever is signed in looks after a page of the shop and has no shop.
  bool _isMember = false;

  @override
  void initState() {
    super.initState();
    Provider.of<AuthController>(context, listen: false)
        .setUnAuthorize(false, update: false);
    initCall();
  }

  Future<void> initCall() async {
    if (mounted) setState(() => _answer = _Answer.awaited);
    NetworkInfo.checkConnectivity(context);

    final bool isAnswered =
        await Provider.of<SplashController>(context, listen: false)
            .initConfig();
    if (mounted) {
      setState(() => _answer = isAnswered ? _Answer.given : _Answer.missing);
    }
    if (!isAnswered) return;

    final BuildContext app = Get.context!;
    if (!app.mounted) return;
    _isMember =
        !Provider.of<AuthController>(app, listen: false).isLoggedIn() &&
            await _findsAMember();
    if (!app.mounted) return;
    final SplashController splash =
        Provider.of<SplashController>(app, listen: false);
    unawaited(splash.getBusinessPagesList('default'));
    // This one is asked of a shop, and its refusal would lead a member to the sign-in.
    if (!_isMember) splash.initShippingTypeList(app, '');
    Timer(const Duration(seconds: 1), _goOn);
  }

  static Future<bool> _findsAMember() async =>
      await MemberSession.ofTheApp?.restore() ?? false;

  /// Whether this version may no longer be used on this kind of phone. The platform's own switch stands beside the minimum it
  /// published and never instead of it: a minimum typed one digit too high used to lock every seller out before the login screen,
  /// and the only way back was to type another number. A null switch, which is every platform that sends none, leaves the gate
  /// where it was (K-V5, Discovery E19-F06).
  bool _isTooOld(ConfigModel? config) {
    final SellerAppVersionControl? appVersion = config?.sellerAppVersionControl;
    String? minimumVersion = '0';
    int? versionGateStatus;
    if (Platform.isAndroid) {
      minimumVersion = appVersion?.forAndroid?.version ?? '0';
      versionGateStatus = appVersion?.forAndroid?.status;
    } else if (Platform.isIOS) {
      minimumVersion = appVersion?.forIos?.version ?? '0';
      versionGateStatus = appVersion?.forIos?.status;
    }

    return AppVersion.refusesEntryUntilUpdated(minimumVersion: minimumVersion, publishedStatus: versionGateStatus);
  }

  static bool _isClosedForWork(ConfigModel? config) =>
      config?.maintenanceModeData?.maintenanceStatus == 1 &&
      config?.maintenanceModeData?.selectedMaintenanceSystem?.vendorApp == 1;

  static void _open(Widget page, {RouteSettings? settings}) =>
      Navigator.of(Get.context!).pushReplacement(
          MaterialPageRoute<void>(builder: (_) => page, settings: settings));

  Future<void> _goOn() async {
    final ConfigModel? config =
        Provider.of<SplashController>(Get.context!, listen: false).configModel;

    if (_isTooOld(config)) return _open(const UpdateScreen());
    if (_isClosedForWork(config)) {
      return _open(const MaintenanceScreen(),
          settings: const RouteSettings(name: 'MaintenanceScreen'));
    }
    await _enter();
  }

  /// The screen a notification opens is NotificationScreens' to say, and it is the same list the opener used while the app is running
  /// asks (K-11). There were two lists here and they disagreed: this one switched on the type alone, so an order notice carrying an
  /// order number and no type -- which is most of them -- opened the notification LIST when it started the app and the ORDER when the
  /// app was already running, and an order notice with a type and no number crashed on `int.parse` of the word "null". A notification
  /// that was tapped and names no screen this build knows still opens the list it is in: the seller tapped something and has to land
  /// somewhere about it.
  Future<void> _enter() async {
    final AuthController auth =
        Provider.of<AuthController>(context, listen: false);
    final bool isSignedIn = auth.isLoggedIn();
    final Widget? fromNotification = widget.body != null && isSignedIn
        ? (NotificationScreens.of(widget.body, signedIn: true) ??
            const NotificationScreen())
        : null;

    if (fromNotification != null &&
        await MyNotification.marketIsReady(widget.body)) {
      _open(fromNotification);
    } else if (isSignedIn) {
      if (!mounted) return;
      unawaited(auth.updateToken(context));
      _open(const DashboardScreen());
    } else if (_isMember) {
      // As after a sign-in: a late refusal of a seller's question is not theirs.
      auth.setUnAuthorize(true, update: false);
      _open(const MemberShellScreen());
    } else {
      // A deep link or a push lands here too when there is no session: every one of those screens fetches on open, so following it
      // signed out meant a 401 and a bounce, rather than a login screen.
      _open(const AuthScreen());
    }

    // A push of the platform that started the app asks for the platform's own session, whoever the shop is or is not.
    MyNotification.openWhatThePlatformSent();
  }

  @override
  Widget build(BuildContext context) => AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light,
        child: Theme(
          data: auraTheme(Brightness.dark,
              languageCode: AuraType.languageCode),
          child: Scaffold(
            body: Stack(fit: StackFit.expand, children: <Widget>[
              const _NightOfTheHouse(),
              SafeArea(
                top: _answer == _Answer.missing,
                bottom: _answer == _Answer.missing,
                child: Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(32),
                    child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          SizedBox(
                              height: _answer == _Answer.missing
                                  ? 0
                                  : _air + _room),
                          const _ArrivingLogo(),
                          const SizedBox(height: _air),
                          _underTheLogo(context),
                        ]),
                  ),
                ),
              ),
            ]),
          ),
        ),
      );

  /// What stands under the logo, and how far from it. As much is left free above it, so that it stands in the middle of the page.
  static const double _room = 92;
  static const double _air = 34;

  Widget _underTheLogo(BuildContext context) => switch (_answer) {
        _Answer.awaited => SizedBox(
            height: _room,
            child: Center(
                child: AuraRingsWidget(
                    label: getTranslated('loading', context)))),
        _Answer.given => const SizedBox(
            height: _room,
            child: AuraStripWidget(AuraStrip.doorOpen, height: _room)),
        _Answer.missing => _NobodyAnswers(onRetry: initCall),
      };
}

/// The logo as the phone's own launch screen had it, coming nearer, while a soft light passes over it once: on its letters themselves
/// and nowhere else.
class _ArrivingLogo extends StatelessWidget {
  const _ArrivingLogo();

  static const Size _room = Size(216, 156);
  static const Duration _way = Duration(milliseconds: 1100);
  static const Interval _nearing =
      Interval(0, .5, curve: Curves.easeInOutCubic);
  static const Interval _passing = Interval(.35, 1);

  /// The circle Android 12 shows of a logo on its launch screen, with some air within.
  static const double _circle = 180;

  static final StandingMark _before =
      AuraLogoWidget.fittedInACircle(_circle, onDark: true);
  static final StandingMark _mark = AuraLogoWidget.fitted(
      height: _room.height, width: _room.width, onDark: true);

  @override
  Widget build(BuildContext context) => AuraMotion.isReducedByDevice(context)
      ? _logo
      : TweenAnimationBuilder<double>(
          tween: Tween<double>(begin: 0, end: 1),
          duration: _way,
          builder: (BuildContext context, double at, _) => _PassingLight(
              at: _passing.transform(at), child: _near(_nearing.transform(at))),
        );

  static final Widget _logo = Hero(
      tag: 'logo',
      child: AuraLogoWidget(
          height: _room.height, width: _room.width, onDark: true));

  /// From what the phone showed to what there is room for here. Where that was the sign alone, the whole logo comes out of it.
  Widget _near(double near) {
    final bool isAnother = _before.drawing != _mark.drawing;

    return SizedBox.fromSize(
      size: Size.lerp(_before.size, _mark.size, near),
      child: Stack(fit: StackFit.expand, children: <Widget>[
        if (isAnother && near < 1)
          Opacity(
              opacity: 1 - near,
              child: FittedBox(
                  child: AuraLogoWidget(
                      height: _before.size.height,
                      onDark: true,
                      isSign: true))),
        Opacity(
            opacity: isAnother ? near : 1, child: FittedBox(child: _logo)),
      ]),
    );
  }
}

class _PassingLight extends StatelessWidget {
  const _PassingLight({required this.at, required this.child});

  final double at;
  final Widget child;

  /// Half as wide as the light, and how much it leans, in the measure of an [Alignment].
  static const double _half = .7;
  static const double _lean = .35;

  @override
  Widget build(BuildContext context) {
    final double middle = lerpDouble(-1 - _half, 1 + _half, at)!;
    final Color light = AuraPalette.dark.accent;

    return ShaderMask(
      blendMode: BlendMode.srcATop,
      shaderCallback: (Rect box) => LinearGradient(
        begin: AlignmentDirectional(middle - _half, -_lean),
        end: AlignmentDirectional(middle + _half, _lean),
        colors: <Color>[
          light.withValues(alpha: 0),
          light.withValues(alpha: .85),
          light.withValues(alpha: 0),
        ],
      ).createShader(box, textDirection: Directionality.of(context)),
      child: child,
    );
  }
}

class _NightOfTheHouse extends StatelessWidget {
  const _NightOfTheHouse();

  @override
  Widget build(BuildContext context) => DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: AuraLight.day.stage),
        ),
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: RadialGradient(radius: .8, colors: <Color>[
              AuraPalette.dark.accent.withValues(alpha: .2),
              AuraPalette.dark.accent.withValues(alpha: 0),
            ]),
          ),
        ),
      );
}

/// Without this the app sat on the logo for ever whenever the shop could not be reached, with no way out but to close it by force.
class _NobodyAnswers extends StatelessWidget {
  const _NobodyAnswers({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final AuraPalette palette = AuraPalette.of(context);

    return Column(mainAxisSize: MainAxisSize.min, children: <Widget>[
      const AuraSceneWidget(AuraScene.candleOut, size: 132),
      const SizedBox(height: 14),
      Text(getTranslated('connection_failed_title', context)!,
          textAlign: TextAlign.center,
          style: AuraType.words(21, FontWeight.w800, palette.text)),
      const SizedBox(height: 6),
      Text(getTranslated('connection_failed_message', context)!,
          textAlign: TextAlign.center,
          style: AuraType.note.copyWith(
              fontSize: 15, height: 1.6, color: palette.secondText)),
      const SizedBox(height: 26),
      FilledButton.icon(
        style: FilledButton.styleFrom(
            minimumSize: const Size(190, AuraShape.touch + 4)),
        onPressed: onRetry,
        icon: const Icon(Icons.refresh_rounded, size: 20),
        label: Text(getTranslated('retry', context)!),
      ),
    ]);
  }
}

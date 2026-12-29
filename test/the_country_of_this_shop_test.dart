import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:syriacosmeticsmanger/features/storefront/domain/models/market_scope.dart';
import 'package:syriacosmeticsmanger/features/storefront/seller_market_choice.dart';
import 'package:syriacosmeticsmanger/utill/home_country.dart';

/// The app goes by the country of the shop it was built for. It went by Saudi Arabia in every shop, so a telephone number written without
/// a code was taken for a Saudi one, and a shop outside the Gulf that opened a second country opened on Saudi Arabia.
void main() {
  /// This is a shop of Syria.
  test('this shop is a shop of its own country', () {
    expect(HomeCountry.ofThisShop.code, 'SY');
    expect(HomeCountry.ofThisShop.currency, 'SYP');
    expect(HomeCountry.ofThisShop.dialCode, '+963');
  });

  group('elsewhere', () {
    tearDown(() => HomeCountry.current =
        const HomeCountry(code: 'SA', currency: 'SAR', dialCode: '+966'));

    test(
        'a shop outside the Gulf works in its own country until it says otherwise',
        () async {
      SharedPreferences.setMockInitialValues(const <String, Object>{});
      HomeCountry.current =
          const HomeCountry(code: 'IQ', currency: 'IQD', dialCode: '+964');

      final MarketScope market = SellerMarketChoice(
              await SharedPreferences.getInstance(),
              enabled: true)
          .current();

      expect(market.countryCode, 'IQ');
      expect(market.currencyCode, 'IQD');
      expect(MarketScope.gccMarkets, hasLength(7));
      expect(MarketScope.fromCountryCode('iq'), market);
    });

    test('a shop of the Gulf is one of the six and no seventh', () {
      HomeCountry.current =
          const HomeCountry(code: 'KW', currency: 'KWD', dialCode: '+965');

      expect(MarketScope.defaultScope, MarketScope.kuwait);
      expect(MarketScope.gccMarkets, hasLength(6));
    });
  });
}

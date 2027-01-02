# The look of the management app

One app with two modes, a shop and the platform, drawn from one kit. This page says what the parts are,
when to take which, and the rules that hold them together. The code is the source: where this page and a
doc comment differ, the comment is right and this page is a fault.

* The parts: `lib/common/basewidgets/aura/`, one small file for each.
* Colours, letters, light, movement, page transitions: `lib/theme/`.
* All parts on paper, without a server: `flutter test tool/draw_the_kit_test.dart` (see "Draw it").
* Which screens are already composed from it, and which still wait: the [register](design-register/README.md). Whoever composes a
  screen says so there with `dart run tool/design_register.dart composed`.

## The idea

A perfume counter in the evening. Nobody lights the room; the figures do. What matters now glows, the
rest stands in the shade, and when a figure changes the light changes, not the place of things. By day it
is the same place in the sun, and the pane that leads the page keeps the colours of the night: it is what
gives the day its strength.

## How a page is composed

Ask first what a person comes to this page for. That one thing leads: it stands in the stage, large.
Everything else is quieter and further down.

```dart
Scaffold(
  appBar: CustomAppBarWidget(title: getTranslated('stock', context)),
  body: ListView(
    padding: const EdgeInsets.only(bottom: Dimensions.floatingNavClearance),
    children: <Widget>[
      AuraStageWidget(child: ...),              // the one thing
      AuraWaitingWidget(figure: '13', words: ..., onTap: ...), // the one lamp card
      AuraSectionTitleWidget(title: ..., onViewAll: ...),
      AuraCardWidget(child: ...),
    ],
  ),
)
```

* At most one stage and one lamp card to a page. With the lit place of the bar that makes two lamps.
* A stage at the head of every page would be a new row of equal cards. It belongs where the subject can be drawn; a list of contacts or a small form is a good list or a good sheet, with a clear name and a lot of air.
* One left and one right edge that everything keeps, twice as much room between groups as inside them, and no more than three sizes of letters in one part.
* When words and a figure share a line the words get the room they need, and the figure steps down a size.
* One to three cut corners (`AuraCut`), each with a round button in it.
* No row of identical cards. Things of one kind are rows of one card, niches on one shelf, or stops of one road.
* A small question is a sheet, not a page. What is done most stands within reach of the thumb.
* The ground with its two fields of light comes from the theme; a page paints no background of its own.
* `Dimensions.floatingNavClearance` below the last thing of a page that has the bar over it.

Every part of a page has four states, and none of them is a blank or a zero that is not true:

| State | Part |
|---|---|
| Waiting, a part of the page | `AuraBonesWidget(of: AuraBones.row, count: 4)`: `pane`, `row`, `niches` or `stage`, whatever comes |
| Waiting, the whole page | `AuraRingsWidget()` in the middle: a light that runs along a ring |
| Refused or not reached | `AuraUnreadWidget(why: controller.whyNotRead(), again: load, waiting: bones)`; `.line(...)` for one part of a page whose other parts were read. Who may never read it sees the lock and who can change that, and no second try: `lib/helper/refused_for_good.dart` knows those answers |
| Nothing there | `AuraEmptyWidget(scene: AuraScene.shelf, title: ..., note: ..., action: ...)` |

A controller tells why something could not be read with `with TellsWhatWasNotRead`:
`readsAgain('orders')` before the question, `wasNotRead(answer, 'orders')` after a refusal,
`whyNotRead('orders')` on the page. A field the server did not answer is not drawn at all.

## The shop itself

Who the shop is stands in one place, `brand/brand.json`: its names, its colours, its two families of letters
and its logo with the least width its guide allows. `php scripts/brand/apply.php` writes from it the colours
of `lib/theme/` and `lib/theme/aura_identity.dart`; with `--check` it only says whether they agree. No page
names a colour, a family of letters or a file of the logo.

`AuraLogoWidget(height: 30, width: 56)` puts the logo, the small sign or the name in words into the room it is
given, whichever of them the guide allows there. Nothing lies behind it, and nothing recolours or turns it.

## Colours

`final AuraPalette palette = AuraPalette.of(context);` and never a colour written in a page. The five
colours of the house (`forest`, `ivory`, `sand`, `sage`, `rose`) are the names of five places, whatever colour
the shop has there. Inside a `AuraStageWidget` the same call gives the colours of the night in both lights.

| Name | For |
|---|---|
| `background` | the ground |
| `surface`, `surfaceAlt`, `surfaceOver` | a pane, a quieter pane, a sheet |
| `text`, `secondText`, `mutedText` | three steps of words |
| `border`, `strongBorder`, `fill`, `strongFill` | lines and quiet fills |
| `accent`, `accentBright` | the light itself: chosen, now |
| `leaf`, `leafSoft` | the living colour of the shop: the light in a niche, a figure of its own, its side of a talk; it says nothing |
| `success`, `successMark`, `successLow`, `successSoft` | green in every shop: sold, arrived, enough of it |
| `warning`, `warningSoft` | waits for a hand, runs out, sold out, taken off a price |
| `error`, `errorMark`, `errorSoft` | **only** what went back, failed or was cancelled, and what deletes |
| `before`, `rest` | the period before, and everything else |
| `badge`, `onBadge` | counts; the theme gives them to every `Badge` |
| `heat`, `series` | six and six: hours, and several lines in one chart, always in this order |

* **Rose is not a colour for attention.** Attention is sand. A figure that fell is quiet, not rose.
* One measure has three steps of light: chosen, the period before, the rest.
* Hatch (`AuraTexture.hatch`): not in the hand yet, or gone. Dots (`AuraTexture.dots`): not travelled yet.
* The state of an order is told by its fill and by a word, never by colour alone: `AuraStateMark(AuraState.ofOrder(status))`.
* Words 4.5 : 1, marks 3 : 1. `test/signature_glass_look_test.dart` measures the palette in both lights.

## Letters and figures

| Style | Size, weight | For |
|---|---|---|
| `AuraType.pageTitle` | 27, 800 | the name of a page |
| `AuraType.title` | 17, 800 | a part of a page, a sheet |
| `AuraType.label` | 14, 700 | the name of a figure, a row, a button |
| `AuraType.note` | 14, 500 | everything that is read |
| `AuraType.small` | 13, 700 | a word beside a figure |
| `AuraType.axis` | 12, 500 | a number on the axis of a chart, the smallest there is |
| `AuraType.figure(size)` | thin | a number that stands alone |

* Arabic and English are each written in the shop's own family, figures in `AuraFigures` (its Latin letters drawn between 200 and 700, all digits equally wide). Digits are 0 to 9 in both languages.
* Figures are thin and large, words heavy and small. Currency and fraction are set smaller by the part that writes the figure, not by the page.
* No word below 12.5 (12 only for the numbers on the axis of a chart), none written in capitals. Facts are not joined into "A · B · C": each has its line, or room between it and the next.
* Pages from before this look read their sizes from `Dimensions`; its two smallest are 13 and 12.5 now.

Corners: `AuraShape.stage` 28 (stage, sheet), `card` 24, `inner`, `photo` and `input` 16, `button` round.
Whatever is touched is at least `AuraShape.touch` (48) high.

## Light and movement

All in `lib/theme/aura_motion.dart`. A movement shows what changed or where it went; nothing moves
because a page opened, and nothing moves for ever on a page at rest.

| What | How |
|---|---|
| Light on what is pressed | 160 ms in, 420 ms out |
| Anything small | `AuraMotion.elegant.duration` 280 ms, `stagger` 22 ms, `curve` |
| Bars and liquids grow from their line | `grow` 620 ms, once; draw them in `AuraGrown` |
| A figure rolls to the one that replaces it | `roll` 560 ms; under a finger `quickRoll` 170 ms |
| A pane whose figure changed brightens; a band of light crosses what was asked for anew | `litBy:`, `sweptBy:` of a pane or stage: give them the value, a change of it starts the light |
| Tabs, handles, rows | spring `AuraMotion.tight` |
| Sheets | spring `AuraMotion.soft` |
| A value that follows a hand or a goal | `controller.follow(goal, AuraMotion.following(16))`: caught on the way it goes on from where it is and as fast as it is |
| A page opens out of what was touched | by itself for a `MaterialPageRoute` opened from a part of the kit, 440 ms and 300 ms back; `AuraOpening.touched(context)` for a card of your own |

**Reduced motion:** `AuraMotion.of(context)` is then zero, everything is there at once and nothing is
missing. A part with a controller of its own asks `AuraMotion.isReducedByDevice(context)` and draws its
last frame.

## In the hand

`AuraHaptics` has one word for each thing that happens. The parts of the kit call it themselves.

| Call | When |
|---|---|
| `selection()` | another segment, day, step, place of the bar, value of a wheel |
| `light()` | a small act: a sheet pulled up, dots opened |
| `threshold()` | a swipe has gone far enough: letting go does it |
| `success()`, `error()` | what the server answered. A message of the app does this by itself |
| `warning()` | something is still missing before it can be asked for |

Never while a page scrolls.

## Icons and scenes

* Icons are written `Icons.name` as always. The font behind that name is ours: Lucide lines, 1.8 thick (`tool/icon_font/README.md` tells how to add one). A name that is not in the set fails `test/every_icon_is_a_line_of_the_set_test.dart`.
* Scenes are pictures of our own, still (`AuraSceneWidget(AuraScene.van)`) or moving (`AuraStripWidget(AuraStrip.vanDrive)`), and each has one meaning:

| Meaning | Still | Moving |
|---|---|---|
| Waiting to be accepted | `hourglass` | `sandTurn` |
| Confirmed | `receipt` | |
| Being packed | `parcelOpen` | `parcelPack` |
| On the way | `van` | `vanDrive` |
| Arrived | `door` | `doorOpen` |
| Cancelled, not connected | `ringsApart` | |
| Sent back | `parcel` | |
| It worked | | `ringsLink` |
| Not reached, an error | `candleOut` | |
| Nothing found, no products, no figures yet | `searchNone`, `shelf`, `lipstickChart` | |
| No permission | `lock` | |
| A stock: enough, little, none | `bottleFull`, `bottleLow`, `bottleEmpty` | `bottleLevel` (`level:` picks its frame) |
| Coupons, notices, messages, reviews, addresses, wallet, marketing, gifts, an empty till | `ticket`, `bell`, `chat`, `star`, `pin`, `card`, `megaphone`, `gift`, `bagEmpty` | |

## The parts

### Surfaces

| Part | Take it for | Example |
|---|---|---|
| `AuraStageWidget` | the one thing that leads a page | `AuraStageWidget(buttons: <Widget>[AuraRoundButtonWidget(icon: Icons.north_east_rounded, label: more, onTap: open)], child: ...)` |
| `AuraStageNameWidget` | what the stage is about, clear of its cut corner | `AuraStageNameWidget('Sales today', note: '12 orders')` |
| `AuraLampCardWidget` | the one lit card | `AuraLampCardWidget(figure: '13', words: 'Waiting for you to accept', onTap: open)` |
| `AuraWaitingWidget` | the lit card with what waits after it beside it | `AuraWaitingWidget(figure: '13', words: ..., onTap: open, after: <AuraCountPillWidget>[...])`; `AuraNothingWaitsWidget(words: ...)` when all is done |
| `AuraCardWidget` | any other pane | `AuraCardWidget(onTap: open, child: ...)` |
| `AuraPaperWidget` | one of many in a list: nothing shines through it, so it can be pushed aside, and the page it opens grows out of it | `AuraPaperWidget(margin: const EdgeInsets.fromLTRB(16, 0, 16, 12), padding: const EdgeInsets.all(16), onTap: open, child: ...)` |
| `AuraPaneWidget` | the pane under all of these, for an outline of its own | `AuraPaneWidget(cut: const AuraCut(buttons: 2), child: ...)`, `outline: const AuraReceiptBorder()` |
| `AuraNightPanelWidget` | a stage inside a sheet or a card | `AuraNightPanelWidget(child: ...)` |
| `AuraGroupWidget`, `AuraFactWidget` | facts under one heading | `AuraGroupWidget(title: 'Payment', child: Column(children: <Widget>[AuraFactWidget(name: 'Paid by', value: 'Card')]))` |
| `AuraTwoInARowWidget` | small facts side by side, two in a row, one under the other where the writing is enlarged | `AuraTwoInARowWidget(children: <Widget>[available, pending, reserved, paid])` |
| `AuraLeavesWidget` | the two days a time lies between, as two leaves of a calendar | `AuraLeavesWidget(from: from, to: to, onFrom: pickFrom, onTo: pickTo, toFault: fault)` |
| `AuraLifeWidget` | how much of the time between two days is gone, as a thread with a bead on today | `AuraLifeWidget(from: from, to: to, isQuiet: !works)` |
| `AuraOffFieldWidget` | how much comes off a price, in per cent or in money, typed as large as it will stand on the ticket | `AuraOffFieldWidget(controller: amount, currencyMark: mark, isPercent: isPercent, onPercent: turn, fault: fault)` |
| `AuraRowsWidget`, `AuraRowWidget` | rows that lead somewhere, in one card | `AuraRowsWidget(title: 'Shop', children: <Widget>[AuraRowWidget(icon: Icons.storefront_outlined, title: 'Details', onTap: open)])` |
| `AuraNoticeWidget` | something to know before going on | `AuraNoticeWidget(icon: Icons.info_outline_rounded, title: 'Shop is closed', child: Text(...))`; `onClose:` puts it away |
| `AuraReceiptWidget`, `AuraDottedLineWidget`, `AuraPaperSlotWidget` | sums that belong together, on torn paper | `AuraReceiptWidget(lines: <Widget>[AuraFactWidget(...)], total: AuraFactWidget(..., isStrong: true))`; a paper of your own wears `AuraReceiptBorder(isTornAbove: ...)` and comes out of a `AuraPaperSlotWidget()` |
| `AuraTicketWidget` | a coupon: what it is worth on the stub | `AuraTicketWidget(worth: AuraFigureText('15%'), isSpent: false, child: ...)` |
| `AuraStampWidget` | a decision that was made | `AuraStampWidget(words: 'Approved', lands: true)` |
| `AuraFileLeafWidget` | a file as a sheet of paper that bears its kind | `AuraFileLeafWidget(name: 'orders.csv')` |
| `AuraSealWidget` | the wax on a letter with a sign or a number pressed into it; the place for it while there is no wax. `AuraFlap` is the flap of the envelope under it | `AuraSealWidget(wax: palette.accent, child: Text('3'))` |
| `AuraGateWidget`, `AuraLogoWidget` | the pages before one is signed in: the shop by night, one thing standing in its light that says what the page is about, and the mark above it. What stands there goes while somebody types. A house that is not a shop wears a plate | `AuraGateWidget(title: 'Sign in', standing: AuraSceneWidget(AuraScene.door, size: AuraGateWidget.height), plate: 'Administration', child: form)` |

### Figures

A figure is a finished text: an amount comes from `PriceConverter` or from the server, never from a page.

| Part | Take it for | Example |
|---|---|---|
| `AuraCountWidget` | the figure that leads; it rolls and ends on exactly this text | `AuraCountWidget(amount, size: 58)`, `isUnderFinger: true` while a chart is read |
| `AuraFigureText` | any other figure that stands still; a sign before the amount (`− SAR 20.00`) belongs to the figure | `AuraFigureText('1,204', size: 20)`; `auraFigureSpan('1,204', size: 17)` inside a sentence |
| `AuraDeltaWidget` | the change against the period before | `AuraDeltaWidget.percent(change: 12.4, against: 'vs. yesterday')`, `isLessBetter: true` for returns |
| `AuraMainFigureWidget` | a figure with its name over it | `AuraMainFigureWidget(name: 'Balance', value: amount)`; amounts of several currencies are joined with a line break and stand under each other |
| `AuraFiguresWidget` | two to six figures of equal weight | `AuraFiguresWidget(figures: <AuraFigure>[AuraFigure(name: 'Orders', value: '184')])` |
| `AuraCountPillWidget` | a count that is a way somewhere | `AuraCountPillWidget(figure: '9', words: 'Waiting to be packed', onTap: open)` |
| `AuraPriceWidget`, `AuraPriceBeforeText` | what something costs, with the price from before struck through and what was taken off | `AuraPriceWidget(now: amount, before: amountBefore, off: '-5 %')`; `isInLine: true` where there is width |
| `Counted.orders.inWords` | a count with its word, in the right plural | `Counted.orders.inWords(context, 12)` |

### Charts

Each reads out its values, can be walked through with a finger or a screen reader, and shows no value a
finger is needed for alone: under a large one stands `AuraChartListWidget`, or the leading figure is
written beside it.

| Part | Take it for | Example |
|---|---|---|
| `AuraDayBarsWidget` | up to three weeks of days | `AuraDayBarsWidget(bars: <AuraBar>[AuraBar(value: 12, spoken: 'Monday, 12 orders')], chosen: day, onChosen: choose, label: 'Orders by day')` |
| `AuraSkylineWidget` | a month or more, with the period before and what went back | `AuraSkylineWidget(bars: bars, chosen: day, onChosen: choose, label: ..., written: (double value) => ...)`; `AuraBar(value:, before:, wentBack:, spoken:)` |
| `AuraReadingWidget` | day read by the finger, and back to today when it leaves | `AuraReadingWidget(builder: (BuildContext context, AuraReading reading) => ...)` |
| `AuraSparkWidget` | the course of one row | `AuraSparkWidget(values: series, isBars: true)` |
| `AuraHeatWidget` | orders by day and hour | `AuraHeatWidget(hours: hours, days: days, tell: (int day, int hour, int orders) => ...)` |
| `AuraRingWidget` | one part of a whole, with the period before | `AuraRingWidget(part: .2, spoken: '1 of 5', child: ...)` |
| `AuraGoalWidget` | the way to a goal; only if the server has one | `AuraGoalWidget(part: .62, spoken: ...)` |
| `AuraSharesWidget` | who has how much of it, as bars side by side | `AuraSharesWidget(shares: <AuraShare>[AuraShare(name: 'KW', part: .4, figure: '40%')])` |
| `AuraSplitBarWidget`, `AuraKeyWidget` | one bar of several kinds, and what its colours mean | `AuraSplitBarWidget(parts: <(int, Color)>[(8, palette.successMark), (2, palette.before)])` |
| `AuraChartListWidget` | the same values as a list, with the order said over it | `AuraChartListWidget(order: 'Latest first', lines: <AuraChartLine>[...])` |
| `AuraStarsWidget` | what customers gave, to the exact part | `AuraStarsWidget(rating: 4.3)` |

### Orders

| Part | Take it for | Example |
|---|---|---|
| `AuraRoadWidget` | where all orders stand, with the exits | `AuraRoadWidget(stops: <AuraStop>[...], exits: <AuraStop>[...])` |
| `AuraJourneyWidget` | the way of one order | `AuraJourneyWidget.ofOrder(context, order.orderStatus)`, or `steps:` and `at:` for any other way |
| `AuraHistoryWidget` | what happened, with its hours | `AuraHistoryWidget(happenings: <AuraHappening>[AuraHappening(name: 'Packed', when: '14:20', happened: AuraHappened.last)])` |
| `AuraWaysideWidget` | anything else that stands along a road | `AuraWaysideWidget(mark: ..., on: AuraRoadOn.ahead, child: ...)` |
| `AuraPillWidget` | a state in a word | `AuraPillWidget.ofOrder(context, status: 'pending', text: ...)` |
| `AuraUrgencyMark` | how soon it wants a hand | `AuraUrgencyMark(AuraUrgency.now)`; `soon`, `later`, `known` |
| `AuraPhotoStackWidget` | the goods of an order at a glance | `AuraPhotoStackWidget(urls: urls, count: 5)` |

### Stock and products

| Part | Take it for | Example |
|---|---|---|
| `AuraLevelsWidget` | the whole stock in one bar: enough, nearly gone, gone | `AuraLevelsWidget(parts: <AuraLevelPart>[AuraLevelPart(level: AuraLevel.low, count: 7, figure: '7', name: 'Nearly gone')])` |
| `AuraStockNicheWidget` | one product as its stock | `AuraStockNicheWidget(product: id, left: 4, limit: 10, name: name, brand: brand, onTap: open, onMore: actions)`; `isRunningLow` where the page knows better than the shop's number |
| `AuraVesselWidget` | the bottle of a product as full as its stock, wherever it stands alone | `AuraVesselWidget(product: id, left: 4, limit: 10)`; a quarter full at the shop's own number, full at forty pieces where the shop named none |
| `AuraNicheWidget`, `AuraBottleWidget` | the same for something else, or larger | `AuraNicheWidget(child: AuraBottleWidget(bottle: AuraBottle.ofProduct(id), level: .6, state: AuraLevel.plenty))` |
| `AuraQuantityWidget` | changing a stock by drawing the liquid, by a step or by typing | `AuraQuantityWidget(quantity: 12, words: 'Pieces in stock', onChanged: keep)`; saving stays with the button of the sheet |
| `AuraStepperWidget` | how many pieces of a line: a bill, a basket, an order that is corrected | `AuraStepperWidget(quantity: 2, most: left, onChanged: keep)`; `least: 0` where the last one may go |
| `AuraProductRowWidget` | a product as a line | `AuraProductRowWidget(url: url, name: name, brand: brand, note: '8 sold', figure: amount, onTap: open)`; with a button in `trailing` say `isFigureUnderTheWords: true`, so the name keeps its width |
| `AuraPhotoWidget` | a photograph; it travels to the page it opens. With a size and no journey it is read into memory at twice its room (`CustomImageWidget.readAt`), never at the size of its file | `AuraPhotoWidget.arched(url: url, travels: 'product-$id')` |
| `AuraNoPhotoWidget` | where there is no photograph, or none yet; `AuraPhotoWidget` and `CustomImageWidget` show it by themselves | `AuraNoPhotoWidget(width: 58, height: 58)` |
| `showAuraPhotos` | photographs, large | `showAuraPhotos(context, urls, at: 2)` |
| `AuraFaceWidget` | a person or a shop | `AuraFaceWidget(name: name, address: url)` |
| `AuraBubbleWidget` | a message of a talk | `AuraBubbleWidget(isMine: true, when: '14:20', child: Text(...))` |

### Choosing and filling in

| Part | Take it for | Example |
|---|---|---|
| `AuraSegmentsWidget` | two to four that share the width | `AuraSegmentsWidget<int>(segments: <int, String>{0: 'Today', 1: 'This week'}, chosen: 0, onChosen: choose)` |
| `AuraChoicesWidget` | more than that, in a row that is drawn past, with counts | `AuraChoicesWidget<int>(choices: names, counts: counts, chosen: 1, onChosen: choose)`; the chosen one comes into sight; `drawnAs:` for another look than the chip, such as the doors of the markets |
| `AuraListFieldWidget` | many, in a menu | `AuraListFieldWidget<int>(choices: names, chosen: 3, onChosen: choose)` |
| `AuraSelectWidget` | many with a name over them, chosen on a sheet | `AuraSelectWidget<int>(label: 'Brand', options: names, chosen: 3, onChosen: choose)` |
| `AuraFieldWidget`, `AuraFaultWidget` | the name over any field, and what is wrong with it under it | `AuraFieldWidget(name: 'Name', isRequired: true, fault: 'Write the name', child: TextFormField(...))`; the look of the field itself comes from the theme. `fault` is also a word of `AuraTapFieldWidget` and `AuraSelectWidget`, whose edge turns rose with it; `AuraFaultWidget('Write the name')` alone stands under a part that is no field |
| `AuraTapFieldWidget` | a field that opens something of yours | `AuraTapFieldWidget(label: 'Region', value: region, onTap: open)`; `isNamedAbove: true` in a form of `AuraFieldWidget`s, here and for `AuraSelectWidget` |
| `PlacesOfAnAddressWidget`, `PlaceSheetWidget` | where an address lies, asked as its country has it, and the paged list a place is looked for in | `PlacesOfAnAddressWidget(places: places, country: country, city: city, postcode: zip, district: district, nationalAddress: national)`, only where `AddressPlacesController.where(context)` is not null |
| `AuraTickTilesWidget` | a few things of which any number may be on, with their pictures | `AuraTickTilesWidget(ticks: <AuraTick>[AuraTick(name: 'Paid', icon: Icons.payments_outlined, isOn: true, onChanged: keep)])` |
| `AuraPickWidget`, `AuraDaysWidget` | the way to a day, and to days that can be cleared | `AuraPickWidget(hint: 'Any day', value: day, onTap: ask)` |
| `pickAuraDay`, `pickAuraDays`, `pickAuraHour` | asking for them | `final DateTime? day = await pickAuraDay(context, first: first, last: last);` never `showDatePicker` |
| `AuraWheelWidget`, `AuraCalendarWidget` | the wheel and the calendar on their own | `AuraWheelWidget(label: 'Hour', values: hours, chosen: 9, onChosen: keep)` |
| `AuraSwitchFieldWidget`, `AuraSwitchRowWidget` | on or off, in a form and in a list of settings | `AuraSwitchRowWidget(icon: Icons.bed_outlined, title: 'Closed', value: isClosed, onChanged: close)` |
| `AuraSwitchWidget` | the switch alone, beside words that already stand there | `AuraSwitchWidget(isOn: isOffered, onTurn: offer)`; without `onTurn` it cannot be turned |
| `AuraCheckWidget` | a box to tick in front of what one agrees to | `AuraCheckWidget(isTicked: hasAgreed, onTick: agree)` |
| `AuraPhotoFieldWidget` | a photograph to add | `AuraPhotoFieldWidget(address: url, onPick: pick, onRemove: remove)` |
| `AuraChipWidget` | several words that may be chosen together, or a filter that is in force and goes at a touch | `AuraChipWidget(label: 'Rose', isChosen: true, onTap: choose)`; `AuraChipWidget(label: 'This week', icon: Icons.close_rounded, does: 'All days', isChosen: null, onTap: clear)` |
| `AuraFilterPartWidget` | one part of a filter that can be closed | `AuraFilterPartWidget(title: 'Brands', isOpen: false, children: ...)` |
| `CustomSearchFieldWidget` | searching a list | the pill of glass with its filter button |

### Acting

| Part | Take it for | Example |
|---|---|---|
| `AuraBottomBarWidget` | the buttons of a page, at its foot; of two the last one leads and is wider, unless `isShareEven: true` | `AuraBottomBarWidget(children: <Widget>[AuraBusyButtonWidget(text: 'Save', isBusy: isSaving, onPressed: save)])` |
| `AuraRoundButtonWidget` | the button of a cut corner, or beside a title | `AuraRoundButtonWidget(icon: Icons.tune_rounded, label: 'Filter', look: AuraRoundLook.lamp, onTap: open)`; `isBusy` while its answer is on the way |
| `AuraBusyMarkWidget` | the small ring on what was touched, while its answer is on the way | `AuraBusyMarkWidget(size: 18)`; a page or a list waits with `AuraBonesWidget` |
| `AuraIconButtonWidget` | a small act on a row | `AuraIconButtonWidget(icon: Icons.call_outlined, label: 'Call', onTap: call)` |
| `AuraPressWidget` | anything else that is pressed: light, sinking, a page that opens out of it | `AuraPressWidget(onTap: open, child: ...)` |
| `AuraSwipeRowWidget` | a row pushed towards its end (the next step) or its start (call, write) | `AuraSwipeRowWidget(list: 'orders', towardsEnd: AuraSwipeAct(icon: Icons.check_rounded, label: 'Accept', onDone: ask), child: card)` |
| `AuraGrowWidget` | something that opens or closes in the middle of a page: its room follows it | `AuraGrowWidget(child: isOpen ? details : null)`; `alignment:` says which edge stands still; never `AnimatedSize`, which fails where nothing may move |
| `AuraSwipeHintWidget` | saying so over the list, until it was done once | `AuraSwipeHintWidget(list: 'orders', words: ...)` |
| `AuraActionsWidget` | what can be done with one thing, on a sheet | `AuraActionsWidget(actions: <AuraAction>[AuraAction(icon: Icons.edit_outlined, name: 'Edit', onTap: edit)])` |
| `AuraMoreWidget` | the same behind three dots of a small row | `AuraMoreWidget(actions: actions)`; `isRefused: true` where each of them only says why it cannot be done here |
| `showAuraSheet` | a sheet; it is as high as what is in it, a high one opens at two thirds and rises when it is pulled or read | `showAuraSheet<void>(context, (_) => AuraSheetWidget(title: ..., actions: <Widget>[save], child: ...))`, `above:` for a sum or a reason that stays over the buttons; `AuraSheetHeadWidget(title: ...)` for a sheet laid out in a way of its own |
| `AuraAskWidget` | a question before what cannot be taken back | `showAuraSheet<void>(context, (_) => AuraAskWidget(title: 'Cancel this order?', note: ..., action: 'Cancel the order', onYes: cancel))` |
| `AuraDeedSheetWidget` | what moves an order, money or stock: it says what follows, only its button waits, and the answer takes the place of the question | `showAuraSheet<bool>(context, (_) => AuraDeedSheetWidget(title: ..., child: Text('The customer is told.'), action: 'Accept', onDeed: send, done: 'Accepted', refused: 'It was not accepted'))`; `onDeed` answers nothing, or why it was refused; `mayGo:` asks the fields first; `filled:` names what stands in the fields, which then stay in sight under a refusal until something in them changes; `isReady: false` keeps its button dead while something is missing; `onward:` are the ways that lead on once it is done, in the place of "close"; an empty answer of `onDeed` means that `refused` says it all |
| `AuraGraveButtonWidget` | the button of what cannot be taken back, and `isGrave: true` on the sheet above | `AuraGraveButtonWidget(text: 'Cancel the order', onPressed: ask)` |
| `AuraQuestionWidget` | a question with a field in it | `AuraQuestionWidget(title: ..., onYes: send, child: TextField(...))` |
| `AuraDialogWidget` | the frame of a small page in the middle of the screen, for what has to be answered before anything else; it scrolls when the keyboard is up | `AuraDialogWidget(child: ...)`; a question with two answers is `AuraQuestionWidget` |
| `AuraAnswerWidget` | what became of it, drawn | `AuraAnswerWidget.done(title: 'Order accepted', strip: AuraStrip.ringsLink)`, `.refused(title:, note:)` |
| `showCustomSnackBarWidget`, `showCustomToast` | a message; it hangs under the clock and never over a button | as always; both hang a `AuraToastWidget` over everything (`auraMessage`), and it is felt in the hand |
| `showAuraUndo` | a message with a way back, only where the server can take it back | `showAuraUndo(context, message: ..., onUndo: restore)` |

A swipe is never the only way: the same act stands on the page as a button. What moves money or stock asks
first. What cannot be taken back stands apart from the next step, in an outline of rose.

### The frame

| Part | Take it for |
|---|---|
| `AuraNavBarWidget` | the bar of both modes: a word under every icon, one lamp that travels, counts in sand |
| `AuraPagesWidget` | the pages behind the bar: `AuraPagesWidget(shown: 2, pages: pages)`; each stays as it was left, one passes into the next |
| `AuraHeadShadeWidget` | over a page without a title bar, so that nothing is read behind the clock |
| `AuraSectionTitleWidget` | the name of a part of a page, with the way to all of it |
| `AuraPageBarWidget` | the head of a page: its name, the way back and what the page offers; a name that is too long for one line stands on two. `AuraPageBarWidget.withHead(head: ...)` where a person stands in place of a name |
| `CustomAppBarWidget` | the same head for the pages of a shop, with the market and the bill on it |
| `AuraFlagWidget` | a flag on a small card with an edge: `AuraFlagWidget(code: 'SA', width: 24)` |

### Names and words

* `AuraProductNameWidget(name: name, brand: brand)`: the name in full on up to two lines, its maker on a line of its own. `auraProductName(name)` is the name alone, for a sentence.
* `AuraNameText(name)`: any name that may be written in the other direction.
* `auraApart('Saudi Arabia (SA)')` keeps a Latin piece whole inside an Arabic line, `auraQuotesApart(...)` does it for everything between quotation marks.
* `auraTogether('9,000.00 SAR')` keeps an amount and its currency on one line inside a sentence.
* `count.grouped` (`lib/helper/counted.dart`) writes a count with its thousands apart: 66,086. Order numbers, codes and years stay as they are.
* `DayNames.named(context, day)`, `.range(...)`, `.hour(...)`: "Today", "Yesterday", "14 December". Never a date with slashes.
* `auraSpoken(<String?>[name, figure])` joins what a screen reader is told.

### For a part of your own

`AuraGrown` (grows once, again when its data changes), `AuraReadableBars` (touch, drag and reading out
for anything with bars), `auraOutline` (a path from an SVG string), `auraWay` (a road through points),
`AuraTexture`, `AuraCutBorder`, `AuraLight.of(context)` (every gradient there is). For what stands in a
row: `AuraFairLineWidget(words: ..., figure: ...)` (words and a figure on one line, each with the room it
needs), `AuraUnderPlaces` (things under places of unequal width, each near its own), `AuraNamesUnder` with
`AuraNameUnder` (names under marks that do not fit beside each other).

The app writes as large as the phone does, up to one and three tenths. Where `AuraLetters.areLarge(context)` says so, what stood
side by side stands under each other and one line may become two; `AuraLetters.widestWord(...)` tells how wide a place has to be
so that no word is broken.

## In the platform's mode

The same kit, with less light and more figures. What is different in `lib/features/platform_admin/`:

* An amount is shown digit for digit as the server wrote it, with the code of its currency before it as everywhere in the app (`PlatformAdminTexts.money`, `.codeFirst`). Nothing there rounds, adds or converts money, and nothing there reads the shop's `PriceConverter` (`test/platform_admin/platform_admin_money_rule_test.dart`).
* Over several markets only counts are put together, never amounts: markets sell in different currencies.
* A page imports from its own folder, the kit, the theme and the few helpers that `test/platform_admin/platform_admin_source_rules_test.dart` names, and from no other feature.
* An approval stays what it is: two people, a reason, a fresh code. Its page may look different, its steps may not.
* `PlatformCodeDisc('SA')` stands for a market, `PlatformTrendsStage`, `PlatformWaitingWork` and `PlatformMarketRows` are the first page and an example of the kit over figures of the platform.

## Rules a reviewer looks for

1. The page has one thing that leads, and it is the thing people come for.
2. Every amount is written by `PriceConverter` or by the server. Amounts of two currencies are never added; each has its line. In this code "amount" means money; a number of things is a quantity or a count.
3. A list says what it is sorted by. A list and its total come from the same answer.
4. Nothing is said by colour alone, by a swipe alone, or by a finger on a chart alone.
5. Every picture was looked at: day and night, Arabic and English, 360 and 390 wide, empty, waiting, refused, and with reduced motion.
6. Every function that was there is still there: `test/no_feature_is_lost_test.dart` counts them, and asks for a true reason in `tool/feature_inventory.dart` when one has moved.
7. Every screen, sheet and dialog has its row in `docs/design-register/`: `dart run tool/design_register.dart build` after a new one, `composed "<key>" "<what it is now>"` once it was judged by eye. `test/every_screen_is_in_the_design_register_test.dart` keeps the number that still waits, and it only goes down.

## Draw it

```bash
# Every part of the kit, both lights and both languages, without a server:
PICTURES=build/kit flutter test tool/draw_the_kit_test.dart

# Pages of the app against a server that holds test data (LOOK light|dark, LANGUAGE ar|en):
LOOK=dark LANGUAGE=ar WIDTH=360 TALL=740 ONLY=home,orders PICTURES=build/pictures \
  SELLER_EMAIL=... SELLER_PASSWORD=... flutter test --dart-define=GCC_STOREFRONTS_ENABLED=true \
  --dart-define=SHOP_ADDRESS=http://127.0.0.1:8420 tool/draw_the_app_test.dart

# Pages of the platform, over the answers its tests are given:
LOOK=dark LANGUAGE=ar WIDE=360 TALL=740 PICTURES=build/platform \
  flutter test tool/draw_the_platform_admin_test.dart

# The players of a product's own files, with small files of any kind in one folder.
PICTURES=build/players FILES=/a/folder/of/files \
  flutter test tool/draw_the_players_test.dart
```

`STILL=1` draws with reduced motion, `LETTERS=1.3` with larger letters. `ANSWERS=folder` answers the app from files instead: a file named after
the address holds the answer, one that ends in `.404` or `.500` refuses it, one that ends in `.never` keeps
the page waiting (`tool/answers_from_a_folder.dart`).

A movement is filmed one picture for each sixtieth of a second of the app's own clock, so that the film shows
what a phone draws when it keeps up, however slow the computer is. A circle stands where the finger is:

```bash
# FILM is today, sales, bar, swipe, order or stock:
FILM=swipe LOOK=light LANGUAGE=ar PICTURES=build/film SELLER_EMAIL=... SELLER_PASSWORD=... \
  flutter test --dart-define=GCC_STOREFRONTS_ENABLED=true --dart-define=SHOP_ADDRESS=http://127.0.0.1:8420 \
  tool/film_a_movement_test.dart
ffmpeg -framerate 60 -i build/film/%05d.png -c:v libx264 -crf 25 -pix_fmt yuv420p -movflags +faststart swipe.mp4
```

`COUNT=1` keeps no pictures and counts what a movement asks of a phone: the parts that were built anew for each
picture, and photographs decoded larger than they stand; `FILM=lists` throws the long lists. It does not say how
fast a real phone is: that is measured on one, in profile mode.

Read the log as well as the pictures. `WRONG page` is something that did not fit or broke, `CUT page` names
words that were shortened, `SMALL page` Arabic letters under 12.5 and any others under 11.

Parts are tested in `test/aura_kit/` with `showPart(tester, part, isStill: true, language: 'ar')` from
`test/support/a_part_of_the_kit.dart`; `feltSince(tester)` tells what the hand felt. A page with its words
is opened with `openWithWords` from `test/support/a_page_with_words.dart`.
`test/aura_kit/every_part_is_written_down_test.dart` keeps this page complete.

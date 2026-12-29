import 'package:syriacosmeticsmanger/theme/aura_look.dart';

/// Several small texts as one sentence for whoever hears the page, with the comma of its language.
String auraSpoken(Iterable<String?> parts) => parts
    .where((String? part) => part != null && part.isNotEmpty)
    .join(AuraType.languageCode == 'ar' ? '، ' : ', ');

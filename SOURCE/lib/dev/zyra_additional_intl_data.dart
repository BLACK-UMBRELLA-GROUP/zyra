// Generated from existing Node 24.22.3 / ICU 78.3 / CLDR 48.0.
// Adds only missing Hausa/Somali date and decimal metadata through public Intl
// APIs. Existing Intl locale metadata is never overwritten. No SDK file changes.
import 'dart:convert';
import 'package:intl/intl.dart' as intl;
import 'package:intl/date_symbol_data_custom.dart';
import 'package:intl/date_symbols.dart';
import 'package:intl/number_symbols.dart';
import 'package:intl/number_symbols_data.dart';

/// Call after initializeDateFormatting(), before constructing preview delegates.
/// Covers the used Gregorian date/decimal formats. Quarter labels and unused
/// timezone/currency/scientific formats are not claimed by this data extension.
void initializeZyraAdditionalIntlData() {
  final data = jsonDecode(_additionalIntlData) as Map<String, dynamic>;
  for (final entry in data.entries) {
    final row = entry.value as Map<String, dynamic>;
    final baseName = entry.key.replaceAll('-', '_');
    for (final name in [baseName, baseName.split('_').first]) {
      if (!intl.DateFormat.localeExists(name)) {
        final symbols = Map<String, dynamic>.from(row['symbols'] as Map);
        symbols['NAME'] = name;
        initializeDateFormattingCustom(
          locale: name,
          symbols: DateSymbols.deserializeFromMap(symbols),
          patterns: Map<String, String>.from(row['patterns'] as Map),
        );
      }
      if (!intl.NumberFormat.localeExists(name)) {
        final numbers = row['numbers'] as Map<String, dynamic>;
        numberFormatSymbols[name] = NumberSymbols(
          NAME: name,
          DECIMAL_SEP: numbers['DECIMAL_SEP'] as String,
          GROUP_SEP: numbers['GROUP_SEP'] as String,
          PERCENT: numbers['PERCENT'] as String,
          ZERO_DIGIT: numbers['ZERO_DIGIT'] as String,
          PLUS_SIGN: numbers['PLUS_SIGN'] as String,
          MINUS_SIGN: numbers['MINUS_SIGN'] as String,
          EXP_SYMBOL: numbers['EXP_SYMBOL'] as String,
          PERMILL: numbers['PERMILL'] as String,
          INFINITY: numbers['INFINITY'] as String,
          NAN: numbers['NAN'] as String,
          DECIMAL_PATTERN: numbers['DECIMAL_PATTERN'] as String,
          SCIENTIFIC_PATTERN: numbers['SCIENTIFIC_PATTERN'] as String,
          PERCENT_PATTERN: numbers['PERCENT_PATTERN'] as String,
          CURRENCY_PATTERN: numbers['CURRENCY_PATTERN'] as String,
          DEF_CURRENCY_CODE: numbers['DEF_CURRENCY_CODE'] as String,
        );
      }
    }
  }
}

const _additionalIntlData =
    r'''{"ha-NG":{"symbols":{"NAME":"ha_NG","ERAS":["K.H","BHAI"],"ERANAMES":["Kafin haihuwar annab","Bayan haihuwar annab"],"NARROWMONTHS":["J","F","M","A","M","Y","Y","A","S","O","N","D"],"STANDALONENARROWMONTHS":["J","F","M","A","M","Y","Y","A","S","O","N","D"],"MONTHS":["Janairu","Faburairu","Maris","Afirilu","Mayu","Yuni","Yuli","Agusta","Satumba","Oktoba","Nuwamba","Disamba"],"STANDALONEMONTHS":["Janairu","Faburairu","Maris","Afirilu","Mayu","Yuni","Yuli","Agusta","Satumba","Oktoba","Nuwamba","Disamba"],"SHORTMONTHS":["Jan","Fab","Mar","Afi","May","Yun","Yul","Agu","Sat","Okt","Nuw","Dis"],"STANDALONESHORTMONTHS":["Jan","Fab","Mar","Afi","May","Yun","Yul","Agu","Sat","Okt","Nuw","Dis"],"WEEKDAYS":["Lahadi","Litinin","Talata","Laraba","Alhamis","Jummaʼa","Asabar"],"STANDALONEWEEKDAYS":["Lahadi","Litinin","Talata","Laraba","Alhamis","Jummaʼa","Asabar"],"SHORTWEEKDAYS":["Lah","Lit","Tal","Lar","Alh","Jum","Asa"],"STANDALONESHORTWEEKDAYS":["Lah","Lit","Tal","Lar","Alh","Jum","Asa"],"NARROWWEEKDAYS":["L","L","T","L","A","J","A"],"STANDALONENARROWWEEKDAYS":["L","L","T","L","A","J","A"],"SHORTQUARTERS":[],"QUARTERS":[],"AMPMS":["SF","YM"],"FIRSTDAYOFWEEK":0,"WEEKENDRANGE":[5,6],"FIRSTWEEKCUTOFFDAY":0,"ZERODIGIT":"0","DATEFORMATS":["EEEE' 'd' 'MMMM', 'y","d' 'MMMM', 'y","d' 'MMM', 'y","d'/'M'/'yy"],"TIMEFORMATS":["HH':'mm':'ss' 'zzzz","HH':'mm':'ss' 'zzzz","HH':'mm':'ss","HH':'mm"],"DATETIMEFORMATS":["{1} da {0}","{1} da {0}","{1}, {0}","{1}, {0}"]},"patterns":{"y":"y","yMd":"y'-'MM'-'dd","yMMMd":"d' 'MMM', 'y","MMMEd":"EEE', 'MMM' 'd","yMMMMEEEEd":"EEEE' 'd' 'MMMM', 'y","yMMMM":"MMMM' 'y","MMMd":"MMM' 'd","d":"d","E":"EEE","H":"HH","Hm":"HH':'mm","Hms":"HH':'mm':'ss","jm":"HH':'mm","jms":"HH':'mm':'ss"},"numbers":{"NAME":"ha_NG","DECIMAL_SEP":".","GROUP_SEP":",","PERCENT":"%","ZERO_DIGIT":"0","PLUS_SIGN":"+","MINUS_SIGN":"-","EXP_SYMBOL":"E","PERMILL":"‰","INFINITY":"∞","NAN":"NaN","DECIMAL_PATTERN":"#,##0.###","SCIENTIFIC_PATTERN":"#E0","PERCENT_PATTERN":"#,##0%","CURRENCY_PATTERN":"¤ #,##0.00","DEF_CURRENCY_CODE":"NGN"}},"so-SO":{"symbols":{"NAME":"so_SO","ERAS":["BC","AD"],"ERANAMES":["Ciise Hortii","Ciise Dabadii"],"NARROWMONTHS":["J","F","M","A","M","J","L","O","S","O","N","D"],"STANDALONENARROWMONTHS":["J","F","M","A","M","J","L","O","S","O","N","D"],"MONTHS":["Janaayo","Febraayo","Maarso","Abriil","Maayo","Juun","Luulyo","Agosto","Sebtembar","Oktoobar","Noofeembar","Diseembar"],"STANDALONEMONTHS":["Jannaayo","Febraayo","Maarso","Abriil","Maayo","Juun","Luulyo","Ogosto","Sebteembar","Oktoobar","Noofeembar","Diseembar"],"SHORTMONTHS":["Jan","Feb","Mar","Abr","May","Jun","Lul","Ogs","Seb","Okt","Nof","Dis"],"STANDALONESHORTMONTHS":["Jan","Feb","Mar","Abr","May","Jun","Lul","Ogs","Seb","Okt","Nof","Dis"],"WEEKDAYS":["Axad","Isniin","Talaado","Arbaco","Khamiis","Jimco","Sabti"],"STANDALONEWEEKDAYS":["Axad","Isniin","Talaado","Arbaco","Khamiis","Jimco","Sabti"],"SHORTWEEKDAYS":["Axd","Isn","Tldo","Arbc","Khms","Jmc","Sbti"],"STANDALONESHORTWEEKDAYS":["Axd","Isn","Tldo","Arbc","Khms","Jmc","Sbti"],"NARROWWEEKDAYS":["A","I","T","A","Kh","J","S"],"STANDALONENARROWWEEKDAYS":["A","I","T","A","Kh","J","S"],"SHORTQUARTERS":[],"QUARTERS":[],"AMPMS":["GH","GD"],"FIRSTDAYOFWEEK":0,"WEEKENDRANGE":[5,6],"FIRSTWEEKCUTOFFDAY":0,"ZERODIGIT":"0","DATEFORMATS":["EEEE', 'MMMM' 'd', 'y","MMMM' 'd', 'y","dd'-'MMM'-'y","dd'/'MM'/'yy"],"TIMEFORMATS":["h':'mm':'ss' 'a' 'zzzz","h':'mm':'ss' 'a' 'zzzz","h':'mm':'ss' 'a","h':'mm' 'a"],"DATETIMEFORMATS":["{1} ee {0}","{1} ee {0}","{1} ee {0}","{1}, {0}"]},"patterns":{"y":"y","yMd":"M'/'d'/'y","yMMMd":"MMM' 'd', 'y","MMMEd":"EEE', 'MMM' 'd","yMMMMEEEEd":"EEEE', 'MMMM' 'd', 'y","yMMMM":"MMMM' 'y","MMMd":"MMM' 'd","d":"d","E":"EEE","H":"HH","Hm":"HH':'mm","Hms":"HH':'mm':'ss","jm":"h':'mm' 'a","jms":"h':'mm':'ss' 'a"},"numbers":{"NAME":"so_SO","DECIMAL_SEP":".","GROUP_SEP":",","PERCENT":"%","ZERO_DIGIT":"0","PLUS_SIGN":"+","MINUS_SIGN":"-","EXP_SYMBOL":"E","PERMILL":"‰","INFINITY":"∞","NAN":"MaL","DECIMAL_PATTERN":"#,##0.###","SCIENTIFIC_PATTERN":"#E0","PERCENT_PATTERN":"#,##0%","CURRENCY_PATTERN":"¤ #,##0","DEF_CURRENCY_CODE":"SOS"}}}''';

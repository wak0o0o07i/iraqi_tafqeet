/// Arabic words for whole Iraqi dinar amounts.
library;

const _ones = [
  '',
  'واحد',
  'اثنان',
  'ثلاثة',
  'أربعة',
  'خمسة',
  'ستة',
  'سبعة',
  'ثمانية',
  'تسعة',
  'عشرة',
  'أحد عشر',
  'اثنا عشر',
  'ثلاثة عشر',
  'أربعة عشر',
  'خمسة عشر',
  'ستة عشر',
  'سبعة عشر',
  'ثمانية عشر',
  'تسعة عشر',
];
const _tens = [
  '',
  '',
  'عشرون',
  'ثلاثون',
  'أربعون',
  'خمسون',
  'ستون',
  'سبعون',
  'ثمانون',
  'تسعون',
];
const _hundreds = [
  '',
  'مئة',
  'مئتان',
  'ثلاثمئة',
  'أربعمئة',
  'خمسمئة',
  'ستمئة',
  'سبعمئة',
  'ثمانمئة',
  'تسعمئة',
];

class _Scale {
  const _Scale(this.value, this.one, this.two, this.few, this.many);
  final int value;
  final String one, two, few, many;
}

const _scales = [
  _Scale(1000000000000, 'ترليون', 'ترليونان', 'ترليونات', 'ترليوناً'),
  _Scale(1000000000, 'مليار', 'ملياران', 'مليارات', 'ملياراً'),
  _Scale(1000000, 'مليون', 'مليونان', 'ملايين', 'مليوناً'),
  _Scale(1000, 'ألف', 'ألفان', 'آلاف', 'ألفاً'),
];

/// Largest supported amount.
const int maxAmount = 999999999999999;

/// 1..999. [construct] is true when a counted noun follows directly.
String _below1000(int n, {bool construct = false}) {
  final h = n ~/ 100, r = n % 100;
  final parts = <String>[];
  if (h > 0) {
    parts.add(construct && r == 0 && h == 2 ? 'مئتا' : _hundreds[h]);
  }
  if (r > 0) {
    if (r < 20) {
      parts.add(_ones[r]);
    } else {
      final u = r % 10;
      parts.add(u == 0 ? _tens[r ~/ 10] : '${_ones[u]} و${_tens[r ~/ 10]}');
    }
  }
  return parts.join(' و');
}

/// A group (1..999) followed by its scale word.
String _group(int g, _Scale s, {required bool construct}) {
  if (g == 1) return s.one;
  if (g == 2) return construct ? s.two.substring(0, s.two.length - 1) : s.two;
  final r = g % 100;
  if (r == 1 || r == 2) {
    final rest = _group(r, s, construct: construct);
    return '${_below1000(g - r, construct: true)} ${s.one} و$rest';
  }
  if (r == 0) return '${_below1000(g, construct: true)} ${s.one}';
  if (r <= 10) return '${_below1000(g)} ${s.few}';
  return '${_below1000(g)} ${construct ? s.one : s.many}';
}

String _words(int n, {required bool construct}) {
  final parts = <String>[];
  var rest = n;
  for (final s in _scales) {
    final g = rest ~/ s.value;
    rest %= s.value;
    if (g > 0) parts.add(_group(g, s, construct: construct && rest == 0));
  }
  if (rest > 0) parts.add(_below1000(rest, construct: construct));
  return parts.join(' و');
}

/// Returns [amount] dinars in words.
///
/// With [receipt] the result is wrapped in "فقط ... لا غير".
/// With [iraqi] the adjective "عراقي" is added in the matching form.
String tafqeetIqd(int amount, {bool receipt = false, bool iraqi = false}) {
  if (amount < 0 || amount > maxAmount) {
    throw RangeError.range(amount, 0, maxAmount, 'amount');
  }
  final r = amount % 100;
  String text;
  var adjective = 'عراقي';
  if (amount == 0) {
    text = 'صفر دينار';
  } else if (amount == 1) {
    text = 'دينار واحد';
  } else if (amount == 2) {
    text = 'ديناران';
    adjective = 'عراقيان';
  } else if (r == 1 || r == 2) {
    final tail = r == 1 ? 'دينار' : 'ديناران';
    if (r == 2) adjective = 'عراقيان';
    text = '${_words(amount - r, construct: true)} دينار و$tail';
  } else if (r >= 3 && r <= 10) {
    text = '${_words(amount, construct: true)} دنانير';
    adjective = 'عراقية';
  } else if (r >= 11) {
    text = '${_words(amount, construct: false)} ديناراً';
    adjective = 'عراقياً';
  } else {
    text = '${_words(amount, construct: true)} دينار';
  }
  if (iraqi) text = '$text $adjective';
  return receipt ? 'فقط $text لا غير' : text;
}

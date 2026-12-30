// Run: dart test/tafqeet_test.dart
import '../lib/iraqi_tafqeet.dart';

void main() {
  const cases = {
    0: 'صفر دينار',
    1: 'دينار واحد',
    2: 'ديناران',
    3: 'ثلاثة دنانير',
    10: 'عشرة دنانير',
    11: 'أحد عشر ديناراً',
    25: 'خمسة وعشرون ديناراً',
    100: 'مئة دينار',
    101: 'مئة دينار ودينار',
    200: 'مئتا دينار',
    250: 'مئتان وخمسون ديناراً',
    1000: 'ألف دينار',
    2000: 'ألفا دينار',
    3000: 'ثلاثة آلاف دينار',
    25000: 'خمسة وعشرون ألف دينار',
    25500: 'خمسة وعشرون ألفاً وخمسمئة دينار',
    101000: 'مئة ألف وألف دينار',
    200000: 'مئتا ألف دينار',
    1250000: 'مليون ومئتان وخمسون ألف دينار',
    2000000: 'مليونا دينار',
    15000000: 'خمسة عشر مليون دينار',
    3000000000: 'ثلاثة مليارات دينار',
  };
  var failed = 0;
  cases.forEach((n, want) {
    final got = tafqeetIqd(n);
    if (got != want) {
      failed++;
      print('FAIL $n: $got (expected $want)');
    }
  });
  if (tafqeetIqd(5000, receipt: true, iraqi: true) !=
      'فقط خمسة آلاف دينار عراقي لا غير')
    failed++;
  for (var n = 0; n <= 200000; n++) {
    final s = tafqeetIqd(n);
    if (s.isEmpty || s.contains('  ')) failed++;
  }
  tafqeetIqd(maxAmount);
  for (final bad in [-1, maxAmount + 1]) {
    try {
      tafqeetIqd(bad);
      failed++;
    } on RangeError {
      // expected
    }
  }
  if (failed > 0) throw StateError('$failed failures');
  print('OK: ${cases.length} cases + range checks');
}

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile/widgets/target_row.dart';

import '../test_utils/test_utils.dart';

void main() {
  testWidgets("Shows each target in a square of the given size",
      (tester) async {
    await pumpContext(
      tester,
      (_) => const TargetRow(
        [Placeholder(key: ValueKey(1)), Placeholder(key: ValueKey(2))],
        size: 12,
      ),
    );
    expect(find.byType(Placeholder), findsNWidgets(2));
    expect(tester.getSize(find.byKey(const ValueKey(1))), const Size(12, 12));
    expect(tester.getSize(find.byKey(const ValueKey(2))), const Size(12, 12));
  });

  testWidgets("Stays on one line, scaled down, if it doesn't fit",
      (tester) async {
    await pumpContext(
      tester,
      (_) => const Center(
        child: SizedBox(
          width: 50,
          child: TargetRow(
            [
              Placeholder(key: ValueKey(1)),
              Placeholder(key: ValueKey(2)),
              Placeholder(key: ValueKey(3)),
            ],
            size: 40,
          ),
        ),
      ),
    );
    var first = tester.getRect(find.byKey(const ValueKey(1)));
    var last = tester.getRect(find.byKey(const ValueKey(3)));
    expect(first.top, last.top);
    expect(first.width, lessThan(40));
    expect(last.right - first.left, moreOrLessEquals(50));
  });
}

// Run with flutter test --no-pub -r expanded test/benchmarks/match_history.dart.
// This measures Dart work in the host test VM, excluding raster and native I/O.
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../lib/logic/chessground_adapter.dart';
import '../../lib/logic/game_controller.dart';
import '../../lib/logic/move_calculation/move_classes/move.dart';
import '../../lib/model/app_model.dart';
import '../../lib/model/match_snapshot.dart';

void measure(String label, Object? Function() work) {
  for (var i = 0; i < 1500; i++) {
    work();
  }
  final samples = <int>[];
  final watch = Stopwatch();
  for (var i = 0; i < 1000; i++) {
    watch
      ..reset()
      ..start();
    work();
    watch.stop();
    samples.add(watch.elapsedMicroseconds);
  }
  samples.sort();
  print('$label (us) median ${samples[499]}, p95 ${samples[949]}');
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('history workloads', () {
    SharedPreferences.setMockInitialValues({});
    final model = AppModel()..playerCount = 2;
    addTearDown(model.dispose);
    final controller = GameController(model);
    model.gameController = controller;
    final board = controller.liveBoard;
    // Repeat a legal knight cycle without adjudicating draws, to isolate
    // position rendering and replay costs at controlled history lengths.
    const cycle = [(62, 45), (6, 21), (45, 62), (21, 6)];
    for (final plies in [20, 100, 300]) {
      while (board.moveStack.length < plies) {
        final step = cycle[board.moveStack.length % 4];
        board.push(Move(step.$1, step.$2));
      }
      measure(
        '$plies plies, warm board data',
        () => ChessgroundAdapter.buildGameData(model),
      );
      measure(
        '$plies plies, move serialization',
        () => board.moveStack.map(MatchSnapshot.encodeMove).toList(),
      );
      measure('$plies plies, review round trip', () {
        controller.reviewThrough(-1);
        controller.reviewThrough(plies - 2);
        controller.reviewThrough(null);
        return controller.board.moveStack.length;
      });
      expect(controller.board, same(board));
      expect(board.moveStack.length, plies);
    }
  });
}

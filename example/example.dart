import 'package:material_ui/material_ui.dart';
import 'package:reactive_notifier_replay/reactive_notifier_replay.dart';

/// A counter with undo and redo.
void main() => runApp(const CounterApp());

/// Holds the counter and its history, following the "create once, reuse
/// always" pattern of reactive_notifier.
mixin CounterService {
  static final counter = ReplayReactiveNotifier<int>(
    create: () => 0,
    historyLimit: 50,
  );

  static void increment() => counter.updateState(counter.notifier + 1);

  static void decrement() => counter.updateState(counter.notifier - 1);
}

class CounterApp extends StatelessWidget {
  const CounterApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(home: CounterPage());
  }
}

class CounterPage extends StatelessWidget {
  const CounterPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Replay counter'),
        actions: const [HistoryButtons()],
      ),
      body: Center(
        child: ListenableBuilder(
          listenable: CounterService.counter,
          builder: (context, _) => Text(
            '${CounterService.counter.notifier}',
            style: Theme.of(context).textTheme.displayMedium,
          ),
        ),
      ),
      floatingActionButton: const Column(
        mainAxisSize: .min,
        spacing: 12,
        children: [
          FloatingActionButton(
            heroTag: 'increment',
            onPressed: CounterService.increment,
            child: Icon(Icons.add),
          ),
          FloatingActionButton(
            heroTag: 'decrement',
            onPressed: CounterService.decrement,
            child: Icon(Icons.remove),
          ),
        ],
      ),
    );
  }
}

/// Undo and redo, enabled only when there is history to move through.
class HistoryButtons extends StatelessWidget {
  const HistoryButtons({super.key});

  @override
  Widget build(BuildContext context) {
    final counter = CounterService.counter;
    return ListenableBuilder(
      listenable: counter,
      builder: (context, _) => Row(
        mainAxisSize: .min,
        children: [
          IconButton(
            onPressed: counter.canUndo ? counter.undo : null,
            icon: const Icon(Icons.undo),
          ),
          IconButton(
            onPressed: counter.canRedo ? counter.redo : null,
            icon: const Icon(Icons.redo),
          ),
        ],
      ),
    );
  }
}

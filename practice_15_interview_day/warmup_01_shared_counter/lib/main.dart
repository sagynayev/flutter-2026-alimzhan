import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

void main() => runApp(
  ChangeNotifierProvider(create: (_) => CounterModel(), child: const App()),
);

class CounterModel extends ChangeNotifier {
  int value = 0;
  void increment() {
    value++;
    notifyListeners();
  }
}

class App extends StatelessWidget {
  const App({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Shared Counter',
    theme: ThemeData(colorSchemeSeed: Colors.blue),
    home: const CounterScreen(title: 'First screen'),
  );
}

class CounterScreen extends StatelessWidget {
  const CounterScreen({
    super.key,
    required this.title,
    this.canOpenNext = true,
  });
  final String title;
  final bool canOpenNext;
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(title)),
    body: Center(
      child: Text(
        'Count: ${context.watch<CounterModel>().value}',
        style: const TextStyle(fontSize: 28),
      ),
    ),
    floatingActionButton: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (canOpenNext)
          FloatingActionButton.small(
            heroTag: 'next',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const CounterScreen(
                  title: 'Second screen',
                  canOpenNext: false,
                ),
              ),
            ),
            child: const Icon(Icons.arrow_forward),
          ),
        const SizedBox(width: 12),
        FloatingActionButton(
          heroTag: 'add',
          onPressed: context.read<CounterModel>().increment,
          child: const Icon(Icons.add),
        ),
      ],
    ),
  );
}

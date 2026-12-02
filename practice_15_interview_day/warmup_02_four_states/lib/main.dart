import 'package:flutter/material.dart';

void main() => runApp(const MaterialApp(home: FourStatesScreen()));

enum ViewState { loading, data, empty, error }

class FourStatesScreen extends StatefulWidget {
  const FourStatesScreen({super.key});
  @override
  State<FourStatesScreen> createState() => _FourStatesScreenState();
}

class _FourStatesScreenState extends State<FourStatesScreen> {
  ViewState state = ViewState.loading;
  Widget content() => switch (state) {
    ViewState.loading => const CircularProgressIndicator(),
    ViewState.data => const Text('Three items loaded'),
    ViewState.empty => const Text('Nothing here yet'),
    ViewState.error => FilledButton(
      onPressed: () => setState(() => state = ViewState.loading),
      child: const Text('Retry'),
    ),
  };
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Four states')),
    body: Column(
      children: [
        Wrap(
          children: ViewState.values
              .map(
                (value) => TextButton(
                  onPressed: () => setState(() => state = value),
                  child: Text(value.name),
                ),
              )
              .toList(),
        ),
        Expanded(child: Center(child: content())),
      ],
    ),
  );
}

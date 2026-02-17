import 'package:flutter/material.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Counter App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(primarySwatch: Colors.blue),
      home: const CounterWidget(),
    );
  }
}

class CounterWidget extends StatefulWidget {
  const CounterWidget({super.key});

  @override
  State<CounterWidget> createState() => _CounterWidgetState();
}

class _CounterWidgetState extends State<CounterWidget> {
  static const int _minCounter = 0;
  static const int _maxCounter = 100;
  static const int _greenThreshold = 50;

  int _counter = 0;
  int _incrementBy = 1;

  final TextEditingController _incController =
      TextEditingController(text: "1");

  final List<int> _history = [];

  String _statusMessage = "";

  @override
  void dispose() {
    _incController.dispose();
    super.dispose();
  }

  // color logic
  Color get counterColor {
    if (_counter == 0) return Colors.red;
    if (_counter > _greenThreshold) return Colors.green;
    return Colors.black;
  }

  void _setCounter(int newValue) {
    if (newValue < _minCounter) newValue = _minCounter;

    if (newValue > _maxCounter) {
      newValue = _maxCounter;
      _statusMessage = "Maximum limit reached!";
    } else {
      _statusMessage = "";
    }

    setState(() {
      _counter = newValue;
    });

    if (newValue == 100) {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text("Maximum limit reached!"),
          content: Text("Counter has to be lower than $newValue!"),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("OK"),
            )
          ],
        ),
      );
    }
  }

  void _incrementCounter() {
    _history.add(_counter);
    _setCounter(_counter + _incrementBy);
  }

  void _decrementCounter() {
    if (_counter == 0) {
      setState(() {
        _statusMessage = "Counter can't go below 0.";
      });
      return;
    }
    _history.add(_counter);
    _setCounter(_counter - 1);
  }

  void _resetCounter() {
    if (_counter == 0) return;
    _history.add(_counter);
    _setCounter(0);
  }

  void _undo() {
    if (_history.isEmpty) {
      setState(() {
        _statusMessage = "Nothing to undo.";
      });
      return;
    }

    setState(() {
      _counter = _history.removeLast();
      _statusMessage = "";
    });
  }

  void _updateIncrementValue(String text) {
    final parsed = int.tryParse(text.trim());

    setState(() {
      if (parsed == null || parsed <= 0) {
        _incrementBy = 1;
        _statusMessage = "Invalid increment. Using +1.";
      } else {
        _incrementBy = parsed;
        _statusMessage = "";
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Enhanced Counter App")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Counter Display
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                border: Border.all(color: counterColor, width: 2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  const Text("Counter Value",
                      style: TextStyle(fontSize: 18)),
                  const SizedBox(height: 10),
                  Text(
                    "$_counter",
                    style: TextStyle(
                      fontSize: 56,
                      fontWeight: FontWeight.bold,
                      color: counterColor,
                    ),
                  ),
                  if (_statusMessage.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    Text(_statusMessage),
                  ]
                ],
              ),
            ),

            const SizedBox(height: 16),

            Slider(
              min: _minCounter.toDouble(),
              max: _maxCounter.toDouble(),
              value: _counter.toDouble(),

              onChanged: (double value) {
                setState(() {
                  _counter = value.toInt();
                });
              },

              // Save history ONCE upon releases
              onChangeEnd: (double value) {
                int newValue = value.toInt();

                if (_history.isEmpty || _history.last != _counter) {
                  _history.add(_counter);
                }

                _setCounter(newValue);
              },

              activeColor: Colors.blue,
              inactiveColor: Colors.red,
            ),

            const SizedBox(height: 8),

            // Custom incremnt input
            TextField(
              controller: _incController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: "Custom Increment (ex: 2, 5)",
                helperText: "Current increment: +$_incrementBy",
                border: const OutlineInputBorder(),
              ),
              onChanged: _updateIncrementValue,
            ),

            const SizedBox(height: 16),

            // Buttons
            Wrap(
              spacing: 10,
              children: [
                ElevatedButton(
                  onPressed: _incrementCounter,
                  child: Text("Increment (+$_incrementBy)"),
                ),
                ElevatedButton(
                  onPressed: _decrementCounter,
                  child: const Text("Decrement"),
                ),
                ElevatedButton(
                  onPressed: _resetCounter,
                  child: const Text("Reset"),
                ),
                OutlinedButton(
                  onPressed: _undo,
                  child: const Text("Undo"),
                ),
              ],
            ),

            const SizedBox(height: 20),

            // History
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                "Counter History (most recent last):",
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            const SizedBox(height: 8),

            if (_history.isEmpty)
              const Align(
                alignment: Alignment.centerLeft,
                child: Text("No history yet."),
              )
            else
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: _history
                      .asMap()
                      .entries
                      .map(
                        (entry) => Align(
                          alignment: Alignment.centerLeft,
                          child: Text("${entry.key + 1}. ${entry.value}"),
                        ),
                      )
                      .toList(),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';

void main() => runApp(NumberGridApp());

enum Rule { odd, even, prime, fibonacci }

class NumberGridApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Number Grid',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: NumberGridPage(),
    );
  }
}

class NumberGridPage extends StatefulWidget {
  @override
  _NumberGridPageState createState() => _NumberGridPageState();
}

class _NumberGridPageState extends State<NumberGridPage> {
  Rule _selectedRule = Rule.odd;
  final List<int> numbers = List<int>.generate(100, (i) => i + 1);
  Set<int> _primeSet = {};
  Set<int> _fibSet = {};
  Set<int> _highlightSet = {};

  @override
  void initState() {
    super.initState();
    _primeSet = _sievePrimesUpTo(100);
    _fibSet = _fibonacciUpTo(100);
    // initialize highlight set without calling setState during init
    _updateHighlightSet();
  }

  Set<int> _sievePrimesUpTo(int n) {
    if (n < 2) return {};
    final isPrime = List<bool>.filled(n + 1, true);
    isPrime[0] = false;
    isPrime[1] = false;
    for (int p = 2; p * p <= n; p++) {
      if (isPrime[p]) {
        for (int multiple = p * p; multiple <= n; multiple += p) {
          isPrime[multiple] = false;
        }
      }
    }
    final primes = <int>{};
    for (int i = 2; i <= n; i++) {
      if (isPrime[i]) primes.add(i);
    }
    return primes;
  }

  Set<int> _fibonacciUpTo(int n) {
    final fibs = <int>{};
    int a = 0, b = 1;
    while (a <= n) {
      if (a >= 1) fibs.add(a);
      int next = a + b;
      a = b;
      b = next;
    }
    return fibs;
  }

  void _updateHighlightSet() {
    switch (_selectedRule) {
      case Rule.odd:
        _highlightSet = numbers.where((x) => x.isOdd).toSet();
        break;
      case Rule.even:
        _highlightSet = numbers.where((x) => x.isEven).toSet();
        break;
      case Rule.prime:
        _highlightSet = _primeSet;
        break;
      case Rule.fibonacci:
        _highlightSet = _fibSet;
        break;
    }
    // removed setState() from here to avoid redundant rebuilds;
    // callers should call setState when appropriate.
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Number Grid (1..100)'),
        centerTitle: true,
      ),
      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              children: [
                Text('Highlight rule:'),
                SizedBox(width: 12),
                DropdownButton<Rule>(
                  value: _selectedRule,
                  onChanged: (Rule? newRule) {
                    if (newRule == null) return;
                    // call setState once and update highlight set inside it
                    setState(() {
                      _selectedRule = newRule;
                      _updateHighlightSet();
                    });
                  },
                  items: [
                    DropdownMenuItem(value: Rule.odd, child: Text('Odd Numbers')),
                    DropdownMenuItem(value: Rule.even, child: Text('Even Numbers')),
                    DropdownMenuItem(value: Rule.prime, child: Text('Prime Numbers')),
                    DropdownMenuItem(value: Rule.fibonacci, child: Text('Fibonacci Numbers')),
                  ],
                ),
                Spacer(),
                // small legend
                Row(
                  children: [
                    Container(width: 16, height: 16, color: Colors.orange),
                    SizedBox(width: 6),
                    Text('Highlighted'),
                  ],
                )
              ],
            ),
          ),
          Expanded(
            child: Padding(
              padding: EdgeInsets.all(8),
              child: GridView.count(
                crossAxisCount: 10,
                crossAxisSpacing: 6,
                mainAxisSpacing: 6,
                children: numbers.map((num) {
                  final highlighted = _highlightSet.contains(num);
                  return AnimatedContainer(
                    duration: Duration(milliseconds: 220),
                    decoration: BoxDecoration(
                      color: highlighted ? Colors.orange : Colors.grey.shade200,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: Colors.black12),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      '$num',
                      style: TextStyle(
                        fontWeight: highlighted ? FontWeight.bold : FontWeight.normal,
                        color: highlighted ? Colors.white : Colors.black87,
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// No changes needed — current implementation meets the requirements:
// - Displays numbers 1..100 in a GridView
// - Rules: odd, even, prime (sieve), fibonacci (precomputed)
// - Dropdown to change rule; updates highlight set efficiently
// - AnimatedContainer for smooth UI transitions

import 'package:flutter/material.dart';

class CalculatorScreen extends StatefulWidget {
  const CalculatorScreen({super.key});

  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  static const List<String> _buttons = [
    'C',
    '*',
    '/',
    '<-',
    '1',
    '2',
    '3',
    '+',
    '4',
    '5',
    '6',
    '-',
    '7',
    '8',
    '9',
    '*',
    '%',
    '0',
    '.',
    '=',
  ];

  String _display = '0';
  double? _acc;
  String? _pendingOp;
  bool _shouldResetInput = true;



  void _clearAll() {
    setState(() {
      _display = '0';
      _acc = null;
      _pendingOp = null;
      _shouldResetInput = true;
    });
  }

  void _backspace() {
    if (_shouldResetInput) return;
    setState(() {
      if (_display.length <= 1) {
        _display = '0';
      } else {
        _display = _display.substring(0, _display.length - 1);
      }
    });
  }

  double _parseDisplay() => double.tryParse(_display) ?? 0.0;

  String _formatNumber(double value) {
    // Avoid showing 2.00000000003 etc.
    final rounded = (value * 1e12).roundToDouble() / 1e12;
    if (rounded == rounded.roundToDouble()) {
      return rounded.toStringAsFixed(0);
    }
    return rounded.toString();
  }

  double _applyOp(double left, double right, String op) {
    switch (op) {
      case '+':
        return left + right;
      case '-':
        return left - right;
      case '*':
        return left * right;
      case '/':
        return right == 0 ? double.nan : left / right;
      case '%':
        return left % right;
      default:
        return right;
    }
  }

  void _inputDigitOrDot(String label) {
    setState(() {
      if (_shouldResetInput) {
        _display = label == '.' ? '0.' : label;
        _shouldResetInput = false;
        return;
      }

      if (label == '.') {
        if (_display.contains('.')) return;
        _display = '$_display.';
        return;
      }

      if (_display == '0') {
        _display = label;
      } else {
        _display += label;
      }
    });
  }

  void _chooseOperator(String op) {
    final current = _parseDisplay();

    setState(() {
      if (_pendingOp == null) {
        _acc = current;
      } else {
        final a = _acc ?? 0.0;
        final result = _applyOp(a, current, _pendingOp!);
        _acc = result;
        if (result.isNaN || result.isInfinite) {
          _display = 'Error';
          _shouldResetInput = true;
          _pendingOp = null;
          _acc = null;
          return;
        }
        _display = _formatNumber(result);
      }

      _pendingOp = op;
      _shouldResetInput = true;
    });
  }

  void _evaluate() {
    if (_pendingOp == null) return;
    final current = _parseDisplay();

    setState(() {
      final a = _acc ?? 0.0;
      final result = _applyOp(a, current, _pendingOp!);
      if (result.isNaN || result.isInfinite) {
        _display = 'Error';
        _acc = null;
        _pendingOp = null;
        _shouldResetInput = true;
        return;
      }

      _display = _formatNumber(result);
      _acc = null;
      _pendingOp = null;
      _shouldResetInput = true;
    });
  }

  bool _isOperator(String label) => '+-*/%'.contains(label);

  @override
  Widget build(BuildContext context) {
    final displayStyle = TextStyle(
      fontSize: 28,
      color: _display == 'Error' ? Colors.red : Colors.black,
      fontFeatures: const [FontFeature.tabularFigures()],
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Calculator App'),
        centerTitle: true,
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        leading: const BackButton(color: Colors.white),
      ),
      body: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Container(
              width: double.infinity,
              height: 80,
              padding: const EdgeInsets.all(12),
              alignment: Alignment.centerRight,
              decoration: BoxDecoration(
                color: const Color(0xFFFAFAFA),
                border: Border.all(color: Colors.grey.shade400),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(_display, style: displayStyle),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: GridView.builder(
                itemCount: _buttons.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 4,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 0.8,
                ),
                itemBuilder: (context, index) {
                  final label = _buttons[index];

                  final isAction = label == 'C' || label == '<-' || label == '=';
                  final isOperator = _isOperator(label);

                  return ElevatedButton(
                    onPressed: () {
                      if (label == 'C') {
                        _clearAll();
                      } else if (label == '<-') {
                        _backspace();
                      } else if (label == '=') {
                        _evaluate();
                      } else if (isOperator) {
                        _chooseOperator(label);
                      } else {
                        _inputDigitOrDot(label);
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: isAction
                          ? const Color(0xFFE3F2FD)
                          : isOperator
                              ? const Color(0xFFEDEDED)
                              : const Color(0xFFEDEDED),
                      foregroundColor: Colors.black,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    child: Text(
                      label,
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: isAction ? FontWeight.w700 : FontWeight.w500,
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
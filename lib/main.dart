import 'package:material_ui/material_ui.dart';

void main() {
  runApp(const CalculatorApp());
}

class CalculatorApp extends StatelessWidget {
  const CalculatorApp({super.key});

  @override
  Widget build(BuildContext context) {
    const accent = Color(0xFF8F9BFF);
    return MaterialApp(
      title: 'Calculator',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        colorScheme: ColorScheme.fromSeed(
          seedColor: accent,
          brightness: Brightness.dark,
        ),
        scaffoldBackgroundColor: const Color(0xFF111318),
        useMaterial3: true,
      ),
      home: const CalculatorPage(),
    );
  }
}

class CalculatorPage extends StatefulWidget {
  const CalculatorPage({super.key});

  @override
  State<CalculatorPage> createState() => _CalculatorPageState();
}

class _CalculatorPageState extends State<CalculatorPage> {
  String _display = '0';
  String _history = '';
  String? _pendingOperator;
  double? _leftOperand;
  bool _startNewNumber = true;

  void _handleButton(String label) {
    setState(() {
      if ('0123456789.'.contains(label) && label.isNotEmpty) {
        _inputDigit(label);
        return;
      }

      switch (label) {
        case 'AC':
          _clear();
        case '⌫':
          _deleteLastDigit();
        case '+/−':
          _toggleSign();
        case '%':
          _applyPercent();
        case '+':
        case '−':
        case '×':
        case '÷':
          _selectOperator(label);
        case '=':
          _calculateResult();
      }
    });
  }

  void _inputDigit(String digit) {
    if (_display == 'Error') {
      _clear();
    }

    if (digit == '.' && !_startNewNumber && _display.contains('.')) {
      return;
    }

    if (_startNewNumber) {
      _display = digit == '.' ? '0.' : digit;
      _startNewNumber = false;
      return;
    }

    if (_display == '0' && digit != '.') {
      _display = digit;
    } else {
      _display += digit;
    }
  }

  void _selectOperator(String operator) {
    final current = double.tryParse(_display);
    if (current == null) return;

    if (_pendingOperator != null && !_startNewNumber && _leftOperand != null) {
      final result = _calculate(_leftOperand!, current, _pendingOperator!);
      if (result == null) {
        _showError();
        return;
      }
      _leftOperand = result;
      _display = _formatNumber(result);
    } else {
      _leftOperand = current;
    }

    _pendingOperator = operator;
    _history = '${_formatNumber(_leftOperand!)} $operator';
    _startNewNumber = true;
  }

  void _calculateResult() {
    final left = _leftOperand;
    final operator = _pendingOperator;
    final right = double.tryParse(_display);
    if (left == null || operator == null || right == null) return;

    final result = _calculate(left, right, operator);
    if (result == null) {
      _showError();
      return;
    }

    _history = '${_formatNumber(left)} $operator ${_formatNumber(right)} =';
    _display = _formatNumber(result);
    _leftOperand = null;
    _pendingOperator = null;
    _startNewNumber = true;
  }

  double? _calculate(double left, double right, String operator) {
    switch (operator) {
      case '+':
        return left + right;
      case '−':
        return left - right;
      case '×':
        return left * right;
      case '÷':
        return right == 0 ? null : left / right;
    }
    return null;
  }

  void _toggleSign() {
    final value = double.tryParse(_display);
    if (value == null) return;
    _display = _formatNumber(-value);
    _startNewNumber = false;
  }

  void _applyPercent() {
    final value = double.tryParse(_display);
    if (value == null) return;
    _display = _formatNumber(value / 100);
    _startNewNumber = false;
  }

  void _deleteLastDigit() {
    if (_display == 'Error') {
      _clear();
      return;
    }
    if (_display.length <= 1 ||
        (_display.length == 2 && _display.startsWith('-'))) {
      _display = '0';
    } else {
      _display = _display.substring(0, _display.length - 1);
    }
    _startNewNumber = false;
  }

  void _clear() {
    _display = '0';
    _history = '';
    _pendingOperator = null;
    _leftOperand = null;
    _startNewNumber = true;
  }

  void _showError() {
    _display = 'Error';
    _history = '';
    _pendingOperator = null;
    _leftOperand = null;
    _startNewNumber = true;
  }

  String _formatNumber(double value) {
    if (!value.isFinite) return 'Error';
    if (value == 0) return '0';
    if (value.abs() >= 1e12) return value.toString();
    return value.toStringAsFixed(8).replaceFirst(RegExp(r'\.?0+$'), '');
  }

  @override
  Widget build(BuildContext context) {
    const rows = [
      ['AC', '+/−', '%', '÷'],
      ['7', '8', '9', '×'],
      ['4', '5', '6', '−'],
      ['1', '2', '3', '+'],
      ['0', '.', '⌫', '='],
    ];

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'CALCULATOR',
                style: TextStyle(
                  color: Color(0xFF9297A3),
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 2,
                ),
              ),
              Expanded(
                flex: 3,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    SizedBox(
                      width: double.infinity,
                      child: Text(
                        _history,
                        key: const ValueKey('history'),
                        maxLines: 1,
                        textAlign: TextAlign.right,
                        style: const TextStyle(
                          color: Color(0xFF9297A3),
                          fontSize: 22,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      width: double.infinity,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerRight,
                        child: Text(
                          _display,
                          key: const ValueKey('display'),
                          style: const TextStyle(
                            fontSize: 72,
                            fontWeight: FontWeight.w300,
                            height: 1.1,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Expanded(
                flex: 5,
                child: Column(
                  children: [
                    for (final row in rows)
                      Expanded(
                        child: Row(
                          children: [
                            for (final label in row)
                              Expanded(
                                child: Padding(
                                  padding: const EdgeInsets.all(5),
                                  child: _CalculatorButton(
                                    label: label,
                                    onPressed: () => _handleButton(label),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CalculatorButton extends StatelessWidget {
  const _CalculatorButton({required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final isEquals = label == '=';
    final isOperator = const {'+', '−', '×', '÷'}.contains(label);
    final isUtility = const {'AC', '+/−', '%', '⌫'}.contains(label);
    final backgroundColor = isEquals
        ? const Color(0xFF8F9BFF)
        : isOperator
        ? const Color(0xFF252A36)
        : isUtility
        ? const Color(0xFF252830)
        : const Color(0xFF1A1D24);
    final foregroundColor = isEquals
        ? const Color(0xFF10131A)
        : isOperator
        ? const Color(0xFFADB6FF)
        : Colors.white;

    return SizedBox.expand(
      child: FilledButton(
        key: ValueKey('button_$label'),
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: backgroundColor,
          foregroundColor: foregroundColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          padding: EdgeInsets.zero,
        ),
        child: Text(
          label,
          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w500),
        ),
      ),
    );
  }
}

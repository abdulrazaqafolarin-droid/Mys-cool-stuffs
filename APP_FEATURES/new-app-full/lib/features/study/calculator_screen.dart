import 'package:flutter/material.dart';

import '../../design/app_theme.dart';

class CalculatorScreen extends StatefulWidget {
  const CalculatorScreen({super.key});

  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  String _input = '';
  String _result = '';
  String? _error;

  void _press(String key) {
    setState(() {
      _error = null;
      switch (key) {
        case 'C':
          _input = '';
          _result = '';
          break;
        case 'DEL':
          if (_input.isNotEmpty) {
            _input = _input.substring(0, _input.length - 1);
          }
          break;
        case '=':
          _evaluate();
          break;
        default:
          _input += key;
      }
    });
  }

  void _evaluate() {
    if (_input.trim().isEmpty) return;
    try {
      final value = _ExpressionParser(_input).parse();
      if (value.isNaN || value.isInfinite) {
        _error = 'Cannot divide by zero';
        return;
      }
      _result = _format(value);
    } catch (_) {
      _error = 'Invalid expression';
    }
  }

  String _format(double value) {
    if (value == value.roundToDouble()) return value.toInt().toString();
    return value
        .toStringAsFixed(6)
        .replaceFirst(RegExp(r'0+$'), '')
        .replaceFirst(
          RegExp(r'\.$'),
          '',
        );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Calculator')),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              flex: 2,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                color: AppColors.ink,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Text(
                        _input.isEmpty ? '0' : _input,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 32,
                          fontWeight: FontWeight.w300,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _error ?? (_result.isEmpty ? '' : '= $_result'),
                      style: TextStyle(
                        color: _error == null
                            ? AppColors.rose200
                            : AppColors.error,
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              flex: 3,
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: Column(
                  children: [
                    _row(['C', 'DEL', '%', '÷']),
                    _row(['7', '8', '9', '×']),
                    _row(['4', '5', '6', '-']),
                    _row(['1', '2', '3', '+']),
                    _row(['0', '.', '=', '='], mergeLast: true),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
              child: Text(
                'Basic calculator ported from the old app. It supports '
                '+ - × ÷, brackets, decimals and percentages.',
                textAlign: TextAlign.center,
                style: theme.textTheme.labelSmall,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _row(List<String> keys, {bool mergeLast = false}) {
    return Expanded(
      child: Row(
        children: [
          for (var i = 0; i < keys.length; i++)
            if (!(mergeLast && i == keys.length - 1))
              Expanded(
                flex: mergeLast && i == 2 ? 2 : 1,
                child: Padding(
                  padding: const EdgeInsets.all(4),
                  child: _button(
                    mergeLast && i == 2 ? '=' : keys[i],
                    wide: mergeLast && i == 2,
                  ),
                ),
              ),
        ],
      ),
    );
  }

  Widget _button(String label, {bool wide = false}) {
    final isOperator = ['÷', '×', '-', '+', '=', '%'].contains(label);
    final isAction = ['C', 'DEL'].contains(label);
    final background = isOperator
        ? AppColors.primary
        : isAction
            ? AppColors.primarySoft
            : AppColors.surface;
    final foreground = isOperator
        ? Colors.white
        : isAction
            ? AppColors.primaryDeep
            : AppColors.ink;

    return SizedBox(
      width: double.infinity,
      child: Material(
        color: background,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: () => _press(wide ? '=' : label),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w600,
                color: foreground,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Small recursive-descent evaluator. It deliberately avoids `eval`.
class _ExpressionParser {
  _ExpressionParser(String input)
      : _text = input.replaceAll('×', '*').replaceAll('÷', '/');

  final String _text;
  int _pos = 0;

  double parse() {
    final value = _expression();
    _skip();
    if (_pos != _text.length) throw const FormatException('Unexpected input');
    return value;
  }

  double _expression() {
    var value = _term();
    while (true) {
      _skip();
      if (_match('+')) {
        value += _term();
      } else if (_match('-')) {
        value -= _term();
      } else {
        return value;
      }
    }
  }

  double _term() {
    var value = _factor();
    while (true) {
      _skip();
      if (_match('*')) {
        value *= _factor();
      } else if (_match('/')) {
        value /= _factor();
      } else {
        return value;
      }
    }
  }

  double _factor() {
    _skip();
    if (_match('+')) return _factor();
    if (_match('-')) return -_factor();
    if (_match('(')) {
      final value = _expression();
      if (!_match(')')) throw const FormatException('Missing )');
      return value;
    }
    final start = _pos;
    while (_pos < _text.length && RegExp(r'[0-9.]').hasMatch(_text[_pos])) {
      _pos += 1;
    }
    if (start == _pos) throw const FormatException('Expected number');
    var value = double.parse(_text.substring(start, _pos));
    if (_match('%')) value /= 100;
    return value;
  }

  bool _match(String char) {
    _skip();
    if (_pos < _text.length && _text[_pos] == char) {
      _pos += 1;
      return true;
    }
    return false;
  }

  void _skip() {
    while (_pos < _text.length && _text[_pos] == ' ') {
      _pos += 1;
    }
  }
}

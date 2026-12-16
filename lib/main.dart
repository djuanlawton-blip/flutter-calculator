import 'package:flutter/material.dart';
import 'package:expressions/expressions.dart';

void main() {
  runApp(const MyApp());
}

// Main application
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Calculator',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.deepPurple,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      home: const Calculator(),
    );
  }
}

// Calculator screen
class Calculator extends StatefulWidget {
  const Calculator({super.key});

  @override
  State<Calculator> createState() => _CalculatorState();
}

class _CalculatorState extends State<Calculator> {
  // Stores the current expression and result
  String _expression = '';
  String _result = '';
  bool _calculated = false;

  // Calculator buttons
  final List<String> _buttons = [
  '7', '8', '9', '/',
  '4', '5', '6', '*',
  '1', '2', '3', '-',
  'C', '0', '=', '+',
  'x²',
];

  // Check whether a button is an arithmetic operator
  bool _isOperator(String value) {
    return ['+', '-', '*', '/'].contains(value);
  }

  // Handle calculator button presses
  void _onButtonPressed(String value) {
    setState(() {

      // Square the current expression or previous result
if (value == 'x²') {
  if (_expression.isEmpty) {
    return;
  }

  if (!_calculated) {
    _calculate();
  }

  final number = double.tryParse(_result);

  if (number == null) {
    return;
  }

  _expression = '($number)*($number)';
  _calculate();
  return;
}
      // Clear the calculator
      if (value == 'C') {
        _expression = '';
        _result = '';
        _calculated = false;
        return;
      }

      // Evaluate the expression
      if (value == '=') {
        if (!_calculated && _expression.isNotEmpty) {
          _calculate();
        }
        return;
      }

      // Continue from the previous result
      // or begin a new calculation
      if (_calculated) {
        if (_isOperator(value) && _result != 'Error') {
          _expression = _result;
        } else {
          _expression = '';
        }

        _result = '';
        _calculated = false;
      }

      // Prevent invalid operator placement
      if (_isOperator(value)) {
        if (_expression.isEmpty) {
          if (value == '-') {
            _expression = value;
          }
          return;
        }

        if (_expression == '-') {
          return;
        }

        String lastCharacter =
            _expression[_expression.length - 1];

        // Replace consecutive operators
        if (_isOperator(lastCharacter)) {
          _expression = _expression.substring(
            0,
            _expression.length - 1,
          );
        }
      }

      // Add the selected number or operator
      _expression += value;
    });
  }

  // Calculate using algebraic order of operations
  void _calculate() {
    try {
      final expression = Expression.parse(_expression);

      const evaluator = ExpressionEvaluator();

      final answer = evaluator.eval(
        expression,
        <String, dynamic>{},
      );

      // Handle division by zero and invalid results
      if (answer is! num || !answer.isFinite) {
        throw Exception('Invalid calculation');
      }

      // Format the result
      if (answer is int) {
        _result = answer.toString();
      } else {
        _result = answer
            .toStringAsPrecision(12)
            .replaceFirst(
              RegExp(r'(\.\d*?[1-9])0+$'),
              r'$1',
            )
            .replaceFirst(RegExp(r'\.0+$'), '');
      }

      _calculated = true;
    } catch (e) {
      _result = 'Error';
      _calculated = true;
    }
  }

  // Format the expression with spaces for readability
  String _formatExpression(String expression) {
    return expression
        .replaceAllMapped(
          RegExp(r'[+\-*/]'),
          (match) => ' ${match.group(0)} ',
        )
        .trim();
  }

  // Assign colors to different button types
  Color _buttonColor(String value) {
    if (value == 'C') {
      return Colors.red.shade700;
    }

    if (value == '=') {
      return Colors.green.shade700;
    }

    if (_isOperator(value) || value == 'x²') {
      return Colors.deepPurple;
    }

    return const Color(0xFF30303E);
  }

  // Create an individual calculator button
  Widget _buildButton(String value) {
    return ElevatedButton(
      onPressed: () => _onButtonPressed(value),
      style: ElevatedButton.styleFrom(
        backgroundColor: _buttonColor(value),
        foregroundColor: Colors.white,
        padding: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(15),
        ),
      ),
      child: Text(
        value,
        style: const TextStyle(
          fontSize: 28,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  // Build the calculator interface
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF15151E),

      appBar: AppBar(
        title: const Text(
          "D'juan Lawton's Calculator",
        ),
        centerTitle: true,
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),

      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),

          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: 450,
            ),

            child: Column(
              children: [
                // Accumulator display
                Container(
                  width: double.infinity,
                  constraints: const BoxConstraints(
                    minHeight: 130,
                  ),
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: const Color(0xFF252532),
                    borderRadius: BorderRadius.circular(15),
                  ),

                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.end,
                    children: [
                      // Display the current expression
                      Text(
                        _expression.isEmpty
                            ? '0'
                            : '${_formatExpression(_expression)}'
                                '${_calculated ? ' =' : ''}',
                        textAlign: TextAlign.right,
                        style: const TextStyle(
                          fontSize: 25,
                          color: Colors.white70,
                        ),
                      ),

                      const SizedBox(height: 10),

                      // Display the calculation result
                      Text(
                        _result,
                        textAlign: TextAlign.right,
                        style: TextStyle(
                          fontSize: 40,
                          fontWeight: FontWeight.bold,
                          color: _result == 'Error'
                              ? Colors.redAccent
                              : Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // Calculator button grid
                GridView.builder(
                  shrinkWrap: true,
                  physics:
                      const NeverScrollableScrollPhysics(),
                  itemCount: _buttons.length,

                  gridDelegate:
                      const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 4,
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                    childAspectRatio: 1.2,
                  ),

                  itemBuilder: (context, index) {
                    return _buildButton(_buttons[index]);
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
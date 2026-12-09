
import 'package:flutter/material.dart';

const Color bmiDarkGreen = Color(0xFF145C42);
const Color bmiGreen = Color(0xFF239B68);
const Color bmiLightGreen = Color(0xFFE8F5EC);
const Color bmiBackground = Color(0xFFF5F9F4);

class BmiCalculatorScreen extends StatefulWidget {
  const BmiCalculatorScreen({super.key});

  @override
  State<BmiCalculatorScreen> createState() =>
      _BmiCalculatorScreenState();
}

class _BmiCalculatorScreenState extends State<BmiCalculatorScreen> {
  final TextEditingController _heightController =
      TextEditingController(text: '170');

  final TextEditingController _weightController =
      TextEditingController(text: '65');

  double? _bmi;
  double? _healthyMin;
  double? _healthyMax;

  String _category = '';
  Color _resultColor = bmiGreen;
  String _message = '';

  double _height = 170;
  double _weight = 65;

  @override
  void dispose() {
    _heightController.dispose();
    _weightController.dispose();
    super.dispose();
  }

  void _calculateBMI() {
    final double? height =
        double.tryParse(_heightController.text.trim());
    final double? weight =
        double.tryParse(_weightController.text.trim());

    if (height == null ||
        weight == null ||
        height <= 0 ||
        weight <= 0) {
      _showMessage('Please enter valid height and weight.');
      return;
    }

    if (height < 50 || height > 250) {
      _showMessage('Please enter height between 50 and 250 cm.');
      return;
    }

    if (weight < 10 || weight > 300) {
      _showMessage('Please enter weight between 10 and 300 kg.');
      return;
    }

    final double heightInMetres = height / 100;
    final double bmi = weight /
        (heightInMetres * heightInMetres);

    setState(() {
      _height = height;
      _weight = weight;
      _bmi = bmi;

      _healthyMin =
          18.5 * heightInMetres * heightInMetres;
      _healthyMax =
          24.9 * heightInMetres * heightInMetres;

      if (bmi < 18.5) {
        _category = 'Underweight';
        _resultColor = Colors.blue;
        _message =
            'Your weight is below the standard adult BMI range.';
      } else if (bmi < 25) {
        _category = 'Normal Weight';
        _resultColor = bmiGreen;
        _message =
            'Great! Your BMI is within the standard healthy adult range.';
      } else if (bmi < 30) {
        _category = 'Overweight';
        _resultColor = Colors.orange;
        _message =
            'Your BMI is above the standard healthy adult range.';
      } else {
        _category = 'Obese';
        _resultColor = Colors.redAccent;
        _message =
            'Your BMI is in the obesity range. Consider discussing it with a healthcare professional.';
      }
    });
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: bmiDarkGreen,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _changeValue(String type, double amount) {
    setState(() {
      if (type == 'height') {
        _height = (_height + amount).clamp(50, 250);
        _heightController.text =
            _height.toStringAsFixed(0);
      } else {
        _weight = (_weight + amount).clamp(10, 300);
        _weightController.text =
            _weight.toStringAsFixed(1);
      }

      _bmi = null;
    });
  }

  void _reset() {
    setState(() {
      _height = 170;
      _weight = 65;

      _heightController.text = '170';
      _weightController.text = '65';

      _bmi = null;
      _healthyMin = null;
      _healthyMax = null;
      _category = '';
      _resultColor = bmiGreen;
      _message = '';
    });
  }

  Widget _inputCard({
    required String title,
    required String subtitle,
    required String unit,
    required IconData icon,
    required TextEditingController controller,
    required VoidCallback onMinus,
    required VoidCallback onPlus,
    required Function(String) onChanged,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: bmiLightGreen),
          boxShadow: [
            BoxShadow(
              color: bmiDarkGreen.withOpacity(0.05),
              blurRadius: 12,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: bmiGreen, size: 27),
            const SizedBox(height: 12),
            Text(
              title,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: bmiDarkGreen,
              ),
            ),
            Text(
              subtitle,
              style: TextStyle(
                fontSize: 11,
                color: Colors.grey.shade600,
              ),
            ),
            const SizedBox(height: 15),
            Row(
              children: [
                _smallButton(Icons.remove, onMinus),
                const SizedBox(width: 5),
                Expanded(
                  child: TextField(
                    controller: controller,
                    keyboardType:
                        const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.bold,
                      color: bmiDarkGreen,
                    ),
                    decoration: const InputDecoration(
                      border: InputBorder.none,
                      isDense: true,
                      contentPadding: EdgeInsets.zero,
                    ),
                    onChanged: onChanged,
                  ),
                ),
                const SizedBox(width: 5),
                _smallButton(Icons.add, onPlus),
              ],
            ),
            Center(
              child: Text(
                unit,
                style: TextStyle(
                  color: Colors.grey.shade600,
                  fontSize: 12,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _smallButton(
      IconData icon, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        width: 29,
        height: 29,
        decoration: BoxDecoration(
          color: bmiLightGreen,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(
          icon,
          size: 18,
          color: bmiDarkGreen,
        ),
      ),
    );
  }

  // NEW BMI CHART WITH MOVING INDICATOR

  Widget _buildBmiChart() {
    if (_bmi == null) {
      return const SizedBox.shrink();
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: bmiLightGreen),
        boxShadow: [
          BoxShadow(
            color: bmiDarkGreen.withOpacity(0.05),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'BMI HEALTH CHART',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: bmiDarkGreen,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Your BMI: ${_bmi!.toStringAsFixed(1)}',
            style: TextStyle(
              fontSize: 14,
              color: _resultColor,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 20),

          LayoutBuilder(
            builder: (context, constraints) {
              final double width =
                  constraints.maxWidth;

              final double position =
                  ((_bmi! - 15) / 25)
                      .clamp(0.0, 1.0) *
                  width;

              final double indicatorLeft =
                  (position - 19)
                      .clamp(0.0, width - 38);

              return SizedBox(
                height: 65,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Positioned(
                      top: 29,
                      left: 0,
                      right: 0,
                      child: ClipRRect(
                        borderRadius:
                            BorderRadius.circular(20),
                        child: Row(
                          children: [
                            Expanded(
                              flex: 14,
                              child: Container(
                                height: 17,
                                color: Colors.blue,
                              ),
                            ),
                            Expanded(
                              flex: 26,
                              child: Container(
                                height: 17,
                                color: bmiGreen,
                              ),
                            ),
                            Expanded(
                              flex: 20,
                              child: Container(
                                height: 17,
                                color: Colors.orange,
                              ),
                            ),
                            Expanded(
                              flex: 40,
                              child: Container(
                                height: 17,
                                color: Colors.redAccent,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    AnimatedPositioned(
                      duration:
                          const Duration(milliseconds: 500),
                      curve: Curves.easeOut,
                      left: indicatorLeft,
                      top: 0,
                      child: Column(
                        children: [
                          Container(
                            padding:
                                const EdgeInsets.symmetric(
                              horizontal: 9,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: bmiDarkGreen,
                              borderRadius:
                                  BorderRadius.circular(8),
                            ),
                            child: Text(
                              _bmi!.toStringAsFixed(1),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          const Icon(
                            Icons.arrow_drop_down,
                            color: bmiDarkGreen,
                            size: 22,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),

          const Row(
            mainAxisAlignment:
                MainAxisAlignment.spaceBetween,
            children: [
              Text('15',
                  style: TextStyle(fontSize: 10)),
              Text('18.5',
                  style: TextStyle(fontSize: 10)),
              Text('25',
                  style: TextStyle(fontSize: 10)),
              Text('30',
                  style: TextStyle(fontSize: 10)),
              Text('40',
                  style: TextStyle(fontSize: 10)),
            ],
          ),

          const SizedBox(height: 18),

          _chartLegend(Colors.blue, 'Underweight'),
          _chartLegend(bmiGreen, 'Normal Weight'),
          _chartLegend(Colors.orange, 'Overweight'),
          _chartLegend(Colors.redAccent, 'Obese'),

          const SizedBox(height: 12),

          Text(
            'The marker shows your position on the BMI scale.',
            style: TextStyle(
              fontSize: 11,
              color: Colors.grey.shade600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _chartLegend(Color color, String label) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Container(
            width: 11,
            height: 11,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(3),
            ),
          ),
          const SizedBox(width: 9),
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              color: bmiDarkGreen,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResultCard() {
    if (_bmi == null) {
      return const SizedBox.shrink();
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(25),
        boxShadow: [
          BoxShadow(
            color: bmiDarkGreen.withOpacity(0.07),
            blurRadius: 15,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          const Text(
            'YOUR BMI RESULT',
            style: TextStyle(
              fontSize: 12,
              letterSpacing: 1.5,
              fontWeight: FontWeight.bold,
              color: Colors.grey,
            ),
          ),
          const SizedBox(height: 18),
          Row(
            crossAxisAlignment:
                CrossAxisAlignment.center,
            children: [
              Container(
                height: 90,
                width: 90,
                decoration: BoxDecoration(
                  color: _resultColor.withOpacity(0.12),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    _bmi!.toStringAsFixed(1),
                    style: TextStyle(
                      fontSize: 27,
                      fontWeight: FontWeight.bold,
                      color: _resultColor,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 18),
              Expanded(
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    Text(
                      _category,
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: _resultColor,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      _message,
                      style: TextStyle(
                        fontSize: 12,
                        height: 1.4,
                        color: Colors.grey.shade700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 22),

          // NEW CHART
          _buildBmiChart(),

          const SizedBox(height: 22),

          Container(
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: bmiLightGreen,
              borderRadius: BorderRadius.circular(17),
            ),
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                const Text(
                  'YOUR HEALTHY WEIGHT RANGE',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: bmiDarkGreen,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '${_healthyMin!.toStringAsFixed(1)} kg - ${_healthyMax!.toStringAsFixed(1)} kg',
                  style: const TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.bold,
                    color: bmiDarkGreen,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  'Based on the standard adult BMI range for your height.',
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.grey.shade700,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Entered: ${_height.toStringAsFixed(0)} cm • ${_weight.toStringAsFixed(1)} kg',
            style: TextStyle(
              color: Colors.grey.shade600,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bmiBackground,
      appBar: AppBar(
        title: const Text(
          'BMI Calculator',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        backgroundColor: bmiDarkGreen,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment:
              CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(23),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [bmiDarkGreen, bmiGreen],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(25),
              ),
              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.monitor_weight_rounded,
                    color: Colors.white,
                    size: 38,
                  ),
                  const SizedBox(height: 15),
                  const Text(
                    'Know Your Body,\nUnderstand Your Health!',
                    style: TextStyle(
                      fontSize: 23,
                      height: 1.3,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 9),
                  Text(
                    'Enter your height and weight to calculate your Body Mass Index.',
                    style: TextStyle(
                      fontSize: 13,
                      height: 1.5,
                      color: Colors.white.withOpacity(0.85),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 25),

            const Text(
              'Enter Your Details',
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.bold,
                color: bmiDarkGreen,
              ),
            ),

            const SizedBox(height: 5),

            Text(
              'Adjust the values or type your own measurements.',
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey.shade600,
              ),
            ),

            const SizedBox(height: 16),

            Row(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                _inputCard(
                  title: 'Height',
                  subtitle: 'Your height',
                  unit: 'Centimetres (cm)',
                  icon: Icons.height_rounded,
                  controller: _heightController,
                  onMinus: () =>
                      _changeValue('height', -1),
                  onPlus: () =>
                      _changeValue('height', 1),
                  onChanged: (_) =>
                      setState(() => _bmi = null),
                ),
                const SizedBox(width: 12),
                _inputCard(
                  title: 'Weight',
                  subtitle: 'Your weight',
                  unit: 'Kilograms (kg)',
                  icon: Icons.monitor_weight_outlined,
                  controller: _weightController,
                  onMinus: () =>
                      _changeValue('weight', -0.5),
                  onPlus: () =>
                      _changeValue('weight', 0.5),
                  onChanged: (_) =>
                      setState(() => _bmi = null),
                ),
              ],
            ),

            const SizedBox(height: 23),

            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton.icon(
                onPressed: _calculateBMI,
                icon: const Icon(Icons.calculate_rounded),
                label: const Text(
                  'Calculate My BMI',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: bmiDarkGreen,
                  foregroundColor: Colors.white,
                  elevation: 3,
                  shape: RoundedRectangleBorder(
                    borderRadius:
                        BorderRadius.circular(17),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 13),

            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: _reset,
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Reset Calculator'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: bmiDarkGreen,
                  side: const BorderSide(
                    color: bmiGreen,
                  ),
                  padding:
                      const EdgeInsets.symmetric(
                    vertical: 14,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius:
                        BorderRadius.circular(15),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 25),

            _buildResultCard(),

            const SizedBox(height: 20),

            Container(
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF5E6),
                borderRadius: BorderRadius.circular(17),
              ),
              child: const Row(
                crossAxisAlignment:
                    CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.info_outline_rounded,
                    color: Colors.orange,
                  ),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'BMI is a general screening tool for adults, not a medical diagnosis. It may not be suitable for children, teenagers, pregnant people or athletes. Consult a healthcare professional for individual advice.',
                      style: TextStyle(
                        fontSize: 11,
                        height: 1.5,
                        color: Color(0xFF765323),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

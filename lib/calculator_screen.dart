import 'widget/app_input_field.dart';
import 'package:flutter/material.dart';
import 'main.dart';

enum WeightType {kg, lbs}
enum HeightType {m, cm, feetInch}

class CalculatorScreen extends StatefulWidget {
  const CalculatorScreen({super.key});

  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {

  WeightType weightType = WeightType.kg;
  HeightType heightType = HeightType.m;

  final TextEditingController _kgLbsController = TextEditingController();
  final TextEditingController _mHeightController = TextEditingController();
  final TextEditingController _cmHeightController = TextEditingController();
  final TextEditingController _feetHeightController = TextEditingController();
  final TextEditingController _inchHeightController = TextEditingController();

  String _bmiResult = '';
  String? category;
  Color _resultColor = Colors.teal;

  double? lbsToKg(){
    final lbs = double.tryParse(_kgLbsController.text.trim());
    if (lbs == null || lbs <= 0) {
      return null;
    }
    return lbs * 0.453592;
  }

  double? mToM(){
    final m = double.tryParse(
        _mHeightController.text.trim()
    );
    if (m == null || m <= 0) {
      return null;
    }
    return m;
  }

  double? cmToM(){
    final cm = double.tryParse(
        _cmHeightController.text.trim()
    );
    if (cm == null || cm <= 0) {
      return null;
    }
    return cm / 100.0;
  }

  double? feetInchToM(){
    final feet = double.tryParse(
        _feetHeightController.text.trim()
    );
    final inch = double.tryParse(
        _inchHeightController.text.trim()
    );

    if(feet == null || feet < 0 || inch == null || inch < 0){
      return null;
    }

    final totalInch = (feet * 12) + inch;
    if(totalInch <= 0){
      return null;
    }

    return totalInch * 0.0254;
  }

  String categoryResult (double bmi ){
    if (bmi < 18.5) {
      return 'Underweight';
    }
    if (bmi < 25.0) {
      return 'Normal';
    }
    if (bmi < 30.0) {
      return 'Overweight';
    }
    if (bmi < 35.0) {
      return 'Obese I';
    }
    if (bmi < 30.0) {
      return 'Obese II';
    }
    return 'Obese III';
  }

  Color _getCategoryColor(String category) {
    switch (category) {
      case 'Underweight':
        return Colors.blue.shade300;
      case 'Normal':
        return Colors.lightGreenAccent;
      case 'Overweight':
        return Colors.orangeAccent;
      case 'Obese I':
      case 'Obese II':
      case 'Obese III':
        return Colors.redAccent;
      default:
        return Colors.tealAccent;
    }
  }

  void _calculate(){
    double? weightKg;

    if (weightType == WeightType.kg) {
      weightKg = double.tryParse(
          _kgLbsController.text.trim()
      );
    } else {
      weightKg = lbsToKg();
    }

    if(weightKg == null || weightKg <= 0){
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please enter a Valid weight ')
          )
      );
      return;
    }

    double? m;
    if (heightType == HeightType.m) {
      m = mToM();
    } else if (heightType == HeightType.cm) {
      m = cmToM();
    } else {
      double? currentInches = double.tryParse(
          _inchHeightController.text.trim()
      );
      if (currentInches != null && currentInches >= 12) {
        int feetCarry = (currentInches / 12).floor();
        double remainingInches = currentInches % 12;

        double currentFeet = double.tryParse(
            _feetHeightController.text.trim()
        ) ?? 0;

        _feetHeightController.text = (currentFeet + feetCarry).toStringAsFixed(remainingInches == 0 ? 0 : 1);
        _inchHeightController.text = remainingInches.toStringAsFixed(remainingInches.truncateToDouble() == remainingInches ? 0 : 1);

        m = feetInchToM();
      } else {
        m = feetInchToM();
      }
    }

    if( m == null){
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please enter a valid height (> 0)')
          )
      );
      return;
    }

    final bmi = weightKg / (m * m);
    final cat = categoryResult(bmi);
    final color = _getCategoryColor(cat);

    setState(() {
      _bmiResult = bmi.toStringAsFixed(1);
      category = cat;
      _resultColor = color;
    });
  }

  Widget _buildThemeSelector() {
    bool isDarkMode = currentTheme.value == ThemeMode.dark;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text('Dark Mode',
              style: TextStyle(
                  fontSize: 16
              )
          ),
          Switch(
            value: isDarkMode,
            onChanged: (bool newValue) {
              setState(() {
                currentTheme.value = newValue ? ThemeMode.dark : ThemeMode.light;
              });
            },
          ),
        ],
      ),
    );
  }

  Widget _buildWeightInput(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Select Weight Type'),
        const SizedBox(
            height: 5
        ),
        SegmentedButton<WeightType>(
            segments: const [
              ButtonSegment<WeightType>(
                  label: Text('KG'),
                  value: WeightType.kg
              ),
              ButtonSegment<WeightType>(
                label: Text('LBS'),
                value: WeightType.lbs,
              ),
            ],
            selected: {weightType},
            onSelectionChanged: (value){
              setState(() {
                weightType = value.first;
                _kgLbsController.clear();
              });
            }
        ),
        const SizedBox(
            height: 8
        ),
        const Text('Weight Input'),
        const SizedBox(
            height: 5
        ),
        AppInputField(
          lableText: weightType == WeightType.kg ? 'Enter Weight (in Kg)' : 'Enter Weight (in Lbs)',
          textInputType: TextInputType.number,
          controller: _kgLbsController,
        ),
      ],
    );
  }

  Widget _buildHeightInput(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(' Select Height Type'),
        const SizedBox(
            height: 5
        ),
        SegmentedButton<HeightType>(
            segments: const [
              ButtonSegment<HeightType>(
                  label: Text('M'),
                  value: HeightType.m
              ),
              ButtonSegment<HeightType>(
                  label: Text('CM'),
                  value: HeightType.cm
              ),
              ButtonSegment<HeightType>(
                label: Text('Feet Inch'),
                value: HeightType.feetInch,
              ),
            ],
            selected: {heightType},
            onSelectionChanged: (value){
              setState(() {
                heightType = value.first;
                _mHeightController.clear();
                _cmHeightController.clear();
                _feetHeightController.clear();
                _inchHeightController.clear();
              });
            }
        ),
        const SizedBox(
            height: 10
        ),
        const Text('Height Input'),
        const SizedBox(
            height: 5
        ),
        if(heightType == HeightType.m)
          AppInputField(
            lableText: 'Enter Height (in m)',
            textInputType: TextInputType.number,
            controller: _mHeightController,
          )
        else if(heightType == HeightType.cm)
          AppInputField(
            lableText: 'Enter Height (in cm)',
            textInputType: TextInputType.number,
            controller: _cmHeightController,
          )
        else
          Row(
            children: [
              Expanded(child:
              AppInputField(
                lableText: 'Feet',
                textInputType: TextInputType.number,
                controller: _feetHeightController,
              ),
              ),
              const SizedBox(
                  width: 8
              ),
              Expanded(child:
              AppInputField(
                lableText: 'Inches',
                textInputType: TextInputType.number,
                controller: _inchHeightController,
              ),
              ),
            ],
          )
      ],
    );
  }

  Widget _buildResultCard() {
    if (category == null) {
      return const SizedBox.shrink();
    }

    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Card(
      color: Colors.teal.shade100,
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15.0),
        side: BorderSide(color: _resultColor, width: 2),
      ),
      margin: const EdgeInsets.symmetric(vertical: 20),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'BMI Score',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                // থিম অনুযায়ী কালার সেট করা হলো
                color: isDarkMode ? Colors.red : Theme.of(context).textTheme.bodyLarge?.color,
              ),
            ),
            const SizedBox(
                height: 5
            ),
            Text(
              _bmiResult,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 48,
                fontWeight: FontWeight.w900,
                color: _resultColor,
              ),
            ),
            const SizedBox(
                height: 15
            ),
            Chip(
              backgroundColor: _resultColor,
              label: Text(
                'Category: $category',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
              avatar: const Icon(Icons.check_circle_outline, color: Colors.white),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isLandscape = MediaQuery.of(context).orientation == Orientation.landscape;
    final screenWidth = MediaQuery.of(context).size.width;

    const double maxContentWidth = 700;

    return Scaffold(
      appBar: AppBar(
        title: const Center(
            child:
            Text('BMI Calculator',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            )
        ),
        backgroundColor: Theme.of(context).appBarTheme.backgroundColor,
      ),
      body:
      Center(
        child: Container(
          width: screenWidth > maxContentWidth ? maxContentWidth : screenWidth,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: ListView(
            children: [
              _buildThemeSelector(),

              if (isLandscape || screenWidth > 600)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: _buildWeightInput(context)),
                    const SizedBox(
                        width: 20
                    ),
                    Expanded(child: _buildHeightInput(context)),
                  ],
                )
              else
                Column(
                  children: [
                    _buildWeightInput(context),
                    const SizedBox(
                        height: 10
                    ),
                    _buildHeightInput(context),
                  ],

                ),

              const SizedBox
                (height: 20
              ),
              ElevatedButton(
                onPressed: _calculate,
                child: const Text('Calculate BMI'),
              ),

              _buildResultCard(),

              const SizedBox(
                  height: 20
              ),
            ],
          ),
        ),
      ),
    );
  }
}
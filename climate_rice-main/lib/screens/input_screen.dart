import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:climate_rice/models/field_input.dart';
import 'package:climate_rice/screens/recommendation_screen.dart';
import 'package:climate_rice/state/app_state.dart';
import 'package:climate_rice/theme/app_theme.dart';
import 'package:climate_rice/widgets/design_widgets.dart';

class InputScreen extends StatefulWidget {
  const InputScreen({super.key});

  @override
  State<InputScreen> createState() => _InputScreenState();
}

class _InputScreenState extends State<InputScreen> {
  int _tabIndex = 0;
  final _formKey = GlobalKey<FormState>();

  double _nitrogen = 40;
  double _phosphorus = 30;
  double _potassium = 50;
  double _ph = 6.5;
  String _soilType = 'Clay Loam';

  double _temperature = 28;
  double _rainfall = 180;
  double _humidity = 75;
  String _climateRisk = 'None';
  String _season = 'Wet Season';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadLastInput());
  }

  void _loadLastInput() {
    final last = context.read<AppState>().lastInput;
    if (last == null) return;
    setState(() {
      _nitrogen = last.nitrogen;
      _phosphorus = last.phosphorus;
      _potassium = last.potassium;
      _ph = last.ph;
      _soilType = last.soilType;
      _temperature = last.temperature;
      _rainfall = last.rainfall;
      _humidity = last.humidity;
      _climateRisk = last.climateRisk;
      _season = last.season;
    });
  }

  FieldInput _buildInput() => FieldInput(
        nitrogen: _nitrogen,
        phosphorus: _phosphorus,
        potassium: _potassium,
        ph: _ph,
        soilType: _soilType,
        temperature: _temperature,
        rainfall: _rainfall,
        humidity: _humidity,
        climateRisk: _climateRisk,
        season: _season,
      );

  void _runPrediction() {
    if (!(_formKey.currentState?.validate() ?? true)) return;
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => RecommendationScreen(input: _buildInput()),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    context.watch<AppState>();

    return Scaffold(
      backgroundColor: AppTheme.cream,
      body: Column(
        children: [
          Container(
            width: double.infinity,
            color: AppTheme.forest,
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                child: Text(
                  'Enter Field Data',
                  style: AppTheme.poppins(
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
            child: PillTabBar(
              tabs: const ['Soil Data', 'Climate Data'],
              selectedIndex: _tabIndex,
              onChanged: (i) => setState(() => _tabIndex = i),
            ),
          ),
          Expanded(
            child: Form(
              key: _formKey,
              child: _tabIndex == 0 ? _buildSoilTab() : _buildClimateTab(),
            ),
          ),
          _PredictButton(onPressed: _runPrediction),
        ],
      ),
    );
  }

  Widget _buildSoilTab() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
      children: [
        SliderInputCard(
          title: 'Nitrogen (N)',
          valueLabel: '${_nitrogen.toStringAsFixed(1)} mg/kg',
          value: _nitrogen,
          min: 0,
          max: 140,
          divisions: 140,
          accent: AppTheme.leaf,
          minLabel: '0',
          maxLabel: '140',
          onChanged: (v) => setState(() => _nitrogen = v),
        ),
        SliderInputCard(
          title: 'Phosphorus (P)',
          valueLabel: '${_phosphorus.toStringAsFixed(1)} mg/kg',
          value: _phosphorus,
          min: 0,
          max: 145,
          divisions: 145,
          accent: const Color(0xFF5B9BD5),
          minLabel: '0',
          maxLabel: '145',
          onChanged: (v) => setState(() => _phosphorus = v),
        ),
        SliderInputCard(
          title: 'Potassium (K)',
          valueLabel: '${_potassium.toStringAsFixed(1)} mg/kg',
          value: _potassium,
          min: 0,
          max: 205,
          divisions: 205,
          accent: AppTheme.amber,
          minLabel: '0',
          maxLabel: '205',
          onChanged: (v) => setState(() => _potassium = v),
        ),
        SliderInputCard(
          title: 'Soil pH',
          valueLabel: _ph.toStringAsFixed(1),
          value: _ph,
          min: 4,
          max: 10,
          divisions: 60,
          accent: const Color(0xFF9B7BB8),
          minLabel: '4',
          maxLabel: '10',
          onChanged: (v) => setState(() => _ph = v),
        ),
        ChipSelectorCard(
          title: 'Soil Type',
          options: AppState.soilTypes,
          selected: _soilType,
          onChanged: (v) => setState(() => _soilType = v),
        ),
      ],
    );
  }

  Widget _buildClimateTab() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
      children: [
        SliderInputCard(
          title: 'Temperature',
          valueLabel: '${_temperature.toInt()}°C',
          value: _temperature,
          min: 18,
          max: 42,
          divisions: 48,
          accent: AppTheme.amber,
          minLabel: '18°C',
          maxLabel: '42°C',
          onChanged: (v) => setState(() => _temperature = v),
        ),
        SliderInputCard(
          title: 'Rainfall',
          valueLabel: '${_rainfall.toInt()} mm',
          value: _rainfall,
          min: 0,
          max: 600,
          divisions: 120,
          accent: const Color(0xFF5B9BD5),
          minLabel: '0',
          maxLabel: '600mm',
          onChanged: (v) => setState(() => _rainfall = v),
        ),
        SliderInputCard(
          title: 'Humidity',
          valueLabel: '${_humidity.toInt()}%',
          value: _humidity,
          min: 30,
          max: 100,
          divisions: 70,
          accent: AppTheme.forest,
          minLabel: '30%',
          maxLabel: '100%',
          onChanged: (v) => setState(() => _humidity = v),
        ),
        ChipSelectorCard(
          title: 'Cropping Season',
          options: AppState.seasons,
          selected: _season,
          onChanged: (v) => setState(() => _season = v),
        ),
        ChipSelectorCard(
          title: 'Climate Risk',
          options: AppState.climateRisks,
          selected: _climateRisk,
          onChanged: (v) => setState(() => _climateRisk = v),
        ),
      ],
    );
  }
}

class _PredictButton extends StatelessWidget {
  final VoidCallback onPressed;
  const _PredictButton({required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 88),
      child: SizedBox(
        width: double.infinity,
        height: 54,
        child: ElevatedButton(
          onPressed: onPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppTheme.forest,
            foregroundColor: Colors.white,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'Run RF Prediction',
                style: AppTheme.poppins(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
              const SizedBox(width: 8),
              const Icon(Icons.north_east_rounded, size: 18),
            ],
          ),
        ),
      ),
    );
  }
}

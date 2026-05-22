import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:climate_rice/models/field_input.dart';
import 'package:climate_rice/models/prediction_record.dart';
import 'package:climate_rice/models/prediction_result.dart';
import 'package:climate_rice/services/prediction_service.dart';
import 'package:climate_rice/state/app_state.dart';
import 'package:climate_rice/theme/app_theme.dart';
import 'package:climate_rice/widgets/design_widgets.dart';

class RecommendationScreen extends StatefulWidget {
  final FieldInput? input;
  final PredictionRecord? existingRecord;

  const RecommendationScreen({super.key, required this.input})
      : existingRecord = null;

  const RecommendationScreen.fromHistory({
    super.key,
    required PredictionRecord record,
  })  : input = null,
        existingRecord = record;

  @override
  State<RecommendationScreen> createState() => _RecommendationScreenState();
}

class _RecommendationScreenState extends State<RecommendationScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animController;
  late Animation<double> _fadeAnim;
  bool _isLoading = true;
  int _loadingStep = 0;
  PredictionResult? result;
  String? _error;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _fadeAnim = CurvedAnimation(
      parent: _animController,
      curve: Curves.easeOut,
    );

    if (widget.existingRecord != null) {
      result = widget.existingRecord!.result;
      _isLoading = false;
      _animController.forward();
    } else {
      _runPrediction();
    }
  }

  Future<void> _runPrediction() async {
    final input = widget.input!;
    final appState = context.read<AppState>();
    try {
      final prediction = await appState.runPrediction(
        input,
        onProgress: (step) {
          if (mounted) setState(() => _loadingStep = step);
        },
      );
      if (!mounted) return;
      setState(() {
        result = prediction;
        _isLoading = false;
      });
      _animController.forward();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  Future<void> _shareResult() async {
    if (result == null) return;
    await SharePlus.instance.share(
      ShareParams(text: result!.shareSummary),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_error != null) {
      return Scaffold(
        appBar: AppBar(
          backgroundColor: AppTheme.forest,
          title: const Text('Recommendation'),
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(_error!, textAlign: TextAlign.center),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppTheme.cream,
      body: _isLoading
          ? _LoadingView(currentStep: _loadingStep)
          : _ResultsView(state: this),
    );
  }
}

class _LoadingView extends StatefulWidget {
  final int currentStep;
  const _LoadingView({required this.currentStep});

  @override
  State<_LoadingView> createState() => _LoadingViewState();
}

class _LoadingViewState extends State<_LoadingView>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;

  List<String> get steps => PredictionService.inferenceSteps;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _ctrl.repeat(reverse: true);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppTheme.forest, Color(0xFF2D6A4F)],
        ),
      ),
      child: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(40),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AnimatedBuilder(
                  animation: _ctrl,
                  builder: (context, child) => Transform.scale(
                    scale: 0.9 + 0.1 * _ctrl.value,
                    child: Container(
                      width: 100,
                      height: 100,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.1),
                        shape: BoxShape.circle,
                        border: Border.all(
                            color: AppTheme.gold.withValues(alpha: 0.5), width: 2),
                      ),
                      child: const Center(
                        child: Text('🌲', style: TextStyle(fontSize: 48)),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 32),
                const Text(
                  'Random Forest is\nanalyzing your field...',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 32),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    children: List.generate(steps.length, (i) {
                      final done = i < widget.currentStep;
                      final active = i == widget.currentStep;
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Row(
                          children: [
                            SizedBox(
                              width: 20,
                              height: 20,
                              child: done
                                  ? const Icon(Icons.check_circle,
                                      size: 16, color: AppTheme.mint)
                                  : active
                                      ? const SizedBox(
                                          width: 14,
                                          height: 14,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            color: AppTheme.gold,
                                          ),
                                        )
                                      : const Icon(Icons.circle_outlined,
                                          size: 14, color: Colors.white24),
                            ),
                            const SizedBox(width: 10),
                            Text(
                              steps[i],
                              style: TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: 12,
                                color: done
                                    ? AppTheme.mint
                                    : active
                                        ? Colors.white
                                        : Colors.white38,
                                fontWeight: active
                                    ? FontWeight.w600
                                    : FontWeight.w400,
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ResultsView extends StatelessWidget {
  final _RecommendationScreenState state;
  const _ResultsView({required this.state});

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: state._fadeAnim,
      child: CustomScrollView(
        slivers: [
          SliverAppBar(
            backgroundColor: AppTheme.forest,
            pinned: true,
            title: Row(
              children: [
                Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: AppTheme.gold.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.grass_rounded,
                    size: 18,
                    color: AppTheme.gold,
                  ),
                ),
                const SizedBox(width: 10),
                const Text('RiceAdvisor PH'),
              ],
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.share_rounded),
                onPressed: state._shareResult,
              ),
            ],
          ),
          SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _TopRecommendationCard(state: state),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 24, 20, 40),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SectionLabel('Planting Calendar'),
                      const PlantingCalendarCard(),
                      const SizedBox(height: 24),
                      const SectionLabel('What Drove This Result'),
                      _FeatureImportanceCard(state: state),
                      const SizedBox(height: 24),
                      const SectionLabel('Input Summary'),
                      _InputSummaryCard(state: state),
                      const SizedBox(height: 20),
                      _DisclaimerBox(),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TopRecommendationCard extends StatelessWidget {
  final _RecommendationScreenState state;
  const _TopRecommendationCard({required this.state});

  @override
  Widget build(BuildContext context) {
    final result = state.result!;
    final top = result.rankedVarieties.first;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
      decoration: const BoxDecoration(
        color: AppTheme.forest,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
      ),
      child: Stack(
        children: [
          Positioned(
            right: 0,
            top: 0,
            child: Container(
              width: 90,
              height: 90,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.08),
                  width: 2,
                ),
              ),
              child: Center(
                child: Text(
                  'CONFIDENCE',
                  style: AppTheme.poppins(
                    fontSize: 8,
                    fontWeight: FontWeight.w600,
                    color: Colors.white.withValues(alpha: 0.15),
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                result.topVariety,
                style: AppTheme.displaySerif(fontSize: 32),
              ),
              const SizedBox(height: 10),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  top.tag,
                  style: AppTheme.poppins(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: AppTheme.mint,
                  ),
                ),
              ),
              const SizedBox(height: 28),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'PLANTING WINDOW',
                          style: AppTheme.poppins(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: Colors.white54,
                            letterSpacing: 0.8,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          result.plantingWindow,
                          style: AppTheme.poppins(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.cream,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppTheme.gold,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      result.input.season,
                      style: AppTheme.poppins(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.forest,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Align(
                alignment: Alignment.centerRight,
                child: Text(
                  '${(result.confidence * 100).toInt()}%',
                  style: AppTheme.poppins(
                    fontSize: 36,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.gold.withValues(alpha: 0.35),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _FeatureImportanceCard extends StatelessWidget {
  final _RecommendationScreenState state;
  const _FeatureImportanceCard({required this.state});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: AppTheme.cardDecoration,
      child: Column(
        children: state.result!.featureImportance.map((f) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Row(
              children: [
                SizedBox(
                  width: 130,
                  child: Text(
                    f.feature,
                    style: AppTheme.poppins(
                      fontSize: 12,
                      color: AppTheme.charcoal,
                    ),
                  ),
                ),
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: LinearProgressIndicator(
                      value: f.value,
                      backgroundColor: const Color(0xFFE8E4DC),
                      valueColor:
                          const AlwaysStoppedAnimation<Color>(AppTheme.forest),
                      minHeight: 8,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  '${(f.value * 100).toInt()}%',
                  style: AppTheme.poppins(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.forest,
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _InputSummaryCard extends StatelessWidget {
  final _RecommendationScreenState state;
  const _InputSummaryCard({required this.state});

  String _riskLabel(String risk) => risk == 'None' ? 'No Risk' : '$risk Risk';

  @override
  Widget build(BuildContext context) {
    final w = state.result!.input;
    final chips = <Widget>[
      _summaryChip('N ${w.nitrogen.toInt()} mg/kg', AppTheme.leaf),
      _summaryChip('P ${w.phosphorus.toInt()} mg/kg', const Color(0xFF5B9BD5)),
      _summaryChip('K ${w.potassium.toInt()} mg/kg', AppTheme.amber),
      _summaryChip('pH ${w.ph.toStringAsFixed(1)}', const Color(0xFF9B7BB8)),
      _summaryChip('Temp ${w.temperature.toInt()}°C', AppTheme.amber),
      _summaryChip('Rain ${w.rainfall.toInt()}mm', const Color(0xFF5B9BD5)),
      _summaryChip('Humidity ${w.humidity.toInt()}%', AppTheme.mint),
      _summaryChip(w.soilType, AppTheme.soil),
      if (w.climateRisk != 'None')
        _summaryChip('⚠ ${_riskLabel(w.climateRisk)}', AppTheme.amber),
      _summaryChip(w.season, AppTheme.leaf),
    ];

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: AppTheme.cardDecoration,
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: chips,
      ),
    );
  }

  Widget _summaryChip(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: AppTheme.poppins(
          fontSize: 12,
          fontWeight: FontWeight.w500,
          color: AppTheme.charcoal,
        ),
      ),
    );
  }
}

class _DisclaimerBox extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.amber.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(
        'This is a decision-support tool, not a replacement for agronomic expertise. Always consult your local agricultural extension worker before making final planting decisions.',
        style: AppTheme.poppins(
          fontSize: 12,
          color: AppTheme.soil,
          height: 1.5,
        ),
      ),
    );
  }
}

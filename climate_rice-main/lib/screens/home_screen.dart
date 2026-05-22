import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:climate_rice/models/climate_risk_index.dart';
import 'package:climate_rice/models/prediction_result.dart';
import 'package:climate_rice/models/ranked_variety.dart';
import 'package:climate_rice/services/variety_catalog.dart';
import 'package:climate_rice/state/app_state.dart';
import 'package:climate_rice/theme/app_theme.dart';
import 'package:climate_rice/widgets/design_widgets.dart';
import 'package:climate_rice/widgets/variety_chip.dart';
import 'package:climate_rice/screens/input_screen.dart';
import 'package:climate_rice/screens/history_screen.dart';
import 'package:climate_rice/screens/about_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  late final List<Widget> _pages = const [
    _DashboardPage(),
    InputScreen(),
    HistoryScreen(),
    AboutScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.cream,
      extendBody: true,
      body: IndexedStack(index: _selectedIndex, children: _pages),
      bottomNavigationBar: _BottomNav(
        selectedIndex: _selectedIndex,
        onTap: (i) => setState(() => _selectedIndex = i),
      ),
    );
  }
}

class _BottomNav extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onTap;

  const _BottomNav({required this.selectedIndex, required this.onTap});

  static const _labels = ['Dashboard', 'Predict', 'History', 'About'];

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.forest,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: [
          BoxShadow(
            color: AppTheme.forest.withValues(alpha: 0.25),
            blurRadius: 16,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: List.generate(_labels.length, (i) {
              final selected = i == selectedIndex;
              return GestureDetector(
                onTap: () => onTap(i),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: selected
                        ? Colors.white.withValues(alpha: 0.12)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    _labels[i],
                    style: AppTheme.poppins(
                      fontSize: 13,
                      fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                      color: selected ? AppTheme.gold : Colors.white54,
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}

class _DashboardPage extends StatelessWidget {
  const _DashboardPage();

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();

    if (appState.isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: AppTheme.leaf),
      );
    }

    final result = appState.lastResult;
    final varieties = result != null
        ? result.rankedVarieties.take(4).toList()
        : _demoVarieties();

    return CustomScrollView(
      slivers: [
        SliverAppBar(
          pinned: true,
          backgroundColor: AppTheme.forest,
          toolbarHeight: 56,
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
              Text(
                'RiceAdvisor PH',
                style: AppTheme.poppins(
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ),
        SliverToBoxAdapter(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _FeaturedCard(result: result, varieties: varieties),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SectionLabel('All Varieties'),
                    ...varieties.asMap().entries.map(
                          (e) => _RankedVarietyRow(
                            rank: e.key + 1,
                            variety: e.value,
                          ),
                        ),
                    if (result == null) ...[
                      const SizedBox(height: 8),
                      Text(
                        'Run a prediction from the Predict tab to see live rankings.',
                        style: AppTheme.poppins(
                          fontSize: 11,
                          color: AppTheme.sectionLabel,
                        ),
                      ),
                    ],
                    const SizedBox(height: 24),
                    SectionLabel(
                      '${appState.profile.province.toUpperCase()} CLIMATE RISK',
                    ),
                    _RiskCard(risk: appState.climateRisk),
                    const SizedBox(height: 100),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  static List<RankedVariety> _demoVarieties() {
    final demo = VarietyCatalog.varieties.take(4).toList();
    final scores = [0.98, 0.95, 0.88, 0.86];
    return List.generate(
      demo.length,
      (i) => RankedVariety(
        name: demo[i].name,
        tag: demo[i].tag,
        score: scores[i],
        color: demo[i].color,
      ),
    );
  }
}

class _FeaturedCard extends StatelessWidget {
  final PredictionResult? result;
  final List<RankedVariety> varieties;

  const _FeaturedCard({required this.result, required this.varieties});

  @override
  Widget build(BuildContext context) {
    final top = varieties.first;
    final confidence = result?.confidence ?? top.score;
    final plantingWindow = result?.plantingWindow ?? 'June – August';
    final season = result?.input.season ?? 'Wet Season';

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
              width: 100,
              height: 100,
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
                top.name,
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
                          plantingWindow,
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
                      season,
                      style: AppTheme.poppins(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.forest,
                      ),
                    ),
                  ),
                ],
              ),
              if (result != null) ...[
                const SizedBox(height: 16),
                Align(
                  alignment: Alignment.centerRight,
                  child: Text(
                    '${(confidence * 100).toInt()}%',
                    style: AppTheme.poppins(
                      fontSize: 36,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.gold.withValues(alpha: 0.35),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _RankedVarietyRow extends StatelessWidget {
  final int rank;
  final RankedVariety variety;

  const _RankedVarietyRow({required this.rank, required this.variety});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(16),
      decoration: AppTheme.cardDecoration,
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: variety.color.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                '$rank',
                style: AppTheme.poppins(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: variety.color,
                ),
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  variety.name,
                  style: AppTheme.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.charcoal,
                  ),
                ),
                const SizedBox(height: 4),
                VarietyChip(label: variety.tag, color: variety.color),
              ],
            ),
          ),
          SizedBox(
            width: 72,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '${(variety.score * 100).toInt()}%',
                  style: AppTheme.poppins(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: variety.color,
                  ),
                ),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: variety.score,
                    backgroundColor: variety.color.withValues(alpha: 0.12),
                    valueColor: AlwaysStoppedAnimation<Color>(variety.color),
                    minHeight: 5,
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

class _RiskCard extends StatelessWidget {
  final ClimateRiskIndex risk;
  const _RiskCard({required this.risk});

  static const _riskColors = [
    Color(0xFF5B9BD5),
    Color(0xFFE89B4C),
    Color(0xFFE07A7A),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.navy,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  risk.regionLabel,
                  style: AppTheme.poppins(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFE53935).withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  risk.overallLevel,
                  style: AppTheme.poppins(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFFFF6B6B),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          ...risk.risks.asMap().entries.map((entry) {
            final color = _riskColors[entry.key % _riskColors.length];
            final label = entry.value.$1;
            final value = entry.value.$2;
            return Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        label,
                        style: AppTheme.poppins(
                          fontSize: 12,
                          color: Colors.white70,
                        ),
                      ),
                      Text(
                        '${(value * 100).toInt()}%',
                        style: AppTheme.poppins(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: color,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: value,
                      backgroundColor: Colors.white.withValues(alpha: 0.1),
                      valueColor: AlwaysStoppedAnimation<Color>(color),
                      minHeight: 6,
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}

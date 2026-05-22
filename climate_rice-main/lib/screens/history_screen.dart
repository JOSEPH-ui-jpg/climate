import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:climate_rice/models/prediction_record.dart';
import 'package:climate_rice/screens/recommendation_screen.dart';
import 'package:climate_rice/state/app_state.dart';
import 'package:climate_rice/theme/app_theme.dart';
import 'package:climate_rice/widgets/variety_chip.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final records = appState.history;

    return Scaffold(
      backgroundColor: AppTheme.cream,
      body: CustomScrollView(
        slivers: [
          const SliverAppBar(
            backgroundColor: AppTheme.forest,
            pinned: true,
            title: Text('History'),
          ),
          if (records.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Text(
                    'No predictions yet.\nUse the Predict tab to run your first analysis.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 14,
                      color: Colors.black45,
                    ),
                  ),
                ),
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 100),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, i) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _HistoryItem(
                      record: records[i],
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => RecommendationScreen.fromHistory(
                            record: records[i],
                          ),
                        ),
                      ),
                    ),
                  ),
                  childCount: records.length,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _HistoryItem extends StatelessWidget {
  final PredictionRecord record;
  final VoidCallback onTap;

  const _HistoryItem({required this.record, required this.onTap});

  String _riskSubtitle(String risk) {
    if (risk == 'None') return 'No Risk';
    return '$risk Risk';
  }

  @override
  Widget build(BuildContext context) {
    final result = record.result;
    final input = result.input;
    final top = result.rankedVarieties.first;
    final color = top.color;
    final day = DateFormat('dd').format(record.createdAt);
    final month = DateFormat('MMM').format(record.createdAt).toUpperCase();

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: AppTheme.cardDecoration,
          child: Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: const Color(0xFFE8E4DC),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      day,
                      style: AppTheme.poppins(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.charcoal,
                      ),
                    ),
                    Text(
                      month,
                      style: AppTheme.poppins(
                        fontSize: 9,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.sectionLabel,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      result.topVariety,
                      style: AppTheme.poppins(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.charcoal,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${input.soilType} · ${_riskSubtitle(input.climateRisk)} · ${input.season}',
                      style: AppTheme.poppins(
                        fontSize: 11,
                        color: AppTheme.sectionLabel,
                      ),
                    ),
                    const SizedBox(height: 8),
                    VarietyChip(label: result.topTag, color: color),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '${(result.confidence * 100).toInt()}%',
                    style: AppTheme.poppins(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.charcoal,
                    ),
                  ),
                  Text(
                    'match',
                    style: AppTheme.poppins(
                      fontSize: 10,
                      color: AppTheme.sectionLabel,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

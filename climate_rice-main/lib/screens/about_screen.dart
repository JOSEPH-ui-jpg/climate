import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:climate_rice/state/app_state.dart';
import 'package:climate_rice/theme/app_theme.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.cream,
      body: CustomScrollView(
        slivers: [
          const SliverAppBar(
            backgroundColor: AppTheme.forest,
            pinned: true,
            title: Text('About'),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 100),
              child: Column(
                children: [
                  _HeroCard(),
                  const SizedBox(height: 20),
                  _ModelCard(),
                  const SizedBox(height: 20),
                  _TeamCard(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HeroCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppTheme.forest,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        children: [
          const Icon(Icons.grain_rounded, size: 48, color: AppTheme.gold),
          const SizedBox(height: 14),
          Text(
            'RiceAdvisor PH',
            style: AppTheme.displaySerif(fontSize: 26),
          ),
          const SizedBox(height: 10),
          Text(
            'Predictive Modeling of Climate-Responsive Rice Variety Selection and Planting Schedules using Random Forest',
            textAlign: TextAlign.center,
            style: AppTheme.poppins(
              fontSize: 12,
              color: AppTheme.mint,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 18),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            alignment: WrapAlignment.center,
            children: const [
              _HeroTag('Climate Resilience'),
              _HeroTag('Random Forest'),
              _HeroTag('Agriculture 4.0'),
              _HeroTag('Eastern Visayas'),
            ],
          ),
        ],
      ),
    );
  }
}

class _HeroTag extends StatelessWidget {
  final String label;
  const _HeroTag(this.label);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.gold.withValues(alpha: 0.4)),
      ),
      child: Text(
        label,
        style: AppTheme.poppins(
          fontSize: 10,
          fontWeight: FontWeight.w500,
          color: AppTheme.gold,
        ),
      ),
    );
  }
}

class _ModelCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final meta = context.watch<AppState>().modelMetadata;
    final metrics = [
      ('Accuracy', meta.accuracyLabel, const Color(0xFFD4EDDA), AppTheme.leaf),
      ('Precision', meta.precisionLabel, const Color(0xFFF5E6D3), AppTheme.soil),
      ('Recall', meta.recallLabel, const Color(0xFFD6EAF8), const Color(0xFF5B9BD5)),
      ('F1-Score', meta.f1Label, const Color(0xFFF8D7DA), const Color(0xFFE07A7A)),
    ];

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: AppTheme.cardDecoration,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Model Performance',
            style: AppTheme.poppins(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppTheme.forest,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Evaluated via stratified 10-fold cross-validation',
            style: AppTheme.poppins(fontSize: 11, color: AppTheme.sectionLabel),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(child: _MetricTile(metrics[0])),
              const SizedBox(width: 10),
              Expanded(child: _MetricTile(metrics[1])),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(child: _MetricTile(metrics[2])),
              const SizedBox(width: 10),
              Expanded(child: _MetricTile(metrics[3])),
            ],
          ),
        ],
      ),
    );
  }
}

class _MetricTile extends StatelessWidget {
  final (String, String, Color, Color) metric;
  const _MetricTile(this.metric);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 18),
      decoration: BoxDecoration(
        color: metric.$3,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          Text(
            metric.$2,
            style: AppTheme.poppins(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: metric.$4,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            metric.$1,
            style: AppTheme.poppins(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: metric.$4,
            ),
          ),
        ],
      ),
    );
  }
}

class _TeamCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: AppTheme.cardDecoration,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Research Team',
            style: AppTheme.poppins(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppTheme.forest,
            ),
          ),
          const SizedBox(height: 16),
          const _TeamMember(
            initial: 'A',
            name: 'Arellano, Azriel',
            role: 'Researcher',
            color: AppTheme.leaf,
            bgColor: Color(0xFFD4EDDA),
          ),
          const Divider(height: 24, color: Color(0xFFE8E4DC)),
          const _TeamMember(
            initial: 'L',
            name: 'Laurio, Joseph S.',
            role: 'Researcher',
            color: Color(0xFF5B9BD5),
            bgColor: Color(0xFFD6EAF8),
          ),
          const SizedBox(height: 16),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFFE8E4DC),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: [
                Text(
                  'Department of Information Technology',
                  textAlign: TextAlign.center,
                  style: AppTheme.poppins(
                    fontSize: 11,
                    color: AppTheme.forest,
                  ),
                ),
                Text(
                  'College of Arts and Sciences',
                  textAlign: TextAlign.center,
                  style: AppTheme.poppins(
                    fontSize: 11,
                    color: AppTheme.forest,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Leyte Normal University, Tacloban City',
                  textAlign: TextAlign.center,
                  style: AppTheme.poppins(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.forest,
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

class _TeamMember extends StatelessWidget {
  final String initial;
  final String name;
  final String role;
  final Color color;
  final Color bgColor;

  const _TeamMember({
    required this.initial,
    required this.name,
    required this.role,
    required this.color,
    required this.bgColor,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        CircleAvatar(
          radius: 22,
          backgroundColor: bgColor,
          child: Text(
            initial,
            style: AppTheme.poppins(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ),
        const SizedBox(width: 14),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              name,
              style: AppTheme.poppins(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppTheme.charcoal,
              ),
            ),
            Text(
              role,
              style: AppTheme.poppins(fontSize: 11, color: AppTheme.sectionLabel),
            ),
          ],
        ),
      ],
    );
  }
}

import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ultimateworkouttracker/core/theme/app_spacing.dart';
import 'package:ultimateworkouttracker/core/theme/app_text_styles.dart';
import 'package:ultimateworkouttracker/core/utils/size_config.dart';
import 'package:ultimateworkouttracker/core/widgets/widgets.dart';
import 'package:ultimateworkouttracker/features/health/data/models/health_models.dart';
import 'package:ultimateworkouttracker/features/health/widgets/health_chart_card.dart';

/// Heart Rate card: latest BPM + timestamp + historical trend chart.
class HealthHeartRateSection extends StatelessWidget {
  const HealthHeartRateSection({super.key, required this.samples});

  final List<HealthHeartRateSample> samples;

  static final DateFormat _dtFmt = DateFormat('d MMM · h:mm a');
  static final DateFormat _xFmt = DateFormat('d/M');

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final latest = samples.isEmpty ? null : samples.last;

    if (latest == null) {
      return const SizedBox.shrink();
    }

    final spots = [
      for (var i = 0; i < samples.length; i++)
        FlSpot(i.toDouble(), samples[i].bpm),
    ];
    final xLabels = [
      for (final s in samples) _xFmt.format(s.timestamp),
    ];
    final tooltips = [
      for (final s in samples)
        '${_dtFmt.format(s.timestamp)} · ${s.bpm.round()} BPM',
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppCard(
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Latest Heart Rate',
                      style: AppTextStyles.title(scheme.onSurface),
                    ),
                    AppSizedBox.h4,
                    Text(
                      '${_dtFmt.format(latest.timestamp)} · ${latest.sourceName}',
                      style: AppTextStyles.smallBody(scheme.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
              AppSizedBox.w12,
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '${latest.bpm.round()}',
                    style: AppTextStyles.timerLarge(scheme.primary),
                  ),
                  Text(
                    'BPM',
                    style: AppTextStyles.label(scheme.onSurfaceVariant),
                  ),
                ],
              ),
            ],
          ),
        ),
        AppSizedBox.h8,
        HealthChartCard(
          title: 'Heart Rate Trend (BPM)',
          spots: spots,
          xLabels: xLabels,
          tooltips: tooltips,
          emptyTitle: 'Record at least 2 heart rate readings to see a trend',
        ),
      ],
    );
  }
}

/// Sleep Tracking card: total sleep duration, sessions list, and trend chart.
/// Never fabricates sleep stages when none are recorded by the OS.
class HealthSleepSection extends StatelessWidget {
  const HealthSleepSection({
    super.key,
    required this.sessions,
    required this.totalMinutes,
  });

  final List<HealthSleepSession> sessions;
  final int totalMinutes;

  static final DateFormat _dateFmt = DateFormat('EEE, d MMM');
  static final DateFormat _timeFmt = DateFormat('h:mm a');
  static final DateFormat _xFmt = DateFormat('d/M');

  String _formatHoursMinutes(int mins) {
    final h = mins ~/ 60;
    final m = mins % 60;
    if (h == 0) return '${m}m';
    if (m == 0) return '${h}h';
    return '${h}h ${m}m';
  }

  @override
  Widget build(BuildContext context) {
    if (sessions.isEmpty) return const SizedBox.shrink();

    final scheme = Theme.of(context).colorScheme;
    final sc = SizeConfig.instance;
    final spots = [
      for (var i = 0; i < sessions.length; i++)
        FlSpot(i.toDouble(), sessions[i].durationMinutes / 60.0),
    ];
    final xLabels = [
      for (final s in sessions) _xFmt.format(s.end),
    ];
    final tooltips = [
      for (final s in sessions)
        '${_dateFmt.format(s.end)} · ${_formatHoursMinutes(s.durationMinutes)}',
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppCard(
          padding: EdgeInsets.zero,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: EdgeInsets.all(sc.setWidth(AppSpacing.lg)),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Sleep Tracking',
                            style: AppTextStyles.title(scheme.onSurface),
                          ),
                          AppSizedBox.h4,
                          Text(
                            '${sessions.length} ${sessions.length == 1 ? 'session' : 'sessions'}',
                            style: AppTextStyles.smallBody(
                              scheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      _formatHoursMinutes(totalMinutes),
                      style: AppTextStyles.timerLarge(scheme.primary),
                    ),
                  ],
                ),
              ),
              for (final session in sessions.reversed.take(7)) ...[
                const Divider(height: 1),
                Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: sc.setWidth(AppSpacing.lg),
                    vertical: sc.setHeight(AppSpacing.md),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              '${_dateFmt.format(session.end)} · ${_timeFmt.format(session.start)} – ${_timeFmt.format(session.end)}',
                              style: AppTextStyles.smallBody(scheme.onSurface),
                            ),
                          ),
                          AppSizedBox.w8,
                          Text(
                            _formatHoursMinutes(session.durationMinutes),
                            style: AppTextStyles.numberLarge(scheme.onSurface),
                          ),
                        ],
                      ),
                      if (session.hasStageBreakdown) ...[
                        AppSizedBox.h8,
                        Wrap(
                          spacing: sc.setWidth(AppSpacing.xs),
                          runSpacing: sc.setHeight(AppSpacing.xs),
                          children: [
                            if ((session.deepMinutes ?? 0) > 0)
                              AppChip(
                                label:
                                    'Deep ${_formatHoursMinutes(session.deepMinutes!)}',
                                useSecondaryContainer: true,
                              ),
                            if ((session.lightMinutes ?? 0) > 0)
                              AppChip(
                                label:
                                    'Light ${_formatHoursMinutes(session.lightMinutes!)}',
                                isOutlined: true,
                              ),
                            if ((session.remMinutes ?? 0) > 0)
                              AppChip(
                                label:
                                    'REM ${_formatHoursMinutes(session.remMinutes!)}',
                                isOutlined: true,
                              ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
        AppSizedBox.h8,
        HealthChartCard(
          title: 'Sleep Duration (Hours)',
          spots: spots,
          xLabels: xLabels,
          tooltips: tooltips,
          emptyTitle: 'Record at least 2 sleep sessions to see a trend',
        ),
      ],
    );
  }
}

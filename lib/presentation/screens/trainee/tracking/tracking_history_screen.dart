import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:app/core/constants/app_colors.dart';
import 'package:app/core/constants/app_spacing.dart';
import 'package:app/core/constants/app_text.dart';
import 'package:app/data/models/tracking_session.dart';
import 'package:app/data/services/tracking_service.dart';
import 'package:app/presentation/screens/trainee/tracking/route_replay_screen.dart';

class TrackingHistoryScreen extends StatefulWidget {
  const TrackingHistoryScreen({super.key});

  @override
  State<TrackingHistoryScreen> createState() => _TrackingHistoryScreenState();
}

class _TrackingHistoryScreenState extends State<TrackingHistoryScreen> {
  final TrackingService _service = TrackingService();
  final ScrollController _scrollController = ScrollController();

  List<TrackingSession> _sessions = [];
  bool _isLoading = false;
  bool _hasMore = true;
  int _currentPage = 1;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadHistory();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      _loadHistory();
    }
  }

  Future<void> _loadHistory({bool refresh = false}) async {
    if (_isLoading || (!refresh && !_hasMore)) return;

    if (refresh) {
      _currentPage = 1;
      _sessions = [];
      _hasMore = true;
    }

    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final result = await _service.getHistory(page: _currentPage, perPage: 15);

      final newSessions = result['sessions'] as List<TrackingSession>;
      final pagination = result['pagination'] as Map<String, dynamic>;

      setState(() {
        _sessions.addAll(newSessions);
        _hasMore = _currentPage < (pagination['last_page'] as int);
        _currentPage++;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('سجل النشاط'),
        centerTitle: true,
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.black,
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading && _sessions.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error != null && _sessions.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 64, color: Colors.red),
            const SizedBox(height: AppSpacing.medium),
            Text(_error!),
            const SizedBox(height: AppSpacing.medium),
            ElevatedButton(
              onPressed: () => _loadHistory(refresh: true),
              child: const Text('إعادة المحاولة'),
            ),
          ],
        ),
      );
    }

    if (_sessions.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.history, size: 80, color: Colors.grey.shade600),
            const SizedBox(height: AppSpacing.medium),
            const Text(
              'لا يوجد سجل نشاط بعد',
              style: TextStyle(
                fontSize: AppText.h3,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: AppSpacing.small),
            const Text(
              'ابدأ أول نشاط لك!',
              style: TextStyle(fontSize: AppText.body, color: Colors.grey),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () => _loadHistory(refresh: true),
      child: ListView.separated(
        controller: _scrollController,
        padding: const EdgeInsets.all(AppSpacing.medium),
        itemCount: _sessions.length + (_hasMore ? 1 : 0),
        separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.medium),
        itemBuilder: (context, index) {
          if (index == _sessions.length) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(AppSpacing.medium),
                child: CircularProgressIndicator(),
              ),
            );
          }

          final session = _sessions[index];
          return _buildSessionCard(session);
        },
      ),
    );
  }

  Widget _buildSessionCard(TrackingSession session) {
    final dateFormat = DateFormat('d MMMM yyyy', 'ar');
    final timeFormat = DateFormat('HH:mm', 'ar');
    final isRunning = session.type == SessionType.running;
    final screenWidth = MediaQuery.of(context).size.width;
    final isNarrow = screenWidth < 360;

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.medium),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Session Type Badge and Date/Time
            Row(
              children: [
                // Type badge with icon
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: isRunning
                        ? Colors.orange.withAlpha(30)
                        : Colors.green.withAlpha(30),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    isRunning ? Icons.directions_run : Icons.directions_walk,
                    size: 20,
                    color: isRunning ? Colors.orange : Colors.green,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        session.type.displayName,
                        style: const TextStyle(
                          fontSize: AppText.body,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        '${dateFormat.format(session.startedAt)} - ${timeFormat.format(session.startedAt)}',
                        style: TextStyle(
                          fontSize: AppText.small,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                ),
                // Status indicator
                if (session.status == 'finished')
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.green.withAlpha(20),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(
                      Icons.check_circle,
                      size: 16,
                      color: Colors.green,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.medium),

            // Compact Stats Row
            _buildCompactSessionStats(session, isNarrow),

            // View Route Button (if route is available)
            if (session.routeAvailable) ...[
              const SizedBox(height: AppSpacing.medium),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            RouteReplayScreen(session: session),
                      ),
                    );
                  },
                  icon: const Icon(Icons.map, size: 18),
                  label: const Text('عرض المسار'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.primary,
                    side: const BorderSide(color: AppColors.primary),
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildCompactSessionStats(TrackingSession session, bool isNarrow) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _buildCompactStatItem(
            icon: Icons.straighten,
            value: session.formattedDistance,
            unit: 'كم',
            color: Colors.blue,
            isNarrow: isNarrow,
          ),
          _buildStatDivider(),
          _buildCompactStatItem(
            icon: Icons.timer,
            value: session.formattedDuration,
            unit: '',
            color: Colors.purple,
            isNarrow: isNarrow,
          ),
          _buildStatDivider(),
          _buildCompactStatItem(
            icon: Icons.directions_walk,
            value: _formatNumber(session.steps ?? 0),
            unit: 'خطوة',
            color: Colors.green,
            isNarrow: isNarrow,
          ),
          _buildStatDivider(),
          _buildCompactStatItem(
            icon: Icons.local_fire_department,
            value: _formatNumber(session.calories ?? 0),
            unit: 'سعرة',
            color: Colors.red,
            isNarrow: isNarrow,
          ),
        ],
      ),
    );
  }

  String _formatNumber(int number) {
    if (number >= 1000) {
      return '${(number / 1000).toStringAsFixed(1)}k';
    }
    return number.toString();
  }

  Widget _buildStatDivider() {
    return Container(height: 32, width: 1, color: Colors.grey.withAlpha(40));
  }

  Widget _buildCompactStatItem({
    required IconData icon,
    required String value,
    required String unit,
    required Color color,
    required bool isNarrow,
  }) {
    return Tooltip(
      message: unit.isNotEmpty ? unit : value,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              color: color.withAlpha(25),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 14, color: color),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
          ),
          if (unit.isNotEmpty && !isNarrow)
            Text(
              unit,
              style: TextStyle(fontSize: 9, color: Colors.grey.shade600),
            ),
        ],
      ),
    );
  }
}

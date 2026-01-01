import 'package:flutter/material.dart';
import '../utils/responsive.dart';

/// Responsive Dashboard Screen
/// 
/// Adapts layout based on screen size:
/// - Phones: Single column, stacked cards
/// - Small tablets: Two columns
/// - Large tablets: Three columns
/// - Foldables: Four columns with sidebar
class ResponsiveDashboardScreen extends StatefulWidget {
  const ResponsiveDashboardScreen({super.key});

  @override
  State<ResponsiveDashboardScreen> createState() => 
    _ResponsiveDashboardScreenState();
}

class _ResponsiveDashboardScreenState extends State<ResponsiveDashboardScreen> {
  @override
  Widget build(BuildContext context) {
    final deviceType = ResponsiveBreakpoints.getDeviceType(context);
    final isPortrait = ResponsiveBreakpoints.isPortrait(context);
    
    // Choose layout based on device type
    if (deviceType == DeviceType.phone) {
      return _buildPhoneLayout(context);
    } else if (deviceType == DeviceType.tabletSmall) {
      return _buildTabletSmallLayout(context);
    } else if (deviceType == DeviceType.tabletLarge) {
      return _buildTabletLargeLayout(context);
    } else {
      return _buildFoldableLayout(context);
    }
  }

  /// Phone layout (single column)
  Widget _buildPhoneLayout(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('VitalVice Dashboard'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: ResponsiveBreakpoints.getResponsivePadding(context),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildHydrationCard(context),
            SizedBox(height: ResponsiveBreakpoints.getResponsiveSpacing(context)),
            _buildViceTrackingCard(context),
            SizedBox(height: ResponsiveBreakpoints.getResponsiveSpacing(context)),
            _buildHealthMetricsCard(context),
            SizedBox(height: ResponsiveBreakpoints.getResponsiveSpacing(context)),
            _buildAICoachCard(context),
            SizedBox(height: ResponsiveBreakpoints.getResponsiveSpacing(context)),
            _buildGoalsCard(context),
          ],
        ),
      ),
    );
  }

  /// Small tablet layout (two columns)
  Widget _buildTabletSmallLayout(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('VitalVice Dashboard'),
      ),
      body: SingleChildScrollView(
        padding: ResponsiveBreakpoints.getResponsivePadding(context),
        child: Column(
          children: [
            // Top row - 2 columns
            Row(
              children: [
                Expanded(
                  child: _buildHydrationCard(context),
                ),
                SizedBox(width: ResponsiveBreakpoints.getResponsiveSpacing(context)),
                Expanded(
                  child: _buildViceTrackingCard(context),
                ),
              ],
            ),
            SizedBox(height: ResponsiveBreakpoints.getResponsiveSpacing(context)),
            
            // Second row - 2 columns
            Row(
              children: [
                Expanded(
                  child: _buildHealthMetricsCard(context),
                ),
                SizedBox(width: ResponsiveBreakpoints.getResponsiveSpacing(context)),
                Expanded(
                  child: _buildAICoachCard(context),
                ),
              ],
            ),
            SizedBox(height: ResponsiveBreakpoints.getResponsiveSpacing(context)),
            
            // Full width
            _buildGoalsCard(context),
          ],
        ),
      ),
    );
  }

  /// Large tablet layout (three columns)
  Widget _buildTabletLargeLayout(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('VitalVice Dashboard'),
      ),
      body: SingleChildScrollView(
        padding: ResponsiveBreakpoints.getResponsivePadding(context),
        child: Column(
          children: [
            // Top row - 3 columns
            Row(
              children: [
                Expanded(
                  child: _buildHydrationCard(context),
                ),
                SizedBox(width: ResponsiveBreakpoints.getResponsiveSpacing(context)),
                Expanded(
                  child: _buildViceTrackingCard(context),
                ),
                SizedBox(width: ResponsiveBreakpoints.getResponsiveSpacing(context)),
                Expanded(
                  child: _buildHealthMetricsCard(context),
                ),
              ],
            ),
            SizedBox(height: ResponsiveBreakpoints.getResponsiveSpacing(context)),
            
            // Bottom row - 2 columns
            Row(
              children: [
                Expanded(
                  flex: 2,
                  child: _buildAICoachCard(context),
                ),
                SizedBox(width: ResponsiveBreakpoints.getResponsiveSpacing(context)),
                Expanded(
                  child: _buildGoalsCard(context),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// Foldable layout (sidebar + content)
  Widget _buildFoldableLayout(BuildContext context) {
    return Scaffold(
      body: Row(
        children: [
          // Sidebar
          SizedBox(
            width: 300,
            child: Drawer(
              child: ListView(
                padding: EdgeInsets.zero,
                children: [
                  DrawerHeader(
                    decoration: BoxDecoration(
                      color: Theme.of(context).primaryColor,
                    ),
                    child: const Text(
                      'VitalVice',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  ListTile(
                    title: const Text('Dashboard'),
                    selected: true,
                  ),
                  ListTile(
                    title: const Text('Analytics'),
                  ),
                  ListTile(
                    title: const Text('Settings'),
                  ),
                ],
              ),
            ),
          ),
          
          // Main content
          Expanded(
            child: SingleChildScrollView(
              padding: ResponsiveBreakpoints.getResponsivePadding(context),
              child: Column(
                children: [
                  // 4 columns grid
                  Row(
                    children: [
                      Expanded(
                        child: _buildHydrationCard(context),
                      ),
                      SizedBox(width: ResponsiveBreakpoints.getResponsiveSpacing(context)),
                      Expanded(
                        child: _buildViceTrackingCard(context),
                      ),
                      SizedBox(width: ResponsiveBreakpoints.getResponsiveSpacing(context)),
                      Expanded(
                        child: _buildHealthMetricsCard(context),
                      ),
                      SizedBox(width: ResponsiveBreakpoints.getResponsiveSpacing(context)),
                      Expanded(
                        child: _buildAICoachCard(context),
                      ),
                    ],
                  ),
                  SizedBox(height: ResponsiveBreakpoints.getResponsiveSpacing(context)),
                  _buildGoalsCard(context),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Hydration card
  Widget _buildHydrationCard(BuildContext context) {
    return Card(
      elevation: ResponsiveBreakpoints.getResponsiveElevation(context),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(
          ResponsiveBreakpoints.getResponsiveBorderRadius(context),
        ),
      ),
      child: Padding(
        padding: EdgeInsets.all(
          ResponsiveBreakpoints.getResponsiveSpacing(context),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Hydration',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            SizedBox(height: ResponsiveBreakpoints.getResponsiveSpacing(context)),
            Text(
              '1.2 L / 2.5 L',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            SizedBox(height: ResponsiveBreakpoints.getResponsiveSpacing(context)),
            LinearProgressIndicator(
              value: 0.48,
              minHeight: 8,
            ),
          ],
        ),
      ),
    );
  }

  /// Vice tracking card
  Widget _buildViceTrackingCard(BuildContext context) {
    return Card(
      elevation: ResponsiveBreakpoints.getResponsiveElevation(context),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(
          ResponsiveBreakpoints.getResponsiveBorderRadius(context),
        ),
      ),
      child: Padding(
        padding: EdgeInsets.all(
          ResponsiveBreakpoints.getResponsiveSpacing(context),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Vice Tracking',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            SizedBox(height: ResponsiveBreakpoints.getResponsiveSpacing(context)),
            Text(
              '5 days sober',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: Colors.green,
                  ),
            ),
            SizedBox(height: ResponsiveBreakpoints.getResponsiveSpacing(context)),
            ElevatedButton(
              onPressed: () {},
              child: const Text('Log Vice'),
            ),
          ],
        ),
      ),
    );
  }

  /// Health metrics card
  Widget _buildHealthMetricsCard(BuildContext context) {
    return Card(
      elevation: ResponsiveBreakpoints.getResponsiveElevation(context),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(
          ResponsiveBreakpoints.getResponsiveBorderRadius(context),
        ),
      ),
      child: Padding(
        padding: EdgeInsets.all(
          ResponsiveBreakpoints.getResponsiveSpacing(context),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Health Metrics',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            SizedBox(height: ResponsiveBreakpoints.getResponsiveSpacing(context)),
            _buildMetricRow('Heart Rate', '72 bpm'),
            _buildMetricRow('Sleep', '7.5 hrs'),
            _buildMetricRow('Steps', '8,500'),
          ],
        ),
      ),
    );
  }

  /// AI coach card
  Widget _buildAICoachCard(BuildContext context) {
    return Card(
      elevation: ResponsiveBreakpoints.getResponsiveElevation(context),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(
          ResponsiveBreakpoints.getResponsiveBorderRadius(context),
        ),
      ),
      child: Padding(
        padding: EdgeInsets.all(
          ResponsiveBreakpoints.getResponsiveSpacing(context),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'AI Coach',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            SizedBox(height: ResponsiveBreakpoints.getResponsiveSpacing(context)),
            Text(
              'Great progress this week!',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            SizedBox(height: ResponsiveBreakpoints.getResponsiveSpacing(context)),
            ElevatedButton(
              onPressed: () {},
              child: const Text('Chat'),
            ),
          ],
        ),
      ),
    );
  }

  /// Goals card
  Widget _buildGoalsCard(BuildContext context) {
    return Card(
      elevation: ResponsiveBreakpoints.getResponsiveElevation(context),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(
          ResponsiveBreakpoints.getResponsiveBorderRadius(context),
        ),
      ),
      child: Padding(
        padding: EdgeInsets.all(
          ResponsiveBreakpoints.getResponsiveSpacing(context),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Goals',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            SizedBox(height: ResponsiveBreakpoints.getResponsiveSpacing(context)),
            _buildGoalRow('Stay sober', 0.8),
            _buildGoalRow('Drink 2.5L water', 0.48),
            _buildGoalRow('8 hours sleep', 0.9),
          ],
        ),
      ),
    );
  }

  /// Helper widget for metric row
  Widget _buildMetricRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label),
          Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  /// Helper widget for goal row
  Widget _buildGoalRow(String label, double progress) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label),
          const SizedBox(height: 4),
          LinearProgressIndicator(value: progress),
        ],
      ),
    );
  }
}

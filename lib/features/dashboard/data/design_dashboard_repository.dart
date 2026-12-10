import '../domain/dashboard_repository.dart';
import '../domain/dashboard_summary.dart';

/// The content the client's own page-24 HTML shows, nothing added.
///
/// This is the design-time source only. When `GET /app/instructor/today` and
/// `/app/instructor/earnings` are wired, add an `ApiDashboardRepository` beside
/// this file and override the provider — no screen changes.
class DesignDashboardRepository implements DashboardRepository {
  const DesignDashboardRepository();

  @override
  Future<DashboardSummary> load() async {
    return const DashboardSummary(
      greeting: 'Good morning,',
      trainerName: 'TRAINER!',
      verification: VerificationState.pending,
      // Six of the eight steps done, so the design-time screen draws the ring
      // rather than hiding it. The labels are the API's own wording.
      profileCompletion: ProfileCompletion(
        percent: 75,
        completedSteps: 6,
        totalSteps: 8,
        nextStep: 'bank',
        steps: [
          CompletionStep(key: 'photo', label: 'Profile photo', done: true),
          CompletionStep(
            key: 'personal',
            label: 'Personal details',
            done: true,
          ),
          CompletionStep(
            key: 'address',
            label: 'Address and emergency contact',
            done: true,
          ),
          CompletionStep(
            key: 'professional',
            label: 'Professional background',
            done: true,
          ),
          CompletionStep(
            key: 'categories',
            label: 'Fitness categories',
            done: true,
          ),
          CompletionStep(
            key: 'documents',
            label: 'Verification documents',
            done: true,
          ),
          CompletionStep(
            key: 'bank',
            label: 'Bank and payout details',
            done: false,
          ),
          CompletionStep(
            key: 'availability',
            label: 'Availability',
            done: false,
          ),
        ],
      ),
      metrics: [
        OverviewMetric(
          title: "Today's sessions",
          value: '04',
          caption: '2 completed · 2 upcoming',
        ),
        OverviewMetric(
          title: 'Booking requests',
          value: '03',
          caption: 'Waiting for your response',
        ),
        OverviewMetric(
          title: 'Active clients',
          value: '12',
          caption: 'Your current client list',
        ),
        OverviewMetric(
          title: "This month's earnings",
          value: '₹8,400',
          caption: 'Illustrative dashboard amount',
        ),
      ],
      schedule: [
        ScheduleEntry(
          time: '09:00',
          meridiem: 'AM',
          service: 'Personal Training',
          clientLine: 'Client: Priya S. · 45 min',
          status: 'DONE',
        ),
        ScheduleEntry(
          time: '11:30',
          meridiem: 'AM',
          service: 'Strength Training',
          clientLine: 'Client: Rahul M. · 60 min',
          status: 'UP NEXT',
        ),
      ],
      requests: [
        // One card per booking: the name is the heading and the sessions sit
        // under the arrow (client, 27-11-2026).
        BookingRequestPreview(
          initials: 'AK',
          title: 'Aditi K.',
          subtitle: 'From Aditi K. · Personal training',
          sessions: [
            RequestSessionPreview(
              requestId: 'design-req-1',
              sessionId: 'design-ses-1',
              service: 'Personal Training',
              date: '02-12-2026',
              range: '07:30 AM – 08:30 AM',
            ),
            RequestSessionPreview(
              requestId: 'design-req-2',
              sessionId: 'design-ses-2',
              service: 'Personal Training',
              date: '04-12-2026',
              range: '07:30 AM – 08:30 AM',
            ),
          ],
        ),
      ],
    );
  }
}

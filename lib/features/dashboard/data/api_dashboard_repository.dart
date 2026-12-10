import '../../../core/network/api_client.dart';
import '../../../core/network/api_result.dart';
import '../domain/dashboard_repository.dart';
import '../domain/dashboard_summary.dart';

/// `GET /app/instructor/dashboard` — page 24, one call.
///
/// The API composes the four tiles, the timeline and the request previews,
/// because every caption on the client's HTML is a phrase built from counts
/// ("2 completed · 2 upcoming") and the counts are already in hand there.
/// This class shapes, it does not calculate.
///
/// One route rather than three: `today` + `requests` + `earnings` is three
/// round-trips on a cold mobile connection, and "active clients" is in none
/// of them.
class ApiDashboardRepository implements DashboardRepository {
  const ApiDashboardRepository(this._api);

  final ApiClient _api;

  @override
  Future<DashboardSummary> load() async {
    final result = await _api.get<DashboardSummary>(
      '/app/instructor/dashboard',
      parse: _summary,
    );

    return switch (result) {
      ApiSuccess(:final data) => data,
      // The screen's `error` branch shows this; it must not be swallowed into
      // a half-empty dashboard that looks like real zeroes.
      ApiFailure(:final message) => throw Exception(message),
    };
  }

  static DashboardSummary _summary(dynamic raw) {
    final json = raw as Map<String, dynamic>;
    final trainer = (json['trainer'] as Map<String, dynamic>?) ?? const {};
    final name = (trainer['name'] as String?)?.trim();

    return DashboardSummary(
      greeting: _greeting(),
      // The HTML prints the name in orange after "WELCOME BACK," — first name
      // only, upper-cased, so a long full name cannot wrap the heading.
      trainerName: _firstName(name),
      verification: _verification(trainer['stage'] as String?),
      metrics: _list(json['metrics'], _metric),
      schedule: _list(json['schedule'], _schedule),
      requests: _list(json['requests'], _request),
      profileCompletion: _completion(json['profileCompletion']),
    );
  }

  /// The ring's block (client, 02-12-2026). **Absent stays absent**: an older
  /// API, or a profile the server could not read, leaves this null and the
  /// card is simply not drawn — a 0% ring would accuse the trainer of not
  /// having filled in anything.
  static ProfileCompletion? _completion(dynamic raw) {
    if (raw is! Map<String, dynamic>) return null;

    final steps = _list(raw['steps'], _completionStep);
    // Every number is the server's. `totalSteps` falls back to the length of
    // the list rather than to the eight this app happens to know about.
    return ProfileCompletion(
      percent: _int(raw['percent']),
      completedSteps: _int(raw['completedSteps']),
      totalSteps: _int(raw['totalSteps'], or: steps.length),
      steps: steps,
      nextStep: raw['nextStep'] as String?,
    );
  }

  /// `num`, not `int`: the counts are whole numbers on the server, but a JSON
  /// decoder that hands back `75.0` must not throw the whole dashboard away.
  static int _int(dynamic raw, {int or = 0}) => raw is num ? raw.toInt() : or;

  static CompletionStep _completionStep(Map<String, dynamic> json) =>
      CompletionStep(
        key: json['key'] as String? ?? '',
        label: json['label'] as String? ?? '',
        done: json['done'] as bool? ?? false,
      );

  static List<T> _list<T>(dynamic raw, T Function(Map<String, dynamic>) of) =>
      switch (raw) {
        final List<dynamic> list =>
          list.map((e) => of(e as Map<String, dynamic>)).toList(),
        _ => const [],
      };

  static OverviewMetric _metric(Map<String, dynamic> json) => OverviewMetric(
    title: json['title'] as String? ?? '',
    value: json['value'] as String? ?? '—',
    caption: json['caption'] as String? ?? '',
  );

  static ScheduleEntry _schedule(Map<String, dynamic> json) => ScheduleEntry(
    time: json['time'] as String? ?? '',
    meridiem: json['meridiem'] as String? ?? '',
    service: json['service'] as String? ?? '',
    clientLine: json['clientLine'] as String? ?? '',
    status: json['status'] as String? ?? '',
  );

  /// One card is one booking and `sessions` are the sessions under it
  /// (client, 27-11-2026). `title` is the client name the API sends — the
  /// fallback is only for an API build that predates the change.
  static BookingRequestPreview _request(Map<String, dynamic> json) =>
      BookingRequestPreview(
        initials: json['initials'] as String? ?? '?',
        title: json['title'] as String? ?? 'New client request',
        subtitle: json['subtitle'] as String? ?? '',
        sessionId: json['sessionId'] as String? ?? '',
        sessions: _list(json['sessions'], _requestSession),
      );

  static RequestSessionPreview _requestSession(Map<String, dynamic> json) {
    final slot = (json['slot'] as Map<String, dynamic>?) ?? const {};

    return RequestSessionPreview(
      requestId: json['requestId'] as String? ?? '',
      sessionId: json['sessionId'] as String? ?? '',
      service: json['service'] as String? ?? '',
      date: slot['date'] as String? ?? '',
      range: slot['range'] as String? ?? '',
    );
  }

  /// `APPROVED` is the only stage that clears the banner. `REJECTED` shows
  /// the rejected variant; everything else is still in the pipeline.
  static VerificationState _verification(String? stage) => switch (stage) {
    'APPROVED' => VerificationState.approved,
    'REJECTED' => VerificationState.rejected,
    _ => VerificationState.pending,
  };

  /// Read off the device clock, not the server: the greeting is about where
  /// the trainer is standing, and the API sends no local time.
  static String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning,';
    if (hour < 17) return 'Good afternoon,';
    return 'Good evening,';
  }

  static String _firstName(String? name) {
    if (name == null || name.isEmpty) return 'TRAINER!';
    return '${name.split(RegExp(r'\s+')).first.toUpperCase()}!';
  }
}

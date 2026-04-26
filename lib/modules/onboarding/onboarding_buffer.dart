/// In-memory store for onboarding-quiz answers collected before the user has
/// an account. After a successful `/auth/register`, [replay] flushes the
/// buffered answers to `POST /users/me/onboarding/:step` and clears them.
///
/// Lifecycle:
/// - Cleared when the user enters the new-user funnel from welcome / sign-in.
/// - [put] is called by each quiz step on "Continue".
/// - [replay] is called once after register; on completion the buffer is
///   cleared regardless of per-step success/failure (best-effort flush).
class OnboardingBuffer {
  OnboardingBuffer._();
  static final OnboardingBuffer instance = OnboardingBuffer._();

  final Map<int, Map<String, dynamic>> _answers = {};

  void put(int step, Map<String, dynamic> answer) {
    _answers[step] = answer;
  }

  Map<int, Map<String, dynamic>> snapshot() =>
      Map<int, Map<String, dynamic>>.unmodifiable(_answers);

  bool get isEmpty => _answers.isEmpty;

  void clear() => _answers.clear();
}

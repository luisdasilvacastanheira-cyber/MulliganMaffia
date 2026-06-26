import '../entities/poll.dart';
import '../entities/vote.dart';

class PollOptionResult {
  const PollOptionResult({
    required this.option,
    required this.count,
    required this.percentage,
  });

  final String option;
  final int count;
  final double percentage; // 0..100
}

class PollResults {
  const PollResults({required this.totalVotes, required this.options});

  final int totalVotes;
  final List<PollOptionResult> options;
}

/// Pure functie: berekent stemaantallen en percentages per optie.
/// Bevat geen Firebase-afhankelijkheden en is daarom eenvoudig te unit-testen.
class CalculatePollResults {
  const CalculatePollResults();

  PollResults call(Poll poll, List<Vote> votes) {
    final counts = {for (final o in poll.options) o: 0};
    for (final v in votes) {
      if (counts.containsKey(v.selectedOption)) {
        counts[v.selectedOption] = counts[v.selectedOption]! + 1;
      }
    }
    final total = votes.where((v) => counts.containsKey(v.selectedOption)).length;

    final results = poll.options.map((o) {
      final c = counts[o]!;
      final pct = total == 0 ? 0.0 : (c / total) * 100;
      return PollOptionResult(option: o, count: c, percentage: pct);
    }).toList();

    return PollResults(totalVotes: total, options: results);
  }
}

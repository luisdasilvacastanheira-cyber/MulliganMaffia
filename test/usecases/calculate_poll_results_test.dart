import 'package:flutter_test/flutter_test.dart';
import 'package:golfgroep/features/polls/domain/entities/poll.dart';
import 'package:golfgroep/features/polls/domain/entities/vote.dart';
import 'package:golfgroep/features/polls/domain/usecases/calculate_poll_results.dart';

void main() {
  const calc = CalculatePollResults();

  Poll buildPoll() => Poll(
        id: 'p1',
        groupId: 'g1',
        question: 'Welke baan?',
        options: const ['Baan A', 'Baan B'],
        expiresAt: DateTime(2030),
        createdBy: 'u1',
        closed: false,
      );

  test('telt stemmen en berekent percentages', () {
    final votes = [
      const Vote(id: '1', pollId: 'p1', userId: 'a', selectedOption: 'Baan A'),
      const Vote(id: '2', pollId: 'p1', userId: 'b', selectedOption: 'Baan A'),
      const Vote(id: '3', pollId: 'p1', userId: 'c', selectedOption: 'Baan B'),
    ];

    final results = calc(buildPoll(), votes);

    expect(results.totalVotes, 3);
    final a = results.options.firstWhere((o) => o.option == 'Baan A');
    final b = results.options.firstWhere((o) => o.option == 'Baan B');
    expect(a.count, 2);
    expect(b.count, 1);
    expect(a.percentage, closeTo(66.67, 0.1));
    expect(b.percentage, closeTo(33.33, 0.1));
  });

  test('zonder stemmen zijn alle percentages 0', () {
    final results = calc(buildPoll(), const []);
    expect(results.totalVotes, 0);
    expect(results.options.every((o) => o.percentage == 0), isTrue);
  });
}

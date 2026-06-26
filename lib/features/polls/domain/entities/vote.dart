class Vote {
  const Vote({
    required this.id,
    required this.pollId,
    required this.userId,
    required this.selectedOption,
  });

  final String id;
  final String pollId;
  final String userId;
  final String selectedOption;

  factory Vote.fromMap(String id, Map<String, dynamic> map) => Vote(
        id: id,
        pollId: (map['pollId'] ?? '') as String,
        userId: (map['userId'] ?? '') as String,
        selectedOption: (map['selectedOption'] ?? '') as String,
      );

  Map<String, dynamic> toMap() => {
        'pollId': pollId,
        'userId': userId,
        'selectedOption': selectedOption,
      };
}

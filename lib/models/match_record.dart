class MatchRecord {
  final String opponent;
  final String result; // 'win', 'loss', 'draw'
  final int ratingBefore;
  final int ratingAfter;
  final String
      mode; // 'ai_easy', 'ai_medium', 'ai_hard', 'ai_expert', 'local', 'online'
  final DateTime timestamp;

  MatchRecord({
    required this.opponent,
    required this.result,
    required this.ratingBefore,
    required this.ratingAfter,
    required this.mode,
    required this.timestamp,
  });

  int get ratingChange => ratingAfter - ratingBefore;

  factory MatchRecord.fromJson(Map<String, dynamic> json) => MatchRecord(
        opponent: json['opponent'] as String? ?? '',
        result: json['result'] as String? ?? '',
        ratingBefore: (json['ratingBefore'] as num?)?.toInt() ?? 0,
        ratingAfter: (json['ratingAfter'] as num?)?.toInt() ?? 0,
        mode: json['mode'] as String? ?? '',
        timestamp: DateTime.tryParse(json['timestamp'] as String? ?? '') ??
            DateTime.now(),
      );

  Map<String, dynamic> toJson() => {
        'opponent': opponent,
        'result': result,
        'ratingBefore': ratingBefore,
        'ratingAfter': ratingAfter,
        'mode': mode,
        'timestamp': timestamp.toIso8601String(),
      };
}

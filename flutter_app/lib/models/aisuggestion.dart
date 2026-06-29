/// AI suggestion model for RAG-based suggestions
class AISuggestion {
  final String suggestion;
  final String type;
  final double confidence;

  AISuggestion({
    required this.suggestion,
    required this.type,
    this.confidence = 0.0,
  });

  factory AISuggestion.fromJson(Map<String, dynamic> json) {
    return AISuggestion(
      suggestion: json['suggestion'] ?? '',
      type: json['type'] ?? 'general',
      confidence: (json['confidence'] ?? 0.0).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'suggestion': suggestion,
      'type': type,
      'confidence': confidence,
    };
  }
}

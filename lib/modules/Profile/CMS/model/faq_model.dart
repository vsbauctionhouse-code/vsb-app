class FaqResponse {
  final int code;
  final String message;
  final List<Faq> data;

  FaqResponse({
    required this.code,
    required this.message,
    required this.data,
  });

  factory FaqResponse.fromJson(Map<String, dynamic> json) {
    return FaqResponse(
      code: json['code'] ?? 0,
      message: json['message'] ?? '',
      data: json['data'] != null
          ? List<Faq>.from(
        json['data'].map((x) => Faq.fromJson(x)),
      )
          : [],
    );
  }
}

class Faq {
  final String question;
  final String answer;

  Faq({
    required this.question,
    required this.answer,
  });

  factory Faq.fromJson(Map<String, dynamic> json) {
    return Faq(
      question: json['question'] ?? '',
      answer: json['answer'] ?? '',
    );
  }
}
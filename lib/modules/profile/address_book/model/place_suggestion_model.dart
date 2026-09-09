class PlaceSuggestionsModel {
  final String description;
  final String placeId;
  final StructuredFormatting structuredFormatting;

  PlaceSuggestionsModel({
    required this.description,
    required this.placeId,
    required this.structuredFormatting,
  });

  factory PlaceSuggestionsModel.fromJson(Map<String, dynamic> json) {
    return PlaceSuggestionsModel(
      description: json['description'],
      placeId: json['place_id'],
      structuredFormatting: StructuredFormatting.fromJson(
        json['structured_formatting'],
      ),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'description': description,
      'place_id': placeId,
      'structured_formatting': structuredFormatting.toJson(),
    };
  }
}

class StructuredFormatting {
  final String mainText;

  StructuredFormatting({required this.mainText});

  factory StructuredFormatting.fromJson(Map<String, dynamic> json) {
    return StructuredFormatting(mainText: json['main_text']);
  }

  Map<String, dynamic> toJson() {
    return {'main_text': mainText};
  }
}
// services/ai_recipe_service.dart
import 'package:google_generative_ai/google_generative_ai.dart';
import '../models/food_item.dart';

class AIRecipeService {
  // Replace with your actual API Key from Google AI Studio
  static const _apiKey = "YOUR_GEMINI_API_KEY"; 
  
  static Future<String> getRecipeRecommendation(List<FoodItem> items) async {
    if (items.isEmpty) return "Add some items to your pantry to get recipes!";

    final model = GenerativeModel(model: 'gemini-1.5-flash', apiKey: _apiKey);
    
    final ingredientList = items.map((e) => e.name).join(", ");
    
    final prompt = """
    I have the following ingredients that are about to expire: $ingredientList.
    Please suggest one simple, creative recipe I can make to use them up.
    Format the response with:
    1. Recipe Title
    2. Prep Time
    3. Instructions (numbered steps)
    Keep it concise.
    """;

    final content = [Content.text(prompt)];
    final response = await model.generateContent(content);
    
    return response.text ?? "Could not generate a recipe at this time.";
  }
}
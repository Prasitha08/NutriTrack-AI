class NutritionService {

  Future<Map<String,dynamic>> searchFood(String food) async{

    return{

      "food":food,

      "calories":250,

      "protein":10,

      "carbs":30,

      "fat":5

    };

  }

}
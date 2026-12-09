class Helpers {

  static double calculateBMI(double weight, double height) {
    return weight / ((height / 100) * (height / 100));
  }

  static double calculateBMR({
    required double weight,
    required double height,
    required int age,
    required bool isMale,
  }) {

    if (isMale) {
      return 10 * weight + 6.25 * height - 5 * age + 5;
    } else {
      return 10 * weight + 6.25 * height - 5 * age - 161;
    }
  }

  static String bmiStatus(double bmi) {

    if (bmi < 18.5) {
      return "Underweight";
    }

    if (bmi < 25) {
      return "Normal";
    }

    if (bmi < 30) {
      return "Overweight";
    }

    return "Obese";
  }
}
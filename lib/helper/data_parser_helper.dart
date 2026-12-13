
class DataParserHelper {
  static bool parseBool(dynamic value){
    return value == 'true' || value == true || value == 1 || value == '1';
  }

  static int? parseInt(dynamic value, {bool keepDefaultZero = true}){
    return num.tryParse(value.toString())?.toInt() ?? (keepDefaultZero ? 0 : null);
  }

  static double? parseDouble(dynamic value, {bool keepDefaultZero = true}){
    return num.tryParse(value.toString())?.toDouble() ?? (keepDefaultZero ? 0.0 : null);
  }

}

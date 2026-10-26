import 'package:http/http.dart' as http;
import "dart:convert";

class StreamAPI{
  StreamAPI();

  String api = "http://10.0.2.2:3000";
  
  Future<List?> getSongs() async{
    try{
      http.Response res = await http.get(
        Uri.parse("$api/songs")
      );

      if(res.statusCode == 200){
        Map body = json.decode(res.body);
        if(body["error"] == false){
          return body["data"];
        }
      }
    }catch(e){
      print(e);
      return null;
    }
    return null;
  }

}

var stream = StreamAPI();
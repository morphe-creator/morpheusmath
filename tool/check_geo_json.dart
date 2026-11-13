import "dart:convert";
import "dart:io";
void main() {
  for (final id in ["H-GEO-22","H-GEO-23","H-GEO-24","H-GEO-25","H-GEO-26","H-GEO-27"]) {
    final t = File("assets/questions/high/$id.json").readAsStringSync(encoding: utf8);
    final j = jsonDecode(t) as Map<String, dynamic>;
    final probs = j["problems"] as List;
    final q0 = (probs.first as Map)["question"] as String;
    print("$id n=${probs.length} title=${j["title"]} sample=$q0");
  }
}

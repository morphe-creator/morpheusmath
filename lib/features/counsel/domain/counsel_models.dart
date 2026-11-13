import "package:flutter/foundation.dart";

@immutable
class CounselChatTurn {
  const CounselChatTurn({
    required this.role,
    required this.text,
  });

  /// `user` | `assistant`
  final String role;
  final String text;

  bool get isUser => role == "user";

  Map<String, dynamic> toJson() => {
        "role": role,
        "text": text,
      };

  static CounselChatTurn? fromJson(Map<String, dynamic> json) {
    final role = json["role"] as String?;
    final text = json["text"] as String?;
    if (role == null || text == null) return null;
    if (role != "user" && role != "assistant") return null;
    return CounselChatTurn(role: role, text: text);
  }
}

@immutable
class CounselReply {
  const CounselReply({
    required this.reply,
    required this.memoriesToAdd,
  });

  final String reply;
  final List<String> memoriesToAdd;
}

class ChatTripHelper {

  static ({int tripId, String text})? parse(String? message, String tripLabel) {
    if(message == null) {
      return null;
    }
    // The support sheet writes the trip as the first line, "<label>: #<id>", of the first message.
    final RegExpMatch? match = RegExp('^${RegExp.escape(tripLabel)}: #(\\d+)(?:\\n|\$)').firstMatch(message);
    if(match == null) {
      return null;
    }
    return (tripId: int.parse(match.group(1)!), text: message.substring(match.end).trim());
  }

}

// SUMMARY
// Reads the trip a chat message was started for. The support sheet writes "Trip ID: #<id>" as the first line
// of a rental trip's message, and this splits that line from the rest of the text.

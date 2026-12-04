// O-02 (T3-04): no number of the model's reaches the screen. Every number is a
// placeholder the app fills, so no number character may be left in the model's
// own prose. No number word is on the allowed list (answer_v1.json).

// Digits of every script, superscripts, fractions, Roman numeral and circled
// number characters.
final _number = RegExp(r'\p{N}', unicode: true);

/// Whether [prose], with its placeholders taken out, holds a number character.
bool holdsNumber(String prose) => _number.hasMatch(prose);

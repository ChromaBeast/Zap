/// Evaluates password strength from 0.0 to 1.0.
double calculatePasswordStrength(String password) {
  if (password.isEmpty) return 0.0;
  int score = 0;
  if (password.length >= 6) score++;
  if (password.length >= 10) score++;
  if (password.contains(RegExp(r'[0-9]'))) score++;
  if (password.contains(RegExp(r'[A-Z]')) ||
      password.contains(RegExp(r'[^A-Za-z0-9]'))) {
    score++;
  }
  return score / 4.0;
}

/// Validation helpers — used across forms in the app
class Validators {
  Validators._();

  static String? email(String? value) {
    if (value == null || value.trim().isEmpty) return 'البريد الإلكتروني مطلوب';
    final emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
    if (!emailRegex.hasMatch(value.trim())) return 'بريد إلكتروني غير صحيح';
    return null;
  }

  static String? password(String? value) {
    if (value == null || value.isEmpty) return 'كلمة المرور مطلوبة';
    if (value.length < 6) return 'كلمة المرور يجب أن تكون 6 أحرف على الأقل';
    return null;
  }

  static String? title(String? value) {
    if (value == null || value.trim().isEmpty) return 'العنوان مطلوب';
    if (value.trim().length < 3) return 'العنوان يجب أن يكون 3 أحرف على الأقل';
    if (value.trim().length > 200)
      return 'العنوان يجب أن يكون 200 حرف كحد أقصى';
    return null;
  }

  static String? description(String? value) {
    if (value == null || value.trim().isEmpty) return 'الوصف مطلوب';
    if (value.trim().length < 10) return 'الوصف يجب أن يكون 10 أحرف على الأقل';
    return null;
  }

  static String? revisionNotes(String? value) {
    if (value == null || value.trim().isEmpty) return 'ملاحظات التعديل مطلوبة';
    if (value.trim().length < 10) return 'يجب كتابة 10 أحرف على الأقل';
    return null;
  }

  static String? required(String? value, {String fieldName = 'الحقل'}) {
    if (value == null || value.trim().isEmpty) return '$fieldName مطلوب';
    return null;
  }
}

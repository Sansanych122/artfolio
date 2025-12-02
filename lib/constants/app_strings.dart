abstract class AppStrings {
  const AppStrings._();

  // Загальні
  static const String appTitle = 'ArtFolio';

  // Екран входу
  static const String loginToAccount = 'Вхід до акаунту';
  static const String emailLabel = 'Email';
  static const String passwordLabel = 'Пароль';
  static const String loginButton = 'Увійти';
  static const String noAccount = 'Немає акаунту?';
  static const String registerButton = 'Зареєструватися';

  // Екран реєстрації
  static const String createAccount = 'Створення акаунту';
  static const String nameLabel = "Ваше ім'я";
  static const String alreadyHaveAccount = 'Вже є акаунт?';

  // Валідація
  static const String fieldRequiredError = "Це поле є обов'язковим";
  static const String emailInvalidError = 'Введіть коректну адресу email';
  static const String passwordLengthError = 'Пароль має бути мін. 6 символів';

  // Помилки Firebase (для Завдання 4)
  static const String emailInUseError = 'Ця адреса email вже використовується.';
  static const String weakPasswordError = 'Пароль занадто слабкий.';
  static const String invalidCredentialError = 'Неправильний email або пароль.';
  static const String unknownError = 'Виникла невідома помилка.';
}
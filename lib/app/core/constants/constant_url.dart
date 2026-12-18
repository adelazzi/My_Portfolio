

class UrlsConstants {
  static const String github = "https://github.com/adelazzi";
  static const String linkedin =
      "https://www.linkedin.com/in/adel-azzi-99649933b/";
  /// The CV is served by the site itself (web/Adel_Azzi_CV.pdf), resolved
  /// against the page address so it works locally and on GitHub Pages.
  /// To update it, rebuild cv/adel_azzi_cv.tex: latexmk copies the PDF here.
  static String get cvUrl => Uri.base.resolve('Adel_Azzi_CV.pdf').toString();
  static const String email = "azziadel3939@gmail.com";
  static const String phone = "+7 996 0795448";
  static const String telegram = "https://t.me/adel_azzi";
  static const String whatsapp = "https://wa.me/79960795448";
}

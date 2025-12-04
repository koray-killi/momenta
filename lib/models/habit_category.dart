enum HabitCategory {
  health('Sağlık', '🏥'),
  fitness('Spor & Fitness', '💪'),
  nutrition('Beslenme', '🥗'),
  mindfulness('Meditasyon & Farkındalık', '🧘'),
  productivity('Üretkenlik', '📊'),
  learning('Eğitim & Öğrenme', '📚'),
  creativity('Yaratıcılık', '🎨'),
  social('Sosyal', '👥'),
  finance('Finans', '💰'),
  career('Kariyer', '💼'),
  relationships('İlişkiler', '❤️'),
  selfCare('Öz Bakım', '✨'),
  sleep('Uyku', '😴'),
  hydration('Su İçme', '💧'),
  reading('Okuma', '📖'),
  writing('Yazma', '✍️'),
  music('Müzik', '🎵'),
  language('Dil Öğrenme', '🗣️'),
  coding('Kodlama', '💻'),
  household('Ev İşleri', '🏠'),
  environment('Çevre', '🌱'),
  spirituality('Maneviyat', '🙏'),
  hobby('Hobi', '🎯'),
  travel('Seyahat', '✈️'),
  pets('Evcil Hayvanlar', '🐾'),
  custom('Özel', '⭐');

  final String displayName;
  final String emoji;

  const HabitCategory(this.displayName, this.emoji);

  String get displayWithEmoji => '$emoji $displayName';
}

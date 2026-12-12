// Brecha del endpoint /breaches de Have I Been Pwned.
class Breach {
  final String name;
  final String title;
  final String domain;
  final DateTime? breachDate;
  final DateTime? addedDate;
  final int pwnCount;
  final String description;
  final String logoPath;
  final List<String> dataClasses;
  final bool isVerified;

  const Breach({
    required this.name,
    required this.title,
    required this.domain,
    required this.breachDate,
    required this.addedDate,
    required this.pwnCount,
    required this.description,
    required this.logoPath,
    required this.dataClasses,
    required this.isVerified,
  });

  // La API omite o deja vacíos algunos campos; cada uno tiene un valor por defecto.
  factory Breach.fromJson(Map<String, dynamic> json) {
    return Breach(
      name: json['Name'] as String? ?? '',
      title: json['Title'] as String? ?? json['Name'] as String? ?? 'Sin nombre',
      domain: json['Domain'] as String? ?? '',
      breachDate: DateTime.tryParse(json['BreachDate'] as String? ?? ''),
      addedDate: DateTime.tryParse(json['AddedDate'] as String? ?? ''),
      pwnCount: (json['PwnCount'] as num?)?.toInt() ?? 0,
      description: json['Description'] as String? ?? '',
      logoPath: json['LogoPath'] as String? ?? '',
      dataClasses: (json['DataClasses'] as List<dynamic>? ?? [])
          .whereType<String>()
          .toList(),
      isVerified: json['IsVerified'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'Name': name,
      'Title': title,
      'Domain': domain,
      'BreachDate': breachDate?.toIso8601String().substring(0, 10),
      'AddedDate': addedDate?.toUtc().toIso8601String(),
      'PwnCount': pwnCount,
      'Description': description,
      'LogoPath': logoPath,
      'DataClasses': dataClasses,
      'IsVerified': isVerified,
    };
  }

  // La descripción llega con HTML.
  String get plainDescription {
    return description
        .replaceAll(RegExp(r'<[^>]*>'), '')
        .replaceAll('&quot;', '"')
        .replaceAll('&amp;', '&')
        .replaceAll('&#39;', "'")
        .replaceAll('&lt;', '<')
        .replaceAll('&gt;', '>')
        .trim();
  }

  bool get exposesPasswords =>
      dataClasses.any((c) => c.toLowerCase().contains('password'));
}

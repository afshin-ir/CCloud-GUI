class TvChannel {
  final String nanoid;
  final String name;
  final List<String> iptvUrls;
  final List<String> youtubeUrls;
  final String language;
  final String country;
  final bool isGeoBlocked;
  final String? logoUrl;

  TvChannel({
    required this.nanoid,
    required this.name,
    required this.iptvUrls,
    required this.youtubeUrls,
    required this.language,
    required this.country,
    required this.isGeoBlocked,
    this.logoUrl,
  });

  factory TvChannel.fromJson(Map<String, dynamic> json) {
    // Current Famelack data groups stream URLs under "sources" and stores
    // languages as a list. Keep support for the older TVGarden field names.
    final sources = json['sources'] is Map
        ? Map<String, dynamic>.from(json['sources'] as Map)
        : <String, dynamic>{};

    final streams = sources['streams'] ?? json['iptv_urls'] ?? const [];
    final youtube = sources['youtube'] ?? json['youtube_urls'] ?? const [];
    final languages = json['languages'];

    return TvChannel(
      nanoid: (json['nanoid'] ?? json['id'] ?? '').toString(),
      name: (json['name'] ?? 'Unknown channel').toString(),
      iptvUrls: _stringList(streams),
      youtubeUrls: _stringList(youtube),
      language: languages is List
          ? languages.map((value) => value.toString()).join(', ')
          : (json['language'] ?? '').toString(),
      country: (json['country'] ?? '').toString(),
      isGeoBlocked: json['isGeoBlocked'] == true,
      logoUrl: json['logoUrl']?.toString(),
    );
  }

  static List<String> _stringList(dynamic value) {
    if (value is! List) return const [];
    return value
        .whereType<String>()
        .where((url) => url.trim().isNotEmpty)
        .toList();
  }

  Map<String, dynamic> toJson() {
    return {
      'nanoid': nanoid,
      'name': name,
      'iptv_urls': iptvUrls,
      'youtube_urls': youtubeUrls,
      'language': language,
      'country': country,
      'isGeoBlocked': isGeoBlocked,
      'logoUrl': logoUrl,
    };
  }

  TvChannel copyWith({String? logoUrl}) => TvChannel(
    nanoid: nanoid,
    name: name,
    iptvUrls: iptvUrls,
    youtubeUrls: youtubeUrls,
    language: language,
    country: country,
    isGeoBlocked: isGeoBlocked,
    logoUrl: logoUrl ?? this.logoUrl,
  );

  bool get hasIptv => iptvUrls.isNotEmpty;
  bool get hasYoutube => youtubeUrls.isNotEmpty;
  bool get hasBoth => hasIptv && hasYoutube;
}

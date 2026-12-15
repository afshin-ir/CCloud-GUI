import 'package:flutter/material.dart';
import 'dart:io';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../providers/tv_provider.dart';
import '../models/tv_channel.dart';

const Map<String, String> _countryNamesFa = {
  'AD': 'آندورا',
  'AE': 'امارات متحدهٔ عربی',
  'AF': 'افغانستان',
  'AG': 'آنتیگوا و باربودا',
  'AI': 'آنگویلا',
  'AL': 'آلبانی',
  'AM': 'ارمنستان',
  'AO': 'آنگولا',
  'AQ': 'جنوبگان',
  'AR': 'آرژانتین',
  'AS': 'ساموآی آمریکا',
  'AT': 'اتریش',
  'AU': 'استرالیا',
  'AW': 'آروبا',
  'AX': 'جزایر آلاند',
  'AZ': 'جمهوری آذربایجان',
  'BA': 'بوسنی و هرزگوین',
  'BB': 'باربادوس',
  'BD': 'بنگلادش',
  'BE': 'بلژیک',
  'BF': 'بورکینافاسو',
  'BG': 'بلغارستان',
  'BH': 'بحرین',
  'BI': 'بوروندی',
  'BJ': 'بنین',
  'BL': 'سن بارتلمی',
  'BM': 'برمودا',
  'BN': 'برونئی',
  'BO': 'بولیوی',
  'BQ': 'بونیر',
  'BR': 'برزیل',
  'BS': 'باهاما',
  'BT': 'بوتان',
  'BV': 'جزیرهٔ بووه',
  'BW': 'بوتسوانا',
  'BY': 'بلاروس',
  'BZ': 'بلیز',
  'CA': 'کانادا',
  'CC': 'جزایر کوکوس',
  'CD': 'جمهوری دموکراتیک کنگو',
  'CF': 'جمهوری آفریقای مرکزی',
  'CG': 'کنگو',
  'CH': 'سوئیس',
  'CI': 'ساحل عاج',
  'CK': 'جزایر کوک',
  'CL': 'شیلی',
  'CM': 'کامرون',
  'CN': 'چین',
  'CO': 'کلمبیا',
  'CR': 'کاستاریکا',
  'CU': 'کوبا',
  'CV': 'کابو ورده',
  'CW': 'کوراسائو',
  'CY': 'قبرس',
  'CZ': 'جمهوری چک',
  'DE': 'آلمان',
  'DJ': 'جیبوتی',
  'DK': 'دانمارک',
  'DM': 'دومینیکا',
  'DO': 'جمهوری دومینیکن',
  'DZ': 'الجزایر',
  'EC': 'اکوادور',
  'EE': 'استونی',
  'EG': 'مصر',
  'EH': 'صحرای غربی',
  'ER': 'اریتره',
  'ES': 'اسپانیا',
  'ET': 'اتیوپی',
  'FI': 'فنلاند',
  'FJ': 'فیجی',
  'FK': 'جزایر فالکلند',
  'FM': 'میکرونزی',
  'FO': 'جزایر فارو',
  'FR': 'فرانسه',
  'GA': 'گابن',
  'GD': 'گرنادا',
  'GE': 'گرجستان',
  'GF': 'گویان فرانسه',
  'GG': 'گرنزی',
  'GH': 'غنا',
  'GI': 'جبل‌الطارق',
  'GL': 'گرینلند',
  'GM': 'گامبیا',
  'GN': 'گینه',
  'GP': 'گوادلوپ',
  'GQ': 'گینهٔ استوایی',
  'GR': 'یونان',
  'GS': 'جورجیای جنوبی و جزایر ساندویچ جنوبی',
  'GT': 'گواتمالا',
  'GU': 'گوام',
  'GW': 'گینهٔ بیسائو',
  'GY': 'گویان',
  'HK': 'هنگ‌کنگ',
  'HN': 'هندوراس',
  'HR': 'کرواسی',
  'HT': 'هائیتی',
  'HU': 'مجارستان',
  'ID': 'اندونزی',
  'IE': 'ایرلند',
  'IL': 'اسرائیل',
  'IM': 'جزیرهٔ من',
  'IN': 'هند',
  'IO': 'قلمرو بریتانیا در اقیانوس هند',
  'IQ': 'عراق',
  'IR': 'ایران',
  'IS': 'ایسلند',
  'IT': 'ایتالیا',
  'JM': 'جامائیکا',
  'JO': 'اردن',
  'JP': 'ژاپن',
  'KE': 'کنیا',
  'KG': 'قرقیزستان',
  'KH': 'کامبوج',
  'KI': 'کیریباتی',
  'KM': 'کومور',
  'KN': 'سنت کیتس و نویس',
  'KP': 'کرهٔ شمالی',
  'KR': 'کرهٔ جنوبی',
  'KW': 'کویت',
  'KY': 'جزایر کیمن',
  'KZ': 'قزاقستان',
  'LA': 'لائوس',
  'LB': 'لبنان',
  'LC': 'سنت لوسیا',
  'LI': 'لیختن‌اشتاین',
  'LK': 'سری‌لانکا',
  'LR': 'لیبریا',
  'LS': 'لسوتو',
  'LT': 'لیتوانی',
  'LU': 'لوکزامبورگ',
  'LV': 'لتونی',
  'LY': 'لیبی',
  'MA': 'مراکش',
  'MC': 'موناکو',
  'MD': 'مولداوی',
  'ME': 'مونته‌نگرو',
  'MG': 'ماداگاسکار',
  'MH': 'جزایر مارشال',
  'MK': 'مقدونیهٔ شمالی',
  'ML': 'مالی',
  'MM': 'میانمار',
  'MN': 'مغولستان',
  'MO': 'ماکائو',
  'MP': 'جزایر ماریانای شمالی',
  'MQ': 'مارتینیک',
  'MR': 'موریتانی',
  'MS': 'مونتسرات',
  'MT': 'مالت',
  'MU': 'موریس',
  'MV': 'مالدیو',
  'MW': 'مالاوی',
  'MX': 'مکزیک',
  'MY': 'مالزی',
  'MZ': 'موزامبیک',
  'NA': 'نامیبیا',
  'NC': 'کالدونیای جدید',
  'NE': 'نیجر',
  'NF': 'جزیرهٔ نورفک',
  'NG': 'نیجریه',
  'NI': 'نیکاراگوئه',
  'NL': 'هلند',
  'NO': 'نروژ',
  'NP': 'نپال',
  'NR': 'نائورو',
  'NU': 'نیوئه',
  'NZ': 'نیوزیلند',
  'OM': 'عمان',
  'PA': 'پاناما',
  'PE': 'پرو',
  'PF': 'پلی‌نزی فرانسه',
  'PG': 'پاپوآ گینهٔ نو',
  'PH': 'فیلیپین',
  'PK': 'پاکستان',
  'PL': 'لهستان',
  'PM': 'سن پیر و میکلن',
  'PN': 'جزایر پیت‌کرن',
  'PR': 'پورتوریکو',
  'PS': 'فلسطین',
  'PT': 'پرتغال',
  'PW': 'پالائو',
  'PY': 'پاراگوئه',
  'QA': 'قطر',
  'RE': 'رئونیون',
  'RO': 'رومانی',
  'RS': 'صربستان',
  'RU': 'روسیه',
  'RW': 'رواندا',
  'SA': 'عربستان سعودی',
  'SB': 'جزایر سلیمان',
  'SC': 'سیشل',
  'SD': 'سودان',
  'SE': 'سوئد',
  'SG': 'سنگاپور',
  'SH': 'سنت هلنا',
  'SI': 'اسلوونی',
  'SK': 'اسلواکی',
  'SL': 'سیرالئون',
  'SM': 'سن مارینو',
  'SN': 'سنگال',
  'SO': 'سومالی',
  'SR': 'سورینام',
  'SS': 'سودان جنوبی',
  'ST': 'سائوتومه و پرنسیپ',
  'SV': 'السالوادور',
  'SX': 'سینت مارتن',
  'SY': 'سوریه',
  'SZ': 'اسواتینی',
  'TC': 'جزایر تورکس و کایکوس',
  'TD': 'چاد',
  'TF': 'سرزمین‌های جنوبی فرانسه',
  'TG': 'توگو',
  'TH': 'تایلند',
  'TJ': 'تاجیکستان',
  'TK': 'توکلائو',
  'TL': 'تیمور شرقی',
  'TM': 'ترکمنستان',
  'TN': 'تونس',
  'TO': 'تونگا',
  'TR': 'ترکیه',
  'TT': 'ترینیداد و توباگو',
  'TV': 'تووالو',
  'TW': 'تایوان',
  'TZ': 'تانزانیا',
  'UA': 'اوکراین',
  'UG': 'اوگاندا',
  'UK': 'بریتانیا',
  'US': 'ایالات متحدهٔ آمریکا',
  'UY': 'اروگوئه',
  'UZ': 'ازبکستان',
  'VA': 'واتیکان',
  'VC': 'سنت وینسنت و گرنادین‌ها',
  'VE': 'ونزوئلا',
  'VG': 'جزایر ویرجین بریتانیا',
  'VI': 'جزایر ویرجین آمریکا',
  'VN': 'ویتنام',
  'VU': 'وانواتو',
  'WF': 'والیس و فوتونا',
  'WS': 'ساموآ',
  'XC': 'قبرس شمالی',
  'XK': 'کوزوو',
  'XS': 'سومالی‌لند',
  'YE': 'یمن',
  'YT': 'مایوت',
  'ZA': 'آفریقای جنوبی',
  'ZM': 'زامبیا',
  'ZW': 'زیمبابوه',
};

String _countryNameFa(String code, String fallback) =>
    _countryNamesFa[code.toUpperCase()] ?? fallback;

class LiveTvScreen extends StatefulWidget {
  const LiveTvScreen({super.key});

  @override
  State<LiveTvScreen> createState() => _LiveTvScreenState();
}

class _LiveTvScreenState extends State<LiveTvScreen> {
  String? _selectedCountryCode;
  String? _selectedCountryName;
  String _countrySearchQuery = '';
  String _channelSearchQuery = '';
  late final TextEditingController _countrySearchController;
  late final TextEditingController _channelSearchController;

  @override
  void initState() {
    super.initState();
    _countrySearchController = TextEditingController();
    _channelSearchController = TextEditingController();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<TvProvider>(context, listen: false).loadCountriesMetadata();
    });
  }

  @override
  void dispose() {
    _countrySearchController.dispose();
    _channelSearchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _selectedCountryCode == null
          ? _buildCountriesList()
          : _buildChannelsList(),
    );
  }

  Widget _buildCountriesList() {
    return Padding(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'پخش زنده',
            style: TextStyle(fontFamily: 'Vazirmatn',
              fontSize: 28,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'کشور مورد نظر خود را انتخاب کنید',
            style: TextStyle(fontFamily: 'Vazirmatn',
              fontSize: 16,
              color: Theme.of(context).textTheme.bodyMedium?.color,
            ),
          ),
          const SizedBox(height: 24),
          // Search bar for countries
          TextField(
            controller: _countrySearchController,
            onChanged: (value) {
              setState(() {
                _countrySearchQuery = value;
              });
            },
            decoration: InputDecoration(
              hintText: 'جست‌وجوی کشورها...',
              hintStyle: TextStyle(fontFamily: 'Vazirmatn',
                color: Theme.of(context).textTheme.bodyMedium?.color,
              ),
              prefixIcon: Icon(
                Icons.search,
                color: Theme.of(context).iconTheme.color,
              ),
              suffixIcon: _countrySearchQuery.isNotEmpty
                  ? IconButton(
                      icon: Icon(
                        Icons.clear,
                        color: Theme.of(context).iconTheme.color,
                      ),
                      onPressed: () {
                        setState(() {
                          _countrySearchQuery = '';
                          _countrySearchController.clear();
                        });
                      },
                    )
                  : null,
              filled: true,
              fillColor: Theme.of(context).colorScheme.surfaceVariant,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(24),
                borderSide: BorderSide.none,
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 20,
                vertical: 16,
              ),
            ),
          ),
          const SizedBox(height: 24),
          Expanded(
            child: Consumer<TvProvider>(
              builder: (context, tvProvider, child) {
                if (tvProvider.isLoadingCountries) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (tvProvider.countriesErrorMessage != null) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'دریافت فهرست کشورها با مشکل روبه‌رو شد.',
                          style: TextStyle(fontFamily: 'Vazirmatn',
                            fontSize: 16,
                            color: Theme.of(context).colorScheme.error,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'لطفاً دوباره تلاش کنید',
                          style: TextStyle(fontFamily: 'Vazirmatn',
                            fontSize: 14,
                            color: Theme.of(
                              context,
                            ).textTheme.bodyMedium?.color,
                          ),
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: tvProvider.loadCountriesMetadata,
                          child: Text(
                            'تلاش مجدد',
                            style: TextStyle(fontFamily: 'Vazirmatn',),
                          ),
                        ),
                      ],
                    ),
                  );
                }

                // Filter countries based on search query
                final filteredCountries = <MapEntry<String, dynamic>>[];
                tvProvider.countriesMetadata.forEach((code, data) {
                  final countryData = data as Map<String, dynamic>;
                  final countryName = countryData['country'] as String;
                  final localizedName = _countryNameFa(code, countryName);

                  if (_countrySearchQuery.isEmpty ||
                      localizedName.contains(_countrySearchQuery) ||
                      countryName.toLowerCase().contains(
                        _countrySearchQuery.toLowerCase(),
                      ) ||
                      code.toLowerCase().contains(
                        _countrySearchQuery.toLowerCase(),
                      )) {
                    // Only include countries that have channels
                    if (countryData['hasChannels'] == true) {
                      filteredCountries.add(MapEntry(code, countryData));
                    }
                  }
                });

                if (filteredCountries.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.flag_outlined,
                          size: 48,
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          _countrySearchQuery.isEmpty
                              ? 'کشوری یافت نشد'
                              : 'کشوری با این نام یافت نشد',
                          style: TextStyle(fontFamily: 'Vazirmatn',
                            fontSize: 18,
                            color: Theme.of(context).colorScheme.onSurface,
                          ),
                        ),
                      ],
                    ),
                  );
                }

                return _buildCountriesGrid(filteredCountries);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCountriesGrid(List<MapEntry<String, dynamic>> countries) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final cardWidth = 150.0;
        final spacing = 20.0;
        final crossAxisCount =
            ((constraints.maxWidth + spacing) / (cardWidth + spacing))
                .floor()
                .toInt();

        final count = crossAxisCount.clamp(1, 6);

        return GridView.builder(
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: count,
            childAspectRatio: 1.2,
            crossAxisSpacing: 20,
            mainAxisSpacing: 20,
          ),
          itemCount: countries.length,
          itemBuilder: (context, index) {
            final country = countries[index];
            final code = country.key;
            final data = country.value as Map<String, dynamic>;
            final name = _countryNameFa(code, data['country'] as String);

            return _CountryCard(
              countryCode: code,
              countryName: name,
              onTap: () {
                setState(() {
                  _selectedCountryCode = code;
                  _selectedCountryName = name;
                  // Clear country search query when selecting a country
                  _countrySearchQuery = '';
                  _countrySearchController.clear();
                  // Clear channel search query when selecting a country
                  _channelSearchQuery = '';
                  _channelSearchController.clear();
                });
                // Load channels for the selected country
                Provider.of<TvProvider>(
                  context,
                  listen: false,
                ).loadChannelsByCountry(code);
              },
            );
          },
        );
      },
    );
  }

  Widget _buildChannelsList() {
    return Padding(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              IconButton(
                icon: Icon(
                  Icons.arrow_back,
                  color: Theme.of(context).iconTheme.color,
                ),
                onPressed: () {
                  setState(() {
                    _selectedCountryCode = null;
                    _selectedCountryName = null;
                    // Clear search queries when going back to countries list
                    _countrySearchQuery = '';
                    _channelSearchQuery = '';
                    _countrySearchController.clear();
                    _channelSearchController.clear();
                  });
                },
              ),
              const SizedBox(width: 12),
              Text(
                _selectedCountryName ?? '',
                style: TextStyle(fontFamily: 'Vazirmatn',
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              // Refresh button
              IconButton(
                icon: const Icon(Icons.refresh),
                onPressed: () {
                  if (_selectedCountryCode != null) {
                    Provider.of<TvProvider>(
                      context,
                      listen: false,
                    ).loadChannelsByCountry(_selectedCountryCode!);
                  }
                },
              ),
            ],
          ),
          const SizedBox(height: 24),
          // Search bar for channels
          TextField(
            controller: _channelSearchController,
            onChanged: (value) {
              setState(() {
                _channelSearchQuery = value;
              });
            },
            decoration: InputDecoration(
              hintText: 'جست‌وجوی کانال‌ها...',
              hintStyle: TextStyle(fontFamily: 'Vazirmatn',
                color: Theme.of(context).textTheme.bodyMedium?.color,
              ),
              prefixIcon: Icon(
                Icons.search,
                color: Theme.of(context).iconTheme.color,
              ),
              suffixIcon: _channelSearchQuery.isNotEmpty
                  ? IconButton(
                      icon: Icon(
                        Icons.clear,
                        color: Theme.of(context).iconTheme.color,
                      ),
                      onPressed: () {
                        setState(() {
                          _channelSearchQuery = '';
                          _channelSearchController.clear();
                        });
                      },
                    )
                  : null,
              filled: true,
              fillColor: Theme.of(context).colorScheme.surfaceVariant,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(24),
                borderSide: BorderSide.none,
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 20,
                vertical: 16,
              ),
            ),
          ),
          const SizedBox(height: 24),
          Expanded(
            child: Consumer<TvProvider>(
              builder: (context, tvProvider, child) {
                if (tvProvider.isLoadingChannels &&
                    tvProvider.channels.isEmpty) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (tvProvider.channelsErrorMessage != null &&
                    tvProvider.channels.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'دریافت فهرست شبکه‌ها با مشکل روبه‌رو شد.',
                          style: TextStyle(fontFamily: 'Vazirmatn',
                            fontSize: 16,
                            color: Theme.of(context).colorScheme.error,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'لطفاً دوباره تلاش کنید',
                          style: TextStyle(fontFamily: 'Vazirmatn',
                            fontSize: 14,
                            color: Theme.of(
                              context,
                            ).textTheme.bodyMedium?.color,
                          ),
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: () => tvProvider.loadChannelsByCountry(
                            _selectedCountryCode!,
                          ),
                          child: Text(
                            'تلاش مجدد',
                            style: TextStyle(fontFamily: 'Vazirmatn',),
                          ),
                        ),
                      ],
                    ),
                  );
                }

                if (tvProvider.channels.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.live_tv_outlined,
                          size: 48,
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'کانالی برای این کشور یافت نشد',
                          style: TextStyle(fontFamily: 'Vazirmatn',
                            fontSize: 18,
                            color: Theme.of(context).colorScheme.onSurface,
                          ),
                        ),
                      ],
                    ),
                  );
                }

                return _buildChannelsGrid(tvProvider.channels);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChannelsGrid(List<TvChannel> channels) {
    // Filter channels based on search query
    final filteredChannels = _channelSearchQuery.isEmpty
        ? channels
        : channels.where((channel) {
            return channel.name.contains(_channelSearchQuery) ||
                channel.name.toLowerCase().contains(
                  _channelSearchQuery.toLowerCase(),
                );
          }).toList();

    return LayoutBuilder(
      builder: (context, constraints) {
        final cardWidth = 200.0;
        final spacing = 20.0;
        final crossAxisCount =
            ((constraints.maxWidth + spacing) / (cardWidth + spacing))
                .floor()
                .toInt();

        final count = crossAxisCount.clamp(1, 5);

        return GridView.builder(
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: count,
            childAspectRatio: 0.68,
            crossAxisSpacing: 20,
            mainAxisSpacing: 20,
          ),
          itemCount: filteredChannels.length,
          itemBuilder: (context, index) {
            final channel = filteredChannels[index];
            return _ChannelCard(channel: channel);
          },
        );
      },
    );
  }
}

class _CountryCard extends StatelessWidget {
  final String countryCode;
  final String countryName;
  final VoidCallback onTap;

  const _CountryCard({
    required this.countryCode,
    required this.countryName,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 60,
              height: 40,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(4),
                // Try to load flag from assets
                image: _getFlagImage(countryCode),
                color: _getFlagImage(countryCode) == null
                    ? Theme.of(context).colorScheme.primaryContainer
                    : null,
              ),
              child: _getFlagImage(countryCode) == null
                  ? Center(
                      child: Text(
                        countryCode,
                        style: TextStyle(fontFamily: 'Vazirmatn',
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: Theme.of(
                            context,
                          ).colorScheme.onPrimaryContainer,
                        ),
                      ),
                    )
                  : null,
            ),
            const SizedBox(height: 12),
            Text(
              countryName,
              style: TextStyle(fontFamily: 'Vazirmatn',
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  DecorationImage? _getFlagImage(String countryCode) {
    try {
      // Handle special case for United Kingdom (GB)
      String flagCode = countryCode.toUpperCase();
      if (flagCode == 'UK') flagCode = 'GB';

      return DecorationImage(
        image: AssetImage('assets/CountryFlags/${flagCode.toLowerCase()}.png'),
        fit: BoxFit.cover,
      );
    } catch (e) {
      // Return null if flag image is not found
      return null;
    }
  }
}

class _ChannelCard extends StatelessWidget {
  final TvChannel channel;

  const _ChannelCard({required this.channel});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: Theme.of(context).colorScheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Show the broadcaster's logo when one is available.
          Container(
            height: 126,
            width: double.infinity,
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(16),
              ),
              color: Theme.of(context).colorScheme.surfaceContainerHighest,
            ),
            child: channel.logoUrl == null
                ? _buildFallbackLogo(context)
                : Image.network(
                    channel.logoUrl!,
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) =>
                        _buildFallbackLogo(context),
                  ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  channel.name,
                  style: TextStyle(fontFamily: 'Vazirmatn',
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 8),
                // Show channel type indicators
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: [
                    if (channel.hasIptv)
                      Chip(
                        label: Text(
                          'تلویزیون اینترنتی',
                          style: TextStyle(fontFamily: 'Vazirmatn',fontSize: 12),
                        ),
                        backgroundColor: Theme.of(
                          context,
                        ).colorScheme.secondaryContainer,
                      ),
                    if (channel.hasYoutube)
                      Chip(
                        label: Text(
                          'یوتیوب',
                          style: TextStyle(fontFamily: 'Vazirmatn',fontSize: 12),
                        ),
                        backgroundColor: Theme.of(
                          context,
                        ).colorScheme.secondaryContainer,
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                // Play button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      _playChannel(context, channel);
                    },
                    icon: const Icon(Icons.play_arrow),
                    label: Text('پخش', style: TextStyle(fontFamily: 'Vazirmatn',)),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFallbackLogo(BuildContext context) {
    return Center(
      child: Icon(
        channel.hasYoutube ? Icons.play_circle_fill : Icons.live_tv,
        size: 48,
        color: Theme.of(context).colorScheme.primary,
      ),
    );
  }

  Future<void> _playChannel(BuildContext context, TvChannel channel) async {
    // IPTV is the preferred source: open it directly in VLC without an
    // intermediate choice sheet or an in-app player.
    if (channel.hasIptv) {
      try {
        await Process.start(
          'vlc',
          ['--started-from-file', channel.iptvUrls.first],
          mode: ProcessStartMode.detached,
        );
      } on ProcessException catch (error) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'اجرای VLC ناموفق بود: ${error.message}',
                style: TextStyle(fontFamily: 'Vazirmatn',),
              ),
            ),
          );
        }
      }
      return;
    }

    // If a channel has no IPTV stream but does have a YouTube source,
    // open YouTube externally as the only available playback option.
    if (channel.hasYoutube) {
      await _launchUrlExternally(context, channel.youtubeUrls.first);
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'برای این شبکه نشانی پخشی در دسترس نیست.',
          style: TextStyle(fontFamily: 'Vazirmatn',),
        ),
      ),
    );
  }

  Future<void> _launchUrlExternally(BuildContext context, String url) async {
    String convertedUrl = url;
    if (url.contains('youtube-nocookie.com/embed/') ||
        url.contains('youtube.com/embed/')) {
      final uri = Uri.parse(url);
      final videoId = uri.pathSegments.last;
      convertedUrl = 'https://www.youtube.com/watch?v=$videoId';
    }

    final uri = Uri.parse(convertedUrl);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('نمی‌توان پیوند را باز کرد.', style: TextStyle(fontFamily: 'Vazirmatn',)),
        ),
      );
    }
  }

}

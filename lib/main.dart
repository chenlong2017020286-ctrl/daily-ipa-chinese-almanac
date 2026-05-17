import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  runApp(ChineseAlmanacApp(prefs: prefs));
}

// ---------------------------------------------------------------------------
// Data Model
// ---------------------------------------------------------------------------

class AlmanacDay {
  final DateTime solarDate;
  final int lunarDay;
  final int lunarMonth;
  final String stemBranch;
  final List<String> auspicious;
  final List<String> inauspicious;

  const AlmanacDay({
    required this.solarDate,
    required this.lunarDay,
    required this.lunarMonth,
    required this.stemBranch,
    required this.auspicious,
    required this.inauspicious,
  });

  static const _lunarMonthNames = [
    '',
    '正月',
    '二月',
    '三月',
    '四月',
    '五月',
    '六月',
    '七月',
    '八月',
    '九月',
    '十月',
    '冬月',
    '腊月',
  ];

  static const _lunarDayNames = [
    '',
    '初一',
    '初二',
    '初三',
    '初四',
    '初五',
    '初六',
    '初七',
    '初八',
    '初九',
    '初十',
    '十一',
    '十二',
    '十三',
    '十四',
    '十五',
    '十六',
    '十七',
    '十八',
    '十九',
    '二十',
    '廿一',
    '廿二',
    '廿三',
    '廿四',
    '廿五',
    '廿六',
    '廿七',
    '廿八',
    '廿九',
    '三十',
  ];

  static const _weekdayNames = [
    '星期一',
    '星期二',
    '星期三',
    '星期四',
    '星期五',
    '星期六',
    '星期日',
  ];

  // 2026 is 丙午年 (Year of the Horse)
  String get lunarYearName => '丙午年';
  String get zodiac => '马';

  String get lunarMonthName => _lunarMonthNames[lunarMonth];
  String get lunarDayName => _lunarDayNames[lunarDay];
  String get lunarFullName => '$lunarMonthName$lunarDayName';

  String get weekday => _weekdayNames[solarDate.weekday - 1];

  String get constellation {
    final d = solarDate.day;
    final m = solarDate.month;
    if ((m == 4 && d >= 21) || (m == 5 && d <= 21)) return '金牛座';
    if ((m == 5 && d >= 22) || (m == 6 && d <= 21)) return '双子座';
    if ((m == 6 && d >= 22) || (m == 7 && d <= 22)) return '巨蟹座';
    if ((m == 7 && d >= 23) || (m == 8 && d <= 22)) return '狮子座';
    if ((m == 8 && d >= 23) || (m == 9 && d <= 22)) return '处女座';
    if ((m == 9 && d >= 23) || (m == 10 && d <= 23)) return '天秤座';
    if ((m == 10 && d >= 24) || (m == 11 && d <= 22)) return '天蝎座';
    if ((m == 11 && d >= 23) || (m == 12 && d <= 21)) return '射手座';
    if ((m == 12 && d >= 22) || (m == 1 && d <= 19)) return '摩羯座';
    if ((m == 1 && d >= 20) || (m == 2 && d <= 18)) return '水瓶座';
    if ((m == 2 && d >= 19) || (m == 3 && d <= 20)) return '双鱼座';
    return '白羊座';
  }

  String get solarTerm {
    final d = solarDate.day;
    final m = solarDate.month;
    // 2026 approximate solar terms
    if (m == 5 && d == 5) return '立夏';
    if (m == 5 && d == 21) return '小满';
    if (m == 6 && d == 6) return '芒种';
    if (m == 6 && d == 21) return '夏至';
    if (m == 7 && d == 7) return '小暑';
    if (m == 7 && d == 23) return '大暑';
    return '';
  }

  String get dateKey =>
      '${solarDate.year}-${solarDate.month.toString().padLeft(2, '0')}-${solarDate.day.toString().padLeft(2, '0')}';
}

// ---------------------------------------------------------------------------
// Hardcoded Almanac Data – May 2026
// ---------------------------------------------------------------------------

// Lunar mapping for May 2026 (approximate):
//   May  1–16 → lunar month 3 (三月), days 15–30
//   May 17–31 → lunar month 4 (四月), days  1–15
//
// Stem-Branch (60-cycle), starting from 甲子 on Feb 17 (Chinese New Year 2026).
//   Feb 17 = day 1  → May 1 = day 74 → 丁丑 (day 14 in cycle)
//   May 2 = 戊寅, May 3 = 己卯, ...

const _sixtyCycle = [
  '甲子',
  '乙丑',
  '丙寅',
  '丁卯',
  '戊辰',
  '己巳',
  '庚午',
  '辛未',
  '壬申',
  '癸酉',
  '甲戌',
  '乙亥',
  '丙子',
  '丁丑',
  '戊寅',
  '己卯',
  '庚辰',
  '辛巳',
  '壬午',
  '癸未',
  '甲申',
  '乙酉',
  '丙戌',
  '丁亥',
  '戊子',
  '己丑',
  '庚寅',
  '辛卯',
  '壬辰',
  '癸巳',
  '甲午',
  '乙未',
  '丙申',
  '丁酉',
  '戊戌',
  '己亥',
  '庚子',
  '辛丑',
  '壬寅',
  '癸卯',
  '甲辰',
  '乙巳',
  '丙午',
  '丁未',
  '戊申',
  '己酉',
  '庚戌',
  '辛亥',
  '壬子',
  '癸丑',
  '甲寅',
  '乙卯',
  '丙辰',
  '丁巳',
  '戊午',
  '己未',
  '庚申',
  '辛酉',
  '壬戌',
  '癸亥',
];

// Auspicious & inauspicious activities for each day of May 2026.
const _auspiciousData = <List<String>>[
  ['嫁娶', '出行', '交易', '祈福'],
  ['祭祀', '祈福', '开市', '纳采'],
  ['搬家', '入宅', '安床', '裁衣'],
  ['开业', '交易', '会友', '沐浴'],
  ['栽种', '修造', '扫舍', '酝酿'],
  ['嫁娶', '纳采', '订盟', '理发'],
  ['出行', '祈福', '交易', '入学'],
  ['祭祀', '搬家', '安床', '会友'],
  ['开业', '栽种', '交易', '裁衣'],
  ['嫁娶', '出行', '祈福', '纳采'],
  ['祭祀', '开市', '入宅', '修造'],
  ['移徙', '交易', '祈福', '扫舍'],
  ['嫁娶', '出行', '安床', '会友'],
  ['开业', '栽种', '祭祀', '沐浴'],
  ['祈福', '交易', '纳采', '入学'],
  ['搬家', '入宅', '安床', '酝酿'],
  ['嫁娶', '出行', '开业', '祈福'],
  ['祭祀', '交易', '会友', '裁衣'],
  ['祈福', '开市', '纳采', '修造'],
  ['嫁娶', '搬家', '出行', '理发'],
  ['栽种', '交易', '沐浴', '扫舍'],
  ['祈福', '入宅', '安床', '会友'],
  ['开业', '祭祀', '纳采', '订盟'],
  ['嫁娶', '出行', '交易', '祈福'],
  ['开市', '搬家', '栽种', '沐浴'],
  ['祭祀', '祈福', '纳采', '裁衣'],
  ['嫁娶', '出行', '安床', '修造'],
  ['交易', '开业', '会友', '理发'],
  ['祈福', '入宅', '栽种', '扫舍'],
  ['嫁娶', '祭祀', '纳采', '订盟'],
  ['出行', '交易', '开市', '祈福'],
];

const _inauspiciousData = <List<String>>[
  ['安葬', '动土', '伐木'],
  ['破土', '词讼', '行丧'],
  ['作灶', '开渠', '针灸'],
  ['安葬', '出行', '架马'],
  ['掘井', '乘船', '砍伐'],
  ['作灶', '盖屋', '移徙'],
  ['破土', '安葬', '行丧'],
  ['伐木', '词讼', '置产'],
  ['针灸', '安门', '开渠'],
  ['破土', '安葬', '行丧'],
  ['作灶', '掘井', '架马'],
  ['移徙', '伐木', '安门'],
  ['安葬', '破土', '词讼'],
  ['行丧', '作灶', '针灸'],
  ['伐木', '开渠', '移徙'],
  ['安葬', '破土', '盖屋'],
  ['作灶', '掘井', '行丧'],
  ['伐木', '词讼', '出行'],
  ['安葬', '破土', '架马'],
  ['移徙', '开渠', '置产'],
  ['作灶', '针灸', '安门'],
  ['掘井', '安葬', '行丧'],
  ['伐木', '破土', '词讼'],
  ['移徙', '出行', '盖屋'],
  ['安葬', '作灶', '开渠'],
  ['行丧', '架马', '乘船'],
  ['破土', '伐木', '掘井'],
  ['移徙', '安门', '词讼'],
  ['作灶', '安葬', '置产'],
  ['行丧', '伐木', '开渠'],
  ['破土', '移徙', '掘井'],
];

List<AlmanacDay> _generateMay2026Data() {
  final days = <AlmanacDay>[];
  for (var d = 1; d <= 31; d++) {
    final lunarMonth = d <= 16 ? 3 : 4;
    final lunarDay = d <= 16 ? 14 + d : d - 16;
    final stemIdx = (13 + d) % 60; // May 1 = 丁丑 (index 13 in 0-based)
    days.add(AlmanacDay(
      solarDate: DateTime(2026, 5, d),
      lunarDay: lunarDay,
      lunarMonth: lunarMonth,
      stemBranch: _sixtyCycle[stemIdx],
      auspicious: _auspiciousData[d - 1],
      inauspicious: _inauspiciousData[d - 1],
    ));
  }
  return days;
}

final _may2026Data = _generateMay2026Data();

AlmanacDay? almanacForDate(DateTime date) {
  if (date.year == 2026 && date.month == 5 && date.day >= 1 && date.day <= 31) {
    return _may2026Data[date.day - 1];
  }
  return null;
}

// ---------------------------------------------------------------------------
// App
// ---------------------------------------------------------------------------

class ChineseAlmanacApp extends StatelessWidget {
  final SharedPreferences prefs;

  const ChineseAlmanacApp({super.key, required this.prefs});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '老黄历',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFC62828),
          brightness: Brightness.light,
        ),
        useMaterial3: true,
        fontFamily: 'serif',
      ),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFC62828),
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
        fontFamily: 'serif',
      ),
      home: AlmanacHomePage(prefs: prefs),
    );
  }
}

// ---------------------------------------------------------------------------
// Home Page
// ---------------------------------------------------------------------------

class AlmanacHomePage extends StatefulWidget {
  final SharedPreferences prefs;

  const AlmanacHomePage({super.key, required this.prefs});

  @override
  State<AlmanacHomePage> createState() => _AlmanacHomePageState();
}

class _AlmanacHomePageState extends State<AlmanacHomePage> {
  late DateTime _selectedDate;
  final Set<String> _favorites = {};

  @override
  void initState() {
    super.initState();
    _selectedDate = DateTime.now();
    _loadFavorites();
  }

  Future<void> _loadFavorites() async {
    final raw = widget.prefs.getStringList('favorites') ?? [];
    setState(() {
      _favorites.addAll(raw);
    });
  }

  Future<void> _toggleFavorite(AlmanacDay day) async {
    setState(() {
      if (_favorites.contains(day.dateKey)) {
        _favorites.remove(day.dateKey);
      } else {
        _favorites.add(day.dateKey);
      }
    });
    await widget.prefs.setStringList('favorites', _favorites.toList());
  }

  bool _isFavorite(AlmanacDay day) => _favorites.contains(day.dateKey);

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2026, 5, 1),
      lastDate: DateTime(2026, 5, 31),
      helpText: '选择日期',
      cancelText: '取消',
      confirmText: '确定',
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFFC62828),
          ),
        ),
        child: child!,
      ),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  void _goToToday() {
    setState(() {
      _selectedDate = DateTime.now();
    });
  }

  @override
  Widget build(BuildContext context) {
    final dayData = almanacForDate(_selectedDate);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('老黄历'),
        centerTitle: true,
        actions: [
          if (_selectedDate.day != DateTime.now().day ||
              _selectedDate.month != DateTime.now().month ||
              _selectedDate.year != DateTime.now().year)
            IconButton(
              icon: const Icon(Icons.today),
              tooltip: '回到今天',
              onPressed: _goToToday,
            ),
        ],
      ),
      body: dayData == null
          ? _buildOutOfRangeView(theme)
          : _buildAlmanacView(dayData, theme),
    );
  }

  Widget _buildOutOfRangeView(ThemeData theme) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.calendar_month_outlined,
              size: 64, color: theme.colorScheme.onSurfaceVariant),
          const SizedBox(height: 16),
          Text(
            '当前仅支持 2026年5月',
            style: theme.textTheme.titleMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 8),
          FilledButton.icon(
            onPressed: _goToToday,
            icon: const Icon(Icons.today),
            label: const Text('回到今天'),
          ),
        ],
      ),
    );
  }

  Widget _buildAlmanacView(AlmanacDay dayData, ThemeData theme) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _DateHeader(
          dayData: dayData,
          isFavorite: _isFavorite(dayData),
          onFavoriteToggle: () => _toggleFavorite(dayData),
          onPickDate: _pickDate,
        ),
        const SizedBox(height: 16),
        _LunarInfoCard(dayData: dayData),
        const SizedBox(height: 12),
        _ZodiacConstellationCard(dayData: dayData),
        if (dayData.solarTerm.isNotEmpty) ...[
          const SizedBox(height: 12),
          _SolarTermCard(term: dayData.solarTerm),
        ],
        const SizedBox(height: 12),
        _StemBranchCard(stemBranch: dayData.stemBranch),
        const SizedBox(height: 12),
        _ActivitiesCard(
          title: '宜',
          icon: Icons.check_circle_outline,
          color: Colors.green,
          items: dayData.auspicious,
        ),
        const SizedBox(height: 12),
        _ActivitiesCard(
          title: '忌',
          icon: Icons.cancel_outlined,
          color: Colors.red,
          items: dayData.inauspicious,
        ),
        const SizedBox(height: 24),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Widget: Date Header
// ---------------------------------------------------------------------------

class _DateHeader extends StatelessWidget {
  final AlmanacDay dayData;
  final bool isFavorite;
  final VoidCallback onFavoriteToggle;
  final VoidCallback onPickDate;

  const _DateHeader({
    required this.dayData,
    required this.isFavorite,
    required this.onFavoriteToggle,
    required this.onPickDate,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      elevation: 0,
      color: theme.colorScheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                GestureDetector(
                  onTap: onPickDate,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '${dayData.solarDate.year}年${dayData.solarDate.month}月${dayData.solarDate.day}日',
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: theme.colorScheme.onPrimaryContainer,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Icon(Icons.arrow_drop_down,
                          color: theme.colorScheme.onPrimaryContainer),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                IconButton(
                  icon: Icon(
                    isFavorite ? Icons.star : Icons.star_border,
                    color: isFavorite ? Colors.amber : theme.colorScheme.onPrimaryContainer,
                  ),
                  onPressed: onFavoriteToggle,
                  tooltip: isFavorite ? '取消收藏' : '收藏',
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              dayData.weekday,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onPrimaryContainer.withValues(alpha: 0.7),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Widget: Lunar Info Card
// ---------------------------------------------------------------------------

class _LunarInfoCard extends StatelessWidget {
  final AlmanacDay dayData;

  const _LunarInfoCard({required this.dayData});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Row(
              children: [
                Icon(Icons.nightlight_round,
                    color: theme.colorScheme.primary, size: 20),
                const SizedBox(width: 8),
                Text(
                  '农历',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              '${dayData.lunarYearName}  ${dayData.lunarFullName}',
              style: theme.textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: theme.colorScheme.primary,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Widget: Zodiac & Constellation Card
// ---------------------------------------------------------------------------

class _ZodiacConstellationCard extends StatelessWidget {
  final AlmanacDay dayData;

  const _ZodiacConstellationCard({required this.dayData});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            Expanded(
              child: Column(
                children: [
                  Text(
                    '生肖',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: theme.colorScheme.secondaryContainer,
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      dayData.zodiac,
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: theme.colorScheme.onSecondaryContainer,
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '马年',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              width: 1,
              height: 60,
              color: theme.colorScheme.outlineVariant,
            ),
            Expanded(
              child: Column(
                children: [
                  Text(
                    '星座',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Icon(
                    Icons.stars,
                    size: 40,
                    color: theme.colorScheme.tertiary,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    dayData.constellation,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: theme.colorScheme.onSurface,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Widget: Solar Term Card
// ---------------------------------------------------------------------------

class _SolarTermCard extends StatelessWidget {
  final String term;

  const _SolarTermCard({required this.term});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      color: theme.colorScheme.tertiaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.wb_sunny, color: theme.colorScheme.onTertiaryContainer),
            const SizedBox(width: 12),
            Text(
              '今日节气：$term',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: theme.colorScheme.onTertiaryContainer,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Widget: Stem-Branch Card
// ---------------------------------------------------------------------------

class _StemBranchCard extends StatelessWidget {
  final String stemBranch;

  const _StemBranchCard({required this.stemBranch});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.auto_awesome,
                size: 18, color: theme.colorScheme.onSurfaceVariant),
            const SizedBox(width: 8),
            Text(
              '干支：$stemBranch',
              style: theme.textTheme.bodyLarge?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Widget: Activities Card (宜 / 忌)
// ---------------------------------------------------------------------------

class _ActivitiesCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color color;
  final List<String> items;

  const _ActivitiesCard({
    required this.title,
    required this.icon,
    required this.color,
    required this.items,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: color, size: 22),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: items.map((item) {
                return Chip(
                  label: Text(item),
                  backgroundColor: color.withValues(alpha: 0.1),
                  side: BorderSide(color: color.withValues(alpha: 0.3)),
                  labelStyle: TextStyle(
                    color: color,
                    fontWeight: FontWeight.w500,
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  visualDensity: VisualDensity.compact,
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }
}

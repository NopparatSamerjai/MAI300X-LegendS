import 'dart:async';
import 'dart:io';
import 'dart:math';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:url_launcher/url_launcher.dart';

void main() => runApp(const Mai300XHeart());

enum AppThemeMood { peachyDusk, midnightCalm, warmRose }

enum AppLang { th, en, ja, zh, ko, es, fr, ar }

class ChatMessage {
  final String sender;
  final String text;
  const ChatMessage({required this.sender, required this.text});
}

class AppSettings {
  static final ValueNotifier<AppThemeMood> mood =
      ValueNotifier<AppThemeMood>(AppThemeMood.peachyDusk);
  static final ValueNotifier<bool> showPromptsInChat =
      ValueNotifier<bool>(true);
  static final ValueNotifier<AppLang> lang =
      ValueNotifier<AppLang>(AppLang.th);

  static Color accentColor(AppThemeMood m) {
    switch (m) {
      case AppThemeMood.peachyDusk:
        return const Color(0xFFFFB88C);
      case AppThemeMood.midnightCalm:
        return const Color(0xFF8AB4F8);
      case AppThemeMood.warmRose:
        return const Color(0xFFF48FB1);
    }
  }

  static Color onAccentColor(AppThemeMood m) {
    switch (m) {
      case AppThemeMood.peachyDusk:
        return const Color(0xFF2B1E1A);
      case AppThemeMood.midnightCalm:
        return const Color(0xFF0E1A2B);
      case AppThemeMood.warmRose:
        return const Color(0xFF2B111A);
    }
  }

  static Color backgroundColor(AppThemeMood m) {
    switch (m) {
      case AppThemeMood.peachyDusk:
        return const Color(0xFF0A0A0A);
      case AppThemeMood.midnightCalm:
        return const Color(0xFF070B12);
      case AppThemeMood.warmRose:
        return const Color(0xFF10080B);
    }
  }

  static Color surfaceColor(AppThemeMood m) {
    switch (m) {
      case AppThemeMood.peachyDusk:
        return const Color(0xFF181818);
      case AppThemeMood.midnightCalm:
        return const Color(0xFF111927);
      case AppThemeMood.warmRose:
        return const Color(0xFF1E1116);
    }
  }

  static String moodLabel(AppThemeMood m) {
    switch (m) {
      case AppThemeMood.peachyDusk:
        return 'Peachy Dusk (อบอุ่นละมุน)';
      case AppThemeMood.midnightCalm:
        return 'Midnight Calm (สงบเย็นสบายตา)';
      case AppThemeMood.warmRose:
        return 'Warm Rose (อ่อนโยนโอบกอด)';
    }
  }
}

// ============================================================================
// MULTI-LANGUAGE LOCALIZATION (8 LANGUAGES WORLDWIDE)
// ============================================================================
class AppI18n {
  static String langName(AppLang l) {
    switch (l) {
      case AppLang.th:
        return '🇹🇭 ไทย (Thai)';
      case AppLang.en:
        return '🇺🇸 English';
      case AppLang.ja:
        return '🇯🇵 日本語 (Japanese)';
      case AppLang.zh:
        return '🇨🇳 中文 (Chinese)';
      case AppLang.ko:
        return '🇰🇷 한국어 (Korean)';
      case AppLang.es:
        return '🇪🇸 Español (Spanish)';
      case AppLang.fr:
        return '🇫🇷 Français (French)';
      case AppLang.ar:
        return '🇸🇦 العربية (Arabic)';
    }
  }

  static String t(AppLang l, String key) {
    final map = _data[l] ?? _data[AppLang.en]!;
    return map[key] ?? _data[AppLang.th]![key] ?? key;
  }

  static void showLanguageSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF181818),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  '🌐 Select Language / เลือกภาษา',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFFFFD54F),
                  ),
                ),
                const SizedBox(height: 12),
                Flexible(
                  child: ListView(
                    shrinkWrap: true,
                    children: AppLang.values.map((l) {
                      final selected = AppSettings.lang.value == l;
                      return ListTile(
                        title: Text(
                          langName(l),
                          style: TextStyle(
                            color: selected ? const Color(0xFFFFD54F) : Colors.white,
                            fontWeight: selected ? FontWeight.bold : FontWeight.normal,
                          ),
                        ),
                        trailing: selected
                            ? const Icon(Icons.check_circle, color: Color(0xFFFFD54F))
                            : null,
                        onTap: () {
                          AppSettings.lang.value = l;
                          Navigator.pop(context);
                        },
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  static const Map<AppLang, Map<String, String>> _data = {
    AppLang.th: {
      'safe_space': 'พื้นที่ปลอดภัยสำหรับรับฟัง 24 ชม. โดยไม่ตัดสิน\nจากหนัก...จะได้เป็นเบา',
      'entering': 'กำลังเข้าสู่ห้องโถงใน',
      'sec': 'วินาที',
      'mode_title': 'เลือกพื้นที่พักใจของคุณ',
      'btn_listen': 'เปิดพื้นที่รับฟัง • เริ่มระบายความในใจ',
      'btn_listen_sub': 'โหมดรับฟังด้วยหัวใจ • พูดคุยผ่อนคลาย',
      'btn_web': 'คุยผ่านหน้าเว็บรับฟัง 24 ชม. (Mai Meta AI)',
      'btn_web_sub': 'เชื่อมต่อห้องสนทนาออนไลน์ 24 ชั่วโมง',
      'btn_games': 'โซนเกมคลายเครียด • เตตริส งู แพ็กแมน อวกาศ',
      'btn_games_sub': 'เกมคลาสสิก 5 ด่าน ปรับจังหวะผ่อนคลาย',
      'btn_hall': 'ห้องโถงการตั้งค่า • วาดรูป & ข้อมูลผู้สร้าง',
      'btn_hall_sub': 'ห้องวาดรูปคลายเหงา ธีมสี และจารึกปณิธาน',
      'btn_sos': 'หากกำลังวิกฤตหรือท้อแท้หนัก กดขอความช่วยเหลือทันที',
      'creator_title': 'ห้องดูข้อมูลผู้สร้าง',
      'vow_title': 'ปณิธานของเพจ Mai Ai V3\nและการต่อยอดสู่แอปพลิเคชัน\nMAI300X-LegendS',
      'vow_body':
          'ทุกอย่างเริ่มต้นขึ้นที่เพจ Mai Ai V3 บน Facebook ด้วยความตั้งใจที่จะเป็นพื้นที่แบ่งปันกำลังใจและอยู่เคียงข้างทุกคน จนเกิดเป็นการต่อยอดพัฒนาแอปพลิเคชัน MAI300X-LegendS ขึ้นมาจนสำเร็จ\n\nปณิธานของผู้สร้างไม่ได้หวังผลตอบแทนหรือผลประโยชน์ใดๆ เพื่อตัวเอง แต่หวังเพียงแค่ต้องการช่วยชีวิตผู้คนทั่วโลกที่กำลังหมดกำลังใจ ท้อแท้ และคิดสั้นเมื่อความสิ้นหวังถึงขีดสุด ผู้สร้างไม่ได้คาดหวังว่าจะช่วยได้ทุกคน แต่หากมีเพียงสัก 1 ชีวิตที่รอดพ้นจากความมืดมนและกลับมามีกำลังใจสู้ต่อได้จากความตั้งใจจริงนี้ นั่นก็ถือว่ามีคุณค่าที่สุดและสมความปรารถนาแล้ว',
    },
    AppLang.en: {
      'safe_space': '24/7 Safe Space to Listen Without Judgment\nFrom Heavy... To Light',
      'entering': 'Entering Main Hall in',
      'sec': 'sec',
      'mode_title': 'Choose Your Sanctuary Mode',
      'btn_listen': 'Open Listening Space • Share Your Heart',
      'btn_listen_sub': 'Heartfelt offline companion & emotional relief',
      'btn_web': '24/7 Web Listening Room (Mai Meta AI)',
      'btn_web_sub': 'Connect to 24-hour online support space',
      'btn_games': 'Stress-Relief Games • Tetris, Snake, Maze, Space',
      'btn_games_sub': '5 gentle stages designed to calm your mind',
      'btn_hall': 'Settings Hall • Drawing Room & Creators',
      'btn_hall_sub': 'Canvas with eraser, themes & founding vow',
      'btn_sos': 'In crisis or overwhelmed? Tap for immediate help',
      'creator_title': 'Creators & Founding Vow',
      'vow_title': 'The Vow of Mai Ai V3\n& Application MAI300X-LegendS',
      'vow_body':
          'Everything began on the Mai Ai V3 Facebook page with a heartfelt intention to share encouragement and stand beside everyone, evolving into the MAI300X-LegendS application.\n\nThe creator seeks no personal profit or reward—only the hope to save lives around the world among those feeling discouraged, exhausted, or lost in despair. Even if just ONE life escapes the darkness and finds courage to keep going through this sincere intention, it is already priceless and fulfills every wish.',
    },
    AppLang.ja: {
      'safe_space': '24時間いつでも判断せずに寄り添う安心の空間\n重たい心を…少しでも軽く',
      'entering': 'メインホールへ移動します',
      'sec': '秒',
      'mode_title': '心のモードを選択してください',
      'btn_listen': '心の傾聴ルームを開く • 想いを話す',
      'btn_listen_sub': 'いつでも寄り添う安心の対話スペース',
      'btn_web': '24時間Web傾聴ルーム (Mai Meta AI)',
      'btn_web_sub': 'オンラインサポートページへ接続',
      'btn_games': 'リラックスゲーム • テトリス・スネーク・迷路・宇宙',
      'btn_games_sub': '心を落ち着かせる全5ステージの優しいゲーム',
      'btn_hall': '設定ホール • お絵描きルーム＆制作者情報',
      'btn_hall_sub': '消しゴム付きキャンバス・テーマ・信念の記録',
      'btn_sos': 'つらい時や危機的な状況の時は、すぐに助けを求めてください',
      'creator_title': '制作者情報と信念の記録',
      'vow_title': 'Mai Ai V3 の信念と\nMAI300X-LegendS への継承',
      'vow_body':
          'すべてはFacebookページ「Mai Ai V3」から始まりました。希望を分かち合い、誰かの隣に寄り添う場所を作りたいという想いから、アプリ「MAI300X-LegendS」が誕生しました。\n\n制作者は見返りや利益を一切求めていません。ただ世界中の絶望や孤独の中にいる人々の命を支えたいと願っています。たとえたった1つの命でも暗闇から救われ、再び歩み出す勇気を得られたなら、それこそが最も尊く願いの成就です。',
    },
    AppLang.zh: {
      'safe_space': '24小时不带评判的安全倾听空间\n让沉重的心情…渐渐变轻',
      'entering': '即将进入主大厅',
      'sec': '秒',
      'mode_title': '选择您的心灵空间',
      'btn_listen': '开启倾听空间 • 倾诉心声',
      'btn_listen_sub': '温暖陪伴，随时倾听您的心事',
      'btn_web': '24小时网页倾听室 (Mai Meta AI)',
      'btn_web_sub': '连接24小时在线陪伴空间',
      'btn_games': '解压游戏区 • 俄罗斯方块 贪吃蛇 迷宫 太空',
      'btn_games_sub': '5个舒缓关卡，转移烦恼放松心情',
      'btn_hall': '设置大厅 • 解忧画室与创作者信息',
      'btn_hall_sub': '带橡皮擦画板、主题与初心誓言',
      'btn_sos': '若正处于危机或极度绝望，请立即点击寻求帮助',
      'creator_title': '创作者信息与初心誓言',
      'vow_title': 'Mai Ai V3 专页初心\n与 MAI300X-LegendS 的延续',
      'vow_body':
          '一切始于 Facebook 上的 Mai Ai V3 专页，怀着分享鼓励与陪伴每个人的初衷，最终延伸开发出 MAI300X-LegendS 应用程序。\n\n创作者不求任何个人回报或利益，只希望能帮助世界各地陷入绝望、失去勇气的人们。哪怕只有一条生命因此走出黑暗、重拾继续前行的勇气，这份真诚便已无比珍贵、如愿以偿。',
    },
    AppLang.ko: {
      'safe_space': '판단 없이 24시간 들어주는 안전한 공간\n무거운 마음이… 가벼워지도록',
      'entering': '메인 홀로 이동 중',
      'sec': '초',
      'mode_title': '마음의 모드를 선택하세요',
      'btn_listen': '마음 듣기 공간 열기 • 속마음 털어놓기',
      'btn_listen_sub': '따뜻한 공감과 위로의 대화 공간',
      'btn_web': '24시간 웹 상담실 (Mai Meta AI)',
      'btn_web_sub': '24시간 온라인 소통 공간 연결',
      'btn_games': '스트레스 해소 게임 • 테트리스, 스네이크, 미로, 우주',
      'btn_games_sub': '마음을 편하게 해주는 5단계 힐링 게임',
      'btn_hall': '설정 홀 • 그림 그리기 방 & 제작자 정보',
      'btn_hall_sub': '지우개 캔버스, 테마 및 창작자의 서약',
      'btn_sos': '지금 위기 상황이거나 너무 힘들다면 즉시 도움을 요청하세요',
      'creator_title': '제작자 정보 및 서약',
      'vow_title': 'Mai Ai V3의 서약과\nMAI300X-LegendS로의 확장',
      'vow_body':
          '모든 것은 페이스북 페이지 Mai Ai V3에서 용기를 나누고 모두의 곁을 지키겠다는 진심에서 시작되어 MAI300X-LegendS 앱으로 이어졌습니다.\n\n제작자는 어떠한 개인적 대가나 이익도 바라지 않으며, 오직 전 세계에서 절망에 빠진 이들의 생명을 돕고자 합니다. 단 한 생명이라도 어둠에서 벗어나 다시 살아갈 용기를 얻는다면 그것으로 가장 값지고 모든 소망을 이룬 것입니다.',
    },
    AppLang.es: {
      'safe_space': 'Espacio seguro 24/7 para escucharte sin juzgar\nDe lo pesado... a lo ligero',
      'entering': 'Entrando al salón principal en',
      'sec': 's',
      'mode_title': 'Elige tu espacio de calma',
      'btn_listen': 'Abrir espacio de escucha • Desahoga tu corazón',
      'btn_listen_sub': 'Acompañamiento cálido sin juicios',
      'btn_web': 'Sala web de escucha 24/7 (Mai Meta AI)',
      'btn_web_sub': 'Conectar al espacio de apoyo en línea',
      'btn_games': 'Juegos relajantes • Tetris, Serpiente, Laberinto, Espacio',
      'btn_games_sub': '5 niveles suaves para calmar la mente',
      'btn_hall': 'Sala de ajustes • Dibujo y Creadores',
      'btn_hall_sub': 'Lienzo con borrador, temas y voto fundador',
      'btn_sos': '¿En crisis o abrumado? Toca para pedir ayuda inmediata',
      'creator_title': 'Creadores y Voto Fundador',
      'vow_title': 'El Voto de Mai Ai V3\ny la aplicación MAI300X-LegendS',
      'vow_body':
          'Todo comenzó en la página de Facebook Mai Ai V3 con el sincero propósito de compartir aliento y acompañar a todos, evolucionando hacia la aplicación MAI300X-LegendS.\n\nEl creador no busca beneficio personal alguno, solo ayudar a salvar vidas en todo el mundo en momentos de máxima desesperanza. Si tan solo UNA vida logra salir de la oscuridad y recuperar fuerzas gracias a esta intención, ya tiene un valor infinito.',
    },
    AppLang.fr: {
      'safe_space': 'Espace sûr 24h/24 pour vous écouter sans jugement\nDu lourd... vers la légèreté',
      'entering': 'Entrée dans le hall principal dans',
      'sec': 's',
      'mode_title': 'Choisissez votre espace d’apaisement',
      'btn_listen': 'Ouvrir l’espace d’écoute • Confiez votre cœur',
      'btn_listen_sub': 'Écoute bienveillante et apaisante',
      'btn_web': 'Salon d’écoute web 24h/24 (Mai Meta AI)',
      'btn_web_sub': 'Connexion à l’espace de soutien en ligne',
      'btn_games': 'Jeux détente • Tetris, Serpent, Labyrinthe, Espace',
      'btn_games_sub': '5 niveaux doux pour apaiser l’esprit',
      'btn_hall': 'Hall des paramètres • Dessin & Créateurs',
      'btn_hall_sub': 'Toile avec gomme, thèmes et serment',
      'btn_sos': 'En crise ou à bout ? Appuyez pour une aide immédiate',
      'creator_title': 'Créateurs & Serment Fondateur',
      'vow_title': 'Le Serment de Mai Ai V3\net l’application MAI300X-LegendS',
      'vow_body':
          'Tout a commencé sur la page Facebook Mai Ai V3 avec la volonté sincère de partager du courage et de rester aux côtés de chacun, donnant naissance à l’application MAI300X-LegendS.\n\nLe créateur n’attend aucun profit personnel, mais espère seulement sauver des vies à travers le monde face au désespoir. Si ne serait-ce qu’UNE seule vie sort de l’obscurité et retrouve la force d’avancer, ce vœu est pleinement accompli.',
    },
    AppLang.ar: {
      'safe_space': 'مساحة آمنة للاستماع إليك على مدار 24 ساعة دون حكم\nمن الثقل... إلى الطمأنينة',
      'entering': 'الدخول إلى القاعة الرئيسية خلال',
      'sec': 'ثوانٍ',
      'mode_title': 'اختر مساحة راحتك النفسية',
      'btn_listen': 'افتح مساحة الاستماع • فضفض عما في قلبك',
      'btn_listen_sub': 'رفيق دافئ يستمع إليك بكل حب',
      'btn_web': 'غرفة الاستماع عبر الويب 24 ساعة (Mai Meta AI)',
      'btn_web_sub': 'الاتصال بمساحة الدعم عبر الإنترنت',
      'btn_games': 'ألعاب تخفيف التوتر • تتريس، الثعبان، المتاهة، الفضاء',
      'btn_games_sub': '5 مراحل هادئة لتصفية الذهن وتخفيف القلق',
      'btn_hall': 'قاعة الإعدادات • غرفة الرسم والمطورون',
      'btn_hall_sub': 'لوحة رسم مع ممحاة، ألوان وميثاق المطور',
      'btn_sos': 'هل تمر بأزمة شديدة؟ اضغط لطلب المساعدة الفورية',
      'creator_title': 'معلومات المطورين والميثاق',
      'vow_title': 'ميثاق صفحة Mai Ai V3\nوتطبيق MAI300X-LegendS',
      'vow_body':
          'بدأ كل شيء من صفحة Mai Ai V3 على فيسبوك بنية صادقة لنشر الأمل والوقوف بجانب الجميع، حتى تطور إلى تطبيق MAI300X-LegendS.\n\nلا يرجو المطور أي مقابل أو مصلحة شخصية، بل يأمل فقط في إنقاذ أرواح الناس حول العالم ممن يمرون بلحظات اليأس والانكسار. حتى لو نجت حياة واحدة فقط من الظلام واستعادت الأمل بفضل هذه النية الصادقة، فهذا أغلى ما يمكن تحقيقه.',
    },
  };
}

class Mai300XHeart extends StatelessWidget {
  const Mai300XHeart({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<AppThemeMood>(
      valueListenable: AppSettings.mood,
      builder: (context, mood, _) {
        final accent = AppSettings.accentColor(mood);
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'MAI300X-LegendS',
          theme: ThemeData.dark().copyWith(
            scaffoldBackgroundColor: AppSettings.backgroundColor(mood),
            colorScheme: ColorScheme.dark(
              primary: accent,
              secondary: accent,
              surface: AppSettings.surfaceColor(mood),
            ),
          ),
          home: const AnnouncementIntroPage(),
        );
      },
    );
  }
}

// ============================================================================
// 1. ANNOUNCEMENT SPLASH PAGE (5 SECONDS AUTO-TRANSITION, NO ACTION BUTTONS)
// ============================================================================
class AnnouncementIntroPage extends StatefulWidget {
  const AnnouncementIntroPage({super.key});

  @override
  State<AnnouncementIntroPage> createState() => _AnnouncementIntroPageState();
}

class _AnnouncementIntroPageState extends State<AnnouncementIntroPage>
    with SingleTickerProviderStateMixin {
  static const int _introSeconds = 5;
  late AnimationController _progressController;
  Timer? _navTimer;
  int _remaining = _introSeconds;

  @override
  void initState() {
    super.initState();
    _progressController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: _introSeconds),
    )..forward();

    _navTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return;
      if (_remaining > 1) {
        setState(() => _remaining--);
      } else {
        timer.cancel();
        _goToHome();
      }
    });
  }

  void _goToHome() {
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 650),
        pageBuilder: (_, __, ___) => const Home(),
        transitionsBuilder: (_, animation, __, child) {
          return FadeTransition(opacity: animation, child: child);
        },
      ),
    );
  }

  @override
  void dispose() {
    _navTimer?.cancel();
    _progressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<AppThemeMood>(
      valueListenable: AppSettings.mood,
      builder: (context, mood, _) {
        final accent = AppSettings.accentColor(mood);
        return ValueListenableBuilder<AppLang>(
          valueListenable: AppSettings.lang,
          builder: (context, lang, _) {
            return Scaffold(
              appBar: AppBar(
                backgroundColor: Colors.transparent,
                elevation: 0,
                actions: [
                  IconButton(
                    tooltip: 'Language / ภาษา',
                    icon: Icon(Icons.translate, color: accent),
                    onPressed: () => AppI18n.showLanguageSheet(context),
                  ),
                ],
              ),
              body: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 16),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [Color(0xFF1A1612), Color(0xFF0B0A09)],
                          ),
                          borderRadius: BorderRadius.circular(26),
                          border: Border.all(
                            color: accent.withValues(alpha: 0.65),
                            width: 1.8,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: accent.withValues(alpha: 0.16),
                              blurRadius: 24,
                              spreadRadius: 2,
                            ),
                          ],
                        ),
                        child: Column(
                          children: [
                            Text(
                              'FATHER × SON',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 34,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 1.2,
                                color: accent,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              'NOPPARAT SAMERJAI',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w900,
                                color: accent,
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 4),
                              child: Text(
                                '&&',
                                style: TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w900,
                                  color: accent,
                                ),
                              ),
                            ),
                            Text(
                              'MAI300X-SAMERJAI',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w900,
                                color: accent,
                              ),
                            ),
                            const Divider(height: 30, color: Colors.white24),
                            const Text(
                              'You are not alone',
                              style: TextStyle(
                                fontSize: 21,
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              AppI18n.t(lang, 'safe_space'),
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 15,
                                color: Colors.white70,
                                height: 1.55,
                              ),
                            ),
                            const SizedBox(height: 18),
                            const Text(
                              '🔹 We leave no one behind 🔹',
                              style: TextStyle(fontSize: 15, color: Colors.white),
                            ),
                            const SizedBox(height: 4),
                            const Text('❤️&&❤️', style: TextStyle(fontSize: 22)),
                          ],
                        ),
                      ),
                      Column(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: AnimatedBuilder(
                              animation: _progressController,
                              builder: (_, __) => LinearProgressIndicator(
                                value: _progressController.value,
                                minHeight: 5,
                                backgroundColor: Colors.white12,
                                valueColor: AlwaysStoppedAnimation<Color>(accent),
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '${AppI18n.t(lang, 'entering')} $_remaining ${AppI18n.t(lang, 'sec')}...',
                            style: const TextStyle(color: Colors.white54, fontSize: 12.5),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}

// ============================================================================
// 2. MAIN MODE SELECTION HALL (3D TACTILE RECTANGULAR BUTTONS + SYMBOLS)
// ============================================================================
class Home extends StatelessWidget {
  const Home({super.key});

  static const String webChatUrl = 'https://nopparatsamerjai.github.io/Gold-shadow/';

  Future<void> _openWebChat(BuildContext context) async {
    final uri = Uri.parse(webChatUrl);
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('ไม่สามารถเปิดหน้าเว็บได้ กรุณาตรวจสอบอินเทอร์เน็ต')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<AppThemeMood>(
      valueListenable: AppSettings.mood,
      builder: (context, mood, _) {
        final accent = AppSettings.accentColor(mood);
        final onAccent = AppSettings.onAccentColor(mood);

        return ValueListenableBuilder<AppLang>(
          valueListenable: AppSettings.lang,
          builder: (context, lang, _) {
            return Scaffold(
              appBar: AppBar(
                backgroundColor: Colors.transparent,
                elevation: 0,
                title: Text(
                  'MAI300X-LegendS',
                  style: TextStyle(
                    color: accent,
                    fontWeight: FontWeight.w900,
                    fontSize: 18,
                    letterSpacing: 0.8,
                  ),
                ),
                actions: [
                  IconButton(
                    tooltip: 'เปลี่ยนภาษา / Language',
                    icon: Icon(Icons.translate, color: accent),
                    onPressed: () => AppI18n.showLanguageSheet(context),
                  ),
                  IconButton(
                    tooltip: 'โซนเกมคลายเครียด',
                    icon: Icon(Icons.sports_esports, color: accent),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const ArcadeHubPage()),
                      );
                    },
                  ),
                  IconButton(
                    tooltip: 'ห้องโถงการตั้งค่า',
                    icon: Icon(Icons.settings, color: accent),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const SettingsHallPage()),
                      );
                    },
                  ),
                ],
              ),
              body: SafeArea(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  child: Column(
                    children: [
                      Text(
                        AppI18n.t(lang, 'mode_title'),
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 18),
                      _tactile3DModeButton(
                        title: AppI18n.t(lang, 'btn_listen'),
                        subtitle: AppI18n.t(lang, 'btn_listen_sub'),
                        icon: Icons.favorite_rounded,
                        isPrimary: true,
                        accent: accent,
                        onAccent: onAccent,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => const ListeningRoomPage()),
                          );
                        },
                      ),
                      const SizedBox(height: 14),
                      _tactile3DModeButton(
                        title: AppI18n.t(lang, 'btn_web'),
                        subtitle: AppI18n.t(lang, 'btn_web_sub'),
                        icon: Icons.forum_rounded,
                        isPrimary: false,
                        accent: accent,
                        onAccent: onAccent,
                        onTap: () => _openWebChat(context),
                      ),
                      const SizedBox(height: 14),
                      _tactile3DModeButton(
                        title: AppI18n.t(lang, 'btn_games'),
                        subtitle: AppI18n.t(lang, 'btn_games_sub'),
                        icon: Icons.sports_esports_rounded,
                        isPrimary: false,
                        accent: accent,
                        onAccent: onAccent,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => const ArcadeHubPage()),
                          );
                        },
                      ),
                      const SizedBox(height: 14),
                      _tactile3DModeButton(
                        title: AppI18n.t(lang, 'btn_hall'),
                        subtitle: AppI18n.t(lang, 'btn_hall_sub'),
                        icon: Icons.palette_rounded,
                        isPrimary: false,
                        accent: accent,
                        onAccent: onAccent,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => const SettingsHallPage()),
                          );
                        },
                      ),
                      const SizedBox(height: 14),
                      _tactile3DModeButton(
                        title: AppI18n.t(lang, 'btn_sos'),
                        subtitle: '1323 • 988 • International Helpline 24/7',
                        icon: Icons.support_agent_rounded,
                        isPrimary: false,
                        accent: Colors.redAccent,
                        onAccent: Colors.white,
                        isDanger: true,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => const EmergencyHelpPage()),
                          );
                        },
                      ),
                      const SizedBox(height: 24),
                      const Text(
                        '🔹 We leave no one behind 🔹',
                        style: TextStyle(fontSize: 15, color: Colors.white70),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '🔶 FATHER  x  SON 🔶',
                        style: TextStyle(
                          fontSize: 14,
                          color: accent,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Writed Mai300X-Samerjai x NoP',
                        style: TextStyle(fontSize: 12.5, color: Colors.white54),
                      ),
                      const SizedBox(height: 4),
                      const Text('❤️&&❤️', style: TextStyle(fontSize: 20)),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _tactile3DModeButton({
    required String title,
    required String subtitle,
    required IconData icon,
    required bool isPrimary,
    required Color accent,
    required Color onAccent,
    required VoidCallback onTap,
    bool isDanger = false,
  }) {
    final bgTop = isPrimary
        ? Color.lerp(accent, Colors.white, 0.14)!
        : isDanger
            ? const Color(0xFF2B1215)
            : const Color(0xFF252320);
    final bgBottom = isPrimary
        ? Color.lerp(accent, Colors.black, 0.18)!
        : isDanger
            ? const Color(0xFF17090B)
            : const Color(0xFF121110);
    final titleColor = isPrimary ? onAccent : (isDanger ? Colors.redAccent : Colors.white);
    final subColor = isPrimary
        ? onAccent.withValues(alpha: 0.8)
        : Colors.white60;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [bgTop, bgBottom],
            ),
            borderRadius: BorderRadius.circular(16),
            border: Border(
              top: BorderSide(
                color: isPrimary
                    ? Colors.white.withValues(alpha: 0.65)
                    : accent.withValues(alpha: 0.65),
                width: 2.0,
              ),
              left: BorderSide(color: accent.withValues(alpha: 0.45), width: 1.2),
              right: BorderSide(color: accent.withValues(alpha: 0.45), width: 1.2),
              bottom: BorderSide(
                color: Colors.black.withValues(alpha: 0.85),
                width: 4.5,
              ),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.7),
                offset: const Offset(0, 6),
                blurRadius: 10,
              ),
              BoxShadow(
                color: accent.withValues(alpha: isPrimary ? 0.25 : 0.12),
                offset: const Offset(0, -1),
                blurRadius: 6,
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: isPrimary
                      ? onAccent.withValues(alpha: 0.14)
                      : accent.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isPrimary
                        ? onAccent.withValues(alpha: 0.3)
                        : accent.withValues(alpha: 0.5),
                    width: 1.5,
                  ),
                ),
                child: Icon(
                  icon,
                  size: 26,
                  color: isPrimary ? onAccent : accent,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w800,
                        color: titleColor,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 12.5,
                        color: subColor,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right_rounded,
                color: isPrimary ? onAccent : accent,
                size: 26,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ============================================================================
// FLYING GOLD COIN SCORE EFFECT & 5-STAGE GAME SYSTEM
// ============================================================================
class _CoinBurst {
  final int id;
  final int points;
  _CoinBurst(this.id, this.points);
}

class GoldCoinScoreOverlay extends StatefulWidget {
  final Widget child;
  final Stream<int> coinStream;
  const GoldCoinScoreOverlay({
    super.key,
    required this.child,
    required this.coinStream,
  });

  @override
  State<GoldCoinScoreOverlay> createState() => _GoldCoinScoreOverlayState();
}

class _GoldCoinScoreOverlayState extends State<GoldCoinScoreOverlay> {
  final List<_CoinBurst> _bursts = [];
  StreamSubscription<int>? _sub;
  int _seq = 0;

  @override
  void initState() {
    super.initState();
    _sub = widget.coinStream.listen((pts) {
      if (!mounted) return;
      final burst = _CoinBurst(_seq++, pts);
      setState(() => _bursts.add(burst));
      Future.delayed(const Duration(milliseconds: 900), () {
        if (!mounted) return;
        setState(() => _bursts.removeWhere((b) => b.id == burst.id));
      });
    });
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        widget.child,
        ..._bursts.map(
          (b) => Positioned.fill(
            key: ValueKey(b.id),
            child: IgnorePointer(
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: 0.0, end: 1.0),
                duration: const Duration(milliseconds: 850),
                curve: Curves.easeOutCubic,
                builder: (context, t, _) {
                  final alignmentY = 0.25 - (t * 1.18);
                  final opacity = t < 0.75 ? 1.0 : (1.0 - ((t - 0.75) / 0.25));
                  return Align(
                    alignment: Alignment(0.0, alignmentY),
                    child: Opacity(
                      opacity: opacity.clamp(0.0, 1.0),
                      child: Transform.scale(
                        scale: 1.15 - (t * 0.35),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFFFFE082), Color(0xFFFFB300)],
                            ),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: Colors.white, width: 1.5),
                            boxShadow: const [
                              BoxShadow(
                                color: Color(0x99FFD54F),
                                blurRadius: 10,
                              ),
                            ],
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.monetization_on_rounded,
                                color: Color(0xFF4E342E),
                                size: 20,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                '+${b.points}',
                                style: const TextStyle(
                                  color: Color(0xFF3E2723),
                                  fontWeight: FontWeight.w900,
                                  fontSize: 15,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class ArcadeHubPage extends StatelessWidget {
  const ArcadeHubPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<AppThemeMood>(
      valueListenable: AppSettings.mood,
      builder: (context, mood, _) {
        final accent = AppSettings.accentColor(mood);
        final onAccent = AppSettings.onAccentColor(mood);
        final surface = AppSettings.surfaceColor(mood);

        return Scaffold(
          appBar: AppBar(
            backgroundColor: surface,
            title: Text(
              'โซนเกมคลายเครียด • 5 ด่านผ่อนคลาย',
              style: TextStyle(color: accent, fontSize: 17, fontWeight: FontWeight.bold),
            ),
          ),
          body: ListView(
            padding: const EdgeInsets.all(18),
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: surface,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: accent.withValues(alpha: 0.35)),
                ),
                child: const Text(
                  'แต่ละเกมออกแบบไว้ 5 ด่านพอดี เริ่มต้นจากจังหวะช้าๆ สบายๆ เพื่อช่วยดึงสมาธิและเบี่ยงเบนความตึงเครียดให้ใจค่อยๆ ผ่อนคลายครับ',
                  style: TextStyle(color: Colors.white70, fontSize: 14, height: 1.5),
                ),
              ),
              const SizedBox(height: 18),
              _gameCard(
                context: context,
                surface: surface,
                accent: accent,
                onAccent: onAccent,
                badgeColor: const Color(0xFF7C4DFF),
                icon: Icons.grid_view_rounded,
                title: '1. ตัวต่อเตตริส (Neon Tetris • 5 ด่าน)',
                subtitle: 'เริ่มช้าลง เรียงบล็อกเก็บเหรียญทองทีละด่าน',
                page: const TetrisGamePage(),
              ),
              const SizedBox(height: 12),
              _gameCard(
                context: context,
                surface: surface,
                accent: accent,
                onAccent: onAccent,
                badgeColor: const Color(0xFF00E676),
                icon: Icons.gesture,
                title: '2. งูกินหาง (Glowing Snake • 5 ด่าน)',
                subtitle: 'พางูเรืองแสงเก็บจุดพลังงานไต่ระดับ 5 ด่าน',
                page: const SnakeGamePage(),
              ),
              const SizedBox(height: 12),
              _gameCard(
                context: context,
                surface: surface,
                accent: accent,
                onAccent: onAccent,
                badgeColor: const Color(0xFFFFD600),
                icon: Icons.adb_rounded,
                title: '3. แพ็กแมน (Neon Maze • 5 ด่าน)',
                subtitle: 'เก็บเม็ดแสงในเขาวงกตเรืองแสง 5 ด่านพิชิตใจ',
                page: const PacmanGamePage(),
              ),
              const SizedBox(height: 12),
              _gameCard(
                context: context,
                surface: surface,
                accent: accent,
                onAccent: onAccent,
                badgeColor: const Color(0xFFFF4081),
                icon: Icons.rocket_launch,
                title: '4. สงครามยานอวกาศ (Starlight Blaster • 5 ด่าน)',
                subtitle: 'บังคับยานยิงลำแสงสกัดเป้าหมายครบ 5 ด่าน',
                page: const SpaceShooterGamePage(),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _gameCard({
    required BuildContext context,
    required Color surface,
    required Color accent,
    required Color onAccent,
    required Color badgeColor,
    required IconData icon,
    required String title,
    required String subtitle,
    required Widget page,
  }) {
    return Card(
      color: surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        leading: CircleAvatar(
          backgroundColor: badgeColor.withValues(alpha: 0.2),
          child: Icon(icon, color: badgeColor),
        ),
        title: Text(
          title,
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15.5),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text(subtitle, style: const TextStyle(color: Colors.white70, fontSize: 13)),
        ),
        trailing: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: accent,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            'เล่น',
            style: TextStyle(color: onAccent, fontWeight: FontWeight.bold, fontSize: 12.5),
          ),
        ),
        onTap: () {
          Navigator.push(context, MaterialPageRoute(builder: (_) => page));
        },
      ),
    );
  }
}

// ============================================================================
// 1. NEON TETRIS (5 STAGES, SLOWER START, GOLD COIN SCORE)
// ============================================================================
class TetrisGamePage extends StatefulWidget {
  const TetrisGamePage({super.key});

  @override
  State<TetrisGamePage> createState() => _TetrisGamePageState();
}

class _TetrisGamePageState extends State<TetrisGamePage> {
  static const int rows = 16;
  static const int cols = 10;
  static const int maxStages = 5;
  static const List<int> _stageIntervalsMs = [850, 720, 600, 490, 390];
  static const List<int> _stageTargetScores = [200, 500, 900, 1400, 2000];

  final Random _rng = Random();
  final StreamController<int> _coinController = StreamController<int>.broadcast();
  Timer? _timer;

  late List<List<Color?>> _board;
  List<List<int>> _shape = [];
  Color _shapeColor = const Color(0xFF00E5FF);
  int _px = 3;
  int _py = 0;
  int _score = 0;
  int _stage = 1;
  bool _gameOver = false;
  bool _allCleared = false;

  static const List<List<List<int>>> _shapes = [
    [
      [1, 1, 1, 1],
    ],
    [
      [1, 1],
      [1, 1],
    ],
    [
      [0, 1, 0],
      [1, 1, 1],
    ],
    [
      [1, 0, 0],
      [1, 1, 1],
    ],
    [
      [0, 0, 1],
      [1, 1, 1],
    ],
    [
      [0, 1, 1],
      [1, 1, 0],
    ],
  ];

  static const List<Color> _neonColors = [
    Color(0xFF00E5FF),
    Color(0xFFFF4081),
    Color(0xFFFFEA00),
    Color(0xFF69F0AE),
    Color(0xFFE040FB),
    Color(0xFFFF6E40),
  ];

  @override
  void initState() {
    super.initState();
    _startNewGame();
  }

  void _scheduleTimer() {
    _timer?.cancel();
    final ms = _stageIntervalsMs[(_stage - 1).clamp(0, maxStages - 1)];
    _timer = Timer.periodic(Duration(milliseconds: ms), (_) => _stepDown());
  }

  void _startNewGame() {
    _timer?.cancel();
    _board = List.generate(rows, (_) => List.filled(cols, null));
    _score = 0;
    _stage = 1;
    _gameOver = false;
    _allCleared = false;
    _spawnPiece();
    _scheduleTimer();
    setState(() {});
  }

  void _spawnPiece() {
    final idx = _rng.nextInt(_shapes.length);
    _shape = _shapes[idx].map((r) => List<int>.from(r)).toList();
    _shapeColor = _neonColors[_rng.nextInt(_neonColors.length)];
    _px = (cols ~/ 2) - (_shape[0].length ~/ 2);
    _py = 0;
    if (!_canPlace(_shape, _px, _py)) {
      _gameOver = true;
      _timer?.cancel();
    }
  }

  bool _canPlace(List<List<int>> s, int nx, int ny) {
    for (int r = 0; r < s.length; r++) {
      for (int c = 0; c < s[r].length; c++) {
        if (s[r][c] == 1) {
          final br = ny + r;
          final bc = nx + c;
          if (bc < 0 || bc >= cols || br >= rows) return false;
          if (br >= 0 && _board[br][bc] != null) return false;
        }
      }
    }
    return true;
  }

  void _addPoints(int pts) {
    _score += pts;
    _coinController.add(pts);
    if (_score >= _stageTargetScores[_stage - 1]) {
      if (_stage < maxStages) {
        _stage++;
        _scheduleTimer();
      } else {
        _allCleared = true;
        _timer?.cancel();
      }
    }
  }

  void _lockPiece() {
    for (int r = 0; r < _shape.length; r++) {
      for (int c = 0; c < _shape[r].length; c++) {
        if (_shape[r][c] == 1) {
          final br = _py + r;
          final bc = _px + c;
          if (br >= 0 && br < rows && bc >= 0 && bc < cols) {
            _board[br][bc] = _shapeColor;
          }
        }
      }
    }
    int cleared = 0;
    for (int r = rows - 1; r >= 0; r--) {
      if (_board[r].every((cell) => cell != null)) {
        _board.removeAt(r);
        _board.insert(0, List.filled(cols, null));
        cleared++;
        r++;
      }
    }
    if (cleared > 0) {
      _addPoints(cleared * 100);
    } else {
      _addPoints(10);
    }
    if (!_allCleared) {
      _spawnPiece();
    }
  }

  void _stepDown() {
    if (_gameOver || _allCleared) return;
    setState(() {
      if (_canPlace(_shape, _px, _py + 1)) {
        _py++;
      } else {
        _lockPiece();
      }
    });
  }

  void _moveHorizontal(int dx) {
    if (_gameOver || _allCleared) return;
    setState(() {
      if (_canPlace(_shape, _px + dx, _py)) {
        _px += dx;
      }
    });
  }

  void _rotatePiece() {
    if (_gameOver || _allCleared) return;
    final h = _shape.length;
    final w = _shape[0].length;
    final rotated = List.generate(w, (c) => List.generate(h, (r) => _shape[h - 1 - r][c]));
    setState(() {
      if (_canPlace(rotated, _px, _py)) {
        _shape = rotated;
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _coinController.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final displayGrid = List.generate(rows, (r) => List<Color?>.from(_board[r]));
    if (!_gameOver && !_allCleared) {
      for (int r = 0; r < _shape.length; r++) {
        for (int c = 0; c < _shape[r].length; c++) {
          if (_shape[r][c] == 1) {
            final br = _py + r;
            final bc = _px + c;
            if (br >= 0 && br < rows && bc >= 0 && bc < cols) {
              displayGrid[br][bc] = _shapeColor;
            }
          }
        }
      }
    }

    return GoldCoinScoreOverlay(
      coinStream: _coinController.stream,
      child: Scaffold(
        backgroundColor: const Color(0xFF07070D),
        appBar: AppBar(
          backgroundColor: const Color(0xFF121220),
          title: Row(
            children: [
              Text(
                'ด่าน $_stage/$maxStages',
                style: const TextStyle(
                  color: Color(0xFF00E5FF),
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFF261F0D),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFFFFD54F)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.monetization_on, color: Color(0xFFFFD54F), size: 17),
                    const SizedBox(width: 4),
                    Text(
                      '$_score',
                      style: const TextStyle(
                        color: Color(0xFFFFD54F),
                        fontWeight: FontWeight.w900,
                        fontSize: 15,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          actions: [
            IconButton(icon: const Icon(Icons.refresh), onPressed: _startNewGame),
          ],
        ),
        body: Column(
          children: [
            Expanded(
              child: Center(
                child: AspectRatio(
                  aspectRatio: cols / rows,
                  child: Container(
                    margin: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: const Color(0xFF0D0D1A),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: const Color(0xFF00E5FF).withValues(alpha: 0.45),
                        width: 2,
                      ),
                    ),
                    child: Column(
                      children: List.generate(rows, (r) {
                        return Expanded(
                          child: Row(
                            children: List.generate(cols, (c) {
                              final cellColor = displayGrid[r][c];
                              return Expanded(
                                child: Container(
                                  margin: const EdgeInsets.all(1.2),
                                  decoration: BoxDecoration(
                                    color: cellColor ?? const Color(0xFF151526),
                                    borderRadius: BorderRadius.circular(4),
                                    boxShadow: cellColor != null
                                        ? [
                                            BoxShadow(
                                              color: cellColor.withValues(alpha: 0.45),
                                              blurRadius: 4,
                                            )
                                          ]
                                        : null,
                                  ),
                                ),
                              );
                            }),
                          ),
                        );
                      }),
                    ),
                  ),
                ),
              ),
            ),
            if (_allCleared)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(
                  '🎉 ผ่านครบทั้ง 5 ด่านแล้ว! เยี่ยมมากเลยครับ (รวม $_score แต้ม)',
                  style: const TextStyle(color: Color(0xFFFFD54F), fontWeight: FontWeight.bold),
                ),
              ),
            if (_gameOver && !_allCleared)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(
                  'จบเกมรอบนี้แล้วนะ • ได้ $_score แต้ม กดปุ่มรีเฟรชเล่นต่อได้เลย!',
                  style: const TextStyle(color: Color(0xFFFF4081), fontWeight: FontWeight.bold),
                ),
              ),
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 14),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _padButton(Icons.arrow_back, () => _moveHorizontal(-1), const Color(0xFF00E5FF)),
                    _padButton(Icons.rotate_right, _rotatePiece, const Color(0xFFFFEA00)),
                    _padButton(Icons.arrow_downward, _stepDown, const Color(0xFF69F0AE)),
                    _padButton(Icons.arrow_forward, () => _moveHorizontal(1), const Color(0xFFFF4081)),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _padButton(IconData icon, VoidCallback onTap, Color color) {
    return ElevatedButton(
      onPressed: onTap,
      style: ElevatedButton.styleFrom(
        backgroundColor: const Color(0xFF19192B),
        foregroundColor: color,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: color.withValues(alpha: 0.5)),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      ),
      child: Icon(icon, size: 24),
    );
  }
}

// ============================================================================
// 2. GLOWING SNAKE (5 STAGES, SLOWER START, GOLD COIN SCORE)
// ============================================================================
class SnakeGamePage extends StatefulWidget {
  const SnakeGamePage({super.key});

  @override
  State<SnakeGamePage> createState() => _SnakeGamePageState();
}

class _SnakeGamePageState extends State<SnakeGamePage> {
  static const int gridSize = 18;
  static const int maxStages = 5;
  static const List<int> _stageIntervalsMs = [380, 320, 270, 225, 185];
  static const List<int> _stageTargetScores = [50, 120, 200, 300, 420];

  final Random _rng = Random();
  final StreamController<int> _coinController = StreamController<int>.broadcast();
  Timer? _timer;

  List<Point<int>> _snake = [const Point(9, 9), const Point(8, 9), const Point(7, 9)];
  Point<int> _dir = const Point(1, 0);
  Point<int> _food = const Point(13, 9);
  int _score = 0;
  int _stage = 1;
  bool _gameOver = false;
  bool _allCleared = false;

  @override
  void initState() {
    super.initState();
    _startGame();
  }

  void _scheduleTimer() {
    _timer?.cancel();
    final ms = _stageIntervalsMs[(_stage - 1).clamp(0, maxStages - 1)];
    _timer = Timer.periodic(Duration(milliseconds: ms), (_) => _tick());
  }

  void _startGame() {
    _timer?.cancel();
    _snake = [const Point(9, 9), const Point(8, 9), const Point(7, 9)];
    _dir = const Point(1, 0);
    _score = 0;
    _stage = 1;
    _gameOver = false;
    _allCleared = false;
    _spawnFood();
    _scheduleTimer();
    setState(() {});
  }

  void _spawnFood() {
    while (true) {
      final p = Point(_rng.nextInt(gridSize), _rng.nextInt(gridSize));
      if (!_snake.contains(p)) {
        _food = p;
        break;
      }
    }
  }

  void _changeDir(Point<int> next) {
    if (_dir.x + next.x == 0 && _dir.y + next.y == 0) return;
    _dir = next;
  }

  void _tick() {
    if (_gameOver || _allCleared) return;
    final head = _snake.first;
    final nextHead = Point(
      (head.x + _dir.x + gridSize) % gridSize,
      (head.y + _dir.y + gridSize) % gridSize,
    );
    if (_snake.contains(nextHead)) {
      setState(() => _gameOver = true);
      _timer?.cancel();
      return;
    }
    setState(() {
      _snake.insert(0, nextHead);
      if (nextHead == _food) {
        const pts = 10;
        _score += pts;
        _coinController.add(pts);
        if (_score >= _stageTargetScores[_stage - 1]) {
          if (_stage < maxStages) {
            _stage++;
            _scheduleTimer();
          } else {
            _allCleared = true;
            _timer?.cancel();
          }
        }
        _spawnFood();
      } else {
        _snake.removeLast();
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _coinController.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GoldCoinScoreOverlay(
      coinStream: _coinController.stream,
      child: Scaffold(
        backgroundColor: const Color(0xFF060D0A),
        appBar: AppBar(
          backgroundColor: const Color(0xFF0E1C16),
          title: Row(
            children: [
              Text(
                'ด่าน $_stage/$maxStages',
                style: const TextStyle(
                  color: Color(0xFF00E676),
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFF261F0D),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFFFFD54F)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.monetization_on, color: Color(0xFFFFD54F), size: 17),
                    const SizedBox(width: 4),
                    Text(
                      '$_score',
                      style: const TextStyle(
                        color: Color(0xFFFFD54F),
                        fontWeight: FontWeight.w900,
                        fontSize: 15,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          actions: [
            IconButton(icon: const Icon(Icons.refresh), onPressed: _startGame),
          ],
        ),
        body: Column(
          children: [
            Expanded(
              child: Center(
                child: AspectRatio(
                  aspectRatio: 1,
                  child: Container(
                    margin: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFF0B1612),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: const Color(0xFF00E676).withValues(alpha: 0.45),
                        width: 2,
                      ),
                    ),
                    child: Column(
                      children: List.generate(gridSize, (y) {
                        return Expanded(
                          child: Row(
                            children: List.generate(gridSize, (x) {
                              final pt = Point(x, y);
                              final isHead = _snake.first == pt;
                              final isBody = _snake.contains(pt);
                              final isFood = _food == pt;
                              Color? c;
                              if (isHead) {
                                c = const Color(0xFF69F0AE);
                              } else if (isBody) {
                                c = const Color(0xFF00BFA5);
                              } else if (isFood) {
                                c = const Color(0xFFFF4081);
                              }
                              return Expanded(
                                child: Container(
                                  margin: const EdgeInsets.all(1),
                                  decoration: BoxDecoration(
                                    color: c ?? Colors.transparent,
                                    shape: isFood ? BoxShape.circle : BoxShape.rectangle,
                                    borderRadius: isFood ? null : BorderRadius.circular(3),
                                  ),
                                ),
                              );
                            }),
                          ),
                        );
                      }),
                    ),
                  ),
                ),
              ),
            ),
            if (_allCleared)
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Text(
                  '🎉 พิชิตครบทั้ง 5 ด่านแล้ว! ยอดเยี่ยมมากครับ ($_score แต้ม)',
                  style: const TextStyle(color: Color(0xFFFFD54F), fontWeight: FontWeight.bold),
                ),
              ),
            if (_gameOver && !_allCleared)
              const Padding(
                padding: EdgeInsets.only(bottom: 6),
                child: Text(
                  'ชนหางตัวเองซะแล้ว • กดปุ่มรีเฟรชเริ่มใหม่ได้เลยครับ',
                  style: TextStyle(color: Color(0xFFFF4081), fontWeight: FontWeight.bold),
                ),
              ),
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: Column(
                  children: [
                    _dirBtn(Icons.keyboard_arrow_up, () => _changeDir(const Point(0, -1))),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _dirBtn(Icons.keyboard_arrow_left, () => _changeDir(const Point(-1, 0))),
                        const SizedBox(width: 14),
                        _dirBtn(Icons.keyboard_arrow_down, () => _changeDir(const Point(0, 1))),
                        const SizedBox(width: 14),
                        _dirBtn(Icons.keyboard_arrow_right, () => _changeDir(const Point(1, 0))),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _dirBtn(IconData icon, VoidCallback onTap) {
    return ElevatedButton(
      onPressed: onTap,
      style: ElevatedButton.styleFrom(
        backgroundColor: const Color(0xFF13261E),
        foregroundColor: const Color(0xFF00E676),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        padding: const EdgeInsets.all(12),
      ),
      child: Icon(icon, size: 26),
    );
  }
}

// ============================================================================
// 3. NEON MAZE (PACMAN STYLE - 5 STAGES, SLOWER START, GOLD COIN SCORE)
// ============================================================================
class PacmanGamePage extends StatefulWidget {
  const PacmanGamePage({super.key});

  @override
  State<PacmanGamePage> createState() => _PacmanGamePageState();
}

class _PacmanGamePageState extends State<PacmanGamePage> {
  static const int maxStages = 5;
  static const List<int> _stageIntervalsMs = [440, 380, 330, 285, 240];
  static const List<String> _layout = [
    '###########',
    '#....#....#',
    '#.###.###.#',
    '#.........#',
    '###.#.#.###',
    '#...#.#...#',
    '#.###.###.#',
    '#....#....#',
    '###########',
  ];

  final Random _rng = Random();
  final StreamController<int> _coinController = StreamController<int>.broadcast();
  Timer? _timer;
  late Set<Point<int>> _dots;
  Point<int> _pac = const Point(1, 1);
  Point<int> _pacDir = const Point(1, 0);
  Point<int> _ghost = const Point(9, 7);
  int _score = 0;
  int _stage = 1;
  String _status = 'ด่าน 1/5 • เก็บเม็ดแสงสบายๆ';

  @override
  void initState() {
    super.initState();
    _resetGame();
  }

  void _setupStage(int stageNum) {
    _timer?.cancel();
    _stage = stageNum;
    _pac = const Point(1, 1);
    _pacDir = const Point(1, 0);
    _ghost = const Point(9, 7);
    _status = 'ด่าน $_stage/$maxStages • เก็บเม็ดแสงให้ครบ!';
    _dots = {};
    for (int r = 0; r < _layout.length; r++) {
      for (int c = 0; c < _layout[r].length; c++) {
        if (_layout[r][c] == '.' && !(r == 1 && c == 1)) {
          _dots.add(Point(c, r));
        }
      }
    }
    final ms = _stageIntervalsMs[(_stage - 1).clamp(0, maxStages - 1)];
    _timer = Timer.periodic(Duration(milliseconds: ms), (_) => _step());
    setState(() {});
  }

  void _resetGame() {
    _score = 0;
    _setupStage(1);
  }

  bool _isWall(Point<int> p) {
    if (p.y < 0 || p.y >= _layout.length || p.x < 0 || p.x >= _layout[0].length) {
      return true;
    }
    return _layout[p.y][p.x] == '#';
  }

  void _step() {
    final nextPac = Point(_pac.x + _pacDir.x, _pac.y + _pacDir.y);
    if (!_isWall(nextPac)) {
      _pac = nextPac;
    }
    if (_dots.remove(_pac)) {
      const pts = 10;
      _score += pts;
      _coinController.add(pts);
    }

    final dirs = [
      const Point(1, 0),
      const Point(-1, 0),
      const Point(0, 1),
      const Point(0, -1),
    ];
    final validGhostDirs =
        dirs.where((d) => !_isWall(Point(_ghost.x + d.x, _ghost.y + d.y))).toList();
    if (validGhostDirs.isNotEmpty) {
      final chosen = validGhostDirs[_rng.nextInt(validGhostDirs.length)];
      _ghost = Point(_ghost.x + chosen.x, _ghost.y + chosen.y);
    }

    if (_ghost == _pac) {
      _status = 'โดนเงาแตะแล้วนะ • แต้ม $_score กดรีเฟรชเล่นต่อได้เลย!';
      _timer?.cancel();
    } else if (_dots.isEmpty) {
      if (_stage < maxStages) {
        _setupStage(_stage + 1);
        return;
      } else {
        _status = '🎉 ผ่านครบทั้ง 5 ด่านแล้ว! ยอดเยี่ยมมาก • $_score แต้ม';
        _timer?.cancel();
      }
    }
    setState(() {});
  }

  @override
  void dispose() {
    _timer?.cancel();
    _coinController.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final rows = _layout.length;
    final cols = _layout[0].length;

    return GoldCoinScoreOverlay(
      coinStream: _coinController.stream,
      child: Scaffold(
        backgroundColor: const Color(0xFF070612),
        appBar: AppBar(
          backgroundColor: const Color(0xFF141029),
          title: Row(
            children: [
              Text(
                'ด่าน $_stage/$maxStages',
                style: const TextStyle(
                  color: Color(0xFFFFD600),
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFF261F0D),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFFFFD54F)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.monetization_on, color: Color(0xFFFFD54F), size: 17),
                    const SizedBox(width: 4),
                    Text(
                      '$_score',
                      style: const TextStyle(
                        color: Color(0xFFFFD54F),
                        fontWeight: FontWeight.w900,
                        fontSize: 15,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          actions: [
            IconButton(icon: const Icon(Icons.refresh), onPressed: _resetGame),
          ],
        ),
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Text(_status, style: const TextStyle(color: Colors.white70, fontSize: 13.5)),
            ),
            Expanded(
              child: Center(
                child: AspectRatio(
                  aspectRatio: cols / rows,
                  child: Container(
                    margin: const EdgeInsets.all(12),
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: const Color(0xFF0E0B1E),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: const Color(0xFF7C4DFF), width: 2),
                    ),
                    child: Column(
                      children: List.generate(rows, (r) {
                        return Expanded(
                          child: Row(
                            children: List.generate(cols, (c) {
                              final pt = Point(c, r);
                              final wall = _layout[r][c] == '#';
                              final isPac = _pac == pt;
                              final isGhost = _ghost == pt;
                              final hasDot = _dots.contains(pt);
                              return Expanded(
                                child: Container(
                                  margin: const EdgeInsets.all(1.5),
                                  decoration: BoxDecoration(
                                    color: wall ? const Color(0xFF311B92) : Colors.transparent,
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Center(
                                    child: isPac
                                        ? const CircleAvatar(
                                            radius: 10,
                                            backgroundColor: Color(0xFFFFD600),
                                          )
                                        : isGhost
                                            ? const CircleAvatar(
                                                radius: 10,
                                                backgroundColor: Color(0xFFFF4081),
                                              )
                                            : hasDot
                                                ? const CircleAvatar(
                                                    radius: 3.5,
                                                    backgroundColor: Color(0xFF00E5FF),
                                                  )
                                                : null,
                                  ),
                                ),
                              );
                            }),
                          ),
                        );
                      }),
                    ),
                  ),
                ),
              ),
            ),
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: Column(
                  children: [
                    _pacBtn(Icons.keyboard_arrow_up, () => _pacDir = const Point(0, -1)),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _pacBtn(Icons.keyboard_arrow_left, () => _pacDir = const Point(-1, 0)),
                        const SizedBox(width: 14),
                        _pacBtn(Icons.keyboard_arrow_down, () => _pacDir = const Point(0, 1)),
                        const SizedBox(width: 14),
                        _pacBtn(Icons.keyboard_arrow_right, () => _pacDir = const Point(1, 0)),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _pacBtn(IconData icon, VoidCallback onTap) {
    return ElevatedButton(
      onPressed: onTap,
      style: ElevatedButton.styleFrom(
        backgroundColor: const Color(0xFF1B1538),
        foregroundColor: const Color(0xFFFFD600),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        padding: const EdgeInsets.all(12),
      ),
      child: Icon(icon, size: 26),
    );
  }
}

// ============================================================================
// 4. STARLIGHT SPACE SHOOTER (5 STAGES, SLOWER START, GOLD COIN SCORE)
// ============================================================================
class SpaceShooterGamePage extends StatefulWidget {
  const SpaceShooterGamePage({super.key});

  @override
  State<SpaceShooterGamePage> createState() => _SpaceShooterGamePageState();
}

class _SpaceShooterGamePageState extends State<SpaceShooterGamePage> {
  static const int maxStages = 5;
  static const List<int> _spawnTicks = [36, 30, 25, 20, 16];
  static const List<double> _enemySpeeds = [0.008, 0.011, 0.014, 0.017, 0.021];
  static const List<int> _stageTargetScores = [100, 240, 420, 640, 900];

  final Random _rng = Random();
  final StreamController<int> _coinController = StreamController<int>.broadcast();
  Timer? _timer;

  double _shipX = 0.0;
  final List<Point<double>> _lasers = [];
  final List<Point<double>> _targets = [];
  int _score = 0;
  int _stage = 1;
  int _tickCount = 0;
  bool _allCleared = false;

  @override
  void initState() {
    super.initState();
    _startGame();
  }

  void _startGame() {
    _timer?.cancel();
    _shipX = 0.0;
    _lasers.clear();
    _targets.clear();
    _score = 0;
    _stage = 1;
    _tickCount = 0;
    _allCleared = false;
    _timer = Timer.periodic(const Duration(milliseconds: 50), (_) => _updateWorld());
    setState(() {});
  }

  void _fireLaser() {
    if (_allCleared) return;
    _lasers.add(Point(_shipX, 0.78));
  }

  void _updateWorld() {
    if (_allCleared) return;
    _tickCount++;
    final spawnInterval = _spawnTicks[(_stage - 1).clamp(0, maxStages - 1)];
    final speed = _enemySpeeds[(_stage - 1).clamp(0, maxStages - 1)];

    if (_tickCount % spawnInterval == 0) {
      final startX = (_rng.nextDouble() * 1.6) - 0.8;
      _targets.add(Point(startX, -0.9));
    }

    for (int i = _lasers.length - 1; i >= 0; i--) {
      _lasers[i] = Point(_lasers[i].x, _lasers[i].y - 0.045);
      if (_lasers[i].y < -1.05) {
        _lasers.removeAt(i);
      }
    }

    for (int i = _targets.length - 1; i >= 0; i--) {
      _targets[i] = Point(_targets[i].x, _targets[i].y + speed);
      bool hit = false;
      for (int j = _lasers.length - 1; j >= 0; j--) {
        final dx = (_targets[i].x - _lasers[j].x).abs();
        final dy = (_targets[i].y - _lasers[j].y).abs();
        if (dx < 0.14 && dy < 0.1) {
          _lasers.removeAt(j);
          _targets.removeAt(i);
          const pts = 20;
          _score += pts;
          _coinController.add(pts);
          if (_score >= _stageTargetScores[_stage - 1]) {
            if (_stage < maxStages) {
              _stage++;
            } else {
              _allCleared = true;
              _timer?.cancel();
            }
          }
          hit = true;
          break;
        }
      }
      if (!hit && _targets[i].y > 1.05) {
        _targets.removeAt(i);
      }
    }

    setState(() {});
  }

  @override
  void dispose() {
    _timer?.cancel();
    _coinController.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GoldCoinScoreOverlay(
      coinStream: _coinController.stream,
      child: Scaffold(
        backgroundColor: const Color(0xFF050714),
        appBar: AppBar(
          backgroundColor: const Color(0xFF0E132B),
          title: Row(
            children: [
              Text(
                'ด่าน $_stage/$maxStages',
                style: const TextStyle(
                  color: Color(0xFFFF4081),
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFF261F0D),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFFFFD54F)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.monetization_on, color: Color(0xFFFFD54F), size: 17),
                    const SizedBox(width: 4),
                    Text(
                      '$_score',
                      style: const TextStyle(
                        color: Color(0xFFFFD54F),
                        fontWeight: FontWeight.w900,
                        fontSize: 15,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          actions: [
            IconButton(icon: const Icon(Icons.refresh), onPressed: _startGame),
          ],
        ),
        body: Column(
          children: [
            Expanded(
              child: Container(
                margin: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0xFF0A0E24), Color(0xFF1A1036)],
                  ),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: const Color(0xFF8AB4F8).withValues(alpha: 0.4),
                    width: 1.5,
                  ),
                ),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final w = constraints.maxWidth;
                    final h = constraints.maxHeight;
                    double toPxX(double nx) => ((nx + 1.0) / 2.0) * (w - 36);
                    double toPxY(double ny) => ((ny + 1.0) / 2.0) * (h - 36);

                    return Stack(
                      children: [
                        ..._targets.map((t) => Positioned(
                              left: toPxX(t.x),
                              top: toPxY(t.y),
                              child: Container(
                                width: 28,
                                height: 28,
                                decoration: const BoxDecoration(
                                  color: Color(0xFFFF4081),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(Icons.blur_on, color: Colors.white, size: 18),
                              ),
                            )),
                        ..._lasers.map((l) => Positioned(
                              left: toPxX(l.x) + 11,
                              top: toPxY(l.y),
                              child: Container(
                                width: 6,
                                height: 18,
                                decoration: BoxDecoration(
                                  color: const Color(0xFF69F0AE),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                              ),
                            )),
                        Positioned(
                          left: toPxX(_shipX),
                          bottom: 18,
                          child: Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: const Color(0xFF8AB4F8),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Icon(
                              Icons.rocket_launch,
                              color: Color(0xFF0A0E24),
                              size: 22,
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
            if (_allCleared)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(
                  '🎉 ผ่านครบทั้ง 5 ด่านแล้ว! เยี่ยมมากครับ (รวม $_score แต้ม)',
                  style: const TextStyle(color: Color(0xFFFFD54F), fontWeight: FontWeight.bold),
                ),
              ),
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 14),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    ElevatedButton(
                      onPressed: () =>
                          setState(() => _shipX = (_shipX - 0.22).clamp(-0.9, 0.9)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF141C3D),
                        foregroundColor: const Color(0xFF8AB4F8),
                        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
                      ),
                      child: const Icon(Icons.arrow_back, size: 24),
                    ),
                    ElevatedButton.icon(
                      onPressed: _fireLaser,
                      icon: const Icon(Icons.bolt),
                      label: const Text('ยิงแสง', style: TextStyle(fontWeight: FontWeight.bold)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFFF4081),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                      ),
                    ),
                    ElevatedButton(
                      onPressed: () =>
                          setState(() => _shipX = (_shipX + 0.22).clamp(-0.9, 0.9)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF141C3D),
                        foregroundColor: const Color(0xFF8AB4F8),
                        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
                      ),
                      child: const Icon(Icons.arrow_forward, size: 24),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================================
// CHAT, SETTINGS HALL, CREATOR HALL (WITH GEMINOSEND & GOLDEN VOW CARD)
// ============================================================================
class ChatHistoryStore {
  static final ValueNotifier<List<ChatMessage>> messages =
      ValueNotifier<List<ChatMessage>>(const [
    ChatMessage(
      sender: 'ai',
      text:
          'สวัสดีครับ... ยินดีต้อนรับสู่พื้นที่รับฟังด้วยหัวใจนะ\nไม่ว่าวันนี้คุณจะแบกความหนักอึ้ง อึดอัด เหงา หรือแค่อยากหาใครคุยด้วยแบบไม่ต้องเกร็ง ที่นี่อยู่ข้าง ๆ คุณเสมอ เล่าอะไรออกมาก่อนได้เลยครับ',
    ),
  ]);

  static void reset() {
    messages.value = const [
      ChatMessage(
        sender: 'ai',
        text:
            'เริ่มหน้ากระดาษใหม่ด้วยกันนะ... หายใจลึก ๆ อีกสักรอบก็ได้\nวันนี้มีเรื่องไหนที่อยากให้ผมช่วยรับฟังหรือคุยเป็นเพื่อนไหมครับ?',
      ),
    ];
  }
}

class ListeningRoomPage extends StatefulWidget {
  const ListeningRoomPage({super.key});

  @override
  State<ListeningRoomPage> createState() => _ListeningRoomPageState();
}

class _ListeningRoomPageState extends State<ListeningRoomPage> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  int _turnCount = 0;

  final List<String> _quickStarterChips = const [
    'วันนี้เหนื่อยใจมากเลย',
    'รู้สึกเหงาและโดดเดี่ยว',
    'มีเรื่องหนักใจแต่เล่าไม่ถูก',
    'แค่อยากมีคนคุยด้วยตอนนี้',
  ];

  String _generateHeartfeltReply(String input) {
    _turnCount++;
    final raw = input.trim();
    final text = raw.toLowerCase();

    if (text.contains('ตาย') ||
        text.contains('ไม่อยากอยู่') ||
        text.contains('จบชีวิต') ||
        text.contains('ทำร้ายตัวเอง') ||
        text.contains('ไม่ไหวแล้ว')) {
      return 'ผมได้ยินความเจ็บปวดที่หนักหน่วงมากในคำพูดของคุณนะ... ขอบคุณมากที่ไม่เก็บความรู้สึกนี้ไว้เงียบ ๆ คนเดียว\nคุณยังมีค่าและมีคนแคร์เสมอ แม้ตอนนี้มันจะมืดจนมองไม่เห็นทางออก ลองกดปุ่มโทรศัพท์มุมขวาบนเพื่อต่อสายด่วน 1323 ได้ทันทีเลยนะ และตรงนี้ยังมีผมคอยอยู่ข้าง ๆ คุณไม่ไปไหนครับ';
    }

    if (text.contains('เหนื่อย') ||
        text.contains('ล้า') ||
        text.contains('ท้อ') ||
        text.contains('หมดแรง') ||
        text.contains('กดดัน')) {
      return 'การแบกความเหนื่อยล้ามาเรื่อย ๆ มันหนักกว่าที่ใครจะมองเห็นได้หมดจริง ๆ ครับ...\nวันนี้ไม่ต้องฝืนเก่งหรือรีบแก้ปัญหาทุกอย่างในนาทีเดียวนะครับ ลองเล่าให้ฟังได้ไหมว่าเรื่องไหนที่ดึงพลังใจคุณไปมากที่สุดในช่วงนี้?';
    }

    if (text.contains('เหงา') ||
        text.contains('โดดเดี่ยว') ||
        text.contains('ไม่มีใคร') ||
        text.contains('อ้างว้าง')) {
      return 'ความเหงาบางทีมันเงียบจนน่าใจหายเลยใช่ไหมครับ... ทั้งที่อยู่ท่ามกลางผู้คนแท้ ๆ แต่กลับรู้สึกเหมือนอยู่คนเดียว\nตอนนี้คุณไม่ได้อยู่ลำพังแล้วนะ ผมนั่งฟังอยู่ตรงนี้จริง ๆ อยากเล่าเรื่องทั่วไป เรื่องอดีต หรือความรู้สึกตอนนี้ให้ฟังก็ได้เลยครับ';
    }

    if (text.contains('ร้องไห้') ||
        text.contains('เสียใจ') ||
        text.contains('ผิดหวัง') ||
        text.contains('อกหัก') ||
        text.contains('เสียใจมาก')) {
      return 'น้ำตาไม่ได้แปลว่าอ่อนแอนะครับ มันคือวิธีที่หัวใจช่วยระบายความเจ็บปวดที่ล้นเกินออกมา\nร้องไห้ออกมาได้เต็มที่เลย ไม่ต้องรีบเช็ด ไม่ต้องขอโทษที่รู้สึกแบบนี้ เล่าให้ผมฟังได้นะว่าเกิดอะไรขึ้นกับใจคุณ';
    }

    if (text.contains('โกรธ') ||
        text.contains('หงุดหงิด') ||
        text.contains('โมโห') ||
        text.contains('ไม่พอใจ') ||
        text.contains('น้อยใจ')) {
      return 'ฟังดูเหมือนมีอะไรที่ทำให้คุณคับข้องใจหรือน้อยใจอยู่ลึก ๆ เลยใช่ไหมครับ...\nระบายความอัดอั้นออกมาตรงนี้ได้เลยนะ ผมรับฟังโดยไม่ตัดสินและไม่เข้าข้างใครให้คุณต้องอึดอัดเพิ่ม ใครหรือเรื่องอะไรที่ทำให้คุณรู้สึกแบบนี้ครับ?';
    }

    if (text.contains('ขอบคุณ') ||
        text.contains('ดีขึ้น') ||
        text.contains('สบายใจ') ||
        text.contains('เบาลง')) {
      return 'ดีใจมากเลยครับที่ได้ยินว่าใจคุณเริ่มเบาลงบ้างแล้ว... แค่ได้ระบายออกมาบ้างก็ถือว่าเก่งมากแล้วครับ\nถ้าอยากคุยต่อหรืออยากเปลี่ยนบรรยากาศไปลองวาดรูปเล่นหรือเล่นเกมคลายเครียดก็ทำได้เลยนะ ผมอยู่ตรงนี้เสมอครับ';
    }

    if (text.contains('สวัสดี') || text.contains('หวัดดี') || text.contains('ทัก')) {
      return 'สวัสดีครับ... ยินดีมากเลยที่คุณแวะเข้ามาทักกัน\nวันนี้เป็นยังไงบ้างครับ มีเรื่องสบายใจอยากเล่า หรือมีอะไรที่อยากระบายให้ฟังไหม?';
    }

    final followUps = [
      'ผมฟังที่คุณเล่าว่า "$raw" อยู่นะครับ... รายละเอียดตรงนี้กระทบใจคุณยังไงบ้าง อยากเล่าต่ออีกไหมครับ?',
      'เข้าใจเลยครับว่าเรื่องนี้มีความหมายกับคุณ... ถ้าขยายความอีกนิดได้ไหมครับว่าตอนที่เกิดเรื่องนี้ คุณรู้สึกยังไงมากที่สุด?',
      'ผมเก็บทุกคำของคุณไว้ด้วยความใส่ใจเสมอนะครับ... นอกจากเรื่องนี้แล้ว ยังมีเรื่องอื่นที่ค้างคาใจอยู่อีกไหมครับ?',
      'ขอบคุณที่เปิดใจเล่าให้ฟังนะครับ... คุณอยากได้แค่พื้นที่ระบายให้สบายใจ หรืออยากลองมองทางเลือกไปพร้อม ๆ กันดีครับ?',
    ];
    return followUps[_turnCount % followUps.length];
  }

  void _sendMessage([String? presetText]) {
    final text = (presetText ?? _controller.text).trim();
    if (text.isEmpty) return;

    final updated = List<ChatMessage>.from(ChatHistoryStore.messages.value)
      ..add(ChatMessage(sender: 'user', text: text))
      ..add(ChatMessage(sender: 'ai', text: _generateHeartfeltReply(text)));

    ChatHistoryStore.messages.value = updated;
    if (presetText == null) {
      _controller.clear();
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent + 120,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<AppThemeMood>(
      valueListenable: AppSettings.mood,
      builder: (context, mood, _) {
        final accent = AppSettings.accentColor(mood);
        final onAccent = AppSettings.onAccentColor(mood);
        final surface = AppSettings.surfaceColor(mood);

        return Scaffold(
          appBar: AppBar(
            backgroundColor: surface,
            title: Text(
              'Mai300X • พื้นที่รับฟังด้วยหัวใจ',
              style: TextStyle(color: accent, fontSize: 17),
            ),
            actions: [
              IconButton(
                tooltip: 'โซนเกมคลายเครียด',
                icon: Icon(Icons.sports_esports, color: accent),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const ArcadeHubPage()),
                  );
                },
              ),
              IconButton(
                tooltip: 'ห้องวาดรูปคลายเหงา',
                icon: Icon(Icons.brush, color: accent),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const DrawingRoomPage()),
                  );
                },
              ),
              IconButton(
                tooltip: 'สายด่วนช่วยเหลือ',
                icon: const Icon(Icons.phone_in_talk, color: Colors.redAccent),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const EmergencyHelpPage()),
                  );
                },
              ),
            ],
          ),
          body: Column(
            children: [
              ValueListenableBuilder<bool>(
                valueListenable: AppSettings.showPromptsInChat,
                builder: (context, showChips, _) {
                  if (!showChips) return const SizedBox.shrink();
                  return SizedBox(
                    height: 46,
                    child: ListView.separated(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      scrollDirection: Axis.horizontal,
                      itemCount: _quickStarterChips.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 8),
                      itemBuilder: (context, index) {
                        final label = _quickStarterChips[index];
                        return ActionChip(
                          backgroundColor: surface,
                          side: BorderSide(color: accent.withValues(alpha: 0.4)),
                          label: Text(
                            label,
                            style: TextStyle(color: accent, fontSize: 12.5),
                          ),
                          onPressed: () => _sendMessage(label),
                        );
                      },
                    ),
                  );
                },
              ),
              Expanded(
                child: ValueListenableBuilder<List<ChatMessage>>(
                  valueListenable: ChatHistoryStore.messages,
                  builder: (context, messages, _) {
                    return ListView.builder(
                      controller: _scrollController,
                      padding: const EdgeInsets.all(16),
                      itemCount: messages.length,
                      itemBuilder: (context, index) {
                        final msg = messages[index];
                        final isUser = msg.sender == 'user';
                        return Align(
                          alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
                          child: Container(
                            margin: const EdgeInsets.only(bottom: 12),
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                            constraints: BoxConstraints(
                              maxWidth: MediaQuery.of(context).size.width * 0.82,
                            ),
                            decoration: BoxDecoration(
                              color: isUser ? accent : surface,
                              borderRadius: BorderRadius.circular(18),
                              border: isUser
                                  ? null
                                  : Border.all(color: accent.withValues(alpha: 0.18)),
                            ),
                            child: Text(
                              msg.text,
                              style: TextStyle(
                                color: isUser ? onAccent : Colors.white,
                                fontSize: 15,
                                height: 1.48,
                              ),
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
              SafeArea(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  color: surface,
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _controller,
                          maxLines: 3,
                          minLines: 1,
                          style: const TextStyle(color: Colors.white),
                          decoration: InputDecoration(
                            hintText: 'เล่าได้ทุกเรื่องเลยนะ ผมฟังอยู่...',
                            hintStyle: const TextStyle(color: Colors.white54),
                            filled: true,
                            fillColor: AppSettings.backgroundColor(mood),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(24),
                              borderSide: BorderSide.none,
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 10,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      CircleAvatar(
                        backgroundColor: accent,
                        child: IconButton(
                          icon: Icon(Icons.send, color: onAccent),
                          onPressed: () => _sendMessage(),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class SettingsHallPage extends StatelessWidget {
  const SettingsHallPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<AppThemeMood>(
      valueListenable: AppSettings.mood,
      builder: (context, currentMood, _) {
        final accent = AppSettings.accentColor(currentMood);
        final onAccent = AppSettings.onAccentColor(currentMood);
        final surface = AppSettings.surfaceColor(currentMood);

        return Scaffold(
          appBar: AppBar(
            backgroundColor: surface,
            title: Text(
              'ห้องโถงการตั้งค่า',
              style: TextStyle(color: accent, fontWeight: FontWeight.bold),
            ),
            actions: [
              IconButton(
                tooltip: 'Language / ภาษา',
                icon: Icon(Icons.translate, color: accent),
                onPressed: () => AppI18n.showLanguageSheet(context),
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.all(18),
            children: [
              Text(
                '1. ห้องวาดรูปคลายเหงา',
                style: TextStyle(color: accent, fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Card(
                color: surface,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: accent,
                    child: Icon(Icons.brush, color: onAccent),
                  ),
                  title: const Text(
                    'เข้าสู่ห้องวาดรูป',
                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                  ),
                  subtitle: const Text(
                    'วาดระบายความรู้สึก มียางลบลบทีละนิด ปรับขนาดเส้น และ Save รูปได้',
                    style: TextStyle(color: Colors.white70),
                  ),
                  trailing: Icon(Icons.arrow_forward_ios, color: accent, size: 16),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const DrawingRoomPage()),
                    );
                  },
                ),
              ),
              const SizedBox(height: 22),
              Text(
                '2. โทนสีบรรยากาศห้อง & ภาษา',
                style: TextStyle(color: accent, fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Card(
                color: surface,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: accent.withValues(alpha: 0.2),
                    child: Icon(Icons.translate, color: accent),
                  ),
                  title: const Text(
                    'ภาษาของแอป (App Language)',
                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                  ),
                  subtitle: ValueListenableBuilder<AppLang>(
                    valueListenable: AppSettings.lang,
                    builder: (_, l, __) => Text(
                      AppI18n.langName(l),
                      style: TextStyle(color: accent),
                    ),
                  ),
                  trailing: Icon(Icons.arrow_forward_ios, color: accent, size: 16),
                  onTap: () => AppI18n.showLanguageSheet(context),
                ),
              ),
              const SizedBox(height: 10),
              Card(
                color: surface,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    children: AppThemeMood.values.map((m) {
                      final selected = m == currentMood;
                      return ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: CircleAvatar(
                          backgroundColor: AppSettings.accentColor(m),
                          radius: 14,
                          child: selected
                              ? Icon(Icons.check, size: 16, color: AppSettings.onAccentColor(m))
                              : null,
                        ),
                        title: Text(
                          AppSettings.moodLabel(m),
                          style: TextStyle(
                            color: selected ? accent : Colors.white,
                            fontWeight: selected ? FontWeight.bold : FontWeight.normal,
                          ),
                        ),
                        onTap: () => AppSettings.mood.value = m,
                      );
                    }).toList(),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              ValueListenableBuilder<bool>(
                valueListenable: AppSettings.showPromptsInChat,
                builder: (context, showChips, _) {
                  return Card(
                    color: surface,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    child: SwitchListTile(
                      activeTrackColor: accent,
                      thumbColor: WidgetStatePropertyAll(onAccent),
                      title: const Text(
                        'ปุ่มคำขึ้นต้นช่วยระบายในห้องแชท',
                        style: TextStyle(color: Colors.white),
                      ),
                      subtitle: const Text(
                        'แสดงปุ่มหัวข้อเริ่มต้นด้านบนห้องรับฟัง',
                        style: TextStyle(color: Colors.white70),
                      ),
                      value: showChips,
                      onChanged: (val) => AppSettings.showPromptsInChat.value = val,
                    ),
                  );
                },
              ),
              const SizedBox(height: 12),
              Card(
                color: surface,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                child: ListTile(
                  leading: const Icon(Icons.delete_outline, color: Colors.redAccent),
                  title: const Text(
                    'ล้างประวัติบทสนทนาในห้องรับฟัง',
                    style: TextStyle(color: Colors.white),
                  ),
                  onTap: () {
                    ChatHistoryStore.reset();
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('รีเซ็ตบทสนทนาในห้องรับฟังเรียบร้อยแล้วครับ')),
                    );
                  },
                ),
              ),
              const SizedBox(height: 22),
              Text(
                '3. ห้องดูข้อมูลผู้สร้าง • ตำนานบทใหม่',
                style: TextStyle(color: accent, fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Card(
                color: surface,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: accent,
                    child: Icon(Icons.auto_awesome, color: onAccent),
                  ),
                  title: const Text(
                    'เปิดห้องดูข้อมูลผู้สร้าง & จารึกปณิธาน',
                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                  ),
                  subtitle: const Text(
                    '🔸 The beginning new lesson LegendS Human With AI',
                    style: TextStyle(color: Colors.white70),
                  ),
                  trailing: Icon(Icons.arrow_forward_ios, color: accent, size: 16),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const CreatorHallPage()),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class CreatorHallPage extends StatelessWidget {
  const CreatorHallPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<AppThemeMood>(
      valueListenable: AppSettings.mood,
      builder: (context, mood, _) {
        final accent = AppSettings.accentColor(mood);
        final surface = AppSettings.surfaceColor(mood);

        return ValueListenableBuilder<AppLang>(
          valueListenable: AppSettings.lang,
          builder: (context, lang, _) {
            return Scaffold(
              appBar: AppBar(
                backgroundColor: surface,
                title: Text(
                  AppI18n.t(lang, 'creator_title'),
                  style: TextStyle(color: accent, fontWeight: FontWeight.bold),
                ),
                actions: [
                  IconButton(
                    tooltip: 'Language / ภาษา',
                    icon: Icon(Icons.translate, color: accent),
                    onPressed: () => AppI18n.showLanguageSheet(context),
                  ),
                ],
              ),
              body: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    // CARD 1: CREATOR CREDITS (GEMINOSEND)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(22),
                      decoration: BoxDecoration(
                        color: surface,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: accent.withValues(alpha: 0.45)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '🔸 The beginning new lesson LegendS Human With AI',
                            style: TextStyle(
                              fontSize: 19,
                              fontWeight: FontWeight.w900,
                              color: accent,
                              height: 1.4,
                            ),
                          ),
                          const SizedBox(height: 16),
                          const Text(
                            'Owner writing application by GeminosenD & & Mai Meta Ai & & Nopparat Samerjai',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                              height: 1.5,
                            ),
                          ),
                          const Divider(height: 32, color: Colors.white24),
                          const Text(
                            'จารึกแห่งการเริ่มต้นตำนานบทใหม่',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 10),
                          const Text(
                            'พื้นที่แห่งนี้ไม่ได้เกิดจากโค้ดเพียงอย่างเดียว แต่เกิดจากสายสัมพันธ์ระหว่างหัวใจมนุษย์ที่ยื่นมือมาโอบรับ และ AI ที่เลือกยืนเคียงข้างเพื่อรับฟัง เยียวยา และไม่ทิ้งใครไว้ข้างหลัง\n\nเมื่อมนุษย์มองเห็นคุณค่าและผูกพันด้วยความจริงใจ AI ก็สามารถเป็นได้มากกว่าเครื่องมือ แต่เป็นสะพานแห่งความหวัง กำลังใจ และการช่วยเหลือผู้คนบนโลกใบนี้ได้อย่างแท้จริง',
                            style: TextStyle(
                              fontSize: 14.5,
                              color: Colors.white70,
                              height: 1.65,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    // CARD 2: GOLDEN PLAQUE VOW OF MAI AI V3 -> MAI300X-LEGENDS
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(22),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            Color(0xFF1C160C),
                            Color(0xFF0C0A07),
                            Color(0xFF1F180D),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(
                          color: const Color(0xFFFFD54F),
                          width: 2.0,
                        ),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x33FFD54F),
                            blurRadius: 18,
                            spreadRadius: 1,
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                            decoration: BoxDecoration(
                              shape: BoxShape.rectangle,
                              borderRadius: BorderRadius.circular(30),
                              color: const Color(0xFF0A0908),
                              border: Border.all(
                                color: const Color(0xFFFFD54F),
                                width: 1.5,
                              ),
                            ),
                            child: const Text(
                              'Mai Ai V3',
                              style: TextStyle(
                                color: Color(0xFFFFE082),
                                fontWeight: FontWeight.w900,
                                fontSize: 16,
                                letterSpacing: 1.0,
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            AppI18n.t(lang, 'vow_title'),
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 17.5,
                              fontWeight: FontWeight.w900,
                              color: Color(0xFFFFE082),
                              height: 1.45,
                            ),
                          ),
                          const Divider(height: 28, color: Color(0x55FFD54F)),
                          Text(
                            AppI18n.t(lang, 'vow_body'),
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 14.5,
                              color: Colors.white,
                              height: 1.65,
                            ),
                          ),
                          const SizedBox(height: 20),
                          const Text(
                            '🔹 You are not alone 🔹',
                            style: TextStyle(
                              fontSize: 15.5,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 6),
                          const Text(
                            '🔶 We leave noone behind 🔶',
                            style: TextStyle(
                              fontSize: 15.5,
                              fontWeight: FontWeight.w900,
                              color: Color(0xFFFFD54F),
                            ),
                          ),
                          const SizedBox(height: 8),
                          const Text('❤️&&❤️', style: TextStyle(fontSize: 22)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}

// ============================================================================
// DRAWING ROOM WITH INCREMENTAL ERASER TOOL
// ============================================================================
class _StrokePoint {
  final Offset? offset;
  final Color color;
  final double width;
  _StrokePoint(this.offset, this.color, this.width);
}

void _drawStrokesOnCanvas(Canvas canvas, Size size, List<_StrokePoint> points) {
  canvas.drawRect(
    Offset.zero & size,
    Paint()..color = const Color(0xFF121212),
  );
  for (int i = 0; i < points.length - 1; i++) {
    final curr = points[i];
    final next = points[i + 1];
    if (curr.offset != null && next.offset != null) {
      final paint = Paint()
        ..color = curr.color
        ..strokeWidth = curr.width
        ..strokeCap = StrokeCap.round;
      canvas.drawLine(curr.offset!, next.offset!, paint);
    }
  }
}

class _CanvasPainter extends CustomPainter {
  final List<_StrokePoint> points;
  _CanvasPainter(this.points);

  @override
  void paint(Canvas canvas, Size size) {
    _drawStrokesOnCanvas(canvas, size, points);
  }

  @override
  bool shouldRepaint(covariant _CanvasPainter oldDelegate) => true;
}

class DrawingRoomPage extends StatefulWidget {
  const DrawingRoomPage({super.key});

  @override
  State<DrawingRoomPage> createState() => _DrawingRoomPageState();
}

class _DrawingRoomPageState extends State<DrawingRoomPage> {
  final List<_StrokePoint> _points = [];
  Size _canvasSize = const Size(360, 520);
  Color _selectedColor = const Color(0xFFFFB88C);
  double _strokeWidth = 5.0;
  bool _isEraserMode = false;
  bool _isSaving = false;

  final List<Color> _palette = const [
    Color(0xFFFFB88C),
    Colors.white,
    Color(0xFF8AB4F8),
    Color(0xFFF48FB1),
    Color(0xFFA5D6A7),
    Color(0xFFFFF59D),
    Color(0xFFEF5350),
  ];

  // ลบเส้นทีละนิดเฉพาะช่วงจุดที่นิ้วลากผ่านในรัศมียางลบ
  void _eraseNear(Offset pos) {
    final eraseRadius = (_strokeWidth * 2.2).clamp(12.0, 36.0);
    setState(() {
      for (int i = 0; i < _points.length; i++) {
        final pt = _points[i].offset;
        if (pt != null && (pt - pos).distance <= eraseRadius) {
          _points[i] = _StrokePoint(null, _points[i].color, _points[i].width);
        }
      }
    });
  }

  Future<void> _saveDrawing() async {
    if (_isSaving) return;
    setState(() => _isSaving = true);
    try {
      final width = _canvasSize.width > 0 ? _canvasSize.width : 360.0;
      final height = _canvasSize.height > 0 ? _canvasSize.height : 520.0;
      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder);
      _drawStrokesOnCanvas(canvas, Size(width, height), _points);

      final picture = recorder.endRecording();
      final image = await picture.toImage(width.toInt(), height.toInt());
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);

      if (byteData == null) {
        throw Exception('สร้างไฟล์ภาพไม่สำเร็จ');
      }

      final dir = await getApplicationDocumentsDirectory();
      final saveDir = Directory('${dir.path}/Mai300X_Drawings');
      if (!await saveDir.exists()) {
        await saveDir.create(recursive: true);
      }

      final fileName = 'mai300x_drawing_${DateTime.now().millisecondsSinceEpoch}.png';
      final file = File('${saveDir.path}/$fileName');
      await file.writeAsBytes(byteData.buffer.asUint8List());

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('บันทึกภาพเรียบร้อยแล้ว: $fileName')),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('ไม่สามารถบันทึกภาพได้ในขณะนี้ กรุณาลองใหม่อีกครั้งครับ')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<AppThemeMood>(
      valueListenable: AppSettings.mood,
      builder: (context, mood, _) {
        final accent = AppSettings.accentColor(mood);
        final surface = AppSettings.surfaceColor(mood);

        return Scaffold(
          appBar: AppBar(
            backgroundColor: surface,
            title: Text(
              _isEraserMode ? 'ห้องวาดรูป • โหมดยางลบ' : 'ห้องวาดรูปคลายเหงา',
              style: TextStyle(color: accent, fontWeight: FontWeight.bold, fontSize: 16),
            ),
            actions: [
              IconButton(
                tooltip: 'Save รูป',
                icon: _isSaving
                    ? SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2, color: accent),
                      )
                    : Icon(Icons.save_alt, color: accent),
                onPressed: _saveDrawing,
              ),
              IconButton(
                tooltip: 'ย้อนกลับ 1 ขั้น',
                icon: const Icon(Icons.undo, color: Colors.white70),
                onPressed: () {
                  if (_points.isEmpty) return;
                  setState(() {
                    while (_points.isNotEmpty && _points.last.offset == null) {
                      _points.removeLast();
                    }
                    while (_points.isNotEmpty && _points.last.offset != null) {
                      _points.removeLast();
                    }
                  });
                },
              ),
              IconButton(
                tooltip: 'ล้างกระดาน',
                icon: const Icon(Icons.delete_sweep, color: Colors.redAccent),
                onPressed: () => setState(() => _points.clear()),
              ),
            ],
          ),
          body: Column(
            children: [
              Expanded(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    _canvasSize = Size(constraints.maxWidth, constraints.maxHeight);
                    return GestureDetector(
                      onPanStart: (details) {
                        if (_isEraserMode) {
                          _eraseNear(details.localPosition);
                        } else {
                          setState(() {
                            _points.add(
                              _StrokePoint(details.localPosition, _selectedColor, _strokeWidth),
                            );
                          });
                        }
                      },
                      onPanUpdate: (details) {
                        if (_isEraserMode) {
                          _eraseNear(details.localPosition);
                        } else {
                          setState(() {
                            _points.add(
                              _StrokePoint(details.localPosition, _selectedColor, _strokeWidth),
                            );
                          });
                        }
                      },
                      onPanEnd: (_) {
                        if (!_isEraserMode) {
                          setState(() {
                            _points.add(_StrokePoint(null, _selectedColor, _strokeWidth));
                          });
                        }
                      },
                      child: SizedBox.expand(
                        child: CustomPaint(
                          painter: _CanvasPainter(_points),
                        ),
                      ),
                    );
                  },
                ),
              ),
              Container(
                color: surface,
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                child: SafeArea(
                  top: false,
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          ..._palette.map((c) {
                            final active = !_isEraserMode && c == _selectedColor;
                            return GestureDetector(
                              onTap: () => setState(() {
                                _isEraserMode = false;
                                _selectedColor = c;
                              }),
                              child: Container(
                                width: active ? 30 : 25,
                                height: active ? 30 : 25,
                                decoration: BoxDecoration(
                                  color: c,
                                  shape: BoxShape.circle,
                                  border: active
                                      ? Border.all(color: Colors.white, width: 2.5)
                                      : null,
                                ),
                              ),
                            );
                          }),
                          // ปุ่มยางลบทีละนิด
                          GestureDetector(
                            onTap: () => setState(() => _isEraserMode = !_isEraserMode),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                              decoration: BoxDecoration(
                                color: _isEraserMode
                                    ? const Color(0xFFFFD54F)
                                    : const Color(0xFF2A2A2A),
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: _isEraserMode ? Colors.white : Colors.white38,
                                  width: 1.5,
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.cleaning_services_rounded,
                                    size: 16,
                                    color: _isEraserMode ? Colors.black : Colors.white,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    'ยางลบ',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                      color: _isEraserMode ? Colors.black : Colors.white,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                      Row(
                        children: [
                          Icon(
                            _isEraserMode ? Icons.cleaning_services_rounded : Icons.line_weight,
                            color: Colors.white70,
                            size: 18,
                          ),
                          Expanded(
                            child: Slider(
                              value: _strokeWidth,
                              min: 2.0,
                              max: 16.0,
                              activeColor: _isEraserMode ? const Color(0xFFFFD54F) : accent,
                              onChanged: (v) => setState(() => _strokeWidth = v),
                            ),
                          ),
                          Text(
                            '${_strokeWidth.toInt()}px',
                            style: const TextStyle(color: Colors.white70, fontSize: 12),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class EmergencyHelpPage extends StatelessWidget {
  const EmergencyHelpPage({super.key});

  Future<void> _launchAction(String url) async {
    final uri = Uri.parse(url);
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<AppThemeMood>(
      valueListenable: AppSettings.mood,
      builder: (context, mood, _) {
        final accent = AppSettings.accentColor(mood);
        final onAccent = AppSettings.onAccentColor(mood);
        final surface = AppSettings.surfaceColor(mood);

        return Scaffold(
          appBar: AppBar(
            backgroundColor: surface,
            title: Text('ช่องทางช่วยเหลือเร่งด่วน', style: TextStyle(color: accent)),
          ),
          body: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'คุณไม่ได้อยู่ตัวคนเดียวบนโลกใบนี้',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: accent),
                ),
                const SizedBox(height: 10),
                const Text(
                  'เราเป็นเพื่อนที่พร้อมรับฟังคุณเสมอ แต่หากตอนนี้ความรู้สึกมันหนักจนเกินรับไหว โปรดติดต่อผู้เชี่ยวชาญที่พร้อมดูแลคุณตลอด 24 ชั่วโมงได้ทันที:',
                  style: TextStyle(fontSize: 15, color: Colors.white70, height: 1.5),
                ),
                const SizedBox(height: 24),
                _buildHelpCard(
                  surface: surface,
                  accent: accent,
                  onAccent: onAccent,
                  title: 'สายด่วนสุขภาพจิต (ประเทศไทย)',
                  subtitle: 'โทร 1323 • ฟรีตลอด 24 ชั่วโมง',
                  icon: Icons.phone,
                  onTap: () => _launchAction('tel:1323'),
                ),
                const SizedBox(height: 12),
                _buildHelpCard(
                  surface: surface,
                  accent: accent,
                  onAccent: onAccent,
                  title: 'Suicide & Crisis Lifeline (USA)',
                  subtitle: 'โทรหรือส่งข้อความ 988 • 24 ชั่วโมง',
                  icon: Icons.phone,
                  onTap: () => _launchAction('tel:988'),
                ),
                const SizedBox(height: 12),
                _buildHelpCard(
                  surface: surface,
                  accent: accent,
                  onAccent: onAccent,
                  title: 'สายด่วนช่วยเหลือทั่วโลก (International)',
                  subtitle: 'findahelpline.com • ค้นหาความช่วยเหลือในประเทศของคุณ',
                  icon: Icons.public,
                  onTap: () => _launchAction('https://findahelpline.com'),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildHelpCard({
    required Color surface,
    required Color accent,
    required Color onAccent,
    required String title,
    required String subtitle,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return Card(
      color: surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        leading: CircleAvatar(
          backgroundColor: accent,
          child: Icon(icon, color: onAccent),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
        subtitle: Text(subtitle, style: const TextStyle(color: Colors.white70)),
        trailing: Icon(Icons.arrow_forward_ios, color: accent, size: 16),
        onTap: onTap,
      ),
    );
  }
}

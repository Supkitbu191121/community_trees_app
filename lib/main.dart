import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'api_service.dart';
import 'models.dart';

void main() {
  runApp(const CommunityTreesApp());
}

// ชุดสีพาสเทลอบอุ่นสไตล์ Cozy Cat & Botanical Garden
class CuteColors {
  static const Color creamBg = Color(0xFFFFFDF7);
  static const Color cardWhite = Color(0xFFFFFFFF);
  static const Color matchaDark = Color(0xFF2D6A4F);
  static const Color matcha = Color(0xFF52B788);
  static const Color matchaSoft = Color(0xFFE6F6EC);
  static const Color peach = Color(0xFFFF8FA3);
  static const Color peachSoft = Color(0xFFFFF0F3);
  static const Color butter = Color(0xFFFFD166);
  static const Color butterSoft = Color(0xFFFFF8E1);
  static const Color catCream = Color(0xFFFFF3D6);
  static const Color catOrange = Color(0xFFF4A261);
  static const Color skySoft = Color(0xFFE0F2FE);
  static const Color skyText = Color(0xFF0369A1);
  static const Color cocoaText = Color(0xFF4A3B32);
  static const Color cocoaMuted = Color(0xFF8C7A6B);
  static const Color borderSoft = Color(0xFFEDE4D8);
}

// ข้อมูลส่งกลับจากหน้าลงทะเบียนต้นไม้ใหม่ (ข้อมูลต้นไม้ + รูปที่เลือกจากเครื่อง)
class CreateTreeResult {
  const CreateTreeResult({required this.tree, this.imageBytes});
  final TreeItem tree;
  final Uint8List? imageBytes;
}

class CommunityTreesApp extends StatelessWidget {
  const CommunityTreesApp({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: CuteColors.matcha,
      primary: CuteColors.matchaDark,
      surface: CuteColors.creamBg,
    );

    return MaterialApp(
      title: 'สวนต้นไม้ของเจ้าเหมียว',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: colorScheme,
        scaffoldBackgroundColor: CuteColors.creamBg,
        appBarTheme: const AppBarTheme(
          backgroundColor: CuteColors.creamBg,
          foregroundColor: CuteColors.cocoaText,
          elevation: 0,
          scrolledUnderElevation: 0,
          surfaceTintColor: Colors.transparent,
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: CuteColors.cardWhite,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(22),
            borderSide:
                const BorderSide(color: CuteColors.borderSoft, width: 1.5),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(22),
            borderSide:
                const BorderSide(color: CuteColors.borderSoft, width: 1.5),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(22),
            borderSide: const BorderSide(color: CuteColors.matcha, width: 2),
          ),
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            backgroundColor: CuteColors.matchaDark,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 15),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(24),
            ),
            textStyle: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 15,
            ),
          ),
        ),
      ),
      home: const MainShellPage(),
    );
  }
}

// ============================================================================
// วิดเจ็ตวาดรูปการ์ตูนน้องแมวน่ารักๆ
// ============================================================================

class CuteCatMascot extends StatelessWidget {
  const CuteCatMascot({
    super.key,
    this.size = 54,
    this.furColor = CuteColors.catCream,
    this.isSad = false,
    this.withSprout = true,
  });

  final double size;
  final Color furColor;
  final bool isSad;
  final bool withSprout;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _CuteCatPainter(
          furColor: furColor,
          isSad: isSad,
          withSprout: withSprout,
        ),
      ),
    );
  }
}

class _CuteCatPainter extends CustomPainter {
  _CuteCatPainter({
    required this.furColor,
    required this.isSad,
    required this.withSprout,
  });

  final Color furColor;
  final bool isSad;
  final bool withSprout;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final outline = Paint()
      ..color = CuteColors.cocoaText
      ..style = PaintingStyle.stroke
      ..strokeWidth = (w * 0.038).clamp(1.4, 2.8)
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final furPaint = Paint()
      ..color = furColor
      ..style = PaintingStyle.fill;

    final innerEarPaint = Paint()
      ..color = const Color(0xFFFFB3C1)
      ..style = PaintingStyle.fill;

    // หูแมวซ้าย-ขวา
    final leftEar = Path()
      ..moveTo(w * 0.20, h * 0.44)
      ..lineTo(w * 0.16, h * 0.16)
      ..lineTo(w * 0.40, h * 0.30)
      ..close();

    final rightEar = Path()
      ..moveTo(w * 0.80, h * 0.44)
      ..lineTo(w * 0.84, h * 0.16)
      ..lineTo(w * 0.60, h * 0.30)
      ..close();

    canvas.drawPath(leftEar, furPaint);
    canvas.drawPath(leftEar, outline);
    canvas.drawPath(rightEar, furPaint);
    canvas.drawPath(rightEar, outline);

    final leftInner = Path()
      ..moveTo(w * 0.23, h * 0.40)
      ..lineTo(w * 0.20, h * 0.22)
      ..lineTo(w * 0.35, h * 0.31)
      ..close();
    final rightInner = Path()
      ..moveTo(w * 0.77, h * 0.40)
      ..lineTo(w * 0.80, h * 0.22)
      ..lineTo(w * 0.65, h * 0.31)
      ..close();
    canvas.drawPath(leftInner, innerEarPaint);
    canvas.drawPath(rightInner, innerEarPaint);

    // หัวแมวกลมป้อม
    final headRect = Rect.fromLTWH(w * 0.13, h * 0.26, w * 0.74, h * 0.62);
    final headRRect =
        RRect.fromRectAndRadius(headRect, Radius.circular(w * 0.34));
    canvas.drawRRect(headRRect, furPaint);
    canvas.drawRRect(headRRect, outline);

    // ลายหน้าผากสีส้มอ่อน
    final stripePaint = Paint()
      ..color = CuteColors.catOrange.withAlpha(140)
      ..style = PaintingStyle.stroke
      ..strokeWidth = (w * 0.032).clamp(1.2, 2.4)
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
        Offset(w * 0.50, h * 0.29), Offset(w * 0.50, h * 0.37), stripePaint);
    canvas.drawLine(
        Offset(w * 0.43, h * 0.30), Offset(w * 0.44, h * 0.36), stripePaint);
    canvas.drawLine(
        Offset(w * 0.57, h * 0.30), Offset(w * 0.56, h * 0.36), stripePaint);

    // ต้นกล้าเล็กๆ บนหัวแมว
    if (withSprout) {
      final stemPaint = Paint()
        ..color = CuteColors.matchaDark
        ..style = PaintingStyle.stroke
        ..strokeWidth = (w * 0.035).clamp(1.4, 2.5)
        ..strokeCap = StrokeCap.round;
      canvas.drawLine(
          Offset(w * 0.50, h * 0.26), Offset(w * 0.50, h * 0.12), stemPaint);

      final leafPaint = Paint()
        ..color = CuteColors.matcha
        ..style = PaintingStyle.fill;
      final leftLeaf = Path()
        ..moveTo(w * 0.50, h * 0.15)
        ..quadraticBezierTo(w * 0.34, h * 0.05, w * 0.36, h * 0.17)
        ..quadraticBezierTo(w * 0.43, h * 0.20, w * 0.50, h * 0.15);
      final rightLeaf = Path()
        ..moveTo(w * 0.50, h * 0.13)
        ..quadraticBezierTo(w * 0.66, h * 0.03, w * 0.64, h * 0.15)
        ..quadraticBezierTo(w * 0.57, h * 0.18, w * 0.50, h * 0.13);
      canvas.drawPath(leftLeaf, leafPaint);
      canvas.drawPath(rightLeaf, leafPaint);
    }

    // แก้มชมพู
    final blushPaint = Paint()
      ..color = const Color(0xFFFF8FA3).withAlpha(110)
      ..style = PaintingStyle.fill;
    canvas.drawOval(
        Rect.fromCenter(
            center: Offset(w * 0.27, h * 0.63),
            width: w * 0.14,
            height: h * 0.08),
        blushPaint);
    canvas.drawOval(
        Rect.fromCenter(
            center: Offset(w * 0.73, h * 0.63),
            width: w * 0.14,
            height: h * 0.08),
        blushPaint);

    // ดวงตา
    if (isSad) {
      canvas.drawLine(
          Offset(w * 0.30, h * 0.50), Offset(w * 0.39, h * 0.55), outline);
      canvas.drawLine(
          Offset(w * 0.39, h * 0.55), Offset(w * 0.30, h * 0.60), outline);
      canvas.drawLine(
          Offset(w * 0.70, h * 0.50), Offset(w * 0.61, h * 0.55), outline);
      canvas.drawLine(
          Offset(w * 0.61, h * 0.55), Offset(w * 0.70, h * 0.60), outline);
    } else {
      canvas.drawArc(
        Rect.fromCenter(
            center: Offset(w * 0.35, h * 0.56),
            width: w * 0.13,
            height: h * 0.11),
        math.pi,
        math.pi,
        false,
        outline,
      );
      canvas.drawArc(
        Rect.fromCenter(
            center: Offset(w * 0.65, h * 0.56),
            width: w * 0.13,
            height: h * 0.11),
        math.pi,
        math.pi,
        false,
        outline,
      );
    }

    // จมูกชมพูและปากรูปตัว w
    final nosePaint = Paint()
      ..color = const Color(0xFFFF758F)
      ..style = PaintingStyle.fill;
    final nose = Path()
      ..moveTo(w * 0.47, h * 0.61)
      ..lineTo(w * 0.53, h * 0.61)
      ..lineTo(w * 0.50, h * 0.65)
      ..close();
    canvas.drawPath(nose, nosePaint);

    final mouth = Path()
      ..moveTo(w * 0.43, h * 0.68)
      ..quadraticBezierTo(w * 0.465, h * 0.73, w * 0.50, h * 0.67)
      ..quadraticBezierTo(w * 0.535, h * 0.73, w * 0.57, h * 0.68);
    canvas.drawPath(mouth, outline);

    // หนวดแมว
    final whiskerPaint = Paint()
      ..color = CuteColors.cocoaText.withAlpha(170)
      ..style = PaintingStyle.stroke
      ..strokeWidth = (w * 0.025).clamp(1.0, 1.8)
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
        Offset(w * 0.07, h * 0.56), Offset(w * 0.19, h * 0.59), whiskerPaint);
    canvas.drawLine(
        Offset(w * 0.07, h * 0.65), Offset(w * 0.19, h * 0.64), whiskerPaint);
    canvas.drawLine(
        Offset(w * 0.93, h * 0.56), Offset(w * 0.81, h * 0.59), whiskerPaint);
    canvas.drawLine(
        Offset(w * 0.93, h * 0.65), Offset(w * 0.81, h * 0.64), whiskerPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class CatEarsTab extends StatelessWidget {
  const CatEarsTab({
    super.key,
    this.width = 76,
    this.height = 18,
    this.earColor = CuteColors.cardWhite,
  });

  final double width;
  final double height;
  final Color earColor;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: height,
      child: CustomPaint(
        painter: _CatEarsTabPainter(earColor: earColor),
      ),
    );
  }
}

class _CatEarsTabPainter extends CustomPainter {
  _CatEarsTabPainter({required this.earColor});
  final Color earColor;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final fill = Paint()
      ..color = earColor
      ..style = PaintingStyle.fill;
    final border = Paint()
      ..color = CuteColors.borderSoft
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..strokeJoin = StrokeJoin.round;
    final inner = Paint()
      ..color = const Color(0xFFFFCCD5)
      ..style = PaintingStyle.fill;

    final left = Path()
      ..moveTo(w * 0.06, h)
      ..lineTo(w * 0.20, h * 0.10)
      ..lineTo(w * 0.38, h);
    canvas.drawPath(left, fill);
    canvas.drawPath(left, border);

    final leftIn = Path()
      ..moveTo(w * 0.13, h)
      ..lineTo(w * 0.21, h * 0.38)
      ..lineTo(w * 0.31, h);
    canvas.drawPath(leftIn, inner);

    final right = Path()
      ..moveTo(w * 0.62, h)
      ..lineTo(w * 0.80, h * 0.10)
      ..lineTo(w * 0.94, h);
    canvas.drawPath(right, fill);
    canvas.drawPath(right, border);

    final rightIn = Path()
      ..moveTo(w * 0.69, h)
      ..lineTo(w * 0.79, h * 0.38)
      ..lineTo(w * 0.87, h);
    canvas.drawPath(rightIn, inner);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class PawBackdropPainter extends CustomPainter {
  PawBackdropPainter({required this.color});
  final Color color;

  void _drawPaw(Canvas canvas, Offset center, double r, double angleRad) {
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(angleRad);

    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    canvas.drawOval(
        Rect.fromCenter(center: Offset.zero, width: r * 1.4, height: r * 1.1),
        paint);
    canvas.drawCircle(Offset(-r * 0.68, -r * 0.55), r * 0.28, paint);
    canvas.drawCircle(Offset(-r * 0.24, -r * 0.82), r * 0.30, paint);
    canvas.drawCircle(Offset(r * 0.24, -r * 0.82), r * 0.30, paint);
    canvas.drawCircle(Offset(r * 0.68, -r * 0.55), r * 0.28, paint);

    canvas.restore();
  }

  @override
  void paint(Canvas canvas, Size size) {
    _drawPaw(canvas, Offset(size.width * 0.88, size.height * 0.28), 11, -0.35);
    _drawPaw(canvas, Offset(size.width * 0.76, size.height * 0.75), 9, 0.25);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ============================================================================
// หน้าจอหลักของแอป (MainShellPage)
// ============================================================================

class MainShellPage extends StatefulWidget {
  const MainShellPage({super.key});

  @override
  State<MainShellPage> createState() => _MainShellPageState();
}

class _MainShellPageState extends State<MainShellPage> {
  final BuTreeApiService _api = BuTreeApiService();
  final TextEditingController _searchController = TextEditingController();

  int _currentTab = 0;
  bool _isLoading = true;
  String? _errorMessage;

  List<TreeItem> _trees = [];
  Map<String, SpeciesItem> _speciesMap = {};
  Map<String, VolunteerItem> _volunteerMap = {};

  String _selectedHealthFilter = 'all';
  Set<String> _pinnedTreeIds = {};
  Map<String, Uint8List> _localTreeImages = {};

  @override
  void initState() {
    super.initState();
    _loadLocalData();
    _loadAllData();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // โหลดรายการปักหมุดและรูปภาพที่ผู้ใช้เลือกจากเครื่อง (Local Storage)
  Future<void> _loadLocalData() async {
    final prefs = await SharedPreferences.getInstance();
    final savedPins = prefs.getStringList('pinned_tree_ids') ?? [];
    final loadedImages = <String, Uint8List>{};

    for (final key in prefs.getKeys()) {
      if (key.startsWith('local_tree_image_')) {
        final treeId = key.substring('local_tree_image_'.length);
        final b64 = prefs.getString(key);
        if (b64 != null && b64.isNotEmpty) {
          try {
            loadedImages[treeId] = base64Decode(b64);
          } catch (_) {}
        }
      }
    }

    if (mounted) {
      setState(() {
        _pinnedTreeIds = savedPins.toSet();
        _localTreeImages = loadedImages;
      });
    }
  }

  Future<bool> _saveLocalTreeImage(String treeId, Uint8List? bytes) async {
    final prefs = await SharedPreferences.getInstance();
    final key = 'local_tree_image_$treeId';
    if (bytes == null) {
      await prefs.remove(key);
      if (mounted) {
        setState(() => _localTreeImages.remove(treeId));
      }
      return true;
    }
    try {
      final encoded = base64Encode(bytes);
      await prefs.setString(key, encoded);
      if (mounted) {
        setState(() => _localTreeImages[treeId] = bytes);
      }
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<void> _togglePinTree(String treeId) async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      if (_pinnedTreeIds.contains(treeId)) {
        _pinnedTreeIds.remove(treeId);
      } else {
        _pinnedTreeIds.add(treeId);
      }
    });
    await prefs.setStringList('pinned_tree_ids', _pinnedTreeIds.toList());
  }

  Future<void> _loadAllData({String search = ''}) async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final results = await Future.wait([
        _api.fetchTrees(search: search),
        _api.fetchSpecies(),
        _api.fetchVolunteers(),
      ]);

      final trees = results[0] as List<TreeItem>;
      final speciesList = results[1] as List<SpeciesItem>;
      final volunteerList = results[2] as List<VolunteerItem>;

      if (!mounted) return;
      setState(() {
        _trees = trees;
        _speciesMap = {for (final s in speciesList) s.id: s};
        _volunteerMap = {for (final v in volunteerList) v.id: v};
        _isLoading = false;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
      });
    } on FormatException catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'รูปแบบข้อมูลจาก API ไม่ถูกต้อง: ${e.message}';
        _isLoading = false;
      });
    } on TimeoutException {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'หมดเวลารอการตอบกลับจาก API (Timeout) กรุณาลองใหม่';
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'เชื่อมต่อเซิร์ฟเวอร์ไม่สำเร็จ กรุณาตรวจสอบอินเทอร์เน็ต';
        _isLoading = false;
      });
    }
  }

  List<TreeItem> get _filteredTrees {
    if (_selectedHealthFilter == 'all') return _trees;
    return _trees.where((t) => t.healthStatus == _selectedHealthFilter).toList();
  }

  String _healthLabel(String status) {
    switch (status) {
      case 'healthy':
        return '😻 สุขภาพดี';
      case 'needs_pruning':
        return '✂️ ต้องตัดแต่งกิ่ง';
      case 'needs_inspection':
        return '😿 ต้องตรวจสอบ';
      default:
        return status;
    }
  }

  Color _healthColor(String status) {
    switch (status) {
      case 'healthy':
        return const Color(0xFF15803D);
      case 'needs_pruning':
        return const Color(0xFFB45309);
      case 'needs_inspection':
        return const Color(0xFFBE123C);
      default:
        return CuteColors.cocoaText;
    }
  }

  Color _healthBgColor(String status) {
    switch (status) {
      case 'healthy':
        return const Color(0xFFDCFCE7);
      case 'needs_pruning':
        return const Color(0xFFFEF3C7);
      case 'needs_inspection':
        return const Color(0xFFFFE4E6);
      default:
        return CuteColors.butterSoft;
    }
  }

  Future<void> _openCreateTreeForm() async {
    final result = await Navigator.push<CreateTreeResult>(
      context,
      MaterialPageRoute(
        builder: (_) => CreateTreePage(
          api: _api,
          speciesList: _speciesMap.values.toList(),
          volunteerList: _volunteerMap.values.toList(),
        ),
      ),
    );
    if (result != null) {
      bool imageSaved = true;
      if (result.imageBytes != null) {
        imageSaved =
            await _saveLocalTreeImage(result.tree.id, result.imageBytes);
      }
      await _loadAllData(search: _searchController.text);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            behavior: SnackBarBehavior.floating,
            backgroundColor: CuteColors.matchaDark,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
            content: Text(
              imageSaved
                  ? '🐾 เมี๊ยว! เพิ่ม "${result.tree.title}" เรียบร้อยแล้ว'
                  : 'เพิ่ม "${result.tree.title}" แล้ว (แต่ไฟล์รูปใหญ่เกินพื้นที่เก็บในเบราว์เซอร์)',
            ),
          ),
        );
      }
    }
  }

  Future<void> _openTreeDetail(TreeItem tree) async {
    final result = await Navigator.push<Object>(
      context,
      MaterialPageRoute(
        builder: (_) => TreeDetailPage(
          api: _api,
          tree: tree,
          species: _speciesMap[tree.speciesId],
          volunteer: _volunteerMap[tree.volunteerId],
          isPinned: _pinnedTreeIds.contains(tree.id),
          onTogglePin: () => _togglePinTree(tree.id),
          localImageBytes: _localTreeImages[tree.id],
          onImageChanged: (bytes) => _saveLocalTreeImage(tree.id, bytes),
        ),
      ),
    );
    if (result != null) {
      await _loadAllData(search: _searchController.text);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1040),
            child: Column(
              children: [
                _buildCatHeader(),
                Expanded(child: _buildBody()),
              ],
            ),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openCreateTreeForm,
        backgroundColor: CuteColors.matchaDark,
        foregroundColor: Colors.white,
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
        icon: const Icon(Icons.pets_rounded),
        label: const Text(
          'ลงทะเบียนต้นไม้',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      bottomNavigationBar: _buildFloatingBottomBar(),
    );
  }

  Widget _buildCatHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(left: 26),
            child: CatEarsTab(width: 72, height: 15),
          ),
          Container(
            decoration: BoxDecoration(
              color: CuteColors.cardWhite,
              borderRadius: BorderRadius.circular(28),
              border: Border.all(color: CuteColors.borderSoft, width: 1.5),
              boxShadow: [
                BoxShadow(
                  color: CuteColors.catOrange.withAlpha(28),
                  blurRadius: 14,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: CustomPaint(
              painter: PawBackdropPainter(
                color: CuteColors.catOrange.withAlpha(22),
              ),
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                child: Row(
                  children: [
                    const CuteCatMascot(size: 50),
                    const SizedBox(width: 10),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'สวนต้นไม้ของเจ้าเหมียว 🐾',
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                              color: CuteColors.cocoaText,
                            ),
                          ),
                          Text(
                            'Cat & Community Tree Garden',
                            style: TextStyle(
                              fontSize: 11.5,
                              color: CuteColors.cocoaMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 11, vertical: 6),
                      decoration: BoxDecoration(
                        color: CuteColors.butterSoft,
                        borderRadius: BorderRadius.circular(20),
                        border:
                            Border.all(color: CuteColors.butter, width: 1.2),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text('🐱', style: TextStyle(fontSize: 12)),
                          SizedBox(width: 5),
                          Text(
                            BuTreeApiService.teamId,
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.bold,
                              color: CuteColors.cocoaText,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 6),
                    Material(
                      color: CuteColors.matchaSoft,
                      borderRadius: BorderRadius.circular(16),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(16),
                        onTap: () =>
                            _loadAllData(search: _searchController.text),
                        child: const Padding(
                          padding: EdgeInsets.all(8),
                          child: Icon(
                            Icons.refresh_rounded,
                            color: CuteColors.matchaDark,
                            size: 20,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFloatingBottomBar() {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
        child: Center(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 540),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
              decoration: BoxDecoration(
                color: CuteColors.cardWhite,
                borderRadius: BorderRadius.circular(32),
                border: Border.all(color: CuteColors.borderSoft, width: 1.5),
                boxShadow: [
                  BoxShadow(
                    color: CuteColors.cocoaText.withAlpha(20),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _navPill(0, Icons.park_rounded, 'สำรวจต้นไม้'),
                  _navPill(1, Icons.pie_chart_rounded, 'สรุปรายชุมชน'),
                  _navPill(
                    2,
                    Icons.pets_rounded,
                    'โปรดของเหมียว (${_pinnedTreeIds.length})',
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _navPill(int index, IconData icon, String label) {
    final selected = _currentTab == index;
    return GestureDetector(
      onTap: () => setState(() => _currentTab = index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        decoration: BoxDecoration(
          color: selected
              ? (index == 2 ? CuteColors.peachSoft : CuteColors.matchaSoft)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 20,
              color: selected
                  ? (index == 2 ? CuteColors.peach : CuteColors.matchaDark)
                  : CuteColors.cocoaMuted,
            ),
            if (selected) ...[
              const SizedBox(width: 6),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.bold,
                  color: CuteColors.cocoaText,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CuteCatMascot(size: 84),
            SizedBox(height: 12),
            CircularProgressIndicator(color: CuteColors.matcha),
            SizedBox(height: 12),
            Text(
              'เจ้าเหมียวกำลังวิ่งไปสำรวจต้นไม้ในสวน... 🐾',
              style: TextStyle(
                color: CuteColors.cocoaMuted,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      );
    }

    if (_errorMessage != null) {
      return Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Container(
            margin: const EdgeInsets.all(24),
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: CuteColors.cardWhite,
              borderRadius: BorderRadius.circular(28),
              border: Border.all(color: CuteColors.peach, width: 1.5),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const CuteCatMascot(
                  size: 80,
                  furColor: CuteColors.peachSoft,
                  isSad: true,
                  withSprout: false,
                ),
                const SizedBox(height: 10),
                const Text(
                  'เมี๊ยว... โหลดข้อมูลไม่สำเร็จ',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: CuteColors.cocoaText,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  _errorMessage!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: CuteColors.cocoaMuted),
                ),
                const SizedBox(height: 18),
                FilledButton.icon(
                  onPressed: () =>
                      _loadAllData(search: _searchController.text),
                  icon: const Icon(Icons.refresh_rounded),
                  label: const Text('เรียกเหมียวลองใหม่'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    switch (_currentTab) {
      case 0:
        return _buildExploreTab();
      case 1:
        return _buildCommunitySummaryTab();
      case 2:
        return _buildPinnedTab();
      default:
        return _buildExploreTab();
    }
  }

  Widget _buildExploreTab() {
    final visibleTrees = _filteredTrees;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 6, 16, 8),
          child: Column(
            children: [
              TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: 'ค้นหาชื่อต้นไม้ เช่น ราชพฤกษ์, ประดู่... 🐱',
                  hintStyle: const TextStyle(
                      color: CuteColors.cocoaMuted, fontSize: 14),
                  prefixIcon: const Icon(Icons.search_rounded,
                      color: CuteColors.matcha),
                  suffixIcon: _searchController.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.cancel_rounded,
                              color: CuteColors.cocoaMuted),
                          onPressed: () {
                            _searchController.clear();
                            _loadAllData();
                          },
                        )
                      : null,
                ),
                onSubmitted: (value) => _loadAllData(search: value),
              ),
              const SizedBox(height: 10),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _buildFilterPill('all', '🐾 ทั้งหมด (${_trees.length})'),
                    const SizedBox(width: 8),
                    _buildFilterPill('healthy', '😻 สุขภาพดี'),
                    const SizedBox(width: 8),
                    _buildFilterPill('needs_pruning', '✂️ ต้องตัดแต่งกิ่ง'),
                    const SizedBox(width: 8),
                    _buildFilterPill('needs_inspection', '😿 ต้องตรวจสอบ'),
                  ],
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: visibleTrees.isEmpty
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const CuteCatMascot(size: 76, withSprout: false),
                      const SizedBox(height: 8),
                      const Text(
                        'เหมียวหาต้นไม้ที่ต้องการไม่เจอเลย',
                        style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: CuteColors.cocoaText),
                      ),
                      const SizedBox(height: 12),
                      OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20)),
                        ),
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _selectedHealthFilter = 'all');
                          _loadAllData();
                        },
                        icon: const Icon(Icons.refresh_rounded),
                        label: const Text('แสดงต้นไม้ทั้งหมด'),
                      ),
                    ],
                  ),
                )
              : LayoutBuilder(
                  builder: (context, constraints) {
                    final isWide = constraints.maxWidth >= 700;
                    return RefreshIndicator(
                      color: CuteColors.matcha,
                      onRefresh: () =>
                          _loadAllData(search: _searchController.text),
                      child: SingleChildScrollView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 92),
                        child: isWide
                            ? _buildStaggeredTwoColumns(visibleTrees)
                            : Column(
                                children: [
                                  for (int i = 0; i < visibleTrees.length; i++)
                                    Padding(
                                      padding:
                                          const EdgeInsets.only(bottom: 14),
                                      child: _buildCuteTreeCard(
                                          visibleTrees[i], i),
                                    ),
                                ],
                              ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildStaggeredTwoColumns(List<TreeItem> trees) {
    final leftItems = <MapEntry<int, TreeItem>>[];
    final rightItems = <MapEntry<int, TreeItem>>[];

    for (int i = 0; i < trees.length; i++) {
      if (i.isEven) {
        leftItems.add(MapEntry(i, trees[i]));
      } else {
        rightItems.add(MapEntry(i, trees[i]));
      }
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            children: leftItems
                .map((entry) => Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: _buildCuteTreeCard(entry.value, entry.key),
                    ))
                .toList(),
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(top: 22),
            child: Column(
              children: rightItems
                  .map((entry) => Padding(
                        padding: const EdgeInsets.only(bottom: 14),
                        child: _buildCuteTreeCard(entry.value, entry.key),
                      ))
                  .toList(),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCuteTreeCard(TreeItem tree, int index) {
    final species = _speciesMap[tree.speciesId];
    final volunteer = _volunteerMap[tree.volunteerId];
    final isPinned = _pinnedTreeIds.contains(tree.id);
    final statusColor = _healthColor(tree.healthStatus);
    final statusBg = _healthBgColor(tree.healthStatus);

    final borderRadius = index.isEven
        ? const BorderRadius.only(
            topLeft: Radius.circular(28),
            topRight: Radius.circular(16),
            bottomLeft: Radius.circular(16),
            bottomRight: Radius.circular(28),
          )
        : const BorderRadius.only(
            topLeft: Radius.circular(16),
            topRight: Radius.circular(28),
            bottomLeft: Radius.circular(28),
            bottomRight: Radius.circular(16),
          );

    return Container(
      decoration: BoxDecoration(
        color: CuteColors.cardWhite,
        borderRadius: borderRadius,
        border: Border.all(color: CuteColors.borderSoft, width: 1.5),
        boxShadow: [
          BoxShadow(
            color: CuteColors.matcha.withAlpha(22),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: CustomPaint(
        painter: PawBackdropPainter(
          color: CuteColors.matcha.withAlpha(20),
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: borderRadius,
            onTap: () => _openTreeDetail(tree),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildThumbnail(tree, size: 78),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              tree.title,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 15.5,
                                color: CuteColors.cocoaText,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '🌱 ${species?.scientificName ?? tree.commonName}',
                              style: const TextStyle(
                                fontSize: 12.5,
                                fontStyle: FontStyle.italic,
                                color: CuteColors.cocoaMuted,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              '🧑‍🌾 ${volunteer?.title ?? tree.contactName}',
                              style: const TextStyle(
                                fontSize: 12.5,
                                color: CuteColors.cocoaMuted,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                      GestureDetector(
                        onTap: () => _togglePinTree(tree.id),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: isPinned
                                ? CuteColors.peachSoft
                                : CuteColors.creamBg,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: isPinned
                                  ? CuteColors.peach
                                  : CuteColors.borderSoft,
                            ),
                          ),
                          child: Icon(
                            Icons.pets_rounded,
                            size: 19,
                            color: isPinned
                                ? CuteColors.peach
                                : CuteColors.cocoaMuted,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: statusBg,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          _healthLabel(tree.healthStatus),
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.bold,
                            color: statusColor,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: CuteColors.skySoft,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          '💧 รดน้ำทุก ${tree.wateringIntervalDays} วัน',
                          style: const TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                            color: CuteColors.skyText,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: CuteColors.butterSoft,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          '📍 ${tree.communityName}',
                          style: const TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                            color: CuteColors.cocoaText,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFilterPill(String value, String label) {
    final selected = _selectedHealthFilter == value;
    return GestureDetector(
      onTap: () => setState(() => _selectedHealthFilter = value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? CuteColors.matchaDark : CuteColors.cardWhite,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: selected ? CuteColors.matchaDark : CuteColors.borderSoft,
            width: 1.5,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.bold,
            color: selected ? Colors.white : CuteColors.cocoaText,
          ),
        ),
      ),
    );
  }

  // แสดงรูปที่ผู้ใช้เลือกจากเครื่องก่อน -> ตามด้วยรูปจาก API -> สุดท้ายเป็นน้องแมวต้นกล้า
  Widget _buildThumbnail(TreeItem tree, {double size = 78}) {
    final localBytes = _localTreeImages[tree.id];
    if (localBytes != null) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: Image.memory(
          localBytes,
          width: size,
          height: size,
          fit: BoxFit.cover,
        ),
      );
    }

    if (tree.imageUrl == null || tree.imageUrl!.isEmpty) {
      return Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: CuteColors.matchaSoft,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: CuteColors.matcha.withAlpha(90)),
        ),
        child: const Center(
          child: CuteCatMascot(size: 56),
        ),
      );
    }

    final fullUrl = '${BuTreeApiService.baseUrl}${tree.imageUrl}';
    return ClipRRect(
      borderRadius: BorderRadius.circular(22),
      child: Image.network(
        fullUrl,
        width: size,
        height: size,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: CuteColors.matchaSoft,
            borderRadius: BorderRadius.circular(22),
          ),
          child: const Center(
            child: CuteCatMascot(size: 56),
          ),
        ),
      ),
    );
  }

  Widget _buildCommunitySummaryTab() {
    final Map<String, List<TreeItem>> byCommunity = {};
    for (final tree in _trees) {
      byCommunity.putIfAbsent(tree.communityName, () => []).add(tree);
    }

    final urgentTotal =
        _trees.where((t) => t.healthStatus != 'healthy').length;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 92),
      children: [
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: CuteColors.matchaSoft,
            borderRadius: BorderRadius.circular(28),
            border:
                Border.all(color: CuteColors.matcha.withAlpha(90), width: 1.5),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                children: [
                  CuteCatMascot(size: 42),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'รายงานเดินตรวจสวนของหัวหน้าเหมียว 🐾',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: CuteColors.cocoaText,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _cuteStatBubble(
                      '🌳',
                      'ต้นไม้ทั้งหมด',
                      '${_trees.length} ต้น',
                      CuteColors.cardWhite,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _cuteStatBubble(
                      '😿',
                      'ต้องดูแลพิเศษ',
                      '$urgentTotal ต้น',
                      CuteColors.peachSoft,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _cuteStatBubble(
                      '🐈',
                      'ทีมอาสาสมัคร',
                      '${_volunteerMap.length} ทีม',
                      CuteColors.butterSoft,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        const Text(
          '🏡 สถานะแยกตามชุมชน',
          style: TextStyle(
            fontSize: 16.5,
            fontWeight: FontWeight.bold,
            color: CuteColors.cocoaText,
          ),
        ),
        const SizedBox(height: 10),
        ...byCommunity.entries.map((entry) {
          final community = entry.key;
          final list = entry.value;
          final healthyCount =
              list.where((t) => t.healthStatus == 'healthy').length;
          final urgentCount = list.length - healthyCount;
          final healthyRatio =
              list.isEmpty ? 1.0 : healthyCount / list.length;
          final matchedVol = _volunteerMap.values
              .where((v) => v.communityName == community)
              .toList();

          return Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: CuteColors.cardWhite,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: CuteColors.borderSoft, width: 1.5),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        '📍 $community',
                        style: const TextStyle(
                          fontSize: 15.5,
                          fontWeight: FontWeight.bold,
                          color: CuteColors.cocoaText,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: urgentCount > 0
                            ? CuteColors.peachSoft
                            : CuteColors.matchaSoft,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        urgentCount > 0
                            ? '😿 เร่งด่วน $urgentCount ต้น'
                            : '😻 แข็งแรงทุกต้น',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: urgentCount > 0
                              ? const Color(0xFFBE123C)
                              : CuteColors.matchaDark,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: LinearProgressIndicator(
                    value: healthyRatio,
                    minHeight: 10,
                    backgroundColor: const Color(0xFFFFE4E6),
                    valueColor:
                        const AlwaysStoppedAnimation<Color>(CuteColors.matcha),
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'ทั้งหมด ${list.length} ต้น (ปกติ $healthyCount · ต้องดูแล $urgentCount)',
                  style: const TextStyle(
                      fontSize: 13, color: CuteColors.cocoaText),
                ),
                const SizedBox(height: 4),
                Text(
                  '🧑‍🌾 ทีมดูแล: ${matchedVol.isEmpty ? "ยังไม่มีทีมระบุ" : matchedVol.first.title}',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: CuteColors.matchaDark,
                  ),
                ),
              ],
            ),
          );
        }),
      ],
    );
  }

  Widget _cuteStatBubble(
      String emoji, String label, String value, Color bgColor) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          Text(emoji, style: const TextStyle(fontSize: 22)),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
              color: CuteColors.cocoaText,
            ),
          ),
          Text(
            label,
            style: const TextStyle(
              fontSize: 11.5,
              color: CuteColors.cocoaMuted,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPinnedTab() {
    final pinnedTrees =
        _trees.where((t) => _pinnedTreeIds.contains(t.id)).toList();

    if (pinnedTrees.isEmpty) {
      return Center(
        child: Container(
          margin: const EdgeInsets.all(24),
          padding: const EdgeInsets.all(28),
          decoration: BoxDecoration(
            color: CuteColors.cardWhite,
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: CuteColors.borderSoft, width: 1.5),
          ),
          child: const Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CuteCatMascot(size: 82, furColor: CuteColors.peachSoft),
              SizedBox(height: 10),
              Text(
                'ยังไม่มีต้นไม้โปรดของเจ้าเหมียวเลย 🐾',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: CuteColors.cocoaText,
                ),
              ),
              SizedBox(height: 6),
              Text(
                'ลองกดปุ่มอุ้งเท้าแมวที่การ์ดต้นไม้เพื่อเก็บไว้ดูภายหลัง\nข้อมูลจะบันทึกในเครื่องไม่หายแม้รีเฟรชหน้าเว็บ',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13, color: CuteColors.cocoaMuted),
              ),
            ],
          ),
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 92),
      itemCount: pinnedTrees.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, index) =>
          _buildCuteTreeCard(pinnedTrees[index], index),
    );
  }
}

// ============================================================================
// หน้ารายละเอียดต้นไม้ + เพิ่ม/เปลี่ยนรูปจากเครื่อง + อัปเดต (PATCH) + ลบ (DELETE)
// ============================================================================

class TreeDetailPage extends StatefulWidget {
  const TreeDetailPage({
    super.key,
    required this.api,
    required this.tree,
    required this.species,
    required this.volunteer,
    required this.isPinned,
    required this.onTogglePin,
    this.localImageBytes,
    required this.onImageChanged,
  });

  final BuTreeApiService api;
  final TreeItem tree;
  final SpeciesItem? species;
  final VolunteerItem? volunteer;
  final bool isPinned;
  final VoidCallback onTogglePin;
  final Uint8List? localImageBytes;
  final Future<bool> Function(Uint8List? bytes) onImageChanged;

  @override
  State<TreeDetailPage> createState() => _TreeDetailPageState();
}

class _TreeDetailPageState extends State<TreeDetailPage> {
  final ImagePicker _picker = ImagePicker();
  late TreeItem _currentTree;
  late bool _pinned;
  late String _selectedHealth;
  late TextEditingController _wateringController;
  late TextEditingController _noteController;
  Uint8List? _localBytes;
  bool _isUpdating = false;

  @override
  void initState() {
    super.initState();
    _currentTree = widget.tree;
    _pinned = widget.isPinned;
    _localBytes = widget.localImageBytes;
    _selectedHealth = _currentTree.healthStatus;
    _wateringController = TextEditingController(
      text: _currentTree.wateringIntervalDays.toString(),
    );
    _noteController = TextEditingController(text: _currentTree.description);
  }

  @override
  void dispose() {
    _wateringController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  // เลือกรูปจากเครื่องเพื่อเพิ่มหรือเปลี่ยนรูปของต้นไม้ต้นนี้
  Future<void> _pickAndSaveImage() async {
    try {
      final XFile? picked = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 800,
        maxHeight: 800,
        imageQuality: 75,
      );
      if (picked == null) return;
      final bytes = await picked.readAsBytes();
      if (bytes.length > 2 * 1024 * 1024) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('ไฟล์รูปใหญ่เกิน 2 MB กรุณาเลือกรูปที่มีขนาดเล็กลง'),
          ),
        );
        return;
      }

      final ok = await widget.onImageChanged(bytes);
      if (!mounted) return;
      if (ok) {
        setState(() => _localBytes = bytes);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            behavior: SnackBarBehavior.floating,
            backgroundColor: CuteColors.matchaDark,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
            content: const Text('📸 บันทึกรูปต้นไม้จากเครื่องเรียบร้อยแล้ว'),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('พื้นที่เก็บข้อมูลในเบราว์เซอร์เต็ม กรุณาลบรูปเก่าบางส่วน'),
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('เลือกรูปไม่สำเร็จ: $e')),
      );
    }
  }

  Future<void> _removeLocalImage() async {
    await widget.onImageChanged(null);
    if (!mounted) return;
    setState(() => _localBytes = null);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        behavior: SnackBarBehavior.floating,
        content: Text('ลบรูปที่เลือกจากเครื่องแล้ว'),
      ),
    );
  }

  Future<void> _submitPatch() async {
    if (_isUpdating) return;
    final days = int.tryParse(_wateringController.text.trim());
    if (days == null || days <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('กรุณาระบุจำนวนวันรดน้ำเป็นตัวเลขมากกว่า 0')),
      );
      return;
    }

    setState(() => _isUpdating = true);
    try {
      final updated = await widget.api.updateTreeHealth(
        tree: _currentTree,
        newHealthStatus: _selectedHealth,
        newWateringDays: days,
        updatedNote: _noteController.text,
      );

      if (!mounted) return;
      setState(() {
        _currentTree = updated;
        _isUpdating = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: CuteColors.matchaDark,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          content: const Text('😻 เมี๊ยว! อัปเดตสถานะต้นไม้เรียบร้อยแล้ว'),
        ),
      );
      Navigator.pop(context, updated);
    } catch (e) {
      if (!mounted) return;
      setState(() => _isUpdating = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('อัปเดตไม่สำเร็จ: $e')),
      );
    }
  }

  Future<void> _confirmDelete() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text('🗑️ ยืนยันการลบต้นไม้'),
        content: Text('ต้องการลบ "${_currentTree.title}" ออกจากระบบใช่ไหม?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('ยกเลิก'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red.shade600),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('ลบรายการ'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    setState(() => _isUpdating = true);
    try {
      await widget.api.deleteTree(_currentTree.id);
      await widget.onImageChanged(null);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          behavior: SnackBarBehavior.floating,
          content: Text('ลบรายการต้นไม้เรียบร้อยแล้ว'),
        ),
      );
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      setState(() => _isUpdating = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('ลบไม่สำเร็จ: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final hasApiImage =
        _currentTree.imageUrl != null && _currentTree.imageUrl!.isNotEmpty;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'รายละเอียดต้นไม้ 🐾',
          style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            tooltip: _pinned ? 'เลิกติดตาม' : 'ปักหมุดอุ้งเท้าติดตาม',
            icon: Icon(
              Icons.pets_rounded,
              color: _pinned ? CuteColors.peach : CuteColors.cocoaMuted,
            ),
            onPressed: () {
              widget.onTogglePin();
              setState(() => _pinned = !_pinned);
            },
          ),
          IconButton(
            tooltip: 'ลบรายการต้นไม้นี้',
            icon: const Icon(Icons.delete_outline_rounded, color: Colors.red),
            onPressed: _isUpdating ? null : _confirmDelete,
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 780),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Container(
                decoration: BoxDecoration(
                  color: CuteColors.cardWhite,
                  borderRadius: BorderRadius.circular(28),
                  border: Border.all(color: CuteColors.borderSoft, width: 1.5),
                ),
                clipBehavior: Clip.antiAlias,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // แสดงรูปที่อัปโหลดจากเครื่อง หรือรูปจาก API หรือกล่องเพิ่มรูป
                    if (_localBytes != null) ...[
                      Image.memory(
                        _localBytes!,
                        height: 240,
                        width: double.infinity,
                        fit: BoxFit.cover,
                      ),
                      Container(
                        color: CuteColors.matchaSoft,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 6),
                        child: Row(
                          children: [
                            const Expanded(
                              child: Text(
                                '📸 รูปภาพต้นไม้ที่เลือกจากเครื่อง',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: CuteColors.matchaDark,
                                ),
                              ),
                            ),
                            TextButton.icon(
                              onPressed: _pickAndSaveImage,
                              icon: const Icon(Icons.photo_library_rounded,
                                  size: 16),
                              label: const Text('เปลี่ยนรูป',
                                  style: TextStyle(fontSize: 12)),
                            ),
                            TextButton.icon(
                              onPressed: _removeLocalImage,
                              icon: const Icon(Icons.delete_outline_rounded,
                                  size: 16, color: Colors.red),
                              label: const Text('ลบรูป',
                                  style: TextStyle(
                                      fontSize: 12, color: Colors.red)),
                            ),
                          ],
                        ),
                      ),
                    ] else if (hasApiImage) ...[
                      Image.network(
                        '${BuTreeApiService.baseUrl}${_currentTree.imageUrl}',
                        height: 230,
                        width: double.infinity,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                      ),
                      Container(
                        color: CuteColors.creamBg,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 6),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                _currentTree.imageCredit != null
                                    ? 'ภาพประกอบ: ${_currentTree.imageCredit} (${_currentTree.imageLicense ?? ""})'
                                    : 'ภาพประกอบสายพันธุ์',
                                style: const TextStyle(
                                    fontSize: 11.5,
                                    color: CuteColors.cocoaMuted),
                              ),
                            ),
                            if (_currentTree.imageSourceUrl != null)
                              TextButton.icon(
                                onPressed: () {
                                  Clipboard.setData(
                                    ClipboardData(
                                        text: _currentTree.imageSourceUrl!),
                                  );
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                          'คัดลอกลิงก์ที่มาภาพและใบอนุญาตแล้ว'),
                                    ),
                                  );
                                },
                                icon: const Icon(Icons.copy_rounded, size: 14),
                                label: const Text('อ้างอิง',
                                    style: TextStyle(fontSize: 11.5)),
                              ),
                            TextButton.icon(
                              onPressed: _pickAndSaveImage,
                              icon: const Icon(Icons.add_a_photo_rounded,
                                  size: 15),
                              label: const Text('ใช้รูปจากเครื่อง',
                                  style: TextStyle(fontSize: 11.5)),
                            ),
                          ],
                        ),
                      ),
                    ] else ...[
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 18, vertical: 20),
                        color: CuteColors.matchaSoft,
                        child: Column(
                          children: [
                            const CuteCatMascot(size: 64),
                            const SizedBox(height: 8),
                            const Text(
                              'ต้นไม้นี้ยังไม่มีรูปภาพเลย 🐾',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: CuteColors.cocoaText,
                              ),
                            ),
                            const SizedBox(height: 10),
                            OutlinedButton.icon(
                              style: OutlinedButton.styleFrom(
                                backgroundColor: CuteColors.cardWhite,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(20),
                                ),
                              ),
                              onPressed: _pickAndSaveImage,
                              icon: const Icon(Icons.add_a_photo_rounded),
                              label: const Text('กดเลือกรูปต้นไม้จากเครื่อง'),
                            ),
                          ],
                        ),
                      ),
                    ],

                    Padding(
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _currentTree.title,
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: CuteColors.cocoaText,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 10,
                            runSpacing: 8,
                            children: [
                              _cuteChip('📍 ${_currentTree.communityName}',
                                  CuteColors.butterSoft),
                              _cuteChip('📏 สูง ${_currentTree.heightM} เมตร',
                                  CuteColors.matchaSoft),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: CuteColors.cardWhite,
                  borderRadius: BorderRadius.circular(28),
                  border: Border.all(color: CuteColors.borderSoft, width: 1.5),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      '🌿 ข้อมูลสายพันธุ์ (Species API)',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                        color: CuteColors.cocoaText,
                      ),
                    ),
                    const SizedBox(height: 6),
                    if (widget.species != null)
                      Text(
                        'ชื่อวิทยาศาสตร์: ${widget.species!.scientificName}\n'
                        'แสงแดด: ${widget.species!.sunlight}  ·  น้ำ: ${widget.species!.waterNeed}\n'
                        'ช่วงออกดอก: ${widget.species!.floweringMonths.join(", ")}',
                        style: const TextStyle(
                            height: 1.5, color: CuteColors.cocoaText),
                      )
                    else
                      Text('ชนิดไม้: ${_currentTree.commonName}'),
                    const Divider(height: 26, color: CuteColors.borderSoft),
                    const Text(
                      '🧑‍🌾 ทีมอาสาสมัครผู้ดูแล (Volunteers API)',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                        color: CuteColors.cocoaText,
                      ),
                    ),
                    const SizedBox(height: 6),
                    if (widget.volunteer != null)
                      Text(
                        '${widget.volunteer!.title} (${widget.volunteer!.contactName})\n'
                        'วันว่าง: ${widget.volunteer!.availableDays.join(", ")}  ·  ทักษะ: ${widget.volunteer!.skills.join(", ")}',
                        style: const TextStyle(
                            height: 1.5, color: CuteColors.cocoaText),
                      )
                    else
                      Text('ผู้ประสานงาน: ${_currentTree.contactName}'),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: CuteColors.cardWhite,
                  borderRadius: BorderRadius.circular(28),
                  border: Border.all(color: CuteColors.borderSoft, width: 1.5),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Row(
                      children: [
                        CuteCatMascot(size: 38),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'อัปเดตผลตรวจสุขภาพ (PATCH API)',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: CuteColors.cocoaText,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    DropdownButtonFormField<String>(
                      value: [
                        'healthy',
                        'needs_pruning',
                        'needs_inspection'
                      ].contains(_selectedHealth)
                          ? _selectedHealth
                          : 'healthy',
                      decoration: const InputDecoration(
                        labelText: 'สถานะสุขภาพล่าสุด',
                      ),
                      items: const [
                        DropdownMenuItem(
                            value: 'healthy',
                            child: Text('😻 สุขภาพดี (healthy)')),
                        DropdownMenuItem(
                          value: 'needs_pruning',
                          child: Text('✂️ ต้องตัดแต่งกิ่ง (needs_pruning)'),
                        ),
                        DropdownMenuItem(
                          value: 'needs_inspection',
                          child:
                              Text('😿 ต้องเข้าตรวจสอบ (needs_inspection)'),
                        ),
                      ],
                      onChanged: (val) {
                        if (val != null) {
                          setState(() => _selectedHealth = val);
                        }
                      },
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _wateringController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'รอบการรดน้ำ (ทุกกี่วัน)',
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _noteController,
                      maxLines: 2,
                      decoration: const InputDecoration(
                        labelText: 'บันทึกการดูแล / อาการที่พบ',
                      ),
                    ),
                    const SizedBox(height: 16),
                    FilledButton.icon(
                      onPressed: _isUpdating ? null : _submitPatch,
                      icon: _isUpdating
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                  strokeWidth: 2, color: Colors.white),
                            )
                          : const Icon(Icons.pets_rounded),
                      label: Text(_isUpdating
                          ? 'กำลังบันทึก...'
                          : 'บันทึกการอัปเดต'),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _cuteChip(String text, Color bg) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 12.5,
          fontWeight: FontWeight.w600,
          color: CuteColors.cocoaText,
        ),
      ),
    );
  }
}

// ============================================================================
// หน้าลงทะเบียนต้นไม้ใหม่ (POST) + เลือกรูปต้นไม้จากเครื่อง + บันทึกร่างอัตโนมัติ
// ============================================================================

class CreateTreePage extends StatefulWidget {
  const CreateTreePage({
    super.key,
    required this.api,
    required this.speciesList,
    required this.volunteerList,
  });

  final BuTreeApiService api;
  final List<SpeciesItem> speciesList;
  final List<VolunteerItem> volunteerList;

  @override
  State<CreateTreePage> createState() => _CreateTreePageState();
}

class _CreateTreePageState extends State<CreateTreePage> {
  final _formKey = GlobalKey<FormState>();
  final _picker = ImagePicker();

  final _titleController = TextEditingController();
  final _commonNameController = TextEditingController();
  final _communityController = TextEditingController();
  final _heightController = TextEditingController(text: '3.5');
  final _wateringController = TextEditingController(text: '3');
  final _descController = TextEditingController();

  String _selectedSpeciesId = '1';
  String _selectedVolunteerId = '1';
  Uint8List? _selectedImageBytes;
  String? _selectedImageName;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    if (widget.speciesList.isNotEmpty) {
      _selectedSpeciesId = widget.speciesList.first.id;
    }
    if (widget.volunteerList.isNotEmpty) {
      _selectedVolunteerId = widget.volunteerList.first.id;
    }
    _restoreDraft();
  }

  Future<void> _restoreDraft() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _titleController.text = prefs.getString('draft_tree_title') ?? '';
      _commonNameController.text = prefs.getString('draft_tree_common') ?? '';
      _communityController.text = prefs.getString('draft_tree_community') ?? '';
      _descController.text = prefs.getString('draft_tree_desc') ?? '';
    });
  }

  Future<void> _saveDraft() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('draft_tree_title', _titleController.text);
    await prefs.setString('draft_tree_common', _commonNameController.text);
    await prefs.setString('draft_tree_community', _communityController.text);
    await prefs.setString('draft_tree_desc', _descController.text);
  }

  Future<void> _clearDraft() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('draft_tree_title');
    await prefs.remove('draft_tree_common');
    await prefs.remove('draft_tree_community');
    await prefs.remove('draft_tree_desc');
  }

  // กดเลือกรูปต้นไม้จากเครื่อง
  Future<void> _pickTreeImage() async {
    try {
      final XFile? picked = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 800,
        maxHeight: 800,
        imageQuality: 75,
      );
      if (picked == null) return;

      final bytes = await picked.readAsBytes();
      if (bytes.length > 2 * 1024 * 1024) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('ไฟล์รูปใหญ่เกิน 2 MB กรุณาเลือกรูปที่มีขนาดเล็กลง'),
          ),
        );
        return;
      }

      if (!mounted) return;
      setState(() {
        _selectedImageBytes = bytes;
        _selectedImageName = picked.name;
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('เลือกรูปไม่สำเร็จ: $e')),
      );
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _commonNameController.dispose();
    _communityController.dispose();
    _heightController.dispose();
    _wateringController.dispose();
    _descController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_isSubmitting) return;
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSubmitting = true);
    try {
      final created = await widget.api.createTree(
        title: _titleController.text,
        commonName: _commonNameController.text,
        description: _descController.text.isEmpty
            ? 'ลงทะเบียนต้นไม้ใหม่ผ่านแอปชุมชน'
            : _descController.text,
        communityName: _communityController.text,
        healthStatus: 'healthy',
        heightM: double.tryParse(_heightController.text.trim()) ?? 3.0,
        wateringIntervalDays:
            int.tryParse(_wateringController.text.trim()) ?? 3,
        speciesId: _selectedSpeciesId,
        volunteerId: _selectedVolunteerId,
      );

      await _clearDraft();
      if (!mounted) return;
      Navigator.pop(
        context,
        CreateTreeResult(tree: created, imageBytes: _selectedImageBytes),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _isSubmitting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('บันทึกไม่สำเร็จ (ข้อมูลยังอยู่ครบ): $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          '🌱 ลงทะเบียนต้นไม้กับเจ้าเหมียว',
          style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
        ),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 680),
          child: Form(
            key: _formKey,
            onChanged: _saveDraft,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: CuteColors.butterSoft,
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(color: CuteColors.butter),
                  ),
                  child: const Row(
                    children: [
                      CuteCatMascot(size: 40),
                      SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'เจ้าเหมียวช่วยบันทึกร่างลงเครื่องให้อัตโนมัติ และเลือกรูปต้นไม้จากเครื่องแนบไปด้วยได้ทันที 🐾',
                          style: TextStyle(
                              fontSize: 12.5, color: CuteColors.cocoaText),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: CuteColors.cardWhite,
                    borderRadius: BorderRadius.circular(28),
                    border: Border.all(color: CuteColors.borderSoft, width: 1.5),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // กล่องเลือกรูปภาพต้นไม้จากเครื่อง
                      if (_selectedImageBytes == null)
                        InkWell(
                          borderRadius: BorderRadius.circular(22),
                          onTap: _pickTreeImage,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                vertical: 18, horizontal: 16),
                            decoration: BoxDecoration(
                              color: CuteColors.matchaSoft,
                              borderRadius: BorderRadius.circular(22),
                              border: Border.all(
                                color: CuteColors.matcha,
                                width: 1.5,
                              ),
                            ),
                            child: const Column(
                              children: [
                                CuteCatMascot(size: 56),
                                SizedBox(height: 8),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(Icons.add_a_photo_rounded,
                                        size: 18,
                                        color: CuteColors.matchaDark),
                                    SizedBox(width: 6),
                                    Text(
                                      'กดเลือกรูปต้นไม้จากเครื่อง (ไม่บังคับ)',
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 14,
                                        color: CuteColors.matchaDark,
                                      ),
                                    ),
                                  ],
                                ),
                                SizedBox(height: 4),
                                Text(
                                  'รองรับไฟล์ JPG, PNG รูปจะแสดงบนการ์ดต้นไม้ทันที',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: CuteColors.cocoaMuted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )
                      else
                        Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(22),
                            border: Border.all(
                              color: CuteColors.matcha,
                              width: 1.5,
                            ),
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: Column(
                            children: [
                              Image.memory(
                                _selectedImageBytes!,
                                height: 190,
                                width: double.infinity,
                                fit: BoxFit.cover,
                              ),
                              Container(
                                color: CuteColors.matchaSoft,
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 12, vertical: 6),
                                child: Row(
                                  children: [
                                    const Icon(Icons.image_rounded,
                                        size: 16,
                                        color: CuteColors.matchaDark),
                                    const SizedBox(width: 6),
                                    Expanded(
                                      child: Text(
                                        _selectedImageName ?? 'รูปที่เลือก',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                          color: CuteColors.cocoaText,
                                        ),
                                      ),
                                    ),
                                    TextButton(
                                      onPressed: _pickTreeImage,
                                      child: const Text('เปลี่ยนรูป',
                                          style: TextStyle(fontSize: 12)),
                                    ),
                                    TextButton(
                                      onPressed: () => setState(() {
                                        _selectedImageBytes = null;
                                        _selectedImageName = null;
                                      }),
                                      child: const Text('ลบรูป',
                                          style: TextStyle(
                                              fontSize: 12, color: Colors.red)),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _titleController,
                        decoration: const InputDecoration(
                          labelText: 'ชื่อรายการต้นไม้ *',
                          hintText: 'เช่น ต้นหางนกยูงหน้าสวน · บ้านสวนสุข',
                        ),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'กรุณากรอกชื่อรายการต้นไม้'
                            : null,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _commonNameController,
                        decoration: const InputDecoration(
                          labelText: 'ชื่อสามัญพันธุ์ไม้ *',
                          hintText: 'เช่น ราชพฤกษ์, ประดู่ป่า',
                        ),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'กรุณากรอกชื่อพันธุ์ไม้'
                            : null,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _communityController,
                        decoration: const InputDecoration(
                          labelText: 'ชื่อชุมชนที่ปลูก *',
                          hintText: 'เช่น ชุมชนบ้านสวนสุข',
                        ),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'กรุณากรอกชื่อชุมชน'
                            : null,
                      ),
                      const SizedBox(height: 12),
                      if (widget.speciesList.isNotEmpty) ...[
                        DropdownButtonFormField<String>(
                          value: _selectedSpeciesId,
                          decoration: const InputDecoration(
                            labelText: 'เชื่อมโยงข้อมูลสายพันธุ์ (Species)',
                          ),
                          items: widget.speciesList
                              .map(
                                (s) => DropdownMenuItem(
                                  value: s.id,
                                  child: Text(
                                      '${s.title} (${s.scientificName})'),
                                ),
                              )
                              .toList(),
                          onChanged: (v) {
                            if (v != null) {
                              setState(() => _selectedSpeciesId = v);
                            }
                          },
                        ),
                        const SizedBox(height: 12),
                      ],
                      if (widget.volunteerList.isNotEmpty) ...[
                        DropdownButtonFormField<String>(
                          value: _selectedVolunteerId,
                          decoration: const InputDecoration(
                            labelText: 'มอบหมายทีมอาสาสมัคร (Volunteers)',
                          ),
                          items: widget.volunteerList
                              .map(
                                (v) => DropdownMenuItem(
                                  value: v.id,
                                  child: Text(v.title),
                                ),
                              )
                              .toList(),
                          onChanged: (v) {
                            if (v != null) {
                              setState(() => _selectedVolunteerId = v);
                            }
                          },
                        ),
                        const SizedBox(height: 12),
                      ],
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _heightController,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(
                                labelText: 'ความสูง (เมตร)',
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: TextFormField(
                              controller: _wateringController,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(
                                labelText: 'รดน้ำทุก (วัน)',
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _descController,
                        maxLines: 2,
                        decoration: const InputDecoration(
                          labelText: 'รายละเอียดเพิ่มเติม',
                        ),
                      ),
                      const SizedBox(height: 20),
                      FilledButton.icon(
                        onPressed: _isSubmitting ? null : _submit,
                        icon: _isSubmitting
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                    strokeWidth: 2, color: Colors.white),
                              )
                            : const Icon(Icons.pets_rounded),
                        label: Text(_isSubmitting
                            ? 'กำลังส่งข้อมูล...'
                            : 'บันทึกต้นไม้ขึ้นระบบ'),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'api_service.dart';
import 'models.dart';

void main() {
  runApp(const CommunityTreesApp());
}

class CommunityTreesApp extends StatelessWidget {
  const CommunityTreesApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ระบบดูแลต้นไม้ชุมชน',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF2E6F40),
          surface: const Color(0xFFF7F9F5),
        ),
      ),
      home: const MainShellPage(),
    );
  }
}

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

  @override
  void initState() {
    super.initState();
    _loadLocalPins();
    _loadAllData();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // โหลดรายการต้นไม้ที่ปักหมุดไว้จากหน่วยความจำเครื่อง
  Future<void> _loadLocalPins() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getStringList('pinned_tree_ids') ?? [];
    if (mounted) {
      setState(() => _pinnedTreeIds = saved.toSet());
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

  // โหลดข้อมูลทั้ง 3 ชุดที่สัมพันธ์กันพร้อมกัน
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
        return 'สุขภาพดี';
      case 'needs_pruning':
        return 'ต้องตัดแต่งกิ่ง';
      case 'needs_inspection':
        return 'ต้องตรวจสอบ';
      default:
        return status;
    }
  }

  Color _healthColor(String status) {
    switch (status) {
      case 'healthy':
        return Colors.green.shade700;
      case 'needs_pruning':
        return Colors.orange.shade800;
      case 'needs_inspection':
        return Colors.red.shade700;
      default:
        return Colors.grey.shade700;
    }
  }

  Future<void> _openCreateTreeForm() async {
    final created = await Navigator.push<TreeItem>(
      context,
      MaterialPageRoute(
        builder: (_) => CreateTreePage(
          api: _api,
          speciesList: _speciesMap.values.toList(),
          volunteerList: _volunteerMap.values.toList(),
        ),
      ),
    );
    if (created != null) {
      await _loadAllData(search: _searchController.text);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('เพิ่ม "${created.title}" เรียบร้อยแล้ว')),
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
      appBar: AppBar(
        title: const Text('ระบบดูแลต้นไม้ชุมชน'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: Chip(
              label: const Text(
                BuTreeApiService.teamId,
                style: TextStyle(fontSize: 12),
              ),
              backgroundColor: Colors.green.shade50,
            ),
          ),
          IconButton(
            tooltip: 'โหลดข้อมูลใหม่',
            onPressed: () => _loadAllData(search: _searchController.text),
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: _buildBody(),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openCreateTreeForm,
        icon: const Icon(Icons.add),
        label: const Text('ลงทะเบียนต้นไม้'),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentTab,
        onDestinationSelected: (idx) => setState(() => _currentTab = idx),
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.park_outlined),
            selectedIcon: Icon(Icons.park),
            label: 'สำรวจต้นไม้',
          ),
          const NavigationDestination(
            icon: Icon(Icons.analytics_outlined),
            selectedIcon: Icon(Icons.analytics),
            label: 'สรุปรายชุมชน',
          ),
          NavigationDestination(
            icon: Badge(
              label: Text('${_pinnedTreeIds.length}'),
              child: const Icon(Icons.bookmark_border),
            ),
            selectedIcon: const Icon(Icons.bookmark),
            label: 'ที่ติดตามไว้',
          ),
        ],
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 12),
            Text('กำลังโหลดข้อมูลต้นไม้ สายพันธุ์ และอาสาสมัคร...'),
          ],
        ),
      );
    }

    if (_errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.cloud_off, size: 48, color: Colors.redAccent),
              const SizedBox(height: 12),
              Text(_errorMessage!, textAlign: TextAlign.center),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: () => _loadAllData(search: _searchController.text),
                icon: const Icon(Icons.refresh),
                label: const Text('ลองโหลดใหม่'),
              ),
            ],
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

  // ฟีเจอร์ 1: สำรวจและคัดกรองต้นไม้ (เชื่อม 3 ชุดข้อมูล)
  Widget _buildExploreTab() {
    final visibleTrees = _filteredTrees;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: TextField(
            controller: _searchController,
            decoration: InputDecoration(
              hintText: 'ค้นหาชื่อต้นไม้ เช่น ราชพฤกษ์, ประดู่...',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _searchController.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        _searchController.clear();
                        _loadAllData();
                      },
                    )
                  : null,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              isDense: true,
            ),
            onSubmitted: (value) => _loadAllData(search: value),
          ),
        ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              _buildFilterChip('all', 'ทั้งหมด (${_trees.length})'),
              const SizedBox(width: 8),
              _buildFilterChip('healthy', 'สุขภาพดี'),
              const SizedBox(width: 8),
              _buildFilterChip('needs_pruning', 'ต้องตัดแต่งกิ่ง'),
              const SizedBox(width: 8),
              _buildFilterChip('needs_inspection', 'ต้องตรวจสอบ'),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: visibleTrees.isEmpty
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text('ไม่พบรายการต้นไม้ตามเงื่อนไขที่เลือก'),
                      const SizedBox(height: 12),
                      OutlinedButton(
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _selectedHealthFilter = 'all');
                          _loadAllData();
                        },
                        child: const Text('ล้างตัวกรองและโหลดทั้งหมด'),
                      ),
                    ],
                  ),
                )
              : RefreshIndicator(
                  onRefresh: () => _loadAllData(search: _searchController.text),
                  child: ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 88),
                    itemCount: visibleTrees.length,
                    itemBuilder: (context, index) {
                      final tree = visibleTrees[index];
                      final species = _speciesMap[tree.speciesId];
                      final volunteer = _volunteerMap[tree.volunteerId];
                      final isPinned = _pinnedTreeIds.contains(tree.id);

                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        clipBehavior: Clip.antiAlias,
                        child: InkWell(
                          onTap: () => _openTreeDetail(tree),
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _buildThumbnail(tree),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        tree.title,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 15,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        'พันธุ์: ${species?.scientificName ?? tree.commonName}',
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: Colors.grey.shade700,
                                        ),
                                      ),
                                      Text(
                                        'ดูแลโดย: ${volunteer?.title ?? tree.contactName}',
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: Colors.grey.shade700,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      const SizedBox(height: 8),
                                      Wrap(
                                        spacing: 8,
                                        runSpacing: 4,
                                        children: [
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 8,
                                              vertical: 3,
                                            ),
                                            decoration: BoxDecoration(
                                              color: _healthColor(tree.healthStatus)
                                                  .withAlpha(28),
                                              borderRadius: BorderRadius.circular(8),
                                            ),
                                            child: Text(
                                              _healthLabel(tree.healthStatus),
                                              style: TextStyle(
                                                fontSize: 12,
                                                fontWeight: FontWeight.w600,
                                                color: _healthColor(tree.healthStatus),
                                              ),
                                            ),
                                          ),
                                          Text(
                                            'รดน้ำทุก ${tree.wateringIntervalDays} วัน',
                                            style: const TextStyle(fontSize: 12),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                                IconButton(
                                  tooltip: isPinned ? 'เลิกติดตาม' : 'ติดตามต้นไม้นี้',
                                  icon: Icon(
                                    isPinned ? Icons.bookmark : Icons.bookmark_border,
                                    color: isPinned ? Colors.amber.shade800 : null,
                                  ),
                                  onPressed: () => _togglePinTree(tree.id),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
        ),
      ],
    );
  }

  Widget _buildFilterChip(String value, String label) {
    return FilterChip(
      label: Text(label),
      selected: _selectedHealthFilter == value,
      onSelected: (_) => setState(() => _selectedHealthFilter = value),
    );
  }

  Widget _buildThumbnail(TreeItem tree) {
    if (tree.imageUrl == null || tree.imageUrl!.isEmpty) {
      return Container(
        width: 72,
        height: 72,
        decoration: BoxDecoration(
          color: Colors.green.shade100,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(Icons.nature, color: Colors.green.shade800, size: 32),
      );
    }

    final fullUrl = '${BuTreeApiService.baseUrl}${tree.imageUrl}';
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: Image.network(
        fullUrl,
        width: 72,
        height: 72,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => Container(
          width: 72,
          height: 72,
          color: Colors.grey.shade200,
          child: const Icon(Icons.broken_image),
        ),
      ),
    );
  }

  // ฟีเจอร์ 2: วิเคราะห์ภาพรวมและจุดเสี่ยงรายชุมชน (เชื่อม 3 ชุดข้อมูล)
  Widget _buildCommunitySummaryTab() {
    final Map<String, List<TreeItem>> byCommunity = {};
    for (final tree in _trees) {
      byCommunity.putIfAbsent(tree.communityName, () => []).add(tree);
    }

    final urgentTotal = _trees.where((t) => t.healthStatus != 'healthy').length;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 88),
      children: [
        Card(
          color: Colors.green.shade50,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _statBox('ต้นไม้ทั้งหมด', '${_trees.length} ต้น', Colors.green.shade800),
                _statBox('ต้องดูแลเร่งด่วน', '$urgentTotal ต้น', Colors.orange.shade900),
                _statBox('ทีมอาสาสมัคร', '${_volunteerMap.length} ทีม', Colors.blue.shade800),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        const Text(
          'สรุปสถานะแยกตามชุมชน',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        ...byCommunity.entries.map((entry) {
          final community = entry.key;
          final list = entry.value;
          final urgentCount = list.where((t) => t.healthStatus != 'healthy').length;
          final matchedVol = _volunteerMap.values
              .where((v) => v.communityName == community)
              .toList();

          return Card(
            margin: const EdgeInsets.only(bottom: 10),
            child: ListTile(
              title: Text(
                community,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Text(
                'จำนวน ${list.length} ต้น · ต้องดูแลพิเศษ $urgentCount ต้น\n'
                'ทีมอาสาในพื้นที่: ${matchedVol.isEmpty ? "ยังไม่มีทีมระบุ" : matchedVol.first.title}',
              ),
              trailing: urgentCount > 0
                  ? Chip(
                      label: Text('เร่งด่วน $urgentCount'),
                      backgroundColor: Colors.orange.shade100,
                    )
                  : Chip(
                      label: const Text('ปกติ'),
                      backgroundColor: Colors.green.shade100,
                    ),
            ),
          );
        }),
      ],
    );
  }

  Widget _statBox(String label, String value, Color color) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: color),
        ),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(fontSize: 12)),
      ],
    );
  }

  // ฟีเจอร์ 5 (ส่วนที่ 1): รายการต้นไม้ที่ปักหมุดไว้ในเครื่อง (Local Storage)
  Widget _buildPinnedTab() {
    final pinnedTrees =
        _trees.where((t) => _pinnedTreeIds.contains(t.id)).toList();

    if (pinnedTrees.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            'ยังไม่มีต้นไม้ที่ปักหมุดติดตาม\nกดไอคอนบุ๊กมาร์กที่รายการต้นไม้เพื่อบันทึกไว้ในเครื่อง (ปิดแอปเปิดใหม่ข้อมูลยังอยู่)',
            textAlign: TextAlign.center,
          ),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 88),
      itemCount: pinnedTrees.length,
      itemBuilder: (context, index) {
        final tree = pinnedTrees[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 10),
          child: ListTile(
            leading: _buildThumbnail(tree),
            title: Text(tree.title),
            subtitle: Text('${tree.communityName} · ${_healthLabel(tree.healthStatus)}'),
            trailing: IconButton(
              icon: Icon(Icons.bookmark_remove, color: Colors.red.shade700),
              onPressed: () => _togglePinTree(tree.id),
            ),
            onTap: () => _openTreeDetail(tree),
          ),
        );
      },
    );
  }
}

// หน้ารายละเอียดต้นไม้ + เครดิตภาพ + อัปเดตสุขภาพ (PATCH) + ลบรายการ (DELETE)
class TreeDetailPage extends StatefulWidget {
  const TreeDetailPage({
    super.key,
    required this.api,
    required this.tree,
    required this.species,
    required this.volunteer,
    required this.isPinned,
    required this.onTogglePin,
  });

  final BuTreeApiService api;
  final TreeItem tree;
  final SpeciesItem? species;
  final VolunteerItem? volunteer;
  final bool isPinned;
  final VoidCallback onTogglePin;

  @override
  State<TreeDetailPage> createState() => _TreeDetailPageState();
}

class _TreeDetailPageState extends State<TreeDetailPage> {
  late TreeItem _currentTree;
  late bool _pinned;
  late String _selectedHealth;
  late TextEditingController _wateringController;
  late TextEditingController _noteController;
  bool _isUpdating = false;

  @override
  void initState() {
    super.initState();
    _currentTree = widget.tree;
    _pinned = widget.isPinned;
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

  Future<void> _submitPatch() async {
    if (_isUpdating) return;
    final days = int.tryParse(_wateringController.text.trim());
    if (days == null || days <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('กรุณาระบุจำนวนวันรดน้ำเป็นตัวเลขมากกว่า 0')),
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
        const SnackBar(content: Text('อัปเดตสถานะต้นไม้ผ่าน API สำเร็จ')),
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
        title: const Text('ยืนยันการลบต้นไม้'),
        content: Text('ต้องการลบ "${_currentTree.title}" ออกจากระบบใช่ไหม?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('ยกเลิก'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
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
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('ลบรายการต้นไม้เรียบร้อยแล้ว')),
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
    final hasImage =
        _currentTree.imageUrl != null && _currentTree.imageUrl!.isNotEmpty;

    return Scaffold(
      appBar: AppBar(
        title: const Text('รายละเอียดและอัปเดตสุขภาพ'),
        actions: [
          IconButton(
            icon: Icon(_pinned ? Icons.bookmark : Icons.bookmark_border),
            onPressed: () {
              widget.onTogglePin();
              setState(() => _pinned = !_pinned);
            },
          ),
          IconButton(
            tooltip: 'ลบรายการต้นไม้นี้',
            icon: const Icon(Icons.delete_outline, color: Colors.red),
            onPressed: _isUpdating ? null : _confirmDelete,
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (hasImage) ...[
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.network(
                '${BuTreeApiService.baseUrl}${_currentTree.imageUrl}',
                height: 200,
                width: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => const SizedBox.shrink(),
              ),
            ),
            if (_currentTree.imageCredit != null)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        'ภาพประกอบ: ${_currentTree.imageCredit} (${_currentTree.imageLicense ?? ""})',
                        style: TextStyle(fontSize: 11, color: Colors.grey.shade700),
                      ),
                    ),
                    if (_currentTree.imageSourceUrl != null)
                      TextButton(
                        onPressed: () {
                          Clipboard.setData(
                            ClipboardData(text: _currentTree.imageSourceUrl!),
                          );
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('คัดลอกลิงก์ที่มาภาพและใบอนุญาตแล้ว'),
                            ),
                          );
                        },
                        child: const Text('คัดลอกอ้างอิง', style: TextStyle(fontSize: 11)),
                      ),
                  ],
                ),
              ),
            const SizedBox(height: 12),
          ],
          Text(
            _currentTree.title,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 6),
          Text('ชุมชน: ${_currentTree.communityName}'),
          Text('ความสูงปัจจุบัน: ${_currentTree.heightM} เมตร'),
          const Divider(height: 24),
          const Text(
            'ข้อมูลสายพันธุ์ที่เชื่อมโยง (Species API)',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          if (widget.species != null)
            Text(
              'ชื่อวิทยาศาสตร์: ${widget.species!.scientificName}\n'
              'แสงแดด: ${widget.species!.sunlight} · ความต้องการน้ำ: ${widget.species!.waterNeed}\n'
              'ช่วงออกดอก: ${widget.species!.floweringMonths.join(", ")}',
            )
          else
            Text('ชนิดไม้: ${_currentTree.commonName}'),
          const Divider(height: 24),
          const Text(
            'ทีมอาสาสมัครผู้ดูแล (Volunteers API)',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          if (widget.volunteer != null)
            Text(
              '${widget.volunteer!.title} (${widget.volunteer!.contactName})\n'
              'วันว่าง: ${widget.volunteer!.availableDays.join(", ")} · ทักษะ: ${widget.volunteer!.skills.join(", ")}',
            )
          else
            Text('ผู้ประสานงาน: ${_currentTree.contactName}'),
          const Divider(height: 28),
          const Text(
            'อัปเดตผลการตรวจสุขภาพต้นไม้ (PATCH API)',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            value: ['healthy', 'needs_pruning', 'needs_inspection']
                    .contains(_selectedHealth)
                ? _selectedHealth
                : 'healthy',
            decoration: const InputDecoration(
              labelText: 'สถานะสุขภาพล่าสุด',
              border: OutlineInputBorder(),
            ),
            items: const [
              DropdownMenuItem(value: 'healthy', child: Text('สุขภาพดี (healthy)')),
              DropdownMenuItem(
                value: 'needs_pruning',
                child: Text('ต้องตัดแต่งกิ่ง (needs_pruning)'),
              ),
              DropdownMenuItem(
                value: 'needs_inspection',
                child: Text('ต้องเข้าตรวจสอบ (needs_inspection)'),
              ),
            ],
            onChanged: (val) {
              if (val != null) setState(() => _selectedHealth = val);
            },
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _wateringController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'รอบการรดน้ำ (ทุกกี่วัน)',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _noteController,
            maxLines: 2,
            decoration: const InputDecoration(
              labelText: 'บันทึกการดูแล / อาการที่พบ',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: _isUpdating ? null : _submitPatch,
            icon: _isUpdating
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.save),
            label: Text(_isUpdating ? 'กำลังบันทึก...' : 'บันทึกการอัปเดต'),
          ),
        ],
      ),
    );
  }
}

// ฟีเจอร์เขียน API ตัวที่ 1 (POST ลงทะเบียนต้นไม้) + บันทึกร่างฟอร์มอัตโนมัติ (Local Storage)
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
  final _titleController = TextEditingController();
  final _commonNameController = TextEditingController();
  final _communityController = TextEditingController();
  final _heightController = TextEditingController(text: '3.5');
  final _wateringController = TextEditingController(text: '3');
  final _descController = TextEditingController();

  String _selectedSpeciesId = '1';
  String _selectedVolunteerId = '1';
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

  // กู้คืนข้อความที่พิมพ์ค้างไว้จากเครื่อง (Local Storage)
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
        wateringIntervalDays: int.tryParse(_wateringController.text.trim()) ?? 3,
        speciesId: _selectedSpeciesId,
        volunteerId: _selectedVolunteerId,
      );

      await _clearDraft();
      if (!mounted) return;
      Navigator.pop(context, created);
    } catch (e) {
      // บันทึกพลาด: เก็บสิ่งที่กรอกไว้ไม่ล้างฟอร์ม และปลดล็อกปุ่มให้ส่งใหม่ได้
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
      appBar: AppBar(title: const Text('ลงทะเบียนต้นไม้ใหม่ (POST API)')),
      body: Form(
        key: _formKey,
        onChanged: _saveDraft,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const Text(
              'ระบบจะบันทึกร่างอัตโนมัติในเครื่อง หากปิดแอประหว่างกรอกสามารถกลับมาทำต่อได้',
              style: TextStyle(fontSize: 12, color: Colors.black54),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _titleController,
              decoration: const InputDecoration(
                labelText: 'ชื่อรายการต้นไม้ *',
                hintText: 'เช่น ต้นหางนกยูงหน้าสวน · บ้านสวนสุข',
                border: OutlineInputBorder(),
              ),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'กรุณากรอกชื่อรายการต้นไม้' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _commonNameController,
              decoration: const InputDecoration(
                labelText: 'ชื่อสามัญพันธุ์ไม้ *',
                hintText: 'เช่น ราชพฤกษ์, ประดู่ป่า',
                border: OutlineInputBorder(),
              ),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'กรุณากรอกชื่อพันธุ์ไม้' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _communityController,
              decoration: const InputDecoration(
                labelText: 'ชื่อชุมชนที่ปลูก *',
                hintText: 'เช่น ชุมชนบ้านสวนสุข',
                border: OutlineInputBorder(),
              ),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'กรุณากรอกชื่อชุมชน' : null,
            ),
            const SizedBox(height: 12),
            if (widget.speciesList.isNotEmpty) ...[
              DropdownButtonFormField<String>(
                value: _selectedSpeciesId,
                decoration: const InputDecoration(
                  labelText: 'เชื่อมโยงข้อมูลสายพันธุ์ (Species)',
                  border: OutlineInputBorder(),
                ),
                items: widget.speciesList
                    .map(
                      (s) => DropdownMenuItem(
                        value: s.id,
                        child: Text('${s.title} (${s.scientificName})'),
                      ),
                    )
                    .toList(),
                onChanged: (v) {
                  if (v != null) setState(() => _selectedSpeciesId = v);
                },
              ),
              const SizedBox(height: 12),
            ],
            if (widget.volunteerList.isNotEmpty) ...[
              DropdownButtonFormField<String>(
                value: _selectedVolunteerId,
                decoration: const InputDecoration(
                  labelText: 'มอบหมายทีมอาสาสมัคร (Volunteers)',
                  border: OutlineInputBorder(),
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
                  if (v != null) setState(() => _selectedVolunteerId = v);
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
                      border: OutlineInputBorder(),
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
                      border: OutlineInputBorder(),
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
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: _isSubmitting ? null : _submit,
              icon: _isSubmitting
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.cloud_upload),
              label: Text(_isSubmitting ? 'กำลังส่งข้อมูล...' : 'บันทึกต้นไม้ขึ้นระบบ'),
            ),
          ],
        ),
      ),
    );
  }
}
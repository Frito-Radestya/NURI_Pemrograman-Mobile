import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_theme.dart';
import '../../data/app_controller.dart';
import '../../shared/widgets.dart';
import '../consultation/consultation_widgets.dart';
import '../consultation/nakes_chat_screen.dart';

enum StaffCategory { all, bidan, dokter, kader }

enum StaffWorkStatus {
  ready('Ready', 'Siap Melayani', AppColors.primary, AppColors.mint, Icons.check_circle_rounded),
  nugas('Nugas', 'Sedang Dinas Lapangan', AppColors.amber, Color(0xFFFFF7ED), Icons.work_outline_rounded),
  libur('Libur', 'Sedang Off / Libur', AppColors.muted, Color(0xFFF1F5F9), Icons.pause_circle_outline_rounded);

  const StaffWorkStatus(
    this.label,
    this.description,
    this.color,
    this.bg,
    this.icon,
  );

  final String label;
  final String description;
  final Color color;
  final Color bg;
  final IconData icon;
}

class StaffMember {
  const StaffMember({
    required this.id,
    required this.name,
    required this.role,
    required this.category,
    required this.facility,
    required this.schedule,
    required this.status,
    required this.dutyNote,
    required this.avatarIndex,
  });

  final String id;
  final String name;
  final String role;
  final StaffCategory category;
  final String facility;
  final String schedule;
  final StaffWorkStatus status;
  final String dutyNote;
  final int avatarIndex;

  StaffMember copyWith({StaffWorkStatus? status, String? dutyNote}) {
    return StaffMember(
      id: id,
      name: name,
      role: role,
      category: category,
      facility: facility,
      schedule: schedule,
      status: status ?? this.status,
      dutyNote: dutyNote ?? this.dutyNote,
      avatarIndex: avatarIndex,
    );
  }
}

class StaffScheduleScreen extends ConsumerStatefulWidget {
  const StaffScheduleScreen({super.key});

  @override
  ConsumerState<StaffScheduleScreen> createState() =>
      _StaffScheduleScreenState();
}

class _StaffScheduleScreenState extends ConsumerState<StaffScheduleScreen> {
  final _searchController = TextEditingController();
  StaffCategory _selectedCategory = StaffCategory.all;
  StaffWorkStatus? _statusFilter;

  late List<StaffMember> _staffList;

  @override
  void initState() {
    super.initState();
    _staffList = [
      const StaffMember(
        id: 'nakes_siti',
        name: 'Bidan Siti Aminah, S.Tr.Keb',
        role: 'Bidan Pembina Posyandu & KIA',
        category: StaffCategory.bidan,
        facility: 'Pustu Wilayah Binaan',
        schedule: 'Senin–Jumat • 08:00–14:00',
        status: StaffWorkStatus.ready,
        dutyNote: 'Siap pendampingan KMS & ANC',
        avatarIndex: 2,
      ),
      const StaffMember(
        id: 'nakes_hendra',
        name: 'dr. Hendra Pratama, Sp.A',
        role: 'Dokter Spesialis Anak & Konsultan Gizi',
        category: StaffCategory.dokter,
        facility: 'Puskesmas Wilayah Induk',
        schedule: 'Senin, Rabu, Jumat • 09:00–13:00',
        status: StaffWorkStatus.nugas,
        dutyNote: 'Poli Anak & Verifikasi Rujukan Stunting',
        avatarIndex: 4,
      ),
      const StaffMember(
        id: 'nakes_ratna',
        name: 'Bidan Ratna Dewi, A.Md.Keb',
        role: 'Bidan Praktik Mandiri & Imunisasi',
        category: StaffCategory.bidan,
        facility: 'Klinik Pratama Sehat',
        schedule: 'Selasa & Kamis • 10:00–16:00',
        status: StaffWorkStatus.ready,
        dutyNote: 'Layanan Vaksinasi Balita & Cek HB',
        avatarIndex: 5,
      ),
      const StaffMember(
        id: 'kader_nur',
        name: 'Kader Bu Nurhayati',
        role: 'Ketua Kader Posyandu Balita',
        category: StaffCategory.kader,
        facility: 'Posyandu Wilayah RW 03',
        schedule: 'Sesi Posyandu & Sweeping Balita',
        status: StaffWorkStatus.nugas,
        dutyNote: 'Input Penimbangan & Kunjungan Rumah',
        avatarIndex: 7,
      ),
      const StaffMember(
        id: 'nakes_farida',
        name: 'dr. Farida Rahmawati',
        role: 'Dokter Umum Puskesmas Pembina',
        category: StaffCategory.dokter,
        facility: 'Puskesmas Kelurahan',
        schedule: 'Senin–Sabtu • 08:00–14:00',
        status: StaffWorkStatus.ready,
        dutyNote: 'Skrining KEK Ibu Hamil & USG Dasar',
        avatarIndex: 3,
      ),
      const StaffMember(
        id: 'kader_joko',
        name: 'Kader Joko Susanto',
        role: 'Kader Meja 2 (Penimbangan & Ukur TB)',
        category: StaffCategory.kader,
        facility: 'Posyandu Wilayah RW 03',
        schedule: 'Sesi Timbang Tiap Selasa & Jumat',
        status: StaffWorkStatus.ready,
        dutyNote: 'Pengukuran Antropometri Digital',
        avatarIndex: 6,
      ),
      const StaffMember(
        id: 'kader_sri',
        name: 'Kader Sri Wahyuni',
        role: 'Kader Meja 4 (Penyuluhan & PMT Gizi)',
        category: StaffCategory.kader,
        facility: 'Posyandu Wilayah RW 03',
        schedule: 'Rabu & Sabtu • 09:00–12:00',
        status: StaffWorkStatus.libur,
        dutyNote: 'Cuti Pelatihan Kader Tingkat Kota',
        avatarIndex: 8,
      ),
    ];
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _updateStatus(String id, StaffWorkStatus newStatus) {
    setState(() {
      _staffList = _staffList.map((m) {
        if (m.id == id) {
          return m.copyWith(status: newStatus);
        }
        return m;
      }).toList();
    });
    showNuriSnack(
      context,
      'Status kerja diperbarui menjadi ${newStatus.label}',
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(appControllerProvider);
    final assignedIds = state.assignedNakesIds;
    final query = _searchController.text.trim().toLowerCase();
    final filtered = _staffList.where((m) {
      if (_selectedCategory != StaffCategory.all &&
          m.category != _selectedCategory) {
        return false;
      }
      if (_statusFilter != null && m.status != _statusFilter) {
        return false;
      }
      if (query.isNotEmpty) {
        final matchName = m.name.toLowerCase().contains(query);
        final matchRole = m.role.toLowerCase().contains(query);
        final matchFacility = m.facility.toLowerCase().contains(query);
        if (!matchName && !matchRole && !matchFacility) return false;
      }
      return true;
    }).toList();

    final readyCount =
        _staffList.where((m) => m.status == StaffWorkStatus.ready).length;
    final nugasCount =
        _staffList.where((m) => m.status == StaffWorkStatus.nugas).length;
    final liburCount =
        _staffList.where((m) => m.status == StaffWorkStatus.libur).length;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CurvedHeader(
              borderRadius: 32,
              padding: EdgeInsets.fromLTRB(
                20,
                MediaQuery.paddingOf(context).top + 10,
                20,
                22,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          GestureDetector(
                            onTap: () => Navigator.of(context).pop(),
                            child: Container(
                              width: 36,
                              height: 36,
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.2),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.arrow_back_rounded,
                                color: Colors.white,
                                size: 20,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          const NuriLogo(compact: true, onDark: true),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const Text(
                          'Jadwal & Tim',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Jadwal Bidan, Dokter & Kader',
                    style: TextStyle(
                      fontFamily: 'Nunito',
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                      letterSpacing: -0.3,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Pantau ketersediaan real-time nakes & rekan kader Posyandu',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 12,
                      color: Colors.white70,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 14),
                  // Snapshot status pill
                  Row(
                    children: [
                      _StatusBadge(
                        label: '$readyCount Ready',
                        color: AppColors.primary,
                        bgColor: Colors.white,
                        isActive: _statusFilter == StaffWorkStatus.ready,
                        onTap: () {
                          setState(() {
                            _statusFilter =
                                _statusFilter == StaffWorkStatus.ready
                                    ? null
                                    : StaffWorkStatus.ready;
                          });
                        },
                      ),
                      const SizedBox(width: 8),
                      _StatusBadge(
                        label: '$nugasCount Nugas',
                        color: AppColors.amber,
                        bgColor: Colors.white,
                        isActive: _statusFilter == StaffWorkStatus.nugas,
                        onTap: () {
                          setState(() {
                            _statusFilter =
                                _statusFilter == StaffWorkStatus.nugas
                                    ? null
                                    : StaffWorkStatus.nugas;
                          });
                        },
                      ),
                      const SizedBox(width: 8),
                      _StatusBadge(
                        label: '$liburCount Libur',
                        color: AppColors.muted,
                        bgColor: Colors.white,
                        isActive: _statusFilter == StaffWorkStatus.libur,
                        onTap: () {
                          setState(() {
                            _statusFilter =
                                _statusFilter == StaffWorkStatus.libur
                                    ? null
                                    : StaffWorkStatus.libur;
                          });
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 14),
                  // Search bar
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.line),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.search_rounded,
                          size: 20,
                          color: AppColors.muted,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: TextField(
                            controller: _searchController,
                            onChanged: (_) => setState(() {}),
                            decoration: const InputDecoration(
                              hintText: 'Cari nama bidan, dokter, atau kader…',
                              hintStyle: TextStyle(
                                fontSize: 13,
                                color: AppColors.muted,
                              ),
                              border: InputBorder.none,
                              isDense: true,
                              contentPadding: EdgeInsets.symmetric(
                                vertical: 12,
                              ),
                            ),
                          ),
                        ),
                        if (_searchController.text.isNotEmpty)
                          GestureDetector(
                            onTap: () {
                              _searchController.clear();
                              setState(() {});
                            },
                            child: const Icon(
                              Icons.close_rounded,
                              size: 18,
                              color: AppColors.muted,
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  // Filter kategori
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _CategoryChip(
                          label: 'Semua (${_staffList.length})',
                          selected: _selectedCategory == StaffCategory.all,
                          onTap: () => setState(
                            () => _selectedCategory = StaffCategory.all,
                          ),
                        ),
                        const SizedBox(width: 8),
                        _CategoryChip(
                          label: 'Bidan',
                          selected: _selectedCategory == StaffCategory.bidan,
                          onTap: () => setState(
                            () => _selectedCategory = StaffCategory.bidan,
                          ),
                        ),
                        const SizedBox(width: 8),
                        _CategoryChip(
                          label: 'Dokter',
                          selected: _selectedCategory == StaffCategory.dokter,
                          onTap: () => setState(
                            () => _selectedCategory = StaffCategory.dokter,
                          ),
                        ),
                        const SizedBox(width: 8),
                        _CategoryChip(
                          label: 'Kader',
                          selected: _selectedCategory == StaffCategory.kader,
                          onTap: () => setState(
                            () => _selectedCategory = StaffCategory.kader,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Daftar Petugas (${filtered.length})',
                        style: const TextStyle(
                          fontFamily: 'Nunito',
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: AppColors.onSurface,
                        ),
                      ),
                      if (_statusFilter != null)
                        GestureDetector(
                          onTap: () => setState(() => _statusFilter = null),
                          child: const Text(
                            'Reset Status',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  if (filtered.isEmpty)
                    const EmptyState(
                      title: 'Tidak ada petugas ditemukan',
                      body: 'Coba ubah kata kunci pencarian atau filter.',
                      icon: Icons.person_search_rounded,
                    )
                  else
                    ...filtered.map(
                      (staff) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _StaffCard(
                          staff: staff,
                          isAssigned: assignedIds.contains(staff.id),
                          onToggleAssign: (staff.category == StaffCategory.bidan ||
                                  staff.category == StaffCategory.dokter)
                              ? () {
                                  ref
                                      .read(appControllerProvider.notifier)
                                      .toggleNakesAssignment(staff.id);
                                  final willAssign =
                                      !assignedIds.contains(staff.id);
                                  showNuriSnack(
                                    context,
                                    willAssign
                                        ? '${staff.name} ditugaskan mendampingi Ibu.'
                                        : 'Penugasan ${staff.name} dibatalkan.',
                                  );
                                }
                              : null,
                          onStatusChanged: (newStatus) =>
                              _updateStatus(staff.id, newStatus),
                          onChat: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => NakesChatScreen(
                                  item: NakesItem(
                                    id: staff.id,
                                    name: staff.name,
                                    role: staff.role,
                                    facility: staff.facility,
                                    specialty: staff.dutyNote,
                                    status: staff.status.label,
                                    isReady: staff.status == StaffWorkStatus.ready,
                                    schedule: staff.schedule,
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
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

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({
    required this.label,
    required this.color,
    required this.bgColor,
    required this.isActive,
    required this.onTap,
  });

  final String label;
  final Color color;
  final Color bgColor;
  final bool isActive;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: isActive ? color : bgColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isActive ? Colors.white : color.withValues(alpha: 0.3),
            width: 1.2,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: isActive ? Colors.white : color,
          ),
        ),
      ),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  const _CategoryChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.line,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: selected ? Colors.white : AppColors.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}

class _StaffCard extends StatelessWidget {
  const _StaffCard({
    required this.staff,
    required this.onStatusChanged,
    required this.onChat,
    this.isAssigned = false,
    this.onToggleAssign,
  });

  final StaffMember staff;
  final ValueChanged<StaffWorkStatus> onStatusChanged;
  final VoidCallback onChat;
  final bool isAssigned;
  final VoidCallback? onToggleAssign;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppAvatar(
                name: staff.name,
                index: staff.avatarIndex,
                size: 46,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            staff.name,
                            style: const TextStyle(
                              fontFamily: 'Nunito',
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                              color: AppColors.onSurface,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      staff.role,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primaryDark,
                      ),
                    ),
                    const SizedBox(height: 1),
                    Text(
                      staff.facility,
                      style: const TextStyle(
                        fontSize: 11.5,
                        color: AppColors.muted,
                      ),
                    ),
                  ],
                ),
              ),
              _StatusPillMenu(
                currentStatus: staff.status,
                onSelected: onStatusChanged,
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(height: 1, color: AppColors.line),
          const SizedBox(height: 10),
          Row(
            children: [
              const Icon(
                Icons.calendar_month_rounded,
                size: 15,
                color: AppColors.primary,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  staff.schedule,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.onSurface,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              const Icon(
                Icons.info_outline_rounded,
                size: 15,
                color: AppColors.muted,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  staff.dutyNote,
                  style: const TextStyle(
                    fontSize: 11.5,
                    color: AppColors.muted,
                  ),
                ),
              ),
              if (onToggleAssign != null) ...[
                const SizedBox(width: 8),
                InkWell(
                  onTap: onToggleAssign,
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: isAssigned
                          ? AppColors.primary
                          : AppColors.surfaceSubtle,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: isAssigned
                            ? AppColors.primary
                            : AppColors.line,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          isAssigned
                              ? Icons.check_circle_rounded
                              : Icons.add_circle_outline_rounded,
                          size: 13,
                          color: isAssigned ? Colors.white : AppColors.muted,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          isAssigned ? 'Ditugaskan' : 'Tugaskan',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: isAssigned
                                ? Colors.white
                                : AppColors.onSurface,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
              const SizedBox(width: 6),
              InkWell(
                onTap: onChat,
                borderRadius: BorderRadius.circular(10),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primarySoft,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.chat_bubble_outline_rounded,
                        size: 13,
                        color: AppColors.primaryDark,
                      ),
                      SizedBox(width: 4),
                      Text(
                        'Pesan',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primaryDark,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatusPillMenu extends StatelessWidget {
  const _StatusPillMenu({
    required this.currentStatus,
    required this.onSelected,
  });

  final StaffWorkStatus currentStatus;
  final ValueChanged<StaffWorkStatus> onSelected;

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<StaffWorkStatus>(
      initialValue: currentStatus,
      onSelected: onSelected,
      tooltip: 'Ubah status kerja',
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      itemBuilder: (context) => StaffWorkStatus.values
          .map(
            (status) => PopupMenuItem<StaffWorkStatus>(
              value: status,
              child: Row(
                children: [
                  Icon(status.icon, size: 16, color: status.color),
                  const SizedBox(width: 8),
                  Text(
                    status.label,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: status.color,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '• ${status.description}',
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.muted,
                    ),
                  ),
                ],
              ),
            ),
          )
          .toList(),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
        decoration: BoxDecoration(
          color: currentStatus.bg,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: currentStatus.color.withValues(alpha: 0.3),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(currentStatus.icon, size: 13, color: currentStatus.color),
            const SizedBox(width: 4),
            Text(
              currentStatus.label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w800,
                color: currentStatus.color,
              ),
            ),
            const SizedBox(width: 2),
            Icon(
              Icons.arrow_drop_down_rounded,
              size: 16,
              color: currentStatus.color,
            ),
          ],
        ),
      ),
    );
  }
}

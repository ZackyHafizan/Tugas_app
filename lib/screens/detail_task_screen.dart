import 'package:flutter/material.dart';
import '../models/task_model.dart';

class DetailTaskScreen extends StatefulWidget {
  final Task task;

  const DetailTaskScreen({super.key, required this.task});

  @override
  State<DetailTaskScreen> createState() => _DetailTaskScreenState();
}

class _DetailTaskScreenState extends State<DetailTaskScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animController;
  late Animation<double> _fadeAnim;
  late Animation<Offset> _slideAnim;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    _fadeAnim =
        CurvedAnimation(parent: _animController, curve: Curves.easeIn);
    _slideAnim = Tween<Offset>(
      begin: const Offset(0, 0.1),
      end: Offset.zero,
    ).animate(
        CurvedAnimation(parent: _animController, curve: Curves.easeOut));
    _animController.forward();
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  Color _priorityColor(String priority) {
    switch (priority) {
      case 'Tinggi':
        return const Color(0xFFFF6B6B);
      case 'Sedang':
        return const Color(0xFFFFB347);
      case 'Rendah':
        return const Color(0xFF6BCB77);
      default:
        return const Color(0xFF6BCB77);
    }
  }

  String _formatFullDate(DateTime date) {
    const days = [
      'Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu', 'Minggu'
    ];
    const months = [
      'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
      'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember'
    ];
    final dayName = days[date.weekday - 1];
    return '$dayName, ${date.day} ${months[date.month - 1]} ${date.year}';
  }

  int _daysUntilDeadline() {
    final now = DateTime.now();
    final deadline = DateTime(
      widget.task.deadline.year,
      widget.task.deadline.month,
      widget.task.deadline.day,
    );
    final today = DateTime(now.year, now.month, now.day);
    return deadline.difference(today).inDays;
  }

  @override
  Widget build(BuildContext context) {
    final task = widget.task;
    final priorityColor = _priorityColor(task.priority);
    final daysLeft = _daysUntilDeadline();
    final isOverdue = daysLeft < 0 && !task.isDone;

    return Scaffold(
      backgroundColor: const Color(0xFF0F0E17),
      body: CustomScrollView(
        slivers: [
          // Hero App Bar
          SliverAppBar(
            expandedHeight: 100,
            pinned: true,
            backgroundColor: const Color(0xFF0F0E17),
            leading: GestureDetector(
              onTap: () => Navigator.pop(context),
              child: Container(
                margin: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.black26,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.arrow_back_rounded,
                  color: Colors.white,
                ),
              ),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      priorityColor.withValues(alpha: 0.7),
                      const Color(0xFF6C63FF),
                    ],
                  ),
                ),
                child: const SizedBox.shrink(),
              ),
              title: Padding(
                padding: const EdgeInsets.only(left: 8),
                child: Text(
                  task.subject.isNotEmpty ? task.subject : task.title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              titlePadding: const EdgeInsets.only(left: 56, bottom: 16),
            ),
          ),

          // Body
          SliverToBoxAdapter(
            child: FadeTransition(
              opacity: _fadeAnim,
              child: SlideTransition(
                position: _slideAnim,
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Countdown Card
                      if (!task.isDone)
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: isOverdue
                                  ? [
                                      const Color(0xFFFF6B6B)
                                          .withValues(alpha: 0.2),
                                      const Color(0xFFFF6B6B)
                                          .withValues(alpha: 0.05),
                                    ]
                                  : daysLeft <= 3
                                      ? [
                                          const Color(0xFFFFB347)
                                              .withValues(alpha: 0.2),
                                          const Color(0xFFFFB347)
                                              .withValues(alpha: 0.05),
                                        ]
                                      : [
                                          const Color(0xFF6C63FF)
                                              .withValues(alpha: 0.2),
                                          const Color(0xFF6C63FF)
                                              .withValues(alpha: 0.05),
                                        ],
                            ),
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(
                              color: isOverdue
                                  ? const Color(0xFFFF6B6B).withValues(alpha: 0.4)
                                  : daysLeft <= 3
                                      ? const Color(0xFFFFB347)
                                          .withValues(alpha: 0.4)
                                      : const Color(0xFF6C63FF)
                                          .withValues(alpha: 0.3),
                            ),
                          ),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(14),
                                decoration: BoxDecoration(
                                  color: isOverdue
                                      ? const Color(0xFFFF6B6B)
                                          .withValues(alpha: 0.2)
                                      : daysLeft <= 3
                                          ? const Color(0xFFFFB347)
                                              .withValues(alpha: 0.2)
                                          : const Color(0xFF6C63FF)
                                              .withValues(alpha: 0.2),
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  isOverdue
                                      ? Icons.alarm_off_rounded
                                      : Icons.alarm_rounded,
                                  color: isOverdue
                                      ? const Color(0xFFFF6B6B)
                                      : daysLeft <= 3
                                          ? const Color(0xFFFFB347)
                                          : const Color(0xFF6C63FF),
                                  size: 28,
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      isOverdue
                                          ? 'Melewati deadline!'
                                          : daysLeft == 0
                                              ? 'Deadline hari ini!'
                                              : 'Sisa waktu',
                                      style: TextStyle(
                                        color: isOverdue
                                            ? const Color(0xFFFF6B6B)
                                            : daysLeft <= 3
                                                ? const Color(0xFFFFB347)
                                                : Colors.white70,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      isOverdue
                                          ? '${daysLeft.abs()} hari yang lalu'
                                          : daysLeft == 0
                                              ? 'Harus selesai hari ini!'
                                              : '$daysLeft hari lagi',
                                      style: TextStyle(
                                        color: isOverdue
                                            ? const Color(0xFFFF6B6B)
                                            : daysLeft <= 3
                                                ? const Color(0xFFFFB347)
                                                : Colors.white,
                                        fontSize: 20,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),

                      const SizedBox(height: 20),

                      // Info Cards Grid
                      Row(
                        children: [
                          Expanded(
                            child: _infoCard(
                              icon: Icons.flag_rounded,
                              label: 'Prioritas',
                              value: task.priority,
                              color: priorityColor,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _infoCard(
                              icon: Icons.calendar_today_rounded,
                              label: 'Deadline',
                              value: _formatFullDate(task.deadline),
                              color: const Color(0xFF3ECFCF),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),

                      // Mata Kuliah
                      if (task.subject.isNotEmpty) ...[
                        _sectionTitle('Mata Kuliah'),
                        const SizedBox(height: 10),
                        _contentCard(
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF6C63FF)
                                      .withValues(alpha: 0.15),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: const Icon(
                                  Icons.menu_book_rounded,
                                  color: Color(0xFF6C63FF),
                                  size: 20,
                                ),
                              ),
                              const SizedBox(width: 14),
                              Text(
                                task.subject,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 20),
                      ],

                      // Deskripsi
                      _sectionTitle('Deskripsi Tugas'),
                      const SizedBox(height: 10),
                      _contentCard(
                        child: task.description.isEmpty
                            ? const Row(
                                children: [
                                  Icon(Icons.info_outline_rounded,
                                      color: Colors.white38, size: 18),
                                  SizedBox(width: 10),
                                  Text(
                                    'Tidak ada deskripsi',
                                    style: TextStyle(
                                      color: Colors.white38,
                                      fontSize: 14,
                                      fontStyle: FontStyle.italic,
                                    ),
                                  ),
                                ],
                              )
                            : Text(
                                task.description,
                                style: const TextStyle(
                                  color: Colors.white70,
                                  fontSize: 15,
                                  height: 1.6,
                                ),
                              ),
                      ),
                      const SizedBox(height: 32),

                      // Status Section
                      _sectionTitle('Status Tugas'),
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: const Color(0xFF1A1A2E),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: Colors.white12),
                        ),
                        child: Row(
                          children: [
                            AnimatedContainer(
                              duration: const Duration(milliseconds: 300),
                              width: 28,
                              height: 28,
                              decoration: BoxDecoration(
                                color: task.isDone
                                    ? const Color(0xFF6C63FF)
                                    : Colors.transparent,
                                border: Border.all(
                                  color: task.isDone
                                      ? const Color(0xFF6C63FF)
                                      : Colors.white38,
                                  width: 2,
                                ),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: task.isDone
                                  ? const Icon(Icons.check_rounded,
                                      color: Colors.white, size: 18)
                                  : null,
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    task.isDone
                                        ? 'Tugas Selesai'
                                        : 'Belum Selesai',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 15,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  Text(
                                    task.isDone
                                        ? 'Kamu sudah menyelesaikan tugas ini!'
                                        : 'Tandai selesai dari halaman utama',
                                    style: const TextStyle(
                                      color: Colors.white38,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 30),

                      // Back Button
                      SizedBox(
                        width: double.infinity,
                        height: 54,
                        child: ElevatedButton.icon(
                          onPressed: () => Navigator.pop(context),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF6C63FF),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            elevation: 6,
                            shadowColor:
                                const Color(0xFF6C63FF).withValues(alpha: 0.4),
                          ),
                          icon: const Icon(Icons.arrow_back_rounded,
                              color: Colors.white),
                          label: const Text(
                            'Kembali ke Daftar Tugas',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Row(
      children: [
        Container(
          width: 4,
          height: 18,
          decoration: BoxDecoration(
            color: const Color(0xFF6C63FF),
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 10),
        Text(
          title,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _contentCard({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A2E),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white12),
      ),
      child: child,
    );
  }

  Widget _infoCard({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A2E),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 16),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  color: color.withValues(alpha: 0.8),
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

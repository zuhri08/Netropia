import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class TeacherQuizScreen extends StatefulWidget {
  const TeacherQuizScreen({super.key});

  @override
  State<TeacherQuizScreen> createState() => _TeacherQuizScreenState();
}

class _TeacherQuizScreenState extends State<TeacherQuizScreen> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  final _quizQuestionController = TextEditingController();
  final _quizOptionAController = TextEditingController();
  final _quizOptionBController = TextEditingController();
  final _quizOptionCController = TextEditingController();
  final _quizOptionDController = TextEditingController();

  int _quizCorrectAnswerIndex = 0;
  String _quizType = 'pre_test';
  String _selectedMateriForQuiz = 'Dasar Jaringan';

  final List<String> _materiOptions = [
    'Dasar Jaringan',
    'K3',
    'Komponen Komputer',
    'Perangkat Jaringan',
    'IP Address',
    'Kabel Jaringan',
  ];

  bool _isSubmitting = false;

  @override
  void dispose() {
    _quizQuestionController.dispose();
    _quizOptionAController.dispose();
    _quizOptionBController.dispose();
    _quizOptionCController.dispose();
    _quizOptionDController.dispose();
    super.dispose();
  }

  void _showMessage(String msg, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: isError ? AppTheme.accentRed : const Color(0xFF2E7D32),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _createQuizQuestion() async {
    final question = _quizQuestionController.text.trim();
    final optA = _quizOptionAController.text.trim();
    final optB = _quizOptionBController.text.trim();
    final optC = _quizOptionCController.text.trim();
    final optD = _quizOptionDController.text.trim();

    if (question.isEmpty || optA.isEmpty || optB.isEmpty || optC.isEmpty || optD.isEmpty) {
      _showMessage('Semua bidang soal dan 4 pilihan jawaban harus diisi.', isError: true);
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      final docRef = _firestore.collection('custom_quizzes').doc();

      await docRef.set({
        'id': docRef.id,
        'question': question,
        'options': [optA, optB, optC, optD],
        'answer': _quizCorrectAnswerIndex,
        'type': _quizType,
        'materiTitle': _selectedMateriForQuiz,
        'createdAt': FieldValue.serverTimestamp(),
      });

      _quizQuestionController.clear();
      _quizOptionAController.clear();
      _quizOptionBController.clear();
      _quizOptionCController.clear();
      _quizOptionDController.clear();

      _showMessage('Soal kuis baru berhasil ditambahkan!');
    } catch (e) {
      _showMessage('Gagal menambahkan soal: $e', isError: true);
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('Kelola Kuis & Hasil Ujian', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: AppTheme.primaryTeal,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.quiz_rounded, color: AppTheme.primaryTeal),
                        SizedBox(width: 8),
                        Text(
                          'Tambah Soal Kuis Baru',
                          style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    const Text('Tipe Kuis', style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 6),
                    DropdownButtonFormField<String>(
                      value: _quizType,
                      decoration: InputDecoration(
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      ),
                      items: const [
                        DropdownMenuItem(value: 'pre_test', child: Text('Pre-Test')),
                        DropdownMenuItem(value: 'post_test', child: Text('Post-Test')),
                        DropdownMenuItem(value: 'evaluasi', child: Text('Evaluasi Akhir')),
                      ],
                      onChanged: (val) {
                        if (val != null) setState(() => _quizType = val);
                      },
                    ),
                    const SizedBox(height: 14),
                    const Text('Topik Materi', style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 6),
                    DropdownButtonFormField<String>(
                      value: _selectedMateriForQuiz,
                      decoration: InputDecoration(
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      ),
                      items: _materiOptions.map((m) => DropdownMenuItem(value: m, child: Text(m, overflow: TextOverflow.ellipsis))).toList(),
                      onChanged: (val) {
                        if (val != null) setState(() => _selectedMateriForQuiz = val);
                      },
                    ),
                    const SizedBox(height: 14),
                    const Text('Pertanyaan / Soal', style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 6),
                    TextField(
                      controller: _quizQuestionController,
                      maxLines: 2,
                      decoration: InputDecoration(
                        hintText: 'Tuliskan kalimat soal...',
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                    const SizedBox(height: 14),
                    const Text('Pilihan Jawaban (Pilih Kunci Jawaban):', style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    _buildOptionInput('A', _quizOptionAController, 0),
                    const SizedBox(height: 8),
                    _buildOptionInput('B', _quizOptionBController, 1),
                    const SizedBox(height: 8),
                    _buildOptionInput('C', _quizOptionCController, 2),
                    const SizedBox(height: 8),
                    _buildOptionInput('D', _quizOptionDController, 3),
                    const SizedBox(height: 18),
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton.icon(
                        onPressed: _isSubmitting ? null : _createQuizQuestion,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.primaryTeal,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        icon: const Icon(Icons.add_circle_outline_rounded),
                        label: Text(_isSubmitting ? 'Menyimpan...' : 'Simpan Soal Ke Database Kuis'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'DAFTAR SOAL KUIS BUATAN GURU',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.1,
                color: isDark ? Colors.grey.shade400 : AppTheme.textMuted,
              ),
            ),
            const SizedBox(height: 10),
            StreamBuilder<QuerySnapshot>(
              stream: _firestore.collection('custom_quizzes').orderBy('createdAt', descending: true).snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
                final docs = snapshot.data!.docs;
                if (docs.isEmpty) {
                  return const Card(
                    child: Padding(
                      padding: EdgeInsets.all(20),
                      child: Center(child: Text('Belum ada soal kuis buatan guru.', style: TextStyle(color: Colors.grey))),
                    ),
                  );
                }
                return ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: docs.length,
                  itemBuilder: (context, index) {
                    final data = docs[index].data() as Map<String, dynamic>;
                    final typeLabel = data['type'] == 'pre_test' ? 'Pre-Test' : (data['type'] == 'post_test' ? 'Post-Test' : 'Evaluasi');
                    return Card(
                      margin: const EdgeInsets.only(bottom: 10),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: data['type'] == 'pre_test' ? Colors.orange.shade100 : Colors.green.shade100,
                          child: Text(typeLabel[0], style: const TextStyle(fontWeight: FontWeight.bold)),
                        ),
                        title: Text(data['question'] ?? 'Soal', style: const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text('Tipe: $typeLabel • Topik: ${data['materiTitle']} • Kunci: Opsi #${(data['answer'] ?? 0) + 1}'),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete_outline, color: AppTheme.accentRed),
                          onPressed: () async {
                            await _firestore.collection('custom_quizzes').doc(docs[index].id).delete();
                            _showMessage('Soal dihapus.');
                          },
                        ),
                      ),
                    );
                  },
                );
              },
            ),
            const SizedBox(height: 24),
            _buildQuizResultsSection(),
          ],
        ),
      ),
    );
  }

  Widget _buildOptionInput(String label, TextEditingController controller, int index) {
    final isSelected = _quizCorrectAnswerIndex == index;
    return Row(
      children: [
        Radio<int>(
          value: index,
          groupValue: _quizCorrectAnswerIndex,
          activeColor: AppTheme.primaryTeal,
          onChanged: (val) {
            if (val != null) setState(() => _quizCorrectAnswerIndex = val);
          },
        ),
        Expanded(
          child: TextField(
            controller: controller,
            decoration: InputDecoration(
              hintText: 'Jawaban $label ${isSelected ? '(KUNCI JAWABAN)' : ''}',
              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(color: isSelected ? AppTheme.primaryTeal : Colors.grey),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildQuizResultsSection() {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    return StreamBuilder<QuerySnapshot>(
      stream: _firestore
          .collection('quiz_results')
          .orderBy('createdAt', descending: true)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        final docs = snapshot.data?.docs ?? [];

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Analytics Card Topik Paling Banyak Salah
            _buildQuizAnalyticsCard(docs, isDark),

            const Text(
              'HASIL PRE-TEST & POST-TEST SISWA',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.1,
                color: AppTheme.textMuted,
              ),
            ),
            const SizedBox(height: 10),

            if (docs.isEmpty)
              const Card(
                child: Padding(
                  padding: EdgeInsets.all(20),
                  child: Center(
                    child: Text(
                      'Belum ada hasil kuis yang dikumpulkan oleh siswa.',
                      style: TextStyle(color: Colors.grey),
                    ),
                  ),
                ),
              )
            else
              ListView.builder(
            }

            return ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: docs.length,
              itemBuilder: (context, index) {
                final data = docs[index].data() as Map<String, dynamic>;
                final namaSiswa = data['namaSiswa'] ?? 'Siswa';
                final kelas = data['kelas'] ?? '-';
                final materiTitle = data['materiTitle'] ?? 'Kuis';
                final testType = data['testType'] ?? 'Tes';
                final score = data['score'] ?? 0;
                final correct = data['correct'] ?? 0;
                final total = data['totalQuestions'] ?? 25;
                final cheatCount = data['cheatViolations'] ?? 0;
                final isCheated = cheatCount > 0;

                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            CircleAvatar(
                              backgroundColor: score >= 75 ? Colors.green.shade100 : Colors.orange.shade100,
                              child: Text(
                                '$score',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: score >= 75 ? Colors.green.shade900 : Colors.orange.shade900,
                                  fontSize: 14,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '$namaSiswa ($kelas)',
                                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '$testType: $materiTitle • Benar $correct dari $total',
                                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: isCheated ? AppTheme.accentRed.withOpacity(0.12) : Colors.green.withOpacity(0.12),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                isCheated ? '⚠️ Curang ($cheatCount x)' : '✅ Jujur',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: isCheated ? AppTheme.accentRed : Colors.green.shade800,
                                ),
                              ),
                            ),
                          ],
                        ),
                        if (isCheated) ...[
                          const SizedBox(height: 10),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: AppTheme.accentRed.withOpacity(0.08),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: AppTheme.accentRed.withOpacity(0.3)),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.warning_amber_rounded, color: AppTheme.accentRed, size: 18),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    'Peringatan: Siswa terdeteksi keluar dari layar kuis sebanyak $cheatCount kali saat tes!',
                                    style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold, color: AppTheme.accentRed),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                );
              },
            );
          },
        );
      },
    );
  }

  Widget _buildQuizAnalyticsCard(List<QueryDocumentSnapshot> docs, bool isDark) {
    if (docs.isEmpty) return const SizedBox.shrink();

    int totalSubmissions = docs.length;
    int totalScoreSum = 0;
    int passedCount = 0;
    int cheatedCount = 0;

    Map<String, List<int>> topicScores = {};

    for (var doc in docs) {
      final data = doc.data() as Map<String, dynamic>;
      final score = (data['score'] as num?)?.toInt() ?? 0;
      final topic = data['materiTitle']?.toString() ?? 'Lainnya';
      final cheatCount = (data['cheatViolations'] as num?)?.toInt() ?? 0;

      totalScoreSum += score;
      if (score >= 75) passedCount++;
      if (cheatCount > 0) cheatedCount++;

      topicScores.putIfAbsent(topic, () => []).add(score);
    }

    final double avgScore = totalScoreSum / totalSubmissions;
    final double passRate = (passedCount / totalSubmissions) * 100;

    String hardestTopic = '-';
    double lowestAvgScore = 100.0;

    topicScores.forEach((topic, scores) {
      double avg = scores.reduce((a, b) => a + b) / scores.length;
      if (avg < lowestAvgScore) {
        lowestAvgScore = avg;
        hardestTopic = topic;
      }
    });

    double errorRate = (100 - lowestAvgScore).clamp(0, 100);

    return Card(
      margin: const EdgeInsets.only(bottom: 20),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryTeal.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.analytics_rounded, color: AppTheme.primaryTeal, size: 24),
                ),
                const SizedBox(width: 10),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Analitik Kuis & Analisis Topik Sulit',
                        style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                      ),
                      Text(
                        'Rangkuman evaluasi hasil ujian seluruh siswa',
                        style: TextStyle(fontSize: 11, color: AppTheme.textMuted),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                _buildAnalyticsMetric('Rata-Rata Skor', avgScore.toStringAsFixed(1), Icons.assessment_rounded, Colors.blue),
                const SizedBox(width: 8),
                _buildAnalyticsMetric('Kelulusan (≥75)', '${passRate.round()}%', Icons.check_circle_rounded, Colors.green),
                const SizedBox(width: 8),
                _buildAnalyticsMetric('Kecurangan', '$cheatedCount Siswa', Icons.warning_amber_rounded, AppTheme.accentRed),
              ],
            ),
            const SizedBox(height: 16),
            const Divider(),
            const SizedBox(height: 10),
            if (hardestTopic != '-') ...[
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.amber.shade50,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: Colors.amber.shade300),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.report_problem_rounded, color: Colors.amber, size: 20),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Topik Paling Banyak Salah: $hardestTopic',
                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.brown.shade900),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: LinearProgressIndicator(
                              value: errorRate / 100,
                              minHeight: 8,
                              backgroundColor: Colors.amber.shade200,
                              valueColor: AlwaysStoppedAnimation<Color>(Colors.red.shade700),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          '${errorRate.round()}% Salah',
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.red.shade800),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '💡 Rekomendasi Evaluasi Guru: Tingkat kesalahan siswa pada topik "$hardestTopic" mencapai ${errorRate.round()}%. Disarankan untuk mengulas kembali topik ini saat tatap muka di kelas.',
                      style: TextStyle(fontSize: 11.5, height: 1.4, color: Colors.brown.shade900),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildAnalyticsMetric(String label, String value, IconData icon, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withValues(alpha: 0.2)),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(height: 6),
            Text(value, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5, color: color)),
            const SizedBox(height: 2),
            Text(label, textAlign: TextAlign.center, style: const TextStyle(fontSize: 10, color: AppTheme.textMuted)),
          ],
        ),
      ),
    );
  }
    );
  }
}

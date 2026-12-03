import 'dart:async';
import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class QuizResultSaveStatus {
  final bool success;
  final bool isQueued;
  final String message;

  QuizResultSaveStatus({
    required this.success,
    required this.isQueued,
    required this.message,
  });
}

class QuizResultService {
  static final QuizResultService _instance = QuizResultService._internal();
  factory QuizResultService() => _instance;
  QuizResultService._internal();

  static const String _pendingQuizQueueKey = 'pending_quiz_results_queue';

  /// Menyimpan hasil kuis dengan ID deterministik, retry otomatis 3x, dan offline queue
  Future<QuizResultSaveStatus> saveResult({
    required String materiId,
    required String materiTitle,
    required String testType,
    required int score,
    required int correctCount,
    required int wrongCount,
    required int cheatViolations,
    required bool hasCheated,
  }) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      return QuizResultSaveStatus(
        success: false,
        isQueued: false,
        message: 'Gagal menyimpan: Pengguna belum login.',
      );
    }

    final uid = user.uid;
    String namaSiswa = user.displayName ?? 'Siswa';
    String nisn = '-';
    String kelas = '';

    try {
      final userDoc = await FirebaseFirestore.instance.collection('users').doc(uid).get();
      if (userDoc.exists) {
        final uData = userDoc.data()!;
        namaSiswa = uData['nama'] ?? uData['namaSiswa'] ?? namaSiswa;
        nisn = uData['nisn'] ?? nisn;
        kelas = uData['kelas'] ?? '';
      }
    } catch (e) {
      debugPrint('Warning: Tidak dapat membaca profil user untuk kuis: $e');
    }

    if (kelas.trim().isEmpty) {
      kelas = 'Belum Ditentukan';
    }

    // Hitung nomor percobaan
    final prefs = await SharedPreferences.getInstance();
    final attemptKey = 'quiz_attempt_${uid}_${materiId}_$testType';
    final attemptNumber = (prefs.getInt(attemptKey) ?? 0) + 1;
    await prefs.setInt(attemptKey, attemptNumber);

    final docId = '${uid}_${materiId}_${testType}_$attemptNumber';

    final payload = {
      'docId': docId,
      'materiId': materiId,
      'materiTitle': materiTitle,
      'testType': testType,
      'siswaId': uid,
      'namaSiswa': namaSiswa,
      'nisn': nisn,
      'kelas': kelas,
      'score': score,
      'correctCount': correctCount,
      'wrongCount': wrongCount,
      'cheatViolations': cheatViolations,
      'hasCheated': hasCheated,
      'attemptNumber': attemptNumber,
      'timestamp': DateTime.now().toIso8601String(),
    };

    // Percobaan Retry hingga 3 kali dengan backoff
    bool isSuccess = false;
    for (int i = 0; i < 3; i++) {
      try {
        await FirebaseFirestore.instance
            .collection('quiz_results')
            .doc(docId)
            .set({
          ...payload,
          'createdAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true)).timeout(const Duration(seconds: 5));

        isSuccess = true;
        break;
      } catch (e) {
        debugPrint('Retry ${i + 1}/3 gagal menyimpan kuis $docId: $e');
        if (i < 2) {
          await Future.delayed(Duration(seconds: (i + 1) * 2));
        }
      }
    }

    if (isSuccess) {
      return QuizResultSaveStatus(
        success: true,
        isQueued: false,
        message: 'Nilai kuis berhasil tersimpan di server.',
      );
    } else {
      // Jika tetap gagal (offline/jaringan), simpan ke antrean lokal
      await _addToPendingQueue(payload);
      return QuizResultSaveStatus(
        success: true,
        isQueued: true,
        message: 'Koneksi lambat. Nilai tersimpan secara lokal dan akan otomatis terkirim saat online.',
      );
    }
  }

  Future<void> _addToPendingQueue(Map<String, dynamic> payload) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final queue = prefs.getStringList(_pendingQuizQueueKey) ?? [];
      queue.add(jsonEncode(payload));
      await prefs.setStringList(_pendingQuizQueueKey, queue);
    } catch (e) {
      debugPrint('Error adding to pending quiz queue: $e');
    }
  }

  /// Memeriksa dan mengirimkan ulang antrean nilai kuis yang tertunda saat jaringan pulih
  Future<void> processPendingQueue() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final queue = prefs.getStringList(_pendingQuizQueueKey) ?? [];
      if (queue.isEmpty) return;

      final remainingQueue = <String>[];
      for (final itemStr in queue) {
        try {
          final Map<String, dynamic> data = jsonDecode(itemStr);
          final docId = data['docId']?.toString() ?? '';
          if (docId.isNotEmpty) {
            await FirebaseFirestore.instance
                .collection('quiz_results')
                .doc(docId)
                .set({
              ...data,
              'createdAt': FieldValue.serverTimestamp(),
            }, SetOptions(merge: true)).timeout(const Duration(seconds: 5));
          }
        } catch (e) {
          debugPrint('Gagal mengirim antrean kuis: $e');
          remainingQueue.add(itemStr);
        }
      }

      await prefs.setStringList(_pendingQuizQueueKey, remainingQueue);
    } catch (e) {
      debugPrint('Error processing pending quiz queue: $e');
    }
  }
}

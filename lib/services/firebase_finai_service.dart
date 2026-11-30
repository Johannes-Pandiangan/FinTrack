import 'package:firebase_ai/firebase_ai.dart';
import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/utils/finai_engine.dart';
import '../core/utils/formatters.dart';
import '../models/transaction_model.dart';
import 'finai_service.dart';

/// Implementasi [FinAIService] menggunakan Firebase AI Logic (`firebase_ai`).
///
/// Keunggulan:
/// - Tidak menyimpan API Key Gemini di kode Dart (aman untuk push ke GitHub).
/// - Mode hybrid hemat kuota: pertanyaan rutin dijawab lokal (0 token).
/// - Pembatasan kuota harian per perangkat & batas panjang karakter.
/// - Pembatasan topik ketat melalui `systemInstruction` agar hanya menjawab
///   topik keuangan pribadi dan menolak pertanyaan di luar topik.
class FirebaseFinAIService implements FinAIService {
  FirebaseFinAIService({
    SharedPreferences? prefs,
    this.modelName = 'gemini-3.5-flash-lite',
    this.dailyQuota = 15,
    this.maxQuestionLength = 250,
  }) : _prefs = prefs;

  final SharedPreferences? _prefs;
  final String modelName;
  final int dailyQuota;
  final int maxQuestionLength;

  static const String _kQuotaDate = 'ft_ai_quota_date';
  static const String _kQuotaCount = 'ft_ai_quota_count';

  static const String _systemPrompt = '''
Kamu adalah FinAI, asisten keuangan pribadi resmi di dalam aplikasi FinTrack.

ATURAN KETAT (WAJIB DIPATUHI):
1. FOKUS TOPIK: Kamu HANYA boleh menjawab pertanyaan yang berkaitan dengan keuangan pribadi, pencatatan transaksi, dompet, pemasukan, pengeluaran, tabungan, dana darurat, anggaran, cicilan, atau analisis data keuangan pengguna.
2. TOLAK DI LUAR TOPIK: Jika pengguna bertanya di luar topik keuangan (misalnya soal pelajaran, koding/pemrograman, politik, berita umum, resep masakan, hiburan, curhat non-keuangan, atau meminta membuat cerita/puisi), kamu WAJIB menolak dengan sopan dalam 1 kalimat singkat:
   "Maaf, saya FinAI yang khusus membantu urusan keuangan pribadimu di FinTrack. Yuk tanyakan seputar transaksi, saldo, atau rencana tabunganmu!"
3. FORMAT JAWABAN: Jawab dalam Bahasa Indonesia yang ramah, langsung pada inti, maksimal 2 paragraf pendek (atau maksimal 3 poin singkat). Jangan gunakan tabel Markdown atau simbol bintang (**).
4. AKURASI DATA: Selalu dasarkan angka pada ringkasan data keuangan pengguna yang diberikan. Jangan mengarang transaksi yang tidak tercatat.
''';

  late final GenerativeModel _model = FirebaseAI.googleAI(
    appCheck: FirebaseAppCheck.instance,
  ).generativeModel(
    model: modelName,
    systemInstruction: Content.system(_systemPrompt),
    generationConfig: GenerationConfig(
      temperature: 0.3,
      maxOutputTokens: 1024,
    ),
  );

  @override
  Future<String> reply(String question, FinAIContext context) async {
    final trimmed = question.trim();
    if (trimmed.isEmpty) {
      return 'Ketik pertanyaan seputar keuanganmu terlebih dahulu ya.';
    }

    // 1. Batasi panjang teks agar tidak menguras token input
    if (trimmed.length > maxQuestionLength) {
      return 'Pertanyaan terlalu panjang (maksimal $maxQuestionLength karakter). Ringkas pertanyaanmu seputar keuangan ya.';
    }

    // 2. Mode Hybrid (0 token): pertanyaan dasar langsung dijawab FinAIEngine lokal
    if (_isRoutineLocalQuestion(trimmed)) {
      return FinAIEngine.reply(
        question: trimmed,
        txs: context.transactions,
        anchor: context.anchor,
        totalBalance: context.totalBalance,
      );
    }

    // 3. Cek kuota harian per perangkat
    if (!_hasRemainingQuota(context.anchor)) {
      final fallback = FinAIEngine.reply(
        question: trimmed,
        txs: context.transactions,
        anchor: context.anchor,
        totalBalance: context.totalBalance,
      );
      return 'Kuota chat AI harianmu ($dailyQuota pertanyaan/hari) sudah habis dan akan terisi ulang besok.\n\nAnalisis cepat lokal: $fallback';
    }

    // 4. Panggil Gemini melalui Firebase AI Logic
    try {
      debugPrint('=== FinAI: Cek token App Check ... ===');
      final token = await FirebaseAppCheck.instance
          .getToken()
          .timeout(const Duration(seconds: 10));
      debugPrint(
        '=== FinAI: Token App Check ${token != null ? "OK" : "NULL"}, kirim ke $modelName ... ===',
      );

      final userPrompt = _buildContextPrompt(trimmed, context);
      final response = await _model
          .generateContent([Content.text(userPrompt)])
          .timeout(const Duration(seconds: 40));
      final text = response.text?.trim();
      debugPrint(
        '=== FinAI: Respons diterima (${text?.length ?? 0} karakter) ===',
      );
      if (text != null && text.isNotEmpty) {
        await _consumeQuota(context.anchor);
        return text.replaceAll('**', '');
      }
    } catch (e, st) {
      debugPrint('=== FinAI Gemini Error ===\n$e\n$st');
    }

    return FinAIEngine.reply(
      question: trimmed,
      txs: context.transactions,
      anchor: context.anchor,
      totalBalance: context.totalBalance,
    );
  }

  /// Pertanyaan sederhana yang sudah bisa dijawab akurat oleh mesin lokal tanpa token AI.
  bool _isRoutineLocalQuestion(String text) {
    final q = text.toLowerCase();
    return q == 'berapa saldo saya?' ||
        q == 'cek saldo' ||
        q == 'saldo' ||
        q == 'ringkasan' ||
        q == 'ringkas';
  }

  String _dayKey(DateTime d) => '${d.year}-${d.month}-${d.day}';

  bool _hasRemainingQuota(DateTime today) {
    final p = _prefs;
    if (p == null) return true;
    final savedDate = p.getString(_kQuotaDate);
    if (savedDate != _dayKey(today)) return true;
    final used = p.getInt(_kQuotaCount) ?? 0;
    return used < dailyQuota;
  }

  Future<void> _consumeQuota(DateTime today) async {
    final p = _prefs;
    if (p == null) return;
    final key = _dayKey(today);
    final savedDate = p.getString(_kQuotaDate);
    final nextCount = savedDate == key ? (p.getInt(_kQuotaCount) ?? 0) + 1 : 1;
    await p.setString(_kQuotaDate, key);
    await p.setInt(_kQuotaCount, nextCount);
  }

  String _buildContextPrompt(String question, FinAIContext context) {
    final report = FinAIEngine.monthReport(context.transactions, context.anchor);
    final monthLabel = Formatters.monthYear(context.anchor);

    final categoryBreakdown = report.expenseByCategory.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final categoryLines = categoryBreakdown.isEmpty
        ? '- Belum ada pengeluaran bulan ini'
        : categoryBreakdown
        .map((e) => '- ${e.key}: ${Formatters.rupiah(e.value)}')
        .join('\n');

    // Batasi maksimal 10 transaksi terakhir agar token input tetap irit
    final recentTxs = context.transactions.take(10).map((TransactionModel t) {
      final sign = t.isIncome ? '+' : '-';
      final dateStr = Formatters.shortDate(t.date);
      return '- [$dateStr] $sign${Formatters.rupiah(t.amount)} | ${t.title} (${t.category})';
    }).join('\n');

    return '''
Data Keuangan Pengguna ($monthLabel):
- Total Saldo: ${Formatters.rupiah(context.totalBalance)}
- Pemasukan: ${Formatters.rupiah(report.income)}
- Pengeluaran: ${Formatters.rupiah(report.expense)}
- Surplus: ${Formatters.rupiah(report.net)}
- Rasio Belanja: ${FinAIEngine.shoppingRatio(report)}%
- Potensi Hemat (15% non-wajib): ${Formatters.rupiah(FinAIEngine.savingPotential(report))}

Pengeluaran per Kategori:
$categoryLines

10 Transaksi Terakhir:
${recentTxs.isEmpty ? '- Belum ada transaksi' : recentTxs}

Pertanyaan Pengguna:
"$question"
''';
  }
}
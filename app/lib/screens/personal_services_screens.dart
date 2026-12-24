import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import '../models/models.dart';
import '../services/auth_service.dart';
import '../services/finance_service.dart';
import '../services/report_export.dart';
import '../theme/app_theme.dart';
import '../widgets/product_image_thumb.dart';
import 'personal_budget_screen.dart';

// ─────────────────────────────────────────────────────────────────────────────
// 0A. GLOBAL LOCATION STORE (বিভাগ, জেলা, উপজেলা — সারা অ্যাপে সিঙ্ক)
// ─────────────────────────────────────────────────────────────────────────────
class AppLocationStore {
  static const String _prefKey = 'personal_shopping_location_v1';

  static final ValueNotifier<({String division, String district, String upazila})>
      notifier = ValueNotifier((
    division: 'সব বিভাগ',
    district: 'সব জেলা',
    upazila: 'সব উপজেলা',
  ));

  static const Map<String, Map<String, List<String>>> bdLocations = {
    'সব বিভাগ': {
      'সব জেলা': ['সব উপজেলা'],
    },
    'ঢাকা': {
      'সব জেলা': ['সব উপজেলা'],
      'ঢাকা': ['সব উপজেলা', 'ধানমন্ডি', 'গুলশান', 'মিরপুর', 'উত্তরা', 'মোহাম্মদপুর', 'সাভার', 'কেরানীগঞ্জ'],
      'গাজীপুর': ['সব উপজেলা', 'গাজীপুর সদর', 'টঙ্গী', 'কালিয়াকৈর', 'শ্রীপুর'],
      'নারায়ণগঞ্জ': ['সব উপজেলা', 'নারায়ণগঞ্জ সদর', 'ফতুল্লা', 'সিদ্ধিরগঞ্জ', 'রূপগঞ্জ'],
      'টাঙ্গাইল': ['সব উপজেলা', 'টাঙ্গাইল সদর', 'মির্জাপুর', 'সখিপুর', 'কালিহাতী'],
      'নরসিংদী': ['সব উপজেলা', 'নরসিংদী সদর', 'মাধবদী', 'পলাশ', 'শিবপুর'],
      'ফরিদপুর': ['সব উপজেলা', 'ফরিদপুর সদর', 'ভাঙ্গা', 'বোয়ালমারী'],
    },
    'চট্টগ্রাম': {
      'সব জেলা': ['সব উপজেলা'],
      'চট্টগ্রাম': ['সব উপজেলা', 'কোতোয়ালী', 'পাঁচলাইশ', 'হালিশহর', 'পতেঙ্গা', 'সীতাকুণ্ড', 'হাটহাজারী'],
      'কক্সবাজার': ['সব উপজেলা', 'কক্সবাজার সদর', 'চকরিয়া', 'উখিয়া', 'টেকনাফ'],
      'কুমিল্লা': ['সব উপজেলা', 'কুমিল্লা সদর', 'চৌদ্দগ্রাম', 'দাউদকান্দি', 'লাকসাম'],
      'নোয়াখালী': ['সব উপজেলা', 'নোয়াখালী সদর', 'বেগমগঞ্জ', 'চাটখিল'],
      'ফেনী': ['সব উপজেলা', 'ফেনী সদর', 'ছাগলনাইয়া', 'দাগনভূঞা'],
    },
    'রাজশাহী': {
      'সব জেলা': ['সব উপজেলা'],
      'রাজশাহী': ['সব উপজেলা', 'বোয়ালিয়া', 'মতিহার', 'পবা', 'গোদাগাড়ী'],
      'বগুড়া': ['সব উপজেলা', 'বগুড়া সদর', 'শেরপুর', 'শিবগঞ্জ'],
      'পাবনা': ['সব উপজেলা', 'পাবনা সদর', 'ঈশ্বরদী', 'বেড়া'],
      'সিরাজগঞ্জ': ['সব উপজেলা', 'সিরাজগঞ্জ সদর', 'উল্লাপাড়া', 'শাহজাদপুর'],
    },
    'খুলনা': {
      'সব জেলা': ['সব উপজেলা'],
      'খুলনা': ['সব উপজেলা', 'খুলনা সদর', 'সোনাডাঙ্গা', 'দৌলতপুর'],
      'যশোর': ['সব উপজেলা', 'যশোর সদর', 'বেনাপোল', 'অভয়নগর'],
      'সাতক্ষীরা': ['সব উপজেলা', 'সাতক্ষীরা সদর', 'শ্যামনগর', 'কালীগঞ্জ'],
    },
    'সিলেট': {
      'সব জেলা': ['সব উপজেলা'],
      'সিলেট': ['সব উপজেলা', 'সিলেট সদর', 'বিয়ানীবাজার', 'গোলাপগঞ্জ'],
      'মৌলভীবাজার': ['সব উপজেলা', 'মৌলভীবাজার সদর', 'শ্রীমঙ্গল', 'কুলাউড়া'],
      'হবিগঞ্জ': ['সব উপজেলা', 'হবিগঞ্জ সদর', 'নবীগঞ্জ', 'মাধবপুর'],
    },
    'বরিশাল': {
      'সব জেলা': ['সব উপজেলা'],
      'বরিশাল': ['সব উপজেলা', 'বরিশাল সদর', 'বাকেরগঞ্জ', 'গৌরনদী'],
      'পটুয়াখালী': ['সব উপজেলা', 'পটুয়াখালী সদর', 'কলাপাড়া', 'গলাচিপা'],
    },
    'রংপুর': {
      'সব জেলা': ['সব উপজেলা'],
      'রংপুর': ['সব উপজেলা', 'রংপুর সদর', 'মিঠাপুকুর', 'পীরগঞ্জ'],
      'দিনাজপুর': ['সব উপজেলা', 'দিনাজপুর সদর', 'পার্বতীপুর', 'বিরামপুর'],
    },
    'ময়মনসিংহ': {
      'সব জেলা': ['সব উপজেলা'],
      'ময়মনসিংহ': ['সব উপজেলা', 'ময়মনসিংহ সদর', 'ত্রিশাল', 'ভালুকা'],
      'জামালপুর': ['সব উপজেলা', 'জামালপুর সদর', 'সরিষাবাড়ী', 'ইসলামপুর'],
    },
  };

  static String get shortLabel {
    final v = notifier.value;
    if (v.upazila != 'সব উপজেলা') return v.upazila;
    if (v.district != 'সব জেলা') return v.district;
    if (v.division != 'সব বিভাগ') return v.division;
    return 'লোকেশন';
  }

  static Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_prefKey);
      if (raw != null && raw.isNotEmpty) {
        final decoded = jsonDecode(raw);
        if (decoded is Map) {
          final div = decoded['division']?.toString() ?? 'সব বিভাগ';
          final dist = decoded['district']?.toString() ?? 'সব জেলা';
          final upz = decoded['upazila']?.toString() ?? 'সব উপজেলা';
          if (bdLocations.containsKey(div)) {
            final dists = bdLocations[div]!;
            final validDist = dists.containsKey(dist) ? dist : 'সব জেলা';
            final upzs = dists[validDist] ?? ['সব উপজেলা'];
            final validUpz = upzs.contains(upz) ? upz : 'সব উপজেলা';
            notifier.value = (
              division: div,
              district: validDist,
              upazila: validUpz,
            );
          }
        }
      }
    } catch (_) {}
  }

  static Future<void> save(
    String division,
    String district,
    String upazila,
  ) async {
    notifier.value = (division: division, district: district, upazila: upazila);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _prefKey,
        jsonEncode({
          'division': division,
          'district': district,
          'upazila': upazila,
        }),
      );
    } catch (_) {}
  }

  static void openPicker(BuildContext context) {
    final searchCtrl = TextEditingController();
    final customAreaCtrl = TextEditingController();
    String query = '';
    String? drillDivision;
    String? drillDistrict;

    final popularDivisions = bdLocations.keys
        .where((k) => k != 'সব বিভাগ')
        .toList();

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) {
          final isDark = Theme.of(ctx).brightness == Brightness.dark;
          final borderCol =
              isDark ? const Color(0xFF23304A) : const Color(0xFFE6EBF4);
          final mutedCol =
              isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B);
          final qLow = query.trim().toLowerCase();

          // Build selectable rows based on search or drill level
          final List<({String title, String sub, VoidCallback onTap})> rows = [];
          if (qLow.isNotEmpty) {
            for (final div in popularDivisions) {
              if (div.toLowerCase().contains(qLow)) {
                rows.add((
                  title: '$div, বাংলাদেশ',
                  sub: 'বিভাগ',
                  onTap: () async {
                    await save(div, 'সব জেলা', 'সব উপজেলা');
                    if (ctx.mounted) Navigator.pop(ctx);
                  },
                ));
              }
              final dists = bdLocations[div]!;
              for (final dist in dists.keys.where((k) => k != 'সব জেলা')) {
                if (dist.toLowerCase().contains(qLow)) {
                  rows.add((
                    title: '$dist, $div',
                    sub: 'জেলা',
                    onTap: () async {
                      await save(div, dist, 'সব উপজেলা');
                      if (ctx.mounted) Navigator.pop(ctx);
                    },
                  ));
                }
                for (final upz in dists[dist]!.where((u) => u != 'সব উপজেলা')) {
                  if (upz.toLowerCase().contains(qLow)) {
                    rows.add((
                      title: '$upz, $dist',
                      sub: 'থানা / উপজেলা',
                      onTap: () async {
                        await save(div, dist, upz);
                        if (ctx.mounted) Navigator.pop(ctx);
                      },
                    ));
                  }
                }
              }
            }
          } else if (drillDivision == null) {
            for (final div in popularDivisions) {
              rows.add((
                title: '$div, বাংলাদেশ',
                sub: '',
                onTap: () => setSheet(() => drillDivision = div),
              ));
            }
          } else if (drillDistrict == null) {
            final div = drillDivision!;
            rows.add((
              title: 'সম্পূর্ণ $div বিভাগ',
              sub: 'সব জেলা',
              onTap: () async {
                await save(div, 'সব জেলা', 'সব উপজেলা');
                if (ctx.mounted) Navigator.pop(ctx);
              },
            ));
            for (final dist
                in bdLocations[div]!.keys.where((k) => k != 'সব জেলা')) {
              rows.add((
                title: '$dist জেলা',
                sub: div,
                onTap: () => setSheet(() => drillDistrict = dist),
              ));
            }
          } else {
            final div = drillDivision!;
            final dist = drillDistrict!;
            rows.add((
              title: 'সম্পূর্ণ $dist জেলা',
              sub: 'সব থানা/উপজেলা',
              onTap: () async {
                await save(div, dist, 'সব উপজেলা');
                if (ctx.mounted) Navigator.pop(ctx);
              },
            ));
            for (final upz in (bdLocations[div]![dist] ?? const <String>[])
                .where((u) => u != 'সব উপজেলা')) {
              rows.add((
                title: upz,
                sub: '$dist, $div',
                onTap: () async {
                  await save(div, dist, upz);
                  if (ctx.mounted) Navigator.pop(ctx);
                },
              ));
            }
          }

          return Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(ctx).viewInsets.bottom,
            ),
            child: FractionallySizedBox(
              heightFactor: 0.78,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(18, 10, 18, 18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 42,
                        height: 4,
                        margin: const EdgeInsets.only(bottom: 14),
                        decoration: BoxDecoration(
                          color: Colors.grey.shade400,
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                    // Header with teal location badge
                    Row(
                      children: [
                        Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            color: const Color(0xFF0D9488).withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.location_on_rounded,
                            color: Color(0xFF0D9488),
                            size: 22,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'আপনার লোকেশন নির্বাচন করুন',
                                style: TextStyle(
                                  fontSize: 16.5,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'এলাকা ভিত্তিক ডাক্তার ও শপের সেবা দেখতে নির্বাচন করুন',
                                style: TextStyle(fontSize: 12, color: mutedCol),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    // Search bar: শহর বা এলাকা খুঁজুন...
                    TextField(
                      controller: searchCtrl,
                      onChanged: (v) => setSheet(() => query = v),
                      decoration: InputDecoration(
                        hintText: 'শহর বা এলাকা খুঁজুন...',
                        hintStyle: TextStyle(fontSize: 13.5, color: mutedCol),
                        prefixIcon: const Icon(
                          Icons.search_rounded,
                          color: Color(0xFF0D9488),
                          size: 21,
                        ),
                        suffixIcon: query.isNotEmpty
                            ? IconButton(
                                icon: const Icon(Icons.close_rounded, size: 18),
                                onPressed: () {
                                  searchCtrl.clear();
                                  setSheet(() => query = '');
                                },
                              )
                            : null,
                        filled: true,
                        fillColor: isDark
                            ? const Color(0xFF151E32)
                            : const Color(0xFFF8FAFC),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide(color: borderCol),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide(color: borderCol),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    // Breadcrumb / section header
                    Row(
                      children: [
                        if (drillDivision != null && qLow.isEmpty)
                          InkWell(
                            onTap: () => setSheet(() {
                              if (drillDistrict != null) {
                                drillDistrict = null;
                              } else {
                                drillDivision = null;
                              }
                            }),
                            child: const Padding(
                              padding: EdgeInsets.only(right: 6),
                              child: Icon(
                                Icons.arrow_back_rounded,
                                size: 18,
                                color: Color(0xFF0D9488),
                              ),
                            ),
                          ),
                        Text(
                          qLow.isNotEmpty
                              ? 'খোঁজার ফলাফল'
                              : (drillDistrict != null
                                  ? '$drillDistrict — থানা / উপজেলা নির্বাচন'
                                  : (drillDivision != null
                                      ? '$drillDivision বিভাগ — জেলা নির্বাচন'
                                      : 'জনপ্রিয় বিভাগ ও শহরসমূহ')),
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            color: mutedCol,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    // List of cities/divisions/upazilas
                    Expanded(
                      child: ListView.separated(
                        itemCount: rows.length,
                        separatorBuilder: (_, _) =>
                            Divider(height: 1, color: borderCol),
                        itemBuilder: (_, i) {
                          final r = rows[i];
                          return ListTile(
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 4,
                              vertical: 2,
                            ),
                            leading: Icon(
                              Icons.location_on_outlined,
                              size: 20,
                              color: mutedCol,
                            ),
                            title: Text(
                              r.title,
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            subtitle: r.sub.isNotEmpty
                                ? Text(
                                    r.sub,
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: mutedCol,
                                    ),
                                  )
                                : null,
                            trailing: Icon(
                              Icons.chevron_right_rounded,
                              size: 18,
                              color: mutedCol,
                            ),
                            onTap: r.onTap,
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 10),
                    // Bottom pinned custom area input + সেভ button
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: customAreaCtrl,
                            decoration: InputDecoration(
                              hintText: 'নিজস্ব এলাকা/উপজেলা লিখুন...',
                              hintStyle:
                                  TextStyle(fontSize: 13, color: mutedCol),
                              isDense: true,
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 12,
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                                borderSide: BorderSide(color: borderCol),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                                borderSide: BorderSide(color: borderCol),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        SizedBox(
                          height: 46,
                          child: ElevatedButton(
                            onPressed: () async {
                              final txt = customAreaCtrl.text.trim();
                              if (txt.isEmpty) return;
                              await save(
                                drillDivision ?? 'ঢাকা',
                                drillDistrict ?? 'সব জেলা',
                                txt,
                              );
                              if (ctx.mounted) Navigator.pop(ctx);
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF0D9488),
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            child: const Text(
                              'সেভ',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  /// Compact top-right location pill widget synced to [notifier].
  static Widget compactButton(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: notifier,
      builder: (ctx, val, _) => InkWell(
        onTap: () => openPicker(ctx),
        borderRadius: BorderRadius.circular(18),
        child: Container(
          margin: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: PartnerTheme.primaryBlue.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: PartnerTheme.primaryBlue.withValues(alpha: 0.28),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.location_on_rounded,
                size: 14,
                color: PartnerTheme.primaryBlue,
              ),
              const SizedBox(width: 3),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 84),
                child: Text(
                  shortLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: PartnerTheme.primaryBlue,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// 0B. PERSONAL SUBSCRIPTION STORE & SCREEN (মাসিক ও বাৎসরিক প্যাকেজ)
// ─────────────────────────────────────────────────────────────────────────────
class PersonalSubscriptionStore {
  static const String _prefKey = 'personal_subscription_v1';

  static Future<String?> activePlan() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final p = prefs.getString(_prefKey);
      if (p != null && p.isNotEmpty) return p;
    } catch (_) {}
    return null;
  }

  static Future<bool> isActive() async => (await activePlan()) != null;

  static Future<void> activate(String planName) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_prefKey, planName);
    } catch (_) {}
  }
}

class PersonalSubscriptionScreen extends StatefulWidget {
  const PersonalSubscriptionScreen({super.key});

  @override
  State<PersonalSubscriptionScreen> createState() =>
      _PersonalSubscriptionScreenState();
}

class _PersonalSubscriptionScreenState
    extends State<PersonalSubscriptionScreen> {
  String? _activePlan;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final p = await PersonalSubscriptionStore.activePlan();
    if (mounted) setState(() => _activePlan = p);
  }

  Future<void> _selectPlan(String planKey, String label) async {
    await PersonalSubscriptionStore.activate(planKey);
    await _load();
    if (!mounted) return;
    final isPersonal = AuthService.isPersonalAccount;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          isPersonal
              ? '$label সফলভাবে চালু হয়েছে! এখন ওয়ালেট থেকে টাকা উত্তোলন করতে পারবেন।'
              : '$label সফলভাবে চালু হয়েছে! এখন অনলাইন শপে পণ্য বিক্রি ও রেফারেল থেকে অতিরিক্ত আয় করতে পারবেন।',
        ),
        backgroundColor: PartnerTheme.primaryEmerald,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = Theme.of(context).cardTheme.color ?? Colors.white;
    final borderCol = isDark ? const Color(0xFF23304A) : const Color(0xFFE6EBF4);
    final mutedCol = isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B);
    final isPersonal = AuthService.isPersonalAccount;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          isPersonal ? 'সাবস্ক্রিপশন প্যাকেজ' : 'ব্যবসায়িক সাবস্ক্রিপশন প্যাকেজ',
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF0A3D7A), Color(0xFF0057FF)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.workspace_premium_rounded,
                      color: Colors.amber,
                      size: 24,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      isPersonal
                          ? 'প্রিয়ডিল মেম্বারশিপ'
                          : 'প্রিয়ডিল বিজনেস সাবস্ক্রিপশন',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  _activePlan == null
                      ? (isPersonal
                          ? 'ক্যাশব্যাক ওয়ালেট থেকে টাকা উত্তোলন ও বিশেষ রেফারেল সুবিধা পেতে নিচের যেকোনো একটি প্যাকেজ চালু করুন।'
                          : 'সাবস্ক্রিপশন চালু করলেই অনলাইন শপে পণ্য বিক্রি করার পূর্ণাঙ্গ সুবিধা এবং রেফারেলের মাধ্যমে অতিরিক্ত আয়ের সুযোগ পাবেন।')
                      : 'আপনার বর্তমান সক্রিয় প্যাকেজ: ${_activePlan == 'yearly' ? 'বাৎসরিক প্যাকেজ' : 'মাসিক প্যাকেজ'}',
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.white70,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          _planCard(
            cardBg: cardBg,
            borderCol: borderCol,
            mutedCol: mutedCol,
            title: isPersonal ? 'মাসিক প্যাকেজ' : 'বিজনেস মাসিক প্যাকেজ',
            price: isPersonal ? '৳৯৯ / মাস' : '৳২৯৯ / মাস',
            badge: 'মাসিক',
            accent: PartnerTheme.primaryBlue,
            isActive: _activePlan == 'monthly',
            perks: isPersonal
                ? const [
                    'ক্যাশব্যাক ওয়ালেট থেকে টাকা উত্তোলন সুবিধা',
                    '৩ জেনারেশন রেফারেল কমিশন ট্র্যাকিং',
                    'সব ডিল ও ডাক্তার সিরিয়ালে অগ্রাধিকার',
                  ]
                : const [
                    'অনলাইন শপে পণ্য তালিকাভুক্ত ও বিক্রির পূর্ণাঙ্গ সুবিধা',
                    'রেফারেলের মাধ্যমে অতিরিক্ত আয় (৩ জেনারেশন কমিশন)',
                    'অনলাইন অর্ডার ট্র্যাকিং ও সরাসরি পেমেন্ট সেটেলমেন্ট',
                  ],
            onTap: () => _selectPlan(
              'monthly',
              isPersonal ? 'মাসিক প্যাকেজ' : 'বিজনেস মাসিক প্যাকেজ',
            ),
          ),
          const SizedBox(height: 12),
          _planCard(
            cardBg: cardBg,
            borderCol: borderCol,
            mutedCol: mutedCol,
            title: isPersonal ? 'বাৎসরিক প্যাকেজ' : 'বিজনেস বাৎসরিক প্যাকেজ',
            price: isPersonal ? '৳৯৯৯ / বছর' : '৳২,৯৯৯ / বছর',
            badge: 'সর্বোচ্চ সাশ্রয়',
            accent: const Color(0xFFEA580C),
            isActive: _activePlan == 'yearly',
            perks: isPersonal
                ? const [
                    'বছরজুড়ে ক্যাশব্যাক ওয়ালেট উত্তোলন সুবিধা',
                    '২ মাস ফ্রি সাশ্রয় ও প্রিমিয়াম রেফারেল বোনাস',
                    'অগ্রাধিকার কাস্টমার সাপোর্ট ও স্পেশাল অফার',
                  ]
                : const [
                    'বছরজুড়ে আনলিমিটেড অনলাইন পণ্য বিক্রি ও অর্ডার ম্যানেজমেন্ট',
                    'রেফারেল নেটওয়ার্ক থেকে বোনাসসহ অতিরিক্ত আয়ের সুযোগ',
                    '২ মাস ফ্রি সাশ্রয় ও প্রিয়ডিল মার্কেটপ্লেসে প্রমোশনাল বুস্ট',
                  ],
            onTap: () => _selectPlan(
              'yearly',
              isPersonal ? 'বাৎসরিক প্যাকেজ' : 'বিজনেস বাৎসরিক প্যাকেজ',
            ),
          ),
        ],
      ),
    );
  }

  Widget _planCard({
    required Color cardBg,
    required Color borderCol,
    required Color mutedCol,
    required String title,
    required String price,
    required String badge,
    required Color accent,
    required bool isActive,
    required List<String> perks,
    required VoidCallback onTap,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isActive ? PartnerTheme.primaryEmerald : borderCol,
          width: isActive ? 2 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                decoration: BoxDecoration(
                  color: (isActive ? PartnerTheme.primaryEmerald : accent)
                      .withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  isActive ? 'সক্রিয়' : badge,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: isActive ? PartnerTheme.primaryEmerald : accent,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            price,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: accent,
            ),
          ),
          const SizedBox(height: 10),
          ...perks.map(
            (p) => Padding(
              padding: const EdgeInsets.only(bottom: 5),
              child: Row(
                children: [
                  const Icon(
                    Icons.check_circle_rounded,
                    size: 16,
                    color: PartnerTheme.primaryEmerald,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      p,
                      style: TextStyle(fontSize: 12.5, color: mutedCol),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: isActive ? null : onTap,
              style: ElevatedButton.styleFrom(
                backgroundColor: accent,
                foregroundColor: Colors.white,
              ),
              child: Text(
                isActive ? 'চালু আছে' : 'প্যাকেজ চালু করুন',
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ],
      ),
    );
  }
}


// ─────────────────────────────────────────────────────────────────────────────
// 0. PERSONAL WALLET STORE (ক্যাশব্যাক ও রেফারেল কমিশন ওয়ালেট)
// ─────────────────────────────────────────────────────────────────────────────
class PersonalWalletStore {
  static const String _entriesKey = 'personal_wallet_entries_v1';

  static List<Map<String, dynamic>> _defaultEntries() => [
        {
          'id': 'WLT-101',
          'type': 'referral', // 'cashback' or 'referral'
          'title': 'রেফারেল কমিশন — রাফি আহমেদ (১ম জেনারেশন)',
          'source': 'রাফি আহমেদ',
          'generation': 1,
          'purchaseAmount': 4500.0,
          'commissionRate': 3.0,
          'amount': 135.0,
          'date': 'আজ',
        },
        {
          'id': 'WLT-102',
          'type': 'cashback',
          'title': 'কেনাকাটার ক্যাশব্যাক — প্রিয়ডিল সুপার শপ',
          'source': 'নিজস্ব ক্রয় (৳২,২০০)',
          'generation': 0,
          'purchaseAmount': 2200.0,
          'commissionRate': 2.0,
          'amount': 44.0,
          'date': 'গতকাল',
        },
        {
          'id': 'WLT-103',
          'type': 'referral',
          'title': 'রেফারেল কমিশন — তানিয়া ইসলাম (২য় জেনারেশন)',
          'source': 'তানিয়া ইসলাম',
          'generation': 2,
          'purchaseAmount': 3000.0,
          'commissionRate': 1.5,
          'amount': 45.0,
          'date': '২ দিন আগে',
        },
        {
          'id': 'WLT-104',
          'type': 'referral',
          'title': 'রেফারেল কমিশন — সজীব হাসান (৩য় জেনারেশন)',
          'source': 'সজীব হাসান',
          'generation': 3,
          'purchaseAmount': 2500.0,
          'commissionRate': 1.0,
          'amount': 25.0,
          'date': '৪ দিন আগে',
        },
      ];

  static Future<List<Map<String, dynamic>>> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_entriesKey);
      if (raw != null && raw.isNotEmpty) {
        final decoded = jsonDecode(raw);
        if (decoded is List) {
          return decoded
              .whereType<Map>()
              .map((e) => Map<String, dynamic>.from(e))
              .toList();
        }
      }
    } catch (_) {}
    final defaults = _defaultEntries();
    await save(defaults);
    return defaults;
  }

  static Future<void> save(List<Map<String, dynamic>> list) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_entriesKey, jsonEncode(list));
    } catch (_) {}
  }

  static Future<void> addCashback({
    required String shopName,
    required String productName,
    required double purchaseAmount,
    double ratePct = 2.0,
  }) async {
    final list = await load();
    final cashback = (purchaseAmount * ratePct / 100.0);
    final now = DateTime.now();
    list.insert(0, {
      'id': 'WLT-${now.millisecondsSinceEpoch.toString().substring(8)}',
      'type': 'cashback',
      'title': 'ক্যাশব্যাক — $productName ($shopName)',
      'source': 'নিজস্ব ক্রয় (${PartnerFinanceService.formatTaka(purchaseAmount)})',
      'generation': 0,
      'purchaseAmount': purchaseAmount,
      'commissionRate': ratePct,
      'amount': cashback,
      'date':
          '${PartnerFinanceService.toBn(now.day)}/${PartnerFinanceService.toBn(now.month)}/${PartnerFinanceService.toBn(now.year)}',
    });
    await save(list);
  }

  static Future<Map<String, dynamic>> addWithdraw({
    required String method,
    required String accountNumber,
    required double amount,
  }) async {
    final list = await load();
    final now = DateTime.now();
    final entry = <String, dynamic>{
      'id': 'WDR-${now.millisecondsSinceEpoch.toString().substring(7)}',
      'type': 'withdraw',
      'status': 'পেন্ডিং',
      'title': 'উত্তোলন — $method ($accountNumber)',
      'source': method,
      'accountNumber': accountNumber,
      'generation': 0,
      'purchaseAmount': amount,
      'commissionRate': 0.0,
      'amount': amount,
      'date':
          '${PartnerFinanceService.toBn(now.day)}/${PartnerFinanceService.toBn(now.month)}/${PartnerFinanceService.toBn(now.year)}',
    };
    list.insert(0, entry);
    await save(list);
    return entry;
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// 1. PERSONAL SHOPPING SCREEN (শপিং — বিভাগ/জেলা ফিল্টার + অর্ডার ও ট্র্যাকিং)
// ─────────────────────────────────────────────────────────────────────────────
class PersonalShoppingScreen extends StatefulWidget {
  final String initialQuery;

  const PersonalShoppingScreen({super.key, this.initialQuery = ''});

  @override
  State<PersonalShoppingScreen> createState() => _PersonalShoppingScreenState();
}

class _PersonalShoppingScreenState extends State<PersonalShoppingScreen> {
  static const String _ordersPrefKey = 'personal_shopping_orders_v1';

  late final TextEditingController _searchCtrl;
  final stt.SpeechToText _speech = stt.SpeechToText();
  bool _isListening = false;
  int _activeTab = 0; // 0 = শপিং ও দোকান, 1 = আমার অর্ডার ও ট্র্যাকিং
  String _searchQuery = '';
  String _selectedShop = 'সব দোকান';
  String _selectedCategory = 'সব';
  String _viewMode = 'products'; // 'products' = সব পণ্য, 'shops' = দোকানসমূহ
  List<Map<String, dynamic>> _orders = [];

  @override
  void initState() {
    super.initState();
    _searchQuery = widget.initialQuery;
    _searchCtrl = TextEditingController(text: widget.initialQuery);
    AppLocationStore.load();
    _loadPrefs();
  }

  Future<void> _loadPrefs() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final ordRaw = prefs.getString(_ordersPrefKey);
      if (ordRaw != null && ordRaw.isNotEmpty) {
        final decoded = jsonDecode(ordRaw);
        if (decoded is List) {
          _orders = decoded
              .whereType<Map>()
              .map((e) => Map<String, dynamic>.from(e))
              .toList();
        }
      }
    } catch (_) {}
    if (mounted) setState(() {});
  }

  Future<void> _saveOrders() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_ordersPrefKey, jsonEncode(_orders));
    } catch (_) {}
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    if (_isListening) _speech.stop();
    super.dispose();
  }

  Future<void> _toggleVoiceSearch() async {
    if (_isListening) {
      await _speech.stop();
      if (mounted) setState(() => _isListening = false);
      return;
    }
    try {
      final ok = await _speech.initialize(
        onStatus: (status) {
          if ((status == 'done' || status == 'notListening') && mounted) {
            setState(() => _isListening = false);
          }
        },
        onError: (_) {
          if (mounted) setState(() => _isListening = false);
        },
      );
      if (!ok) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('ভয়েস সার্চ চালু করা যায়নি — মাইক্রোফোন অনুমতি যাচাই করুন'),
          ),
        );
        return;
      }
      setState(() => _isListening = true);
      await _speech.listen(
        listenOptions: stt.SpeechListenOptions(
          listenMode: stt.ListenMode.search,
          localeId: 'bn_BD',
        ),
        onResult: (res) {
          if (!mounted) return;
          setState(() {
            _searchQuery = res.recognizedWords;
            _searchCtrl.text = res.recognizedWords;
            _searchCtrl.selection = TextSelection.fromPosition(
              TextPosition(offset: _searchCtrl.text.length),
            );
          });
        },
      );
    } catch (_) {
      if (mounted) setState(() => _isListening = false);
    }
  }

  void _openShopCategoryFilterSheet(
    List<String> shops,
    List<String> categories,
  ) {
    String q = '';
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) {
          final qLow = q.trim().toLowerCase();
          final matchedShops = shops
              .where((s) => qLow.isEmpty || s.toLowerCase().contains(qLow))
              .toList();
          final matchedCats = categories
              .where((c) => qLow.isEmpty || c.toLowerCase().contains(qLow))
              .toList();
          return FractionallySizedBox(
            heightFactor: 0.78,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 16, 18, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.tune_rounded,
                        color: PartnerTheme.primaryBlue,
                      ),
                      const SizedBox(width: 8),
                      const Expanded(
                        child: Text(
                          'দোকান ও ক্যাটাগরি ফিল্টার',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close_rounded),
                        onPressed: () => Navigator.pop(ctx),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    onChanged: (v) => setSheet(() => q = v),
                    decoration: InputDecoration(
                      hintText: 'দোকান বা ক্যাটাগরি খুঁজুন...',
                      prefixIcon: const Icon(Icons.search_rounded, size: 20),
                      isDense: true,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Expanded(
                    child: ListView(
                      children: [
                        const Text(
                          'দেখার ধরন (পণ্য / দোকান)',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Wrap(
                          spacing: 8,
                          children: [
                            ChoiceChip(
                              label: const Text('সব পণ্য'),
                              selected: _viewMode == 'products',
                              selectedColor: PartnerTheme.primaryBlue,
                              labelStyle: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: _viewMode == 'products'
                                    ? Colors.white
                                    : null,
                              ),
                              onSelected: (_) {
                                setState(() => _viewMode = 'products');
                                setSheet(() {});
                              },
                            ),
                            ChoiceChip(
                              label: const Text('দোকানসমূহ'),
                              selected: _viewMode == 'shops',
                              selectedColor: PartnerTheme.primaryBlue,
                              labelStyle: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: _viewMode == 'shops'
                                    ? Colors.white
                                    : null,
                              ),
                              onSelected: (_) {
                                setState(() => _viewMode = 'shops');
                                setSheet(() {});
                              },
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        const Text(
                          'দোকান নির্বাচন করুন',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Wrap(
                          spacing: 8,
                          runSpacing: 6,
                          children: matchedShops.map((s) {
                            final sel = s == _selectedShop;
                            return ChoiceChip(
                              label: Text(s),
                              selected: sel,
                              selectedColor: PartnerTheme.primaryBlue,
                              labelStyle: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: sel ? Colors.white : null,
                              ),
                              onSelected: (_) {
                                setState(() => _selectedShop = s);
                                setSheet(() {});
                              },
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 14),
                        const Text(
                          'পণ্যের ক্যাটাগরি',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Wrap(
                          spacing: 8,
                          runSpacing: 6,
                          children: matchedCats.map((c) {
                            final sel = c == _selectedCategory;
                            return ChoiceChip(
                              label: Text(c),
                              selected: sel,
                              selectedColor: PartnerTheme.primaryBlue,
                              labelStyle: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: sel ? Colors.white : null,
                              ),
                              onSelected: (_) {
                                setState(() => _selectedCategory = c);
                                setSheet(() {});
                              },
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () => Navigator.pop(ctx),
                      child: const Text(
                        'প্রয়োগ করুন',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  void _openProductDetail(BusinessProduct p, String shopName) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        final imgPath = (p.imageAsset != null && p.imageAsset!.isNotEmpty)
            ? p.imageAsset!
            : PartnerFinanceService.defaultImageForProduct(p.name, p.category);
        final cashback = p.sellPrice * 0.02;
        return Padding(
          padding: const EdgeInsets.fromLTRB(18, 16, 18, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: SizedBox(
                      width: 72,
                      height: 72,
                      child: ProductImageThumb(imagePath: imgPath),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          p.name,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          '$shopName • ${p.category}',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey.shade600,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${PartnerFinanceService.formatTaka(p.sellPrice)} / ${p.unit}',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: PartnerTheme.primaryBlue,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: PartnerTheme.primaryEmerald.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.card_giftcard_rounded,
                      size: 16,
                      color: PartnerTheme.primaryEmerald,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'এই পণ্য কিনলে ওয়ালেটে ${PartnerFinanceService.formatTaka(cashback)} (২%) ক্যাশব্যাক পাবেন!',
                        style: const TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: PartnerTheme.primaryEmerald,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: () async {
                  final now = DateTime.now();
                  final orderId =
                      'PD-${now.millisecondsSinceEpoch.toString().substring(7)}';
                  final locLabel = AppLocationStore.shortLabel;
                  setState(() {
                    _orders.insert(0, {
                      'id': orderId,
                      'product': p.name,
                      'shop': shopName,
                      'price': p.sellPrice,
                      'location': locLabel,
                      'step': 0, // 0=অর্ডার গৃহীত, 1=প্যাকিং, 2=ডেলিভারির পথে, 3=ডেলিভারড
                      'date':
                          '${PartnerFinanceService.toBn(now.day)}/${PartnerFinanceService.toBn(now.month)}/${PartnerFinanceService.toBn(now.year)}',
                    });
                    _activeTab = 1;
                  });
                  await _saveOrders();
                  await PersonalWalletStore.addCashback(
                    shopName: shopName,
                    productName: p.name,
                    purchaseAmount: p.sellPrice,
                  );
                  if (!ctx.mounted) return;
                  Navigator.pop(ctx);
                  if (!mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        'অর্ডার ($orderId) সফল! ওয়ালেটে ${PartnerFinanceService.formatTaka(cashback)} ক্যাশব্যাক যুক্ত হয়েছে।',
                      ),
                      backgroundColor: PartnerTheme.primaryEmerald,
                    ),
                  );
                },
                icon: const Icon(Icons.shopping_bag_outlined, size: 18),
                label: const Text(
                  'অর্ডার কনফার্ম করুন',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildOrdersTab({
    required Color cardBg,
    required Color borderCol,
    required Color mutedCol,
  }) {
    const steps = ['অর্ডার গৃহীত', 'প্যাকিং', 'ডেলিভারির পথে', 'ডেলিভারড'];

    if (_orders.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.local_shipping_outlined,
                size: 48,
                color: mutedCol.withValues(alpha: 0.5),
              ),
              const SizedBox(height: 10),
              const Text(
                'এখনো কোনো অর্ডার করা হয়নি',
                style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 4),
              Text(
                'শপিং ও দোকান ট্যাব থেকে পণ্য অর্ডার করলে এখানে ট্র্যাক করতে পারবেন',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12, color: mutedCol),
              ),
            ],
          ),
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 24),
      itemCount: _orders.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (_, i) {
        final o = _orders[i];
        final step = (o['step'] as num?)?.toInt() ?? 0;
        final price = (o['price'] as num?)?.toDouble() ?? 0;
        return Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: cardBg,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: borderCol),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: PartnerTheme.primaryBlue.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      o['id']?.toString() ?? '',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: PartnerTheme.primaryBlue,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    o['date']?.toString() ?? '',
                    style: TextStyle(fontSize: 11, color: mutedCol),
                  ),
                  const Spacer(),
                  Text(
                    PartnerFinanceService.formatTaka(price),
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: PartnerTheme.primaryEmerald,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                o['product']?.toString() ?? '',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                '${o['shop'] ?? ''} • ${o['location'] ?? 'সব বিভাগ'}',
                style: TextStyle(fontSize: 11.5, color: mutedCol),
              ),
              const SizedBox(height: 12),
              Row(
                children: List.generate(steps.length, (idx) {
                  final done = idx <= step;
                  return Expanded(
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Container(
                                height: 3,
                                color: idx == 0
                                    ? Colors.transparent
                                    : (done
                                        ? PartnerTheme.primaryEmerald
                                        : borderCol),
                              ),
                            ),
                            Container(
                              width: 16,
                              height: 16,
                              decoration: BoxDecoration(
                                color: done
                                    ? PartnerTheme.primaryEmerald
                                    : borderCol,
                                shape: BoxShape.circle,
                              ),
                              child: done
                                  ? const Icon(
                                      Icons.check_rounded,
                                      size: 11,
                                      color: Colors.white,
                                    )
                                  : null,
                            ),
                            Expanded(
                              child: Container(
                                height: 3,
                                color: idx == steps.length - 1
                                    ? Colors.transparent
                                    : (idx < step
                                        ? PartnerTheme.primaryEmerald
                                        : borderCol),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          steps[idx],
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 9.5,
                            fontWeight: done ? FontWeight.w600 : FontWeight.w600,
                            color: done ? PartnerTheme.primaryEmerald : mutedCol,
                          ),
                        ),
                      ],
                    ),
                  );
                }),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = Theme.of(context).cardTheme.color ?? Colors.white;
    final borderCol = isDark ? const Color(0xFF23304A) : const Color(0xFFE6EBF4);
    final mutedCol = isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B);

    final shops = <String>[
      'সব দোকান',
      ...{
        PartnerFinanceService.activeOutletName,
        ...PartnerFinanceService.outlets.map((o) => o.name),
      }.where((s) => s.trim().isNotEmpty),
    ];

    final allProducts =
        PartnerFinanceService.products.where((p) => p.isActive).toList();
    final categories = <String>[
      'সব',
      ...{
        'নিত্যপ্রয়োজনীয়',
        'গার্মেন্টস',
        'ইলেকট্রনিক্স',
        'বেবি শপ',
        'কসমেটিকস',
        ...allProducts.map((p) => p.category),
      }.where((c) => c.trim().isNotEmpty),
    ];

    final q = _searchQuery.trim().toLowerCase();
    final filtered = allProducts.where((p) {
      if (_selectedCategory != 'সব') {
        final catLow = _selectedCategory.toLowerCase();
        if (!p.category.toLowerCase().contains(catLow) &&
            !p.name.toLowerCase().contains(catLow)) {
          return false;
        }
      }
      if (q.isNotEmpty) {
        final hit = p.name.toLowerCase().contains(q) ||
            p.category.toLowerCase().contains(q) ||
            p.brand.toLowerCase().contains(q);
        if (!hit) return false;
      }
      return true;
    }).toList();

    final displayShop = _selectedShop == 'সব দোকান'
        ? PartnerFinanceService.activeOutletName
        : _selectedShop;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'শপিং ও দোকান',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
        actions: [
          AppLocationStore.compactButton(context),
          const SizedBox(width: 6),
        ],
      ),
      body: Column(
        children: [
          // Top 2-tab switcher: শপিং ও দোকান | আমার অর্ডার ও ট্র্যাকিং
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 10, 14, 4),
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF151E32) : const Color(0xFFF1F5F9),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: borderCol),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: InkWell(
                      onTap: () => setState(() => _activeTab = 0),
                      borderRadius: BorderRadius.circular(10),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 9),
                        decoration: BoxDecoration(
                          color: _activeTab == 0
                              ? PartnerTheme.primaryBlue
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          'শপিং ও দোকান',
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            color: _activeTab == 0 ? Colors.white : mutedCol,
                          ),
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: InkWell(
                      onTap: () => setState(() => _activeTab = 1),
                      borderRadius: BorderRadius.circular(10),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 9),
                        decoration: BoxDecoration(
                          color: _activeTab == 1
                              ? PartnerTheme.primaryBlue
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          'অর্ডার ও ট্র্যাকিং (${PartnerFinanceService.toBn(_orders.length)})',
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            color: _activeTab == 1 ? Colors.white : mutedCol,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (_activeTab == 1)
            Expanded(
              child: _buildOrdersTab(
                cardBg: cardBg,
                borderCol: borderCol,
                mutedCol: mutedCol,
              ),
            )
          else ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 8, 14, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _searchCtrl,
                          onChanged: (v) => setState(() => _searchQuery = v),
                          decoration: InputDecoration(
                            hintText: 'দোকান বা পণ্য খুঁজুন...',
                            hintStyle: TextStyle(fontSize: 13, color: mutedCol),
                            prefixIcon: const Icon(Icons.search_rounded, size: 20),
                            suffixIcon: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (_searchQuery.isNotEmpty)
                                  IconButton(
                                    icon: const Icon(Icons.close_rounded, size: 17),
                                    onPressed: () {
                                      _searchCtrl.clear();
                                      setState(() => _searchQuery = '');
                                    },
                                  ),
                                IconButton(
                                  tooltip: 'ভয়েস সার্চ',
                                  icon: Icon(
                                    _isListening
                                        ? Icons.mic_rounded
                                        : Icons.mic_none_rounded,
                                    size: 20,
                                    color: _isListening
                                        ? PartnerTheme.dangerRose
                                        : PartnerTheme.primaryBlue,
                                  ),
                                  onPressed: _toggleVoiceSearch,
                                ),
                              ],
                            ),
                            isDense: true,
                            filled: true,
                            fillColor: cardBg,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: BorderSide(color: borderCol),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: BorderSide(color: borderCol),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      InkWell(
                        onTap: () =>
                            _openShopCategoryFilterSheet(shops, categories),
                        borderRadius: BorderRadius.circular(14),
                        child: Container(
                          height: 46,
                          width: 46,
                          decoration: BoxDecoration(
                            color: (_selectedShop != 'সব দোকান' ||
                                    _selectedCategory != 'সব')
                                ? PartnerTheme.primaryBlue
                                : cardBg,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: (_selectedShop != 'সব দোকান' ||
                                      _selectedCategory != 'সব')
                                  ? PartnerTheme.primaryBlue
                                  : borderCol,
                            ),
                          ),
                          child: Icon(
                            Icons.tune_rounded,
                            size: 21,
                            color: (_selectedShop != 'সব দোকান' ||
                                    _selectedCategory != 'সব')
                                ? Colors.white
                                : PartnerTheme.primaryBlue,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Expanded(
              child: filtered.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.shopping_bag_outlined,
                            size: 44,
                            color: mutedCol.withValues(alpha: 0.5),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'এখনো কোনো অনলাইন পণ্য যুক্ত হয়নি',
                            style: TextStyle(
                              fontSize: 13,
                              color: mutedCol,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    )
                  : GridView.builder(
                      padding: const EdgeInsets.fromLTRB(14, 4, 14, 24),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: 10,
                        mainAxisSpacing: 10,
                        childAspectRatio: 0.78,
                      ),
                      itemCount: filtered.length,
                      itemBuilder: (_, i) {
                        final p = filtered[i];
                        final imgPath =
                            (p.imageAsset != null && p.imageAsset!.isNotEmpty)
                                ? p.imageAsset!
                                : PartnerFinanceService.defaultImageForProduct(
                                    p.name,
                                    p.category,
                                  );
                        return InkWell(
                          onTap: () => _openProductDetail(p, displayShop),
                          borderRadius: BorderRadius.circular(16),
                          child: Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: cardBg,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: borderCol),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(12),
                                    child: SizedBox(
                                      width: double.infinity,
                                      child: ProductImageThumb(imagePath: imgPath),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  p.name,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  displayShop,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(fontSize: 10.5, color: mutedCol),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  PartnerFinanceService.formatTaka(p.sellPrice),
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                    color: PartnerTheme.primaryBlue,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ],
      ),
    );
  }
}


// ─────────────────────────────────────────────────────────────────────────────
// 2. PERSONAL DOCTOR APPOINTMENT SCREEN (ডাক্তার সিরিয়াল বুকিং)
// ─────────────────────────────────────────────────────────────────────────────
class PersonalDoctorBookingScreen extends StatefulWidget {
  const PersonalDoctorBookingScreen({super.key});

  @override
  State<PersonalDoctorBookingScreen> createState() =>
      _PersonalDoctorBookingScreenState();
}

class _PersonalDoctorBookingScreenState
    extends State<PersonalDoctorBookingScreen> {
  static const String _bookingsKey = 'personal_doctor_bookings_v1';

  final TextEditingController _searchCtrl = TextEditingController();
  final stt.SpeechToText _speech = stt.SpeechToText();
  bool _isListening = false;
  int _activeTab = 0; // 0 = ডাক্তার খুঁজুন, 1 = আমার বুকিং / সিরিয়াল
  String _searchQuery = '';
  String _selectedSpecialty = 'সব';
  List<Map<String, dynamic>> _bookings = [];

  static const List<String> _allSpecialties = [
    'সব',
    'মেডিসিন বিশেষজ্ঞ',
    'শিশু ও নবজাতক বিশেষজ্ঞ',
    'হৃদরোগ বিশেষজ্ঞ',
    'গাইনি ও প্রসূতি বিশেষজ্ঞ',
    'চর্ম ও এলার্জি বিশেষজ্ঞ',
    'অর্থোপেডিক ও হাড় বিশেষজ্ঞ',
    'নাক-কান-গলা (ENT) বিশেষজ্ঞ',
    'চক্ষু বিশেষজ্ঞ',
    'দন্ত (ডেন্টাল) বিশেষজ্ঞ',
    'নিউরোলজি / স্নায়ুরোগ বিশেষজ্ঞ',
    'মানসিক স্বাস্থ্য বিশেষজ্ঞ',
  ];

  Future<void> _toggleVoiceSearch() async {
    if (_isListening) {
      await _speech.stop();
      if (mounted) setState(() => _isListening = false);
      return;
    }
    final available = await _speech.initialize();
    if (!available) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('ভয়েস সার্চ চালু করা যায়নি')),
        );
      }
      return;
    }
    if (mounted) setState(() => _isListening = true);
    await _speech.listen(
      listenOptions: stt.SpeechListenOptions(localeId: 'bn_BD'),
      onResult: (res) {
        if (!mounted) return;
        setState(() {
          _searchCtrl.text = res.recognizedWords;
          _searchQuery = res.recognizedWords;
          if (res.finalResult) _isListening = false;
        });
      },
    );
  }

  Future<void> _openSpecialtyFilterSheet() async {
    String q = '';
    final picked = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) {
          final qLow = q.trim().toLowerCase();
          final items = qLow.isEmpty
              ? _allSpecialties
              : _allSpecialties
                  .where((s) => s.toLowerCase().contains(qLow))
                  .toList();
          return DraggableScrollableSheet(
            initialChildSize: 0.78,
            minChildSize: 0.5,
            maxChildSize: 0.92,
            expand: false,
            builder: (ctx, scrollCtrl) => Padding(
              padding: EdgeInsets.fromLTRB(
                16,
                12,
                16,
                MediaQuery.of(ctx).viewInsets.bottom + 18,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      margin: const EdgeInsets.only(bottom: 10),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade400,
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                  Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'ডাক্তারের ক্যাটাগরি / বিভাগ বেছে নিন',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close_rounded),
                        onPressed: () => Navigator.pop(ctx),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  TextField(
                    autofocus: true,
                    onChanged: (v) => setSheetState(() => q = v),
                    decoration: InputDecoration(
                      hintText: 'বিভাগ খুঁজুন (মেডিসিন, শিশু, হৃদরোগ, চর্ম...)',
                      prefixIcon: const Icon(
                        Icons.search_rounded,
                        color: PartnerTheme.primaryBlue,
                      ),
                      isDense: true,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Expanded(
                    child: items.isEmpty
                        ? Center(
                            child: Text(
                              'কোনো বিভাগ পাওয়া যায়নি',
                              style: TextStyle(color: Colors.grey.shade600),
                            ),
                          )
                        : ListView.separated(
                            controller: scrollCtrl,
                            itemCount: items.length,
                            separatorBuilder: (_, _) => const SizedBox(height: 8),
                            itemBuilder: (_, i) {
                              final sp = items[i];
                              final sel = sp == _selectedSpecialty;
                              return ListTile(
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                  side: BorderSide(
                                    color: sel
                                        ? PartnerTheme.primaryBlue
                                        : Colors.grey.shade300,
                                  ),
                                ),
                                tileColor: sel
                                    ? PartnerTheme.primaryBlue
                                        .withValues(alpha: 0.08)
                                    : null,
                                leading: Icon(
                                  Icons.medical_services_outlined,
                                  color: sel
                                      ? PartnerTheme.primaryBlue
                                      : Colors.grey.shade600,
                                ),
                                title: Text(
                                  sp == 'সব' ? 'সব ডাক্তার (সকল বিভাগ)' : sp,
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: sel
                                        ? FontWeight.w700
                                        : FontWeight.w700,
                                    color: sel ? PartnerTheme.primaryBlue : null,
                                  ),
                                ),
                                trailing: sel
                                    ? const Icon(
                                        Icons.check_circle_rounded,
                                        color: PartnerTheme.primaryBlue,
                                      )
                                    : const Icon(Icons.chevron_right_rounded),
                                onTap: () => Navigator.pop(ctx, sp),
                              );
                            },
                          ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
    if (picked != null && mounted) {
      setState(() => _selectedSpecialty = picked);
    }
  }

  static const List<Map<String, String>> _doctors = [
    {
      'id': 'doc_1',
      'name': 'ডাঃ মোঃ কামরুল ইসলাম',
      'degree': 'MBBS, FCPS (Medicine), BCS (Health)',
      'specialty': 'মেডিসিন বিশেষজ্ঞ',
      'chamber': 'সিটি ডায়াগনস্টিক সেন্টার',
      'time': 'বিকাল ৫:০০ – রাত ৯:০০',
      'fee': '৭০০',
    },
    {
      'id': 'doc_2',
      'name': 'ডাঃ ফারজানা আক্তার',
      'degree': 'MBBS, DCH, FCPS (Pediatrics)',
      'specialty': 'শিশু ও নবজাতক বিশেষজ্ঞ',
      'chamber': 'মাদার অ্যান্ড চাইল্ড কেয়ার',
      'time': 'সকাল ১০:০০ – দুপুর ২:০০',
      'fee': '৮০০',
    },
    {
      'id': 'doc_3',
      'name': 'ডাঃ তানভীর আহমেদ',
      'degree': 'MBBS, MD (Cardiology), FACC',
      'specialty': 'হৃদরোগ বিশেষজ্ঞ',
      'chamber': 'হার্ট কেয়ার হসপিটাল',
      'time': 'বিকাল ৪:০০ – রাত ৮:০০',
      'fee': '১০০০',
    },
    {
      'id': 'doc_4',
      'name': 'ডাঃ নুসরাত জাহান',
      'degree': 'MBBS, FCPS (Gynae & Obs)',
      'specialty': 'গাইনি ও প্রসূতি বিশেষজ্ঞ',
      'chamber': 'প্রাইম মেডিকেল সেন্টার',
      'time': 'সন্ধ্যা ৬:০০ – রাত ৯:৩০',
      'fee': '৮০০',
    },
    {
      'id': 'doc_5',
      'name': 'ডাঃ রফিকুল আলম',
      'degree': 'MBBS, DDV (Dermatology)',
      'specialty': 'চর্ম ও এলার্জি বিশেষজ্ঞ',
      'chamber': 'স্কিন কেয়ার ক্লিনিক',
      'time': 'বিকাল ৫:০০ – রাত ৮:৩০',
      'fee': '৬০০',
    },
  ];

  @override
  void initState() {
    super.initState();
    _loadBookings();
  }

  @override
  void dispose() {
    _speech.stop();
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadBookings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_bookingsKey);
      if (raw != null && raw.isNotEmpty) {
        final list = jsonDecode(raw) as List<dynamic>;
        if (mounted) {
          setState(() {
            _bookings = list
                .whereType<Map>()
                .map((m) => Map<String, dynamic>.from(m))
                .toList();
          });
        }
      }
    } catch (_) {}
  }

  Future<void> _saveBookings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_bookingsKey, jsonEncode(_bookings));
    } catch (_) {}
  }

  Future<void> _shareBookingSlip(Map<String, dynamic> b) async {
    final serialNum =
        PartnerFinanceService.toBn((b['serial'] as num?)?.toInt() ?? 1);
    final text =
        'প্রিয়ডিল ডাক্তার সিরিয়াল স্লিপ\n'
        'সিরিয়াল নম্বর: #$serialNum\n'
        'ডাক্তার: ${b['doctorName'] ?? ''}\n'
        'চেম্বার: ${b['chamber'] ?? ''}\n'
        '${(b['chamberLocation'] ?? '').toString().isNotEmpty ? 'লোকেশন: ${b['chamberLocation']}\n' : ''}'
        '${(b['chamberPhone'] ?? '').toString().isNotEmpty ? 'ফোন: ${b['chamberPhone']}\n' : ''}'
        'রোগী: ${b['patientName'] ?? ''} (${b['phone'] ?? ''})\n'
        'তারিখ ও সময়: ${b['date'] ?? ''} • ${b['slot'] ?? ''}\n'
        'স্ট্যাটাস: ${b['status'] ?? 'বুকিং নিশ্চিত'}';
    await SharePlus.instance.share(
      ShareParams(text: text, subject: 'ডাক্তার সিরিয়াল স্লিপ #$serialNum'),
    );
  }

  Future<void> _downloadBookingSlipPdf(Map<String, dynamic> b) async {
    final serialNum =
        PartnerFinanceService.toBn((b['serial'] as num?)?.toInt() ?? 1);
    try {
      await ReportExport.sharePdf(
        title: 'ডাক্তার সিরিয়াল কনফার্মেশন স্লিপ (#$serialNum)',
        subtitle: '${b['doctorName'] ?? ''} • ${b['chamber'] ?? ''}',
        headers: const ['তথ্য', 'বিবরণ'],
        rows: [
          ['সিরিয়াল নম্বর', '#$serialNum'],
          ['ডাক্তার', '${b['doctorName'] ?? ''}'],
          ['বিভাগ', '${b['specialty'] ?? ''}'],
          ['চেম্বার', '${b['chamber'] ?? ''}'],
          if ((b['chamberLocation'] ?? '').toString().isNotEmpty)
            ['চেম্বারের লোকেশন', '${b['chamberLocation']}'],
          if ((b['chamberPhone'] ?? '').toString().isNotEmpty)
            ['চেম্বার ফোন', '${b['chamberPhone']}'],
          ['রোগীর নাম', '${b['patientName'] ?? ''}'],
          ['মোবাইল', '${b['phone'] ?? ''}'],
          ['তারিখ ও সময়', '${b['date'] ?? ''} • ${b['slot'] ?? ''}'],
          ['স্ট্যাটাস', '${b['status'] ?? 'বুকিং নিশ্চিত'}'],
        ],
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('স্লিপ ডাউনলোড করা যায়নি: $e'),
          backgroundColor: PartnerTheme.dangerRose,
        ),
      );
    }
  }

  Future<void> _bookDoctor(Map<String, String> doc) async {
    final res = await Navigator.push<Map<String, dynamic>>(
      context,
      MaterialPageRoute(
        builder: (_) => DoctorSerialBookingPage(
          doc: doc,
          nextSerial: _bookings.length + 1,
        ),
      ),
    );
    if (res != null && mounted) {
      setState(() {
        _bookings.insert(0, res);
        _activeTab = 1;
      });
      await _saveBookings();
      if (!mounted) return;
      final serialNum = PartnerFinanceService.toBn((res['serial'] as num?)?.toInt() ?? 1);
      await showDialog<void>(
        context: context,
        builder: (ctx) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.check_circle_rounded,
                color: PartnerTheme.primaryEmerald,
                size: 52,
              ),
              const SizedBox(height: 10),
              const Text(
                'সিরিয়াল বুকিং নিশ্চিত হয়েছে!',
                style: TextStyle(fontSize: 16.5, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                decoration: BoxDecoration(
                  color: PartnerTheme.primaryBlue.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Column(
                  children: [
                    const Text(
                      'আপনার সিরিয়াল নম্বর',
                      style: TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                    Text(
                      '#$serialNum',
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w700,
                        color: PartnerTheme.primaryBlue,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              Text(
                '${res['doctorName'] ?? ''}\n${res['chamber'] ?? ''}\n${res['date'] ?? ''} • ${res['slot'] ?? ''}',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 12.5, height: 1.4),
              ),
            ],
          ),
          actions: [
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _downloadBookingSlipPdf(res),
                    icon: const Icon(Icons.picture_as_pdf_outlined, size: 16),
                    label: const Text('ডাউনলোড', style: TextStyle(fontSize: 12)),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _shareBookingSlip(res),
                    icon: const Icon(Icons.share_rounded, size: 16),
                    label: const Text('শেয়ার', style: TextStyle(fontSize: 12)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('ঠিক আছে'),
              ),
            ),
          ],
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = Theme.of(context).cardTheme.color ?? Colors.white;
    final borderCol = isDark ? const Color(0xFF23304A) : const Color(0xFFE6EBF4);
    final mutedCol = isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B);

    final q = _searchQuery.trim().toLowerCase();
    final filtered = _doctors.where((d) {
      if (_selectedSpecialty != 'সব' && d['specialty'] != _selectedSpecialty) {
        return false;
      }
      if (q.isNotEmpty) {
        final hay = '${d['name']} ${d['specialty']} ${d['chamber']}'.toLowerCase();
        if (!hay.contains(q)) return false;
      }
      return true;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'ডাক্তার সিরিয়াল বুকিং',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
        actions: [
          AppLocationStore.compactButton(context),
          const SizedBox(width: 6),
        ],
      ),
      body: ListView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(14, 10, 14, 24),
        children: [
          // Top 2-Tab Switcher: ডাক্তার খুঁজুন | আমার বুকিং / সিরিয়াল
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF1E293B) : const Color(0xFFF1F5F9),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: borderCol),
            ),
            child: Row(
              children: [
                Expanded(
                  child: InkWell(
                    onTap: () => setState(() => _activeTab = 0),
                    borderRadius: BorderRadius.circular(10),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      decoration: BoxDecoration(
                        color: _activeTab == 0
                            ? PartnerTheme.primaryBlue
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        'ডাক্তার খুঁজুন',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: _activeTab == 0 ? Colors.white : null,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: InkWell(
                    onTap: () => setState(() => _activeTab = 1),
                    borderRadius: BorderRadius.circular(10),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      decoration: BoxDecoration(
                        color: _activeTab == 1
                            ? PartnerTheme.primaryBlue
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        'আমার বুকিং / সিরিয়াল (${PartnerFinanceService.toBn(_bookings.length)})',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: _activeTab == 1 ? Colors.white : null,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          if (_activeTab == 1) ...[
            if (_bookings.isEmpty)
              Container(
                padding: const EdgeInsets.all(28),
                decoration: BoxDecoration(
                  color: cardBg,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: borderCol),
                ),
                child: Column(
                  children: [
                    Icon(
                      Icons.calendar_today_outlined,
                      size: 38,
                      color: mutedCol.withValues(alpha: 0.5),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'এখনো কোনো ডাক্তারের সিরিয়াল বুক করা হয়নি',
                      style: TextStyle(
                        fontSize: 13,
                        color: mutedCol,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              )
            else
              ..._bookings.map(
                (b) {
                  final serial = (b['serial'] as num?)?.toInt() ?? 1;
                  final completed = serial > 1 ? serial - 1 : 0;
                  final remainingAhead = (serial - completed - 1).clamp(0, 999);
                  return Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: cardBg,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: PartnerTheme.primaryEmerald.withValues(alpha: 0.35),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            CircleAvatar(
                              radius: 20,
                              backgroundColor: PartnerTheme.primaryEmerald,
                              child: Text(
                                '#${PartnerFinanceService.toBn(serial)}',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${b['doctorName']}',
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  Text(
                                    '${b['specialty']} • ${b['chamber']}',
                                    style: TextStyle(fontSize: 11.5, color: mutedCol),
                                  ),
                                  if ((b['chamberLocation'] ?? '').toString().isNotEmpty)
                                    Text(
                                      'লোকেশন: ${b['chamberLocation']} • ${b['chamberPhone'] ?? ''}',
                                      style: TextStyle(fontSize: 10.5, color: mutedCol),
                                    ),
                                  const SizedBox(height: 2),
                                  Text(
                                    'রোগী: ${b['patientName']} • ${b['date']} (${b['slot']})',
                                    style: const TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w600,
                                      color: PartnerTheme.primaryBlue,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              tooltip: 'PDF ডাউনলোড',
                              icon: const Icon(
                                Icons.download_rounded,
                                size: 20,
                                color: PartnerTheme.primaryBlue,
                              ),
                              onPressed: () => _downloadBookingSlipPdf(b),
                            ),
                            IconButton(
                              tooltip: 'শেয়ার করুন',
                              icon: const Icon(
                                Icons.share_rounded,
                                size: 19,
                                color: PartnerTheme.primaryEmerald,
                              ),
                              onPressed: () => _shareBookingSlip(b),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: PartnerTheme.primaryBlue.withValues(alpha: 0.08),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: [
                              Column(
                                children: [
                                  Text(
                                    'আপনার সিরিয়াল',
                                    style: TextStyle(fontSize: 10, color: mutedCol),
                                  ),
                                  Text(
                                    '#${PartnerFinanceService.toBn(serial)}',
                                    style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                      color: PartnerTheme.primaryBlue,
                                    ),
                                  ),
                                ],
                              ),
                              Column(
                                children: [
                                  Text(
                                    'শেষ হয়েছে',
                                    style: TextStyle(fontSize: 10, color: mutedCol),
                                  ),
                                  Text(
                                    '${PartnerFinanceService.toBn(completed)}টি',
                                    style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                      color: PartnerTheme.primaryEmerald,
                                    ),
                                  ),
                                ],
                              ),
                              Column(
                                children: [
                                  Text(
                                    'আপনার আগে বাকি',
                                    style: TextStyle(fontSize: 10, color: mutedCol),
                                  ),
                                  Text(
                                    '${PartnerFinanceService.toBn(remainingAhead)} জন',
                                    style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                      color: Color(0xFFEA580C),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
          ] else ...[
            Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _searchCtrl,
                  onChanged: (v) => setState(() => _searchQuery = v),
                  decoration: InputDecoration(
                    hintText: _selectedSpecialty == 'সব'
                        ? 'ডাক্তার, বিভাগ বা চেম্বার খুঁজুন...'
                        : 'বিভাগ: $_selectedSpecialty',
                    hintStyle: TextStyle(fontSize: 13, color: mutedCol),
                    prefixIcon: const Icon(Icons.search_rounded, size: 20),
                    suffixIcon: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (_searchQuery.isNotEmpty)
                          IconButton(
                            icon: const Icon(Icons.close_rounded, size: 18),
                            onPressed: () {
                              _searchCtrl.clear();
                              setState(() => _searchQuery = '');
                            },
                          ),
                        IconButton(
                          tooltip: 'ভয়েস সার্চ',
                          icon: Icon(
                            _isListening
                                ? Icons.mic_rounded
                                : Icons.mic_none_rounded,
                            size: 20,
                            color: _isListening
                                ? PartnerTheme.dangerRose
                                : PartnerTheme.primaryBlue,
                          ),
                          onPressed: _toggleVoiceSearch,
                        ),
                      ],
                    ),
                    isDense: true,
                    filled: true,
                    fillColor: cardBg,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide(color: borderCol),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide(color: borderCol),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              InkWell(
                onTap: _openSpecialtyFilterSheet,
                borderRadius: BorderRadius.circular(14),
                child: Container(
                  padding: const EdgeInsets.all(11),
                  decoration: BoxDecoration(
                    color: _selectedSpecialty == 'সব'
                        ? cardBg
                        : PartnerTheme.primaryBlue.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: _selectedSpecialty == 'সব'
                          ? borderCol
                          : PartnerTheme.primaryBlue,
                    ),
                  ),
                  child: const Icon(
                    Icons.filter_list_rounded,
                    size: 21,
                    color: PartnerTheme.primaryBlue,
                  ),
                ),
              ),
            ],
          ),
            const SizedBox(height: 14),
            const Text(
              'উপলব্ধ ডাক্তারগণ',
              style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            ...filtered.map(
              (doc) => Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: cardBg,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: borderCol),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 46,
                      height: 46,
                      decoration: BoxDecoration(
                        color: PartnerTheme.primaryBlue.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(
                        Icons.medical_services_outlined,
                        color: PartnerTheme.primaryBlue,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            doc['name']!,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          if ((doc['degree'] ?? '').isNotEmpty)
                            Text(
                              doc['degree']!,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: mutedCol,
                              ),
                            ),
                          Text(
                            doc['specialty']!,
                            style: const TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              color: PartnerTheme.primaryBlue,
                            ),
                          ),
                          Text(
                            '${doc['chamber']} • ${doc['time']}',
                            style: TextStyle(fontSize: 11, color: mutedCol),
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              Text(
                                'ভিজিট: ৳${doc['fee']}',
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: PartnerTheme.primaryEmerald,
                                ),
                              ),
                              const SizedBox(width: 8),
                              const Icon(
                                Icons.star_rounded,
                                size: 14,
                                color: Colors.amber,
                              ),
                              const SizedBox(width: 2),
                              Text(
                                '৪.৯',
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w600,
                                  color: mutedCol,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      onPressed: () => _bookDoctor(doc),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: PartnerTheme.primaryBlue,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        minimumSize: const Size(0, 36),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: const Text(
                        'সিরিয়াল নিন',
                        style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}


class DoctorSerialBookingPage extends StatefulWidget {
  final Map<String, String> doc;
  final int nextSerial;

  const DoctorSerialBookingPage({
    super.key,
    required this.doc,
    required this.nextSerial,
  });

  @override
  State<DoctorSerialBookingPage> createState() =>
      _DoctorSerialBookingPageState();
}

class _DoctorSerialBookingPageState extends State<DoctorSerialBookingPage> {
  final _patientCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _noteCtrl = TextEditingController();
  DateTime _apptDate = DateTime.now().add(const Duration(days: 1));
  String _slot = 'বিকাল ৫:০০';
  late Map<String, String> _selectedChamber;
  late List<Map<String, String>> _chambers;
  int _userRating = 0;

  @override
  void initState() {
    super.initState();
    final primary = widget.doc['chamber'] ?? 'প্রধান চেম্বার';
    _chambers = [
      {
        'name': primary,
        'location': 'ধানমন্ডি রোড ২, ঢাকা',
        'phone': '01711-002233',
      },
      {
        'name': 'প্রিয়ডিল হেলথ সেন্টার (চেম্বার ২)',
        'location': 'মিরপুর ১০ গোলচত্বর, ঢাকা',
        'phone': '01812-445566',
      },
      {
        'name': 'সদর হাসপাতাল রোড চেম্বার (চেম্বার ৩)',
        'location': 'উত্তরা সেক্টর ৭, ঢাকা',
        'phone': '01913-778899',
      },
    ];
    _selectedChamber = _chambers.first;
  }

  void _openRateDoctorDialog() {
    int tempStars = _userRating > 0 ? _userRating : 5;
    final reviewCtrl = TextEditingController();
    showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDlg) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text(
            '${widget.doc['name'] ?? ''} — রেটিং দিন',
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(5, (i) {
                  final star = i + 1;
                  return IconButton(
                    icon: Icon(
                      star <= tempStars
                          ? Icons.star_rounded
                          : Icons.star_outline_rounded,
                      color: Colors.amber,
                      size: 32,
                    ),
                    onPressed: () => setDlg(() => tempStars = star),
                  );
                }),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: reviewCtrl,
                maxLines: 2,
                decoration: InputDecoration(
                  labelText: 'আপনার মতামত (ঐচ্ছিক)',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  isDense: true,
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('বাতিল'),
            ),
            ElevatedButton(
              onPressed: () {
                setState(() => _userRating = tempStars);
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      'আপনার ${PartnerFinanceService.toBn(tempStars)} স্টার রেটিং জমা হয়েছে!',
                    ),
                    backgroundColor: PartnerTheme.primaryEmerald,
                  ),
                );
              },
              child: const Text('রেটিং জমা দিন'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _patientCtrl.dispose();
    _phoneCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = Theme.of(context).cardTheme.color ?? Colors.white;
    final borderCol = isDark ? const Color(0xFF23304A) : const Color(0xFFE6EBF4);
    final mutedCol = isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B);
    final doc = widget.doc;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'ডাক্তার সিরিয়াল বুকিং',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
        actions: [
          AppLocationStore.compactButton(context),
          const SizedBox(width: 6),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF0A3D7A), Color(0xFF0057FF)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 30,
                  backgroundColor: Colors.white.withValues(alpha: 0.2),
                  child: const Icon(
                    Icons.medical_services_rounded,
                    color: Colors.white,
                    size: 30,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        doc['name'] ?? '',
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                      if ((doc['degree'] ?? '').isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Text(
                          doc['degree']!,
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.white70,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                      const SizedBox(height: 4),
                      Text(
                        doc['specialty'] ?? '',
                        style: const TextStyle(
                          fontSize: 12.5,
                          color: Colors.amberAccent,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${doc['chamber'] ?? ''} • ${doc['time'] ?? ''}',
                        style: const TextStyle(
                          fontSize: 11.5,
                          color: Colors.white70,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          const Icon(
                            Icons.star_rounded,
                            size: 16,
                            color: Colors.amber,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            _userRating > 0
                                ? '৪.৯ (আপনার রেটিং: ${PartnerFinanceService.toBn(_userRating)}★)'
                                : '৪.৯ (১২০+ রোগীর রিভিউ)',
                            style: const TextStyle(
                              fontSize: 11.5,
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: cardBg,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: borderCol),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'ডাক্তারের ভিজিট ফি',
                        style: TextStyle(fontSize: 12, color: mutedCol),
                      ),
                      Text(
                        '৳${doc['fee'] ?? '৭০০'}',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: PartnerTheme.primaryEmerald,
                        ),
                      ),
                    ],
                  ),
                ),
                OutlinedButton.icon(
                  onPressed: _openRateDoctorDialog,
                  icon: const Icon(
                    Icons.star_rate_rounded,
                    size: 18,
                    color: Colors.amber,
                  ),
                  label: Text(
                    _userRating > 0 ? 'রেটিং আপডেট' : 'রেটিং দিন',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'চেম্বার নির্বাচন করুন',
            style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          DropdownButtonFormField<String>(
            initialValue: _selectedChamber['name'],
            decoration: InputDecoration(
              prefixIcon: const Icon(Icons.local_hospital_outlined, size: 19),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              isDense: true,
            ),
            items: _chambers
                .map(
                  (c) => DropdownMenuItem(
                    value: c['name'],
                    child: Text(c['name']!),
                  ),
                )
                .toList(),
            onChanged: (v) {
              if (v != null) {
                setState(() {
                  _selectedChamber =
                      _chambers.firstWhere((c) => c['name'] == v);
                });
              }
            },
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
            decoration: BoxDecoration(
              color: PartnerTheme.primaryBlue.withValues(alpha: 0.06),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: PartnerTheme.primaryBlue.withValues(alpha: 0.2),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.location_on_outlined,
                      size: 15,
                      color: PartnerTheme.primaryBlue,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        'লোকেশন: ${_selectedChamber['location']}',
                        style: const TextStyle(fontSize: 12),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(
                      Icons.phone_outlined,
                      size: 15,
                      color: PartnerTheme.primaryEmerald,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'চেম্বার ফোন: ${_selectedChamber['phone']}',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          const Text(
            'রোগীর তথ্য ও সময় নির্বাচন করুন',
            style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _patientCtrl,
            decoration: InputDecoration(
              labelText: 'রোগীর নাম *',
              prefixIcon: const Icon(Icons.person_outline_rounded, size: 20),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _phoneCtrl,
            keyboardType: TextInputType.phone,
            decoration: InputDecoration(
              labelText: 'মোবাইল নম্বর *',
              prefixIcon: const Icon(Icons.phone_outlined, size: 20),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
          const SizedBox(height: 12),
          InkWell(
            onTap: () async {
              final picked = await showDatePicker(
                context: context,
                initialDate: _apptDate,
                firstDate: DateTime.now(),
                lastDate: DateTime.now().add(const Duration(days: 60)),
              );
              if (picked != null && mounted) {
                setState(() => _apptDate = picked);
              }
            },
            child: InputDecorator(
              decoration: InputDecoration(
                labelText: 'সাক্ষাতের তারিখ',
                prefixIcon: const Icon(Icons.calendar_today_rounded, size: 18),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: Text(
                PartnerFinanceService.formatBnDate(_apptDate),
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
          ),
          const SizedBox(height: 14),
          const Text(
            'সাক্ষাতের সময় (স্লট)',
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: const ['সকাল ১০:০০', 'দুপুর ১২:০০', 'বিকাল ৫:০০', 'সন্ধ্যা ৭:০০']
                .map((s) {
              final sel = s == _slot;
              return ChoiceChip(
                label: Text(s),
                selected: sel,
                selectedColor: PartnerTheme.primaryBlue,
                labelStyle: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: sel ? Colors.white : null,
                ),
                onSelected: (_) => setState(() => _slot = s),
              );
            }).toList(),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _noteCtrl,
            maxLines: 2,
            decoration: InputDecoration(
              labelText: 'সমস্যার সংক্ষিপ্ত বিবরণ (ঐচ্ছিক)',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 50,
            child: ElevatedButton.icon(
              onPressed: () {
                if (_patientCtrl.text.trim().isEmpty ||
                    _phoneCtrl.text.trim().isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('অনুগ্রহ করে রোগীর নাম ও মোবাইল নম্বর লিখুন'),
                    ),
                  );
                  return;
                }
                Navigator.pop(context, <String, dynamic>{
                  'serial': widget.nextSerial,
                  'doctorName': doc['name'],
                  'degree': doc['degree'],
                  'specialty': doc['specialty'],
                  'chamber': _selectedChamber['name'],
                  'chamberLocation': _selectedChamber['location'],
                  'chamberPhone': _selectedChamber['phone'],
                  'patientName': _patientCtrl.text.trim(),
                  'phone': _phoneCtrl.text.trim(),
                  'note': _noteCtrl.text.trim(),
                  'date': PartnerFinanceService.formatBnDate(_apptDate),
                  'slot': _slot,
                  'status': 'বুকিং নিশ্চিত',
                });
              },
              icon: const Icon(Icons.check_circle_outline_rounded),
              label: const Text(
                'সিরিয়াল নিশ্চিত করুন',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ],
      ),
    );
  }
}


class PersonalProfileEditScreen extends StatefulWidget {
  final AuthAccount account;

  const PersonalProfileEditScreen({super.key, required this.account});

  @override
  State<PersonalProfileEditScreen> createState() =>
      _PersonalProfileEditScreenState();
}

class _PersonalProfileEditScreenState extends State<PersonalProfileEditScreen> {
  static const String _extraKey = 'personal_profile_extra_v1';
  late final TextEditingController _nameCtrl;
  late final TextEditingController _phone1Ctrl;
  final TextEditingController _phone2Ctrl = TextEditingController();
  late final TextEditingController _emailCtrl;
  final TextEditingController _detailAddrCtrl = TextEditingController();
  String _division = 'সব বিভাগ';
  String _district = 'সব জেলা';
  String _thana = 'সব উপজেলা';

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.account.name);
    _phone1Ctrl = TextEditingController(text: widget.account.phone);
    _emailCtrl = TextEditingController(text: widget.account.email);
    _loadExtra();
  }

  Future<void> _loadExtra() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_extraKey);
      if (raw != null && raw.isNotEmpty) {
        final d = jsonDecode(raw);
        if (d is Map) {
          _phone2Ctrl.text = d['phone2']?.toString() ?? '';
          _detailAddrCtrl.text = d['detailAddress']?.toString() ?? '';
          final div = d['division']?.toString() ?? 'সব বিভাগ';
          final dist = d['district']?.toString() ?? 'সব জেলা';
          final th = d['thana']?.toString() ?? 'সব উপজেলা';
          if (AppLocationStore.bdLocations.containsKey(div)) {
            _division = div;
            final dists = AppLocationStore.bdLocations[div]!;
            _district = dists.containsKey(dist) ? dist : 'সব জেলা';
            final ths = dists[_district] ?? ['সব উপজেলা'];
            _thana = ths.contains(th) ? th : 'সব উপজেলা';
          }
        }
      }
    } catch (_) {}
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phone1Ctrl.dispose();
    _phone2Ctrl.dispose();
    _emailCtrl.dispose();
    _detailAddrCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _extraKey,
        jsonEncode({
          'name': _nameCtrl.text.trim(),
          'phone1': _phone1Ctrl.text.trim(),
          'phone2': _phone2Ctrl.text.trim(),
          'email': _emailCtrl.text.trim(),
          'division': _division,
          'district': _district,
          'thana': _thana,
          'detailAddress': _detailAddrCtrl.text.trim(),
        }),
      );
      if (_division != 'সব বিভাগ') {
        await AppLocationStore.save(_division, _district, _thana);
      }
    } catch (_) {}
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('ব্যক্তিগত প্রোফাইল সফলভাবে সংরক্ষণ হয়েছে!'),
        backgroundColor: PartnerTheme.primaryEmerald,
      ),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final distMap =
        AppLocationStore.bdLocations[_division] ?? {'সব জেলা': ['সব উপজেলা']};
    final districts = distMap.keys.toList();
    if (!districts.contains(_district)) _district = 'সব জেলা';
    final thanas = distMap[_district] ?? ['সব উপজেলা'];
    if (!thanas.contains(_thana)) _thana = 'সব উপজেলা';

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'প্রোফাইল এডিট করুন',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
        children: [
          TextField(
            controller: _nameCtrl,
            decoration: InputDecoration(
              labelText: 'নাম',
              prefixIcon: const Icon(Icons.person_outline_rounded, size: 20),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _phone1Ctrl,
            keyboardType: TextInputType.phone,
            decoration: InputDecoration(
              labelText: 'ফোন নম্বর',
              prefixIcon: const Icon(Icons.phone_outlined, size: 20),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _phone2Ctrl,
            keyboardType: TextInputType.phone,
            decoration: InputDecoration(
              labelText: 'ফোন নম্বর ২ (ঐচ্ছিক)',
              prefixIcon: const Icon(Icons.phone_android_outlined, size: 20),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _emailCtrl,
            keyboardType: TextInputType.emailAddress,
            decoration: InputDecoration(
              labelText: 'ইমেইল অ্যাড্রেস',
              prefixIcon: const Icon(Icons.email_outlined, size: 20),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              const Expanded(
                child: Text(
                  'ঠিকানা (বিভাগ, জেলা ও থানা)',
                  style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700),
                ),
              ),
              TextButton.icon(
                onPressed: () {
                  AppLocationStore.openPicker(context);
                  final v = AppLocationStore.notifier.value;
                  setState(() {
                    _division = v.division;
                    _district = v.district;
                    _thana = v.upazila;
                  });
                },
                icon: const Icon(
                  Icons.my_location_rounded,
                  size: 16,
                  color: Color(0xFF0D9488),
                ),
                label: const Text(
                  'লোকেশন পিকার',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF0D9488),
                  ),
                ),
              ),
            ],
          ),
          ValueListenableBuilder(
            valueListenable: AppLocationStore.notifier,
            builder: (ctx, loc, _) => InkWell(
              onTap: () => AppLocationStore.openPicker(ctx),
              borderRadius: BorderRadius.circular(14),
              child: Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 11,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFF0D9488).withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: const Color(0xFF0D9488).withValues(alpha: 0.3),
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.location_on_rounded,
                      color: Color(0xFF0D9488),
                      size: 20,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'নির্বাচিত এলাকা (Current Location)',
                            style: TextStyle(
                              fontSize: 11,
                              color: Colors.grey,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            AppLocationStore.shortLabel,
                            style: const TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF0D9488).withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Text(
                        'পরিবর্তন ▾',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF0D9488),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          DropdownButtonFormField<String>(
            initialValue: _division,
            decoration: InputDecoration(
              labelText: 'বিভাগ',
              prefixIcon: const Icon(Icons.map_outlined, size: 18),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            items: AppLocationStore.bdLocations.keys
                .map((d) => DropdownMenuItem(value: d, child: Text(d)))
                .toList(),
            onChanged: (v) {
              if (v != null) {
                setState(() {
                  _division = v;
                  _district = 'সব জেলা';
                  _thana = 'সব উপজেলা';
                });
              }
            },
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            initialValue: _district,
            decoration: InputDecoration(
              labelText: 'জেলা',
              prefixIcon: const Icon(Icons.location_city_outlined, size: 18),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            items: districts
                .map((d) => DropdownMenuItem(value: d, child: Text(d)))
                .toList(),
            onChanged: (v) {
              if (v != null) {
                setState(() {
                  _district = v;
                  _thana = 'সব উপজেলা';
                });
              }
            },
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            initialValue: _thana,
            decoration: InputDecoration(
              labelText: 'থানা / উপজেলা',
              prefixIcon: const Icon(Icons.my_location_rounded, size: 18),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            items: thanas
                .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                .toList(),
            onChanged: (v) {
              if (v != null) setState(() => _thana = v);
            },
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _detailAddrCtrl,
            maxLines: 2,
            decoration: InputDecoration(
              labelText: 'বিস্তারিত ঠিকানা (বাসা / রোড / এলাকা)',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 48,
            child: ElevatedButton.icon(
              onPressed: _save,
              icon: const Icon(Icons.check_rounded),
              label: const Text(
                'তথ্য সংরক্ষণ করুন',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ],
      ),
    );
  }
}


// ─────────────────────────────────────────────────────────────────────────────
// 3. PERSONAL "ডিল" TAB SCREEN (ই-কমার্স শপিং + ডাক্তার সিরিয়াল)
// ─────────────────────────────────────────────────────────────────────────────
class PersonalDealsTabScreen extends StatelessWidget {
  const PersonalDealsTabScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const _PersonalHotDealsFeed();
  }
}

class _PersonalHotDealsFeed extends StatefulWidget {
  const _PersonalHotDealsFeed();

  @override
  State<_PersonalHotDealsFeed> createState() => _PersonalHotDealsFeedState();
}

class _PersonalHotDealsFeedState extends State<_PersonalHotDealsFeed> {
  final TextEditingController _searchCtrl = TextEditingController();
  final stt.SpeechToText _speech = stt.SpeechToText();
  bool _isListening = false;
  String _searchQuery = '';
  String _selectedCat = 'সব';

  @override
  void dispose() {
    _searchCtrl.dispose();
    if (_isListening) _speech.stop();
    super.dispose();
  }

  Future<void> _toggleVoiceSearch() async {
    if (_isListening) {
      await _speech.stop();
      if (mounted) setState(() => _isListening = false);
      return;
    }
    try {
      final ok = await _speech.initialize(
        onStatus: (status) {
          if ((status == 'done' || status == 'notListening') && mounted) {
            setState(() => _isListening = false);
          }
        },
        onError: (_) {
          if (mounted) setState(() => _isListening = false);
        },
      );
      if (!ok) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('ভয়েস সার্চ চালু করা যায়নি — মাইক্রোফোন অনুমতি যাচাই করুন'),
          ),
        );
        return;
      }
      setState(() => _isListening = true);
      await _speech.listen(
        listenOptions: stt.SpeechListenOptions(
          listenMode: stt.ListenMode.search,
          localeId: 'bn_BD',
        ),
        onResult: (res) {
          if (!mounted) return;
          setState(() {
            _searchQuery = res.recognizedWords;
            _searchCtrl.text = res.recognizedWords;
            _searchCtrl.selection = TextSelection.fromPosition(
              TextPosition(offset: _searchCtrl.text.length),
            );
          });
        },
      );
    } catch (_) {
      if (mounted) setState(() => _isListening = false);
    }
  }

  void _openDealsCategorySheet() {
    showModalBottomSheet<void>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(18, 16, 18, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'ডিল ও পণ্যের ক্যাটাগরি নির্বাচন করুন',
              style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _catCards.map((c) {
                final sel = _selectedCat == c.name;
                return ChoiceChip(
                  label: Text(c.name),
                  selected: sel,
                  selectedColor: PartnerTheme.primaryBlue,
                  labelStyle: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: sel ? Colors.white : null,
                  ),
                  onSelected: (_) {
                    setState(() => _selectedCat = c.name);
                    Navigator.pop(ctx);
                  },
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  void _openHouseRentSheet() {
    showModalBottomSheet<void>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(18, 16, 18, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.home_work_rounded,
                  color: Color(0xFFEA580C),
                ),
                const SizedBox(width: 8),
                const Expanded(
                  child: Text(
                    'বাসা ভাড়া (To-Let)',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close_rounded),
                  onPressed: () => Navigator.pop(ctx),
                ),
              ],
            ),
            const SizedBox(height: 8),
            const Text(
              'আপনার পছন্দের এলাকায় ফ্যামিলি, ব্যাচেলর ও অফিস স্পেস ভাড়ার তালিকা শীঘ্রই লাইভ হচ্ছে।',
              style: TextStyle(fontSize: 13),
            ),
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('ঠিক আছে'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  static const List<({String name, IconData icon, Color color})> _catCards = [
    (name: 'সব', icon: Icons.apps_rounded, color: PartnerTheme.primaryBlue),
    (
      name: 'নিত্যপ্রয়োজনীয়',
      icon: Icons.shopping_basket_rounded,
      color: Color(0xFF059669),
    ),
    (
      name: 'গার্মেন্টস',
      icon: Icons.checkroom_rounded,
      color: Color(0xFF7C3AED),
    ),
    (
      name: 'ইলেকট্রনিক্স',
      icon: Icons.devices_other_rounded,
      color: Color(0xFF0284C7),
    ),
    (
      name: 'বেবি শপ',
      icon: Icons.child_care_rounded,
      color: Color(0xFFEA580C),
    ),
    (
      name: 'কসমেটিকস',
      icon: Icons.spa_rounded,
      color: Color(0xFFDB2777),
    ),
  ];

  Widget _dealServiceBox({
    required BuildContext context,
    required Color cardBg,
    required Color borderCol,
    required Color mutedCol,
    required IconData icon,
    required Color color,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 10),
        decoration: BoxDecoration(
          color: cardBg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: borderCol),
        ),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.13),
                borderRadius: BorderRadius.circular(11),
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(width: 9),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 10, color: mutedCol),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = Theme.of(context).cardTheme.color ?? Colors.white;
    final borderCol = isDark ? const Color(0xFF23304A) : const Color(0xFFE6EBF4);
    final mutedCol = isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B);

    final allProducts =
        PartnerFinanceService.products.where((p) => p.isActive).toList();
    final qLow = _searchQuery.trim().toLowerCase();
    final searchedProducts = qLow.isEmpty
        ? allProducts
        : allProducts
            .where(
              (p) =>
                  p.name.toLowerCase().contains(qLow) ||
                  p.category.toLowerCase().contains(qLow),
            )
            .toList();
    final hotProducts = searchedProducts.take(6).toList();
    final catFiltered = _selectedCat == 'সব'
        ? searchedProducts
        : searchedProducts
            .where(
              (p) =>
                  p.category.toLowerCase().contains(_selectedCat.toLowerCase()) ||
                  p.name.toLowerCase().contains(_selectedCat.toLowerCase()),
            )
            .toList();

    return ListView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 28),
      children: [
        // Top Search Bar + Voice Control + Category Filter
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _searchCtrl,
                onChanged: (v) => setState(() => _searchQuery = v),
                decoration: InputDecoration(
                  hintText: 'সেবা, বাসা ভাড়া বা পণ্য খুঁজুন...',
                  hintStyle: TextStyle(fontSize: 13, color: mutedCol),
                  prefixIcon: const Icon(Icons.search_rounded, size: 20),
                  suffixIcon: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (_searchQuery.isNotEmpty)
                        IconButton(
                          icon: const Icon(Icons.close_rounded, size: 17),
                          onPressed: () {
                            _searchCtrl.clear();
                            setState(() => _searchQuery = '');
                          },
                        ),
                      IconButton(
                        tooltip: 'ভয়েস সার্চ',
                        icon: Icon(
                          _isListening
                              ? Icons.mic_rounded
                              : Icons.mic_none_rounded,
                          size: 20,
                          color: _isListening
                              ? PartnerTheme.dangerRose
                              : PartnerTheme.primaryBlue,
                        ),
                        onPressed: _toggleVoiceSearch,
                      ),
                    ],
                  ),
                  isDense: true,
                  filled: true,
                  fillColor: cardBg,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide(color: borderCol),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide(color: borderCol),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            InkWell(
              onTap: _openDealsCategorySheet,
              borderRadius: BorderRadius.circular(14),
              child: Container(
                height: 46,
                width: 46,
                decoration: BoxDecoration(
                  color: _selectedCat != 'সব'
                      ? PartnerTheme.primaryBlue
                      : cardBg,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: _selectedCat != 'সব'
                        ? PartnerTheme.primaryBlue
                        : borderCol,
                  ),
                ),
                child: Icon(
                  Icons.tune_rounded,
                  size: 21,
                  color: _selectedCat != 'সব'
                      ? Colors.white
                      : PartnerTheme.primaryBlue,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        // 0. SCALABLE SERVICE BOXES (ক্লিক করলে নিজ নিজ পূর্ণাঙ্গ পেজে যাবে)
        const Text(
          'সেবাসমূহ',
          style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 8),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 10,
          mainAxisSpacing: 10,
          childAspectRatio: 2.15,
          children: [
            _dealServiceBox(
              context: context,
              cardBg: cardBg,
              borderCol: borderCol,
              mutedCol: mutedCol,
              icon: Icons.shopping_bag_rounded,
              color: PartnerTheme.primaryBlue,
              title: 'শপিং ও দোকান',
              subtitle: 'এলাকাভিত্তিক দোকান ও পণ্য',
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const PersonalShoppingScreen(),
                ),
              ),
            ),
            _dealServiceBox(
              context: context,
              cardBg: cardBg,
              borderCol: borderCol,
              mutedCol: mutedCol,
              icon: Icons.medical_services_rounded,
              color: const Color(0xFF0D9488),
              title: 'ডাক্তার সিরিয়াল',
              subtitle: 'বিশেষজ্ঞ ডাক্তার বুকিং',
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const PersonalDoctorBookingScreen(),
                ),
              ),
            ),
            _dealServiceBox(
              context: context,
              cardBg: cardBg,
              borderCol: borderCol,
              mutedCol: mutedCol,
              icon: Icons.home_work_rounded,
              color: const Color(0xFFEA580C),
              title: 'বাসা ভাড়া',
              subtitle: 'ফ্যামিলি ও অফিস To-Let',
              onTap: _openHouseRentSheet,
            ),
            _dealServiceBox(
              context: context,
              cardBg: cardBg,
              borderCol: borderCol,
              mutedCol: mutedCol,
              icon: Icons.miscellaneous_services_rounded,
              color: const Color(0xFF7C3AED),
              title: 'অন্যান্য সেবা',
              subtitle: 'হোম সার্ভিস ও ডেলিভারি',
              onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('নতুন সার্ভিসগুলো শীঘ্রই যুক্ত হচ্ছে!'),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),

        // 1. HOT PRODUCTS SECTION FIRST
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: const Color(0xFFEA580C).withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                Icons.local_fire_department_rounded,
                size: 18,
                color: Color(0xFFEA580C),
              ),
            ),
            const SizedBox(width: 8),
            const Expanded(
              child: Text(
                'হট প্রোডাক্টস (ট্রেন্ডিং ডিল)',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
              ),
            ),
            TextButton(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const PersonalShoppingScreen(),
                ),
              ),
              child: const Text(
                'সব দেখুন ›',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (hotProducts.isEmpty)
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: cardBg,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: borderCol),
            ),
            child: Text(
              'কোনো হট প্রোডাক্ট এখনো যুক্ত হয়নি। অ্যাডমিন/দোকান থেকে পণ্য যুক্ত করলেই এখানে সবার আগে দেখাবে।',
              style: TextStyle(fontSize: 12.5, color: mutedCol),
            ),
          )
        else
          SizedBox(
            height: 205,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: hotProducts.length,
              separatorBuilder: (_, _) => const SizedBox(width: 10),
              itemBuilder: (_, i) {
                final p = hotProducts[i];
                final imgPath =
                    (p.imageAsset != null && p.imageAsset!.isNotEmpty)
                        ? p.imageAsset!
                        : PartnerFinanceService.defaultImageForProduct(
                            p.name,
                            p.category,
                          );
                return InkWell(
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          PersonalShoppingScreen(initialQuery: p.name),
                    ),
                  ),
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    width: 148,
                    padding: const EdgeInsets.all(9),
                    decoration: BoxDecoration(
                      color: cardBg,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: const Color(0xFFEA580C).withValues(alpha: 0.35),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Stack(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: SizedBox(
                                  width: double.infinity,
                                  height: double.infinity,
                                  child: ProductImageThumb(imagePath: imgPath),
                                ),
                              ),
                              Positioned(
                                top: 6,
                                left: 6,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFEA580C),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: const Text(
                                    'HOT',
                                    style: TextStyle(
                                      fontSize: 9.5,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          p.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          p.category,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontSize: 10, color: mutedCol),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          PartnerFinanceService.formatTaka(p.sellPrice),
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: PartnerTheme.primaryBlue,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        const SizedBox(height: 14),

        // 3. FILTERED PRODUCTS
        Row(
          children: [
            Text(
              _selectedCat == 'সব'
                  ? 'সব ডিল ও পণ্য'
                  : '$_selectedCat — পণ্যসমূহ',
              style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700),
            ),
            const Spacer(),
            Text(
              '${PartnerFinanceService.toBn(catFiltered.length)}টি',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: mutedCol,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (catFiltered.isEmpty)
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: cardBg,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: borderCol),
            ),
            child: Center(
              child: Text(
                'এই ক্যাটাগরিতে এখনো কোনো পণ্য পাওয়া যায়নি',
                style: TextStyle(fontSize: 12.5, color: mutedCol),
              ),
            ),
          )
        else
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: 0.82,
            ),
            itemCount: catFiltered.length,
            itemBuilder: (_, i) {
              final p = catFiltered[i];
              final imgPath =
                  (p.imageAsset != null && p.imageAsset!.isNotEmpty)
                      ? p.imageAsset!
                      : PartnerFinanceService.defaultImageForProduct(
                          p.name,
                          p.category,
                        );
              return InkWell(
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                        PersonalShoppingScreen(initialQuery: p.name),
                  ),
                ),
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  padding: const EdgeInsets.all(9),
                  decoration: BoxDecoration(
                    color: cardBg,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: borderCol),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: SizedBox(
                            width: double.infinity,
                            child: ProductImageThumb(imagePath: imgPath),
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        p.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        PartnerFinanceService.formatTaka(p.sellPrice),
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: PartnerTheme.primaryBlue,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// 4. PERSONAL "হিসাব" TAB SCREEN (মোট ব্যালেন্স, ওয়ালেট, টিম ম্যানেজমেন্ট ও হিসাব)
// ─────────────────────────────────────────────────────────────────────────────
class PersonalHisabTabScreen extends StatefulWidget {
  final VoidCallback onOpenBudget;
  final VoidCallback onOpenCashBook;
  final VoidCallback onOpenLedger;
  final VoidCallback onOpenAccounts;
  final VoidCallback onOpenExpense;
  final VoidCallback onOpenTransfer;
  final VoidCallback onOpenReport;

  const PersonalHisabTabScreen({
    super.key,
    required this.onOpenBudget,
    required this.onOpenCashBook,
    required this.onOpenLedger,
    required this.onOpenAccounts,
    required this.onOpenExpense,
    required this.onOpenTransfer,
    required this.onOpenReport,
  });

  @override
  State<PersonalHisabTabScreen> createState() => _PersonalHisabTabScreenState();
}

class _PersonalHisabTabScreenState extends State<PersonalHisabTabScreen> {
  double _walletTotal = 0;
  double _cashbackTotal = 0;
  double _referralTotal = 0;
  double _budgetLimit = 0;
  double _savingsTotal = 0;
  String _periodMode = 'month'; // day, month, year, custom
  DateTimeRange? _customRange;

  Future<void> _pickCustomRange() async {
    final now = DateTime.now();
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(now.year - 2),
      lastDate: DateTime(now.year, now.month, now.day, 23, 59, 59),
      initialDateRange: _customRange ??
          DateTimeRange(start: DateTime(now.year, now.month, 1), end: now),
      helpText: 'তারিখ নির্বাচন করুন',
      saveText: 'প্রয়োগ করুন',
    );
    if (picked != null && mounted) {
      setState(() {
        _customRange = picked;
        _periodMode = 'custom';
      });
    }
  }

  static const String _tileOrderKey = 'personal_hisab_tile_order_v1';
  List<String> _tileOrder = [
    'team',
    'wallet',
    'budget',
    'report_daily',
    'ledger',
    'expense',
    'accounts',
    'transfer',
    'report',
  ];

  @override
  void initState() {
    super.initState();
    _loadWallet();
    _loadTileOrder();
  }

  Future<void> _loadTileOrder() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getStringList(_tileOrderKey);
      if (saved != null && saved.isNotEmpty && mounted) {
        setState(() {
          final valid = saved.where((k) => _tileOrder.contains(k)).toList();
          for (final k in _tileOrder) {
            if (!valid.contains(k)) valid.add(k);
          }
          _tileOrder = valid;
        });
      }
    } catch (_) {}
  }

  Future<void> _saveTileOrder(List<String> order) async {
    setState(() => _tileOrder = order);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(_tileOrderKey, order);
    } catch (_) {}
  }

  void _openReorderSheet(
    Map<String, ({IconData icon, Color color, String title, String sub, VoidCallback onTap})> tileMap,
  ) {
    final tempOrder = List<String>.from(_tileOrder);
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) => FractionallySizedBox(
          heightFactor: 0.72,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 18),
            child: Column(
              children: [
                Row(
                  children: [
                    const Icon(Icons.swap_vert_rounded,
                        color: PartnerTheme.primaryBlue),
                    const SizedBox(width: 8),
                    const Expanded(
                      child: Text(
                        'হিসাবের তালিকা সাজান (উপরে / নিচে)',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close_rounded),
                      onPressed: () => Navigator.pop(ctx),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Expanded(
                  child: ReorderableListView.builder(
                    itemCount: tempOrder.length,
                    onReorderItem: (oldIdx, newIdx) {
                      setSheet(() {
                        final item = tempOrder.removeAt(oldIdx);
                        tempOrder.insert(newIdx, item);
                      });
                    },
                    itemBuilder: (_, i) {
                      final key = tempOrder[i];
                      final t = tileMap[key]!;
                      return ListTile(
                        key: ValueKey(key),
                        leading: Icon(t.icon, color: t.color),
                        title: Text(
                          t.title,
                          style: const TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        trailing: const Icon(Icons.drag_handle_rounded),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      _saveTileOrder(tempOrder);
                      Navigator.pop(ctx);
                    },
                    child: const Text(
                      'সংরক্ষণ করুন',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _loadWallet() async {
    final list = await PersonalWalletStore.load();
    final budgets = await PersonalBudgetStore.load();
    final budgetSum = PersonalBudgetStore.summarize(budgets);
    final savingsSum = await PersonalSavingsStore.totalDeposited();
    double cb = 0;
    double ref = 0;
    double wdr = 0;
    for (final e in list) {
      final amt = (e['amount'] as num?)?.toDouble() ?? 0;
      if (e['type'] == 'cashback') {
        cb += amt;
      } else if (e['type'] == 'withdraw') {
        wdr += amt;
      } else {
        ref += amt;
      }
    }
    if (mounted) {
      setState(() {
        _cashbackTotal = cb;
        _referralTotal = ref;
        _budgetLimit = budgetSum.totalLimit;
        _savingsTotal = savingsSum;
        _walletTotal = (cb + ref - wdr).clamp(0.0, double.infinity);
      });
    }
  }

  Widget _hisabMiniStat({
    required Color cardBg,
    required Color borderCol,
    required String label,
    required double amount,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
          decoration: BoxDecoration(
            color: cardBg,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: borderCol),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w700,
                  color: color,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                PartnerFinanceService.formatTaka(amount),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = Theme.of(context).cardTheme.color ?? Colors.white;
    final borderCol = isDark ? const Color(0xFF23304A) : const Color(0xFFE6EBF4);
    final cashBal = PartnerFinanceService.cashBalance;
    final bankBal = PartnerFinanceService.bankBalance;
    final mfsBal = PartnerFinanceService.mfsBalance;
    final totalBalance = cashBal + bankBal + mfsBal;

    final tileMap = <String,
        ({IconData icon, Color color, String title, String sub, VoidCallback onTap})>{
      'team': (
        icon: Icons.groups_3_rounded,
        color: const Color(0xFF7C3AED),
        title: 'টিম ম্যানেজমেন্ট',
        sub: 'রেফারেল সদস্য, ক্রয়ের পরিমাণ ও অর্জিত কমিশন দেখুন',
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => const PersonalTeamManagementScreen(),
          ),
        ),
      ),
      'wallet': (
        icon: Icons.account_balance_wallet_rounded,
        color: const Color(0xFFEA580C),
        title: 'ক্যাশব্যাক ও ওয়ালেট',
        sub:
            'ক্যাশব্যাক ${PartnerFinanceService.formatTaka(_cashbackTotal)} • রেফারেল ${PartnerFinanceService.formatTaka(_referralTotal)}',
        onTap: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const PersonalWalletReportScreen(),
            ),
          );
          await _loadWallet();
        },
      ),
      'budget': (
        icon: Icons.pie_chart_outline_rounded,
        color: PartnerTheme.primaryBlue,
        title: 'ব্যক্তিগত বাজেট',
        sub: 'খাত অনুযায়ী বাজেট, খরচ ও % হিসাব',
        onTap: widget.onOpenBudget,
      ),
      'report_daily': (
        icon: Icons.menu_book_rounded,
        color: const Color(0xFFD97706),
        title: 'রিপোর্ট',
        sub: 'প্রতিদিনের আয় ও ব্যয়ের তালিকা',
        onTap: widget.onOpenCashBook,
      ),
      'ledger': (
        icon: Icons.groups_outlined,
        color: const Color(0xFF0D9488),
        title: 'দেনা-পাওনা',
        sub: 'ব্যক্তিগত পাওনা ও দেনার হিসাব',
        onTap: widget.onOpenLedger,
      ),
      'expense': (
        icon: Icons.receipt_long_outlined,
        color: PartnerTheme.dangerRose,
        title: 'খরচ যুক্ত করুন',
        sub: 'নতুন ব্যক্তিগত খরচ এন্ট্রি',
        onTap: widget.onOpenExpense,
      ),
      'accounts': (
        icon: Icons.account_balance_outlined,
        color: const Color(0xFF4F46E5),
        title: 'ব্যাংক ও MFS',
        sub: 'ক্যাশ, ব্যাংক ও বিকাশ/নগদ ব্যালেন্স',
        onTap: widget.onOpenAccounts,
      ),
      'transfer': (
        icon: Icons.swap_horiz_rounded,
        color: const Color(0xFF0284C7),
        title: 'ফান্ড ট্রান্সফার',
        sub: 'এক অ্যাকাউন্ট থেকে অন্য অ্যাকাউন্টে',
        onTap: widget.onOpenTransfer,
      ),
      'report': (
        icon: Icons.bar_chart_rounded,
        color: PartnerTheme.primaryEmerald,
        title: 'আয়-ব্যয় রিপোর্ট',
        sub: 'মাসিক ও বাৎসরিক পূর্ণাঙ্গ রিপোর্ট',
        onTap: widget.onOpenReport,
      ),
    };
    final tiles = _tileOrder.where(tileMap.containsKey).map((k) => tileMap[k]!).toList();

    return ListView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
      children: [
        // Top Period Filter Strip: দিন | মাস | বছর | কাস্টম
        Row(
          children: [
            for (final (key, label) in const [
              ('day', 'দিন'),
              ('month', 'মাস'),
              ('year', 'বছর'),
              ('custom', 'কাস্টম'),
            ]) ...[
              Expanded(
                child: InkWell(
                  onTap: () {
                    if (key == 'custom') {
                      _pickCustomRange();
                    } else {
                      setState(() => _periodMode = key);
                    }
                  },
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      vertical: 8,
                      horizontal: 3,
                    ),
                    decoration: BoxDecoration(
                      color: _periodMode == key
                          ? PartnerTheme.primaryBlue
                          : cardBg,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: _periodMode == key
                            ? PartnerTheme.primaryBlue
                            : borderCol,
                      ),
                    ),
                    alignment: Alignment.center,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (key == 'custom') ...[
                          Icon(
                            Icons.calendar_month_rounded,
                            size: 12,
                            color: _periodMode == key
                                ? Colors.white
                                : PartnerTheme.brandOrange,
                          ),
                          const SizedBox(width: 2),
                        ],
                        Flexible(
                          child: Text(
                            label,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: _periodMode == key ? Colors.white : null,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              if (key != 'custom') const SizedBox(width: 6),
            ],
          ],
        ),
        const SizedBox(height: 10),
        // Top Summary Cards: মোট ব্যালেন্স | ওয়ালেট (কমিশন ও ক্যাশব্যাক)
        Row(
          children: [
            Expanded(
              child: InkWell(
                onTap: widget.onOpenAccounts,
                borderRadius: BorderRadius.circular(18),
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF0066CC), Color(0xFF0095D9)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Icon(
                            Icons.account_balance_rounded,
                            size: 16,
                            color: Colors.white,
                          ),
                          SizedBox(width: 6),
                          Text(
                            'মোট ব্যালেন্স',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        PartnerFinanceService.formatTaka(totalBalance),
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'ক্যাশ ${PartnerFinanceService.formatTaka(cashBal)} • ব্যাংক ${PartnerFinanceService.formatTaka(bankBal)} • MFS ${PartnerFinanceService.formatTaka(mfsBal)}',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 9.5,
                          height: 1.25,
                          color: Colors.white.withValues(alpha: 0.90),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: InkWell(
                onTap: () async {
                  await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const PersonalWalletReportScreen(),
                    ),
                  );
                  await _loadWallet();
                },
                borderRadius: BorderRadius.circular(18),
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFFEA580C), Color(0xFFF59E0B)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Icon(
                            Icons.account_balance_wallet_rounded,
                            size: 16,
                            color: Colors.white,
                          ),
                          SizedBox(width: 6),
                          Text(
                            'ওয়ালেট',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        PartnerFinanceService.formatTaka(_walletTotal),
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'ক্যাশব্যাক ও কমিশন ›',
                        style: TextStyle(
                          fontSize: 10.5,
                          color: Colors.white.withValues(alpha: 0.9),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        // 6-Metric Compact Summary Grid: পাওনা | দেনা | মোট আয় | মোট ব্যয় | বাজেট | সঞ্চয়
        Builder(
          builder: (_) {
            final now = DateTime.now();
            double inc = 0;
            double exp = 0;
            for (final t in PartnerFinanceService.transactions) {
              bool match = true;
              if (_periodMode == 'day') {
                match = t.timestamp.year == now.year &&
                    t.timestamp.month == now.month &&
                    t.timestamp.day == now.day;
              } else if (_periodMode == 'month') {
                match = t.timestamp.year == now.year &&
                    t.timestamp.month == now.month;
              } else if (_periodMode == 'year') {
                match = t.timestamp.year == now.year;
              } else if (_periodMode == 'custom' && _customRange != null) {
                final s = DateTime(
                  _customRange!.start.year,
                  _customRange!.start.month,
                  _customRange!.start.day,
                );
                final e = DateTime(
                  _customRange!.end.year,
                  _customRange!.end.month,
                  _customRange!.end.day,
                  23,
                  59,
                  59,
                );
                match = !t.timestamp.isBefore(s) && !t.timestamp.isAfter(e);
              }
              if (!match) continue;
              if (t.type == TransactionType.cashIn) {
                inc += t.amount;
              } else {
                exp += t.amount;
              }
            }
            return Column(
              children: [
                Row(
                  children: [
                    _hisabMiniStat(
                      cardBg: cardBg,
                      borderCol: borderCol,
                      label: 'পাওনা',
                      amount: PartnerFinanceService.totalCustomerDues,
                      color: PartnerTheme.primaryEmerald,
                      onTap: widget.onOpenLedger,
                    ),
                    const SizedBox(width: 8),
                    _hisabMiniStat(
                      cardBg: cardBg,
                      borderCol: borderCol,
                      label: 'দেনা',
                      amount: PartnerFinanceService.totalSupplierPayables,
                      color: PartnerTheme.dangerRose,
                      onTap: widget.onOpenLedger,
                    ),
                    const SizedBox(width: 8),
                    _hisabMiniStat(
                      cardBg: cardBg,
                      borderCol: borderCol,
                      label: 'মোট আয়',
                      amount: inc,
                      color: PartnerTheme.primaryBlue,
                      onTap: widget.onOpenReport,
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    _hisabMiniStat(
                      cardBg: cardBg,
                      borderCol: borderCol,
                      label: 'মোট ব্যয়',
                      amount: exp,
                      color: const Color(0xFFEA580C),
                      onTap: widget.onOpenReport,
                    ),
                    const SizedBox(width: 8),
                    _hisabMiniStat(
                      cardBg: cardBg,
                      borderCol: borderCol,
                      label: 'বাজেট',
                      amount: _budgetLimit,
                      color: const Color(0xFF7C3AED),
                      onTap: widget.onOpenBudget,
                    ),
                    const SizedBox(width: 8),
                    _hisabMiniStat(
                      cardBg: cardBg,
                      borderCol: borderCol,
                      label: 'সঞ্চয়',
                      amount: _savingsTotal,
                      color: const Color(0xFF0D9488),
                      onTap: () async {
                        await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const PersonalSavingsScreen(),
                          ),
                        );
                        await _loadWallet();
                      },
                    ),
                  ],
                ),
              ],
            );
          },
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            const Expanded(
              child: Text(
                'ব্যক্তিগত হিসাব-নিকাশ',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
              ),
            ),
            InkWell(
              onTap: () => _openReorderSheet(tileMap),
              borderRadius: BorderRadius.circular(10),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.swap_vert_rounded,
                      size: 19,
                      color: PartnerTheme.primaryBlue,
                    ),
                    const SizedBox(width: 3),
                    const Text(
                      'সাজান',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: PartnerTheme.primaryBlue,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        GridView.count(
          crossAxisCount: 3,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 10,
          mainAxisSpacing: 10,
          childAspectRatio: 1.0,
          children: tiles.map((t) {
            return InkWell(
              onTap: t.onTap,
              borderRadius: BorderRadius.circular(16),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
                decoration: BoxDecoration(
                  color: cardBg,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: borderCol),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: t.color.withValues(alpha: 0.13),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(t.icon, color: t.color, size: 20),
                    ),
                    const SizedBox(height: 7),
                    Text(
                      t.title,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        height: 1.18,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// 5. PERSONAL WALLET REPORT SCREEN (ক্যাশব্যাক বনাম রেফারেল কমিশন রিপোর্ট)
// ─────────────────────────────────────────────────────────────────────────────
class PersonalWalletReportScreen extends StatefulWidget {
  const PersonalWalletReportScreen({super.key});

  @override
  State<PersonalWalletReportScreen> createState() =>
      _PersonalWalletReportScreenState();
}

class _PersonalWalletReportScreenState
    extends State<PersonalWalletReportScreen> {
  final TextEditingController _searchCtrl = TextEditingController();
  final stt.SpeechToText _speech = stt.SpeechToText();
  bool _isListening = false;
  String _searchQuery = '';
  List<Map<String, dynamic>> _entries = [];
  String _filter = 'all'; // all, cashback, referral, withdraw
  String _datePreset = 'all'; // today, month, year, all, custom
  DateTimeRange? _customRange;

  String get _dateLabel {
    switch (_datePreset) {
      case 'today':
        return 'আজ';
      case 'month':
        return 'এই মাস';
      case 'year':
        return 'এই বছর';
      case 'custom':
        if (_customRange == null) return 'কাস্টম';
        final s = _customRange!.start;
        final e = _customRange!.end;
        return '${PartnerFinanceService.toBn(s.day)}/${PartnerFinanceService.toBn(s.month)} - ${PartnerFinanceService.toBn(e.day)}/${PartnerFinanceService.toBn(e.month)}';
      default:
        return 'সব সময়';
    }
  }

  void _showWithdrawVoucher(Map<String, dynamic> entry) {
    final amt = (entry['amount'] as num?)?.toDouble() ?? 0;
    final status = entry['status']?.toString() ?? 'পেন্ডিং';
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        contentPadding: const EdgeInsets.fromLTRB(20, 20, 20, 14),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 54,
              height: 54,
              decoration: BoxDecoration(
                color: PartnerTheme.warningAmber.withValues(alpha: 0.14),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.receipt_long_rounded,
                color: PartnerTheme.warningAmber,
                size: 28,
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              'উত্তোলন ভাউচার',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: PartnerTheme.warningAmber.withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                '$status • অ্যাডমিন অনুমোদনের অপেক্ষায়',
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFFB45309),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Text(
              PartnerFinanceService.formatTaka(amt),
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w700,
                color: PartnerTheme.primaryBlue,
              ),
            ),
            const Divider(height: 22),
            _voucherRow('ভাউচার আইডি', entry['id']?.toString() ?? ''),
            _voucherRow('মাধ্যম', entry['source']?.toString() ?? ''),
            if ((entry['accountNumber']?.toString() ?? '').isNotEmpty)
              _voucherRow('অ্যাকাউন্ট', entry['accountNumber'].toString()),
            _voucherRow('তারিখ', entry['date']?.toString() ?? ''),
            _voucherRow('স্ট্যাটাস', status),
          ],
        ),
        actions: [
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text(
                'ঠিক আছে',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _voucherRow(String label, String value) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 3.5),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
            Text(
              value,
              style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      );

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    if (_isListening) _speech.stop();
    super.dispose();
  }

  Future<void> _load() async {
    final list = await PersonalWalletStore.load();
    if (mounted) setState(() => _entries = list);
  }

  Future<void> _toggleVoiceSearch() async {
    if (_isListening) {
      await _speech.stop();
      if (mounted) setState(() => _isListening = false);
      return;
    }
    try {
      final ok = await _speech.initialize(
        onStatus: (status) {
          if ((status == 'done' || status == 'notListening') && mounted) {
            setState(() => _isListening = false);
          }
        },
        onError: (_) {
          if (mounted) setState(() => _isListening = false);
        },
      );
      if (!ok) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('ভয়েস সার্চ চালু করা যায়নি — মাইক্রোফোন অনুমতি যাচাই করুন'),
          ),
        );
        return;
      }
      setState(() => _isListening = true);
      await _speech.listen(
        listenOptions: stt.SpeechListenOptions(
          listenMode: stt.ListenMode.search,
          localeId: 'bn_BD',
        ),
        onResult: (res) {
          if (!mounted) return;
          setState(() {
            _searchQuery = res.recognizedWords;
            _searchCtrl.text = res.recognizedWords;
            _searchCtrl.selection = TextSelection.fromPosition(
              TextPosition(offset: _searchCtrl.text.length),
            );
          });
        },
      );
    } catch (_) {
      if (mounted) setState(() => _isListening = false);
    }
  }

  void _openFilterSheet() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(18, 16, 18, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'ওয়ালেট তারিখ ও ধরন ফিল্টার',
              style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 10),
            const Text(
              'তারিখ নির্বাচন করুন',
              style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                for (final d in const [
                  ('today', 'আজ'),
                  ('month', 'এই মাস'),
                  ('year', 'এই বছর'),
                  ('all', 'সব সময়'),
                ])
                  ChoiceChip(
                    label: Text(d.$2),
                    selected: _datePreset == d.$1,
                    selectedColor: PartnerTheme.primaryBlue,
                    labelStyle: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: _datePreset == d.$1 ? Colors.white : null,
                    ),
                    onSelected: (_) {
                      setState(() {
                        _datePreset = d.$1;
                        _customRange = null;
                      });
                      Navigator.pop(ctx);
                    },
                  ),
              ],
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: () async {
                Navigator.pop(ctx);
                final now = DateTime.now();
                final picked = await showDateRangePicker(
                  context: context,
                  firstDate: DateTime(now.year - 3),
                  lastDate: DateTime(now.year, now.month, now.day, 23, 59, 59),
                  initialDateRange: _customRange ??
                      DateTimeRange(
                        start: DateTime(now.year, now.month, 1),
                        end: now,
                      ),
                  helpText: 'তারিখ নির্বাচন করুন',
                  saveText: 'প্রয়োগ করুন',
                );
                if (picked != null && mounted) {
                  setState(() {
                    _customRange = picked;
                    _datePreset = 'custom';
                  });
                }
              },
              icon: const Icon(Icons.date_range_rounded, size: 17),
              label: const Text(
                'কাস্টম তারিখ নির্বাচন করুন',
                style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
              ),
            ),
            const Divider(height: 20),
            const Text(
              'লেনদেনের ধরন',
              style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 4),
            for (final opt in const [
              ('all', 'সব লেনদেন (ক্যাশব্যাক, রেফারেল ও উত্তোলন)'),
              ('cashback', 'শুধু কেনাকাটার ক্যাশব্যাক'),
              ('referral', 'শুধু রেফারেল কমিশন'),
              ('withdraw', 'শুধু উত্তোলন (পেন্ডিং / অনুমোদিত)'),
            ])
              ListTile(
                contentPadding: EdgeInsets.zero,
                dense: true,
                title: Text(
                  opt.$2,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: _filter == opt.$1
                        ? FontWeight.w600
                        : FontWeight.w600,
                    color: _filter == opt.$1 ? PartnerTheme.primaryBlue : null,
                  ),
                ),
                trailing: _filter == opt.$1
                    ? const Icon(
                        Icons.check_circle_rounded,
                        color: PartnerTheme.primaryBlue,
                        size: 20,
                      )
                    : null,
                onTap: () {
                  setState(() => _filter = opt.$1);
                  Navigator.pop(ctx);
                },
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _export(
    List<Map<String, dynamic>> list,
    double cashbackSum,
    double referralSum, {
    required bool isExcel,
  }) async {
    final rows = list.map((e) {
      final isCb = e['type'] == 'cashback';
      final amt = (e['amount'] as num?)?.toDouble() ?? 0;
      final pAmt = (e['purchaseAmount'] as num?)?.toDouble() ?? 0;
      return [
        e['date']?.toString() ?? '',
        e['title']?.toString() ?? '',
        isCb ? 'ক্যাশব্যাক' : 'রেফারেল কমিশন',
        PartnerFinanceService.formatTaka(pAmt),
        PartnerFinanceService.formatTaka(amt),
      ];
    }).toList();
    final sub =
        'মোট ওয়ালেট: ${PartnerFinanceService.formatTaka(cashbackSum + referralSum)} • ক্যাশব্যাক: ${PartnerFinanceService.formatTaka(cashbackSum)} • রেফারেল: ${PartnerFinanceService.formatTaka(referralSum)}';
    try {
      if (isExcel) {
        await ReportExport.shareExcel(
          title: 'ওয়ালেট — ক্যাশব্যাক ও রেফারেল কমিশন রিপোর্ট',
          subtitle: sub,
          headers: const ['তারিখ', 'বিবরণ', 'ধরন', 'ক্রয় মূল্য', 'প্রাপ্ত টাকা'],
          rows: rows,
        );
      } else {
        await ReportExport.sharePdf(
          title: 'ওয়ালেট — ক্যাশব্যাক ও রেফারেল কমিশন রিপোর্ট',
          subtitle: sub,
          headers: const ['তারিখ', 'বিবরণ', 'ধরন', 'ক্রয় মূল্য', 'প্রাপ্ত টাকা'],
          rows: rows,
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('রিপোর্ট তৈরি করা যায়নি: $e'),
          backgroundColor: PartnerTheme.dangerRose,
        ),
      );
    }
  }

  Future<void> _openWithdrawDialog(double availableBalance) async {
    final hasSub = await PersonalSubscriptionStore.isActive();
    if (!hasSub && mounted) {
      await showDialog<void>(
        context: context,
        builder: (ctx) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Row(
            children: [
              Icon(Icons.workspace_premium_rounded, color: Color(0xFFEA580C)),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'সাবস্ক্রিপশন প্রয়োজন',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
          content: const Text(
            'ক্যাশব্যাক ওয়ালেট থেকে টাকা উত্তোলন করতে প্রথমে মাসিক বা বাৎসরিক সাবস্ক্রিপশন প্যাকেজ চালু করুন।',
            style: TextStyle(fontSize: 13),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('পরে'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(ctx);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const PersonalSubscriptionScreen(),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: PartnerTheme.primaryBlue,
                foregroundColor: Colors.white,
              ),
              child: const Text('সাবস্ক্রিপশন চালু করুন'),
            ),
          ],
        ),
      );
      return;
    }
    if (!mounted) return;
    String method = 'বিকাশ';
    final accCtrl = TextEditingController();
    final amtCtrl = TextEditingController();
    String? errText;

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDlg) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Text(
            'ওয়ালেট থেকে টাকা উত্তোলন',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEA580C).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    'উত্তোলনযোগ্য ব্যালেন্স: ${PartnerFinanceService.formatTaka(availableBalance)}',
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFFEA580C),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: method,
                  decoration: InputDecoration(
                    labelText: 'উত্তোলনের মাধ্যম',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    isDense: true,
                  ),
                  items: const [
                    DropdownMenuItem(value: 'বিকাশ', child: Text('বিকাশ (bKash)')),
                    DropdownMenuItem(value: 'নগদ', child: Text('নগদ (Nagad)')),
                    DropdownMenuItem(value: 'রকেট', child: Text('রকেট (Rocket)')),
                    DropdownMenuItem(
                      value: 'ব্যাংক অ্যাকাউন্ট',
                      child: Text('ব্যাংক অ্যাকাউন্ট'),
                    ),
                  ],
                  onChanged: (v) {
                    if (v != null) setDlg(() => method = v);
                  },
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: accCtrl,
                  keyboardType: TextInputType.phone,
                  decoration: InputDecoration(
                    labelText: method == 'ব্যাংক অ্যাকাউন্ট'
                        ? 'ব্যাংক অ্যাকাউন্ট নম্বর ও নাম'
                        : '$method নম্বর (যেমন: 017XXXXXXXX)',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    isDense: true,
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: amtCtrl,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: InputDecoration(
                    labelText: 'উত্তোলনের পরিমাণ (৳)',
                    prefixText: '৳ ',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    isDense: true,
                  ),
                ),
                if (errText != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    errText!,
                    style: const TextStyle(
                      fontSize: 11.5,
                      color: PartnerTheme.dangerRose,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('বাতিল'),
            ),
            ElevatedButton(
              onPressed: () {
                final acc = accCtrl.text.trim();
                final amt = double.tryParse(amtCtrl.text.trim()) ?? 0;
                if (acc.isEmpty) {
                  setDlg(() => errText = 'অনুগ্রহ করে অ্যাকাউন্ট নম্বর লিখুন');
                  return;
                }
                if (amt <= 0) {
                  setDlg(() => errText = 'সঠিক টাকার পরিমাণ লিখুন');
                  return;
                }
                if (amt > availableBalance) {
                  setDlg(
                    () => errText = 'ওয়ালেটে পর্যাপ্ত ব্যালেন্স নেই',
                  );
                  return;
                }
                Navigator.pop(ctx, true);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFEA580C),
                foregroundColor: Colors.white,
              ),
              child: const Text('উত্তোলন অনুরোধ পাঠান'),
            ),
          ],
        ),
      ),
    );

    if (ok == true) {
      final acc = accCtrl.text.trim();
      final amt = double.tryParse(amtCtrl.text.trim()) ?? 0;
      final created = await PersonalWalletStore.addWithdraw(
        method: method,
        accountNumber: acc,
        amount: amt,
      );
      await _load();
      if (mounted) {
        _showWithdrawVoucher(created);
      }
    }
    accCtrl.dispose();
    amtCtrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = Theme.of(context).cardTheme.color ?? Colors.white;
    final borderCol = isDark ? const Color(0xFF23304A) : const Color(0xFFE6EBF4);
    final mutedCol = isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B);

    double cashbackSum = 0;
    double referralSum = 0;
    double withdrawSum = 0;
    for (final e in _entries) {
      final a = (e['amount'] as num?)?.toDouble() ?? 0;
      if (e['type'] == 'cashback') {
        cashbackSum += a;
      } else if (e['type'] == 'withdraw') {
        withdrawSum += a;
      } else {
        referralSum += a;
      }
    }
    final total = (cashbackSum + referralSum - withdrawSum).clamp(
      0.0,
      double.infinity,
    );

    final q = _searchQuery.trim().toLowerCase();
    final filtered = _entries.where((e) {
      if (_filter != 'all' && e['type'] != _filter) return false;
      if (q.isNotEmpty) {
        final hay = '${e['title'] ?? ''} ${e['source'] ?? ''} ${e['date'] ?? ''}'
            .toLowerCase();
        if (!hay.contains(q)) return false;
      }
      return true;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'ওয়ালেট ও কমিশন রিপোর্ট',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
        actions: [
          IconButton(
            tooltip: 'PDF ডাউনলোড',
            icon: const Icon(Icons.picture_as_pdf_outlined, size: 20),
            onPressed: () =>
                _export(filtered, cashbackSum, referralSum, isExcel: false),
          ),
          IconButton(
            tooltip: 'Excel ডাউনলোড',
            icon: const Icon(Icons.table_chart_outlined, size: 20),
            onPressed: () =>
                _export(filtered, cashbackSum, referralSum, isExcel: true),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
            child: Column(
              children: [
                // Search Bar + Voice Icon + Filter Button
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _searchCtrl,
                        onChanged: (v) => setState(() => _searchQuery = v),
                        decoration: InputDecoration(
                          hintText: 'ক্যাশব্যাক বা রেফারেল খুঁজুন...',
                          hintStyle: TextStyle(fontSize: 13, color: mutedCol),
                          prefixIcon: const Icon(Icons.search_rounded, size: 20),
                          suffixIcon: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (_searchQuery.isNotEmpty)
                                IconButton(
                                  icon: const Icon(Icons.close_rounded, size: 17),
                                  onPressed: () {
                                    _searchCtrl.clear();
                                    setState(() => _searchQuery = '');
                                  },
                                ),
                              IconButton(
                                tooltip: 'ভয়েস সার্চ',
                                icon: Icon(
                                  _isListening
                                      ? Icons.mic_rounded
                                      : Icons.mic_none_rounded,
                                  size: 20,
                                  color: _isListening
                                      ? PartnerTheme.dangerRose
                                      : PartnerTheme.primaryBlue,
                                ),
                                onPressed: _toggleVoiceSearch,
                              ),
                            ],
                          ),
                          isDense: true,
                          filled: true,
                          fillColor: cardBg,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: BorderSide(color: borderCol),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: BorderSide(color: borderCol),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    InkWell(
                      onTap: _openFilterSheet,
                      borderRadius: BorderRadius.circular(14),
                      child: Container(
                        height: 46,
                        padding: const EdgeInsets.symmetric(horizontal: 11),
                        decoration: BoxDecoration(
                          color: (_filter != 'all' || _datePreset != 'all')
                              ? PartnerTheme.primaryBlue
                              : cardBg,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: (_filter != 'all' || _datePreset != 'all')
                                ? PartnerTheme.primaryBlue
                                : borderCol,
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.filter_list_rounded,
                              size: 18,
                              color: (_filter != 'all' || _datePreset != 'all')
                                  ? Colors.white
                                  : PartnerTheme.primaryBlue,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              _dateLabel,
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                                color:
                                    (_filter != 'all' || _datePreset != 'all')
                                        ? Colors.white
                                        : PartnerTheme.primaryBlue,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFFEA580C), Color(0xFFF59E0B)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'মোট ওয়ালেট ব্যালেন্স',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.white,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  PartnerFinanceService.formatTaka(total),
                                  style: const TextStyle(
                                    fontSize: 24,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          ElevatedButton.icon(
                            onPressed: () => _openWithdrawDialog(total),
                            icon: const Icon(
                              Icons.payments_outlined,
                              size: 16,
                            ),
                            label: const Text(
                              'উত্তোলন',
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.white,
                              foregroundColor: const Color(0xFFEA580C),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 10,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                              elevation: 0,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.18),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'কেনাকাটার ক্যাশব্যাক',
                                    style: TextStyle(
                                      fontSize: 10.5,
                                      color: Colors.white,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    PartnerFinanceService.formatTaka(
                                      cashbackSum,
                                    ),
                                    style: const TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.white,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.18),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'রেফারেল কমিশন',
                                    style: TextStyle(
                                      fontSize: 10.5,
                                      color: Colors.white,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    PartnerFinanceService.formatTaka(
                                      referralSum,
                                    ),
                                    style: const TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.white,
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
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    for (final tab in const [
                      ('all', 'সব'),
                      ('cashback', 'ক্যাশব্যাক'),
                      ('referral', 'রেফারেল'),
                      ('withdraw', 'উত্তোলন'),
                    ])
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 3),
                          child: InkWell(
                            onTap: () => setState(() => _filter = tab.$1),
                            borderRadius: BorderRadius.circular(10),
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 8),
                              decoration: BoxDecoration(
                                color: _filter == tab.$1
                                    ? PartnerTheme.primaryBlue
                                    : cardBg,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: _filter == tab.$1
                                      ? PartnerTheme.primaryBlue
                                      : borderCol,
                                ),
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                tab.$2,
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w600,
                                  color: _filter == tab.$1
                                      ? Colors.white
                                      : mutedCol,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
              itemCount: filtered.length,
              separatorBuilder: (_, _) => const SizedBox(height: 8),
              itemBuilder: (_, i) {
                final e = filtered[i];
                final isCashback = e['type'] == 'cashback';
                final isWithdraw = e['type'] == 'withdraw';
                final amt = (e['amount'] as num?)?.toDouble() ?? 0;
                final purchaseAmt =
                    (e['purchaseAmount'] as num?)?.toDouble() ?? 0;
                final col = isWithdraw
                    ? PartnerTheme.dangerRose
                    : (isCashback
                        ? PartnerTheme.primaryEmerald
                        : const Color(0xFF7C3AED));
                return InkWell(
                  onTap: isWithdraw ? () => _showWithdrawVoucher(e) : null,
                  borderRadius: BorderRadius.circular(14),
                  child: Container(
                    padding: const EdgeInsets.all(13),
                    decoration: BoxDecoration(
                      color: cardBg,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: borderCol),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: col.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            isWithdraw
                                ? Icons.payments_outlined
                                : (isCashback
                                    ? Icons.card_giftcard_rounded
                                    : Icons.group_add_rounded),
                            color: col,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                e['title']?.toString() ?? '',
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                isWithdraw
                                    ? '${e['status'] ?? 'পেন্ডিং'} • ভাউচার দেখুন • ${e['date'] ?? ''}'
                                    : 'পণ্যের মূল্য: ${PartnerFinanceService.formatTaka(purchaseAmt)} • ${e['date'] ?? ''}',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: isWithdraw
                                      ? const Color(0xFFB45309)
                                      : mutedCol,
                                  fontWeight: isWithdraw
                                      ? FontWeight.w700
                                      : FontWeight.normal,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '${isWithdraw ? '-' : '+'}${PartnerFinanceService.formatTaka(amt)}',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: col,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}


// ─────────────────────────────────────────────────────────────────────────────
// 6. PERSONAL TEAM MANAGEMENT SCREEN (৩ জেনারেশন রেফারেল টিম ও কমিশন রিপোর্ট)
// ─────────────────────────────────────────────────────────────────────────────
class PersonalTeamManagementScreen extends StatefulWidget {
  const PersonalTeamManagementScreen({super.key});

  @override
  State<PersonalTeamManagementScreen> createState() =>
      _PersonalTeamManagementScreenState();
}

class _PersonalTeamManagementScreenState
    extends State<PersonalTeamManagementScreen> {
  final TextEditingController _searchCtrl = TextEditingController();
  final stt.SpeechToText _speech = stt.SpeechToText();
  bool _isListening = false;
  int _selectedGen = 0; // 0 = সব, 1 = ১ম, 2 = ২য়, 3 = ৩য়
  String _query = '';
  String _datePreset = 'all'; // today, month, year, all, custom
  DateTimeRange? _customRange;

  @override
  void dispose() {
    _searchCtrl.dispose();
    if (_isListening) _speech.stop();
    super.dispose();
  }

  Future<void> _toggleVoiceSearch() async {
    if (_isListening) {
      await _speech.stop();
      if (mounted) setState(() => _isListening = false);
      return;
    }
    try {
      final ok = await _speech.initialize(
        onStatus: (status) {
          if ((status == 'done' || status == 'notListening') && mounted) {
            setState(() => _isListening = false);
          }
        },
        onError: (_) {
          if (mounted) setState(() => _isListening = false);
        },
      );
      if (!ok) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('ভয়েস সার্চ চালু করা যায়নি — মাইক্রোফোন অনুমতি যাচাই করুন'),
          ),
        );
        return;
      }
      setState(() => _isListening = true);
      await _speech.listen(
        listenOptions: stt.SpeechListenOptions(
          listenMode: stt.ListenMode.search,
          localeId: 'bn_BD',
        ),
        onResult: (res) {
          if (!mounted) return;
          setState(() {
            _query = res.recognizedWords;
            _searchCtrl.text = res.recognizedWords;
            _searchCtrl.selection = TextSelection.fromPosition(
              TextPosition(offset: _searchCtrl.text.length),
            );
          });
        },
      );
    } catch (_) {
      if (mounted) setState(() => _isListening = false);
    }
  }

  String get _dateLabel {
    switch (_datePreset) {
      case 'today':
        return 'আজ';
      case 'month':
        return 'এই মাস';
      case 'year':
        return 'এই বছর';
      case 'custom':
        if (_customRange == null) return 'কাস্টম';
        final s = _customRange!.start;
        final e = _customRange!.end;
        return '${PartnerFinanceService.toBn(s.day)}/${PartnerFinanceService.toBn(s.month)} - ${PartnerFinanceService.toBn(e.day)}/${PartnerFinanceService.toBn(e.month)}';
      default:
        return 'সব সময়';
    }
  }

  void _openGenFilterSheet() {
    showModalBottomSheet<void>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(18, 16, 18, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'জেনারেশন ক্যাটাগরি নির্বাচন করুন',
              style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 12),
            for (final g in const [
              (0, 'সব জেনারেশন'),
              (1, '১ম জেনারেশন'),
              (2, '২য় জেনারেশন'),
              (3, '৩য় জেনারেশন'),
            ])
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(
                  g.$2,
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: _selectedGen == g.$1
                        ? FontWeight.w600
                        : FontWeight.w600,
                    color: _selectedGen == g.$1
                        ? PartnerTheme.primaryBlue
                        : null,
                  ),
                ),
                trailing: _selectedGen == g.$1
                    ? const Icon(
                        Icons.check_circle_rounded,
                        color: PartnerTheme.primaryBlue,
                      )
                    : null,
                onTap: () {
                  setState(() => _selectedGen = g.$1);
                  Navigator.pop(ctx);
                },
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickTeamCustomRange() async {
    final now = DateTime.now();
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(now.year - 3),
      lastDate: DateTime(now.year, now.month, now.day, 23, 59, 59),
      initialDateRange: _customRange ??
          DateTimeRange(
            start: DateTime(now.year, now.month, 1),
            end: now,
          ),
      helpText: 'তারিখ নির্বাচন করুন',
      saveText: 'প্রয়োগ করুন',
    );
    if (picked != null && mounted) {
      setState(() {
        _customRange = picked;
        _datePreset = 'custom';
      });
    }
  }

  Future<void> _export(
    List<Map<String, dynamic>> list, {
    required bool isExcel,
  }) async {
    final rows = list.map((m) {
      final g = (m['gen'] as num).toInt();
      final pAmt = (m['purchaseTotal'] as num).toDouble();
      final cAmt = (m['commission'] as num).toDouble();
      return [
        m['name'].toString(),
        m['phone'].toString(),
        _genLabel(g),
        PartnerFinanceService.formatTaka(pAmt),
        PartnerFinanceService.formatTaka(cAmt),
      ];
    }).toList();
    final sub = 'সময়কাল: $_dateLabel • মোট সদস্য: ${PartnerFinanceService.toBn(list.length)} জন';
    try {
      if (isExcel) {
        await ReportExport.shareExcel(
          title: 'টিম ম্যানেজমেন্ট রিপোর্ট (৩ জেনারেশন)',
          subtitle: sub,
          headers: const ['নাম', 'ফোন', 'জেনারেশন', 'মোট ক্রয়', 'প্রাপ্ত কমিশন'],
          rows: rows,
        );
      } else {
        await ReportExport.sharePdf(
          title: 'টিম ম্যানেজমেন্ট রিপোর্ট (৩ জেনারেশন)',
          subtitle: sub,
          headers: const ['নাম', 'ফোন', 'জেনারেশন', 'মোট ক্রয়', 'প্রাপ্ত কমিশন'],
          rows: rows,
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('রিপোর্ট তৈরি করা যায়নি: $e'),
          backgroundColor: PartnerTheme.dangerRose,
        ),
      );
    }
  }

  static const List<Map<String, dynamic>> _members = [
    {
      'name': 'রাফি আহমেদ',
      'phone': '01711-223344',
      'gen': 1,
      'joined': '১২ মার্চ ২০২৬',
      'purchaseTotal': 4500.0,
      'commissionRate': 3.0,
      'commission': 135.0,
    },
    {
      'name': 'নাসরিন আক্তার',
      'phone': '01812-556677',
      'gen': 1,
      'joined': '১৫ মার্চ ২০২৬',
      'purchaseTotal': 6200.0,
      'commissionRate': 3.0,
      'commission': 186.0,
    },
    {
      'name': 'তানিয়া ইসলাম',
      'phone': '01913-889900',
      'gen': 2,
      'joined': '১৮ মার্চ ২০২৬',
      'purchaseTotal': 3000.0,
      'commissionRate': 1.5,
      'commission': 45.0,
    },
    {
      'name': 'কামরুল হাসান',
      'phone': '01614-334455',
      'gen': 2,
      'joined': '২০ মার্চ ২০২৬',
      'purchaseTotal': 5400.0,
      'commissionRate': 1.5,
      'commission': 81.0,
    },
    {
      'name': 'সজীব হাসান',
      'phone': '01515-667788',
      'gen': 3,
      'joined': '২২ মার্চ ২০২৬',
      'purchaseTotal': 2500.0,
      'commissionRate': 1.0,
      'commission': 25.0,
    },
    {
      'name': 'মাহমুদুল করিম',
      'phone': '01716-990011',
      'gen': 3,
      'joined': '২৫ মার্চ ২০২৬',
      'purchaseTotal': 4000.0,
      'commissionRate': 1.0,
      'commission': 40.0,
    },
  ];

  String _genLabel(int g) => switch (g) {
        1 => '১ম জেনারেশন',
        2 => '২য় জেনারেশন',
        _ => '৩য় জেনারেশন',
      };

  Color _genColor(int g) => switch (g) {
        1 => PartnerTheme.primaryBlue,
        2 => const Color(0xFF0D9488),
        _ => const Color(0xFFEA580C),
      };

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = Theme.of(context).cardTheme.color ?? Colors.white;
    final borderCol = isDark ? const Color(0xFF23304A) : const Color(0xFFE6EBF4);
    final mutedCol = isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B);

    final gen1Count = _members.where((m) => m['gen'] == 1).length;
    final gen2Count = _members.where((m) => m['gen'] == 2).length;
    final gen3Count = _members.where((m) => m['gen'] == 3).length;

    final q = _query.trim().toLowerCase();
    final filtered = _members.where((m) {
      if (_selectedGen != 0 && m['gen'] != _selectedGen) return false;
      if (q.isNotEmpty) {
        final hit = m['name'].toString().toLowerCase().contains(q) ||
            m['phone'].toString().toLowerCase().contains(q);
        if (!hit) return false;
      }
      return true;
    }).toList();

    final summaryList = _selectedGen == 0 ? _members : filtered;
    final totalPurchase = summaryList.fold<double>(
      0,
      (s, m) => s + ((m['purchaseTotal'] as num?)?.toDouble() ?? 0),
    );
    final totalCommission = summaryList.fold<double>(
      0,
      (s, m) => s + ((m['commission'] as num?)?.toDouble() ?? 0),
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'টিম ম্যানেজমেন্ট (৩ জেনারেশন)',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
        actions: [
          IconButton(
            tooltip: 'PDF ডাউনলোড',
            icon: const Icon(Icons.picture_as_pdf_outlined, size: 20),
            onPressed: () => _export(filtered, isExcel: false),
          ),
          IconButton(
            tooltip: 'Excel ডাউনলোড',
            icon: const Icon(Icons.table_chart_outlined, size: 20),
            onPressed: () => _export(filtered, isExcel: true),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Column(
              children: [
                // Top Network Summary Card
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(15),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF4F46E5), Color(0xFF7C3AED)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _selectedGen == 0
                                      ? 'মোট টিম সদস্য'
                                      : '${_genLabel(_selectedGen)} সদস্য',
                                  style: const TextStyle(
                                    fontSize: 11.5,
                                    color: Colors.white70,
                                  ),
                                ),
                                Text(
                                  '${PartnerFinanceService.toBn(summaryList.length)} জন',
                                  style: const TextStyle(
                                    fontSize: 21,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                const Text(
                                  'মোট অর্জিত কমিশন',
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    color: Colors.white70,
                                  ),
                                ),
                                Text(
                                  PartnerFinanceService.formatTaka(
                                    totalCommission,
                                  ),
                                  style: const TextStyle(
                                    fontSize: 21,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          'টিমের মোট পণ্য ক্রয়: ${PartnerFinanceService.formatTaka(totalPurchase)} • ১ম: ${PartnerFinanceService.toBn(gen1Count)} | ২য়: ${PartnerFinanceService.toBn(gen2Count)} | ৩য়: ${PartnerFinanceService.toBn(gen3Count)}',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                // Date Period Tabs ABOVE Search Bar: দিন | মাস | বছর | কাস্টম
                Row(
                  children: [
                    for (final (key, label) in const [
                      ('today', 'দিন'),
                      ('month', 'মাস'),
                      ('year', 'বছর'),
                      ('custom', 'কাস্টম'),
                    ]) ...[
                      Expanded(
                        child: InkWell(
                          onTap: () {
                            if (key == 'custom') {
                              _pickTeamCustomRange();
                            } else {
                              setState(() {
                                _datePreset = key;
                                _customRange = null;
                              });
                            }
                          },
                          borderRadius: BorderRadius.circular(10),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              vertical: 8,
                              horizontal: 3,
                            ),
                            decoration: BoxDecoration(
                              color: _datePreset == key
                                  ? PartnerTheme.primaryBlue
                                  : cardBg,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: _datePreset == key
                                    ? PartnerTheme.primaryBlue
                                    : borderCol,
                              ),
                            ),
                            alignment: Alignment.center,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (key == 'custom') ...[
                                  Icon(
                                    Icons.calendar_month_rounded,
                                    size: 12,
                                    color: _datePreset == key
                                        ? Colors.white
                                        : PartnerTheme.brandOrange,
                                  ),
                                  const SizedBox(width: 2),
                                ],
                                Flexible(
                                  child: Text(
                                    label,
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      color: _datePreset == key
                                          ? Colors.white
                                          : null,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      if (key != 'custom') const SizedBox(width: 6),
                    ],
                  ],
                ),
                const SizedBox(height: 8),
                // Search Bar + Voice Icon + Generation Category Filter Button
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _searchCtrl,
                        onChanged: (v) => setState(() => _query = v),
                        decoration: InputDecoration(
                          hintText: 'সদস্যের নাম বা ফোন খুঁজুন...',
                          hintStyle: TextStyle(fontSize: 13, color: mutedCol),
                          prefixIcon: const Icon(Icons.search_rounded, size: 20),
                          suffixIcon: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (_query.isNotEmpty)
                                IconButton(
                                  icon: const Icon(Icons.close_rounded, size: 17),
                                  onPressed: () {
                                    _searchCtrl.clear();
                                    setState(() => _query = '');
                                  },
                                ),
                              IconButton(
                                tooltip: 'ভয়েস সার্চ',
                                icon: Icon(
                                  _isListening
                                      ? Icons.mic_rounded
                                      : Icons.mic_none_rounded,
                                  size: 20,
                                  color: _isListening
                                      ? PartnerTheme.dangerRose
                                      : PartnerTheme.primaryBlue,
                                ),
                                onPressed: _toggleVoiceSearch,
                              ),
                            ],
                          ),
                          isDense: true,
                          filled: true,
                          fillColor: cardBg,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: BorderSide(color: borderCol),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: BorderSide(color: borderCol),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    InkWell(
                      onTap: _openGenFilterSheet,
                      borderRadius: BorderRadius.circular(14),
                      child: Container(
                        height: 46,
                        padding: const EdgeInsets.symmetric(horizontal: 11),
                        decoration: BoxDecoration(
                          color: _selectedGen != 0
                              ? PartnerTheme.primaryBlue
                              : cardBg,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: _selectedGen != 0
                                ? PartnerTheme.primaryBlue
                                : borderCol,
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.filter_list_rounded,
                              size: 18,
                              color: _selectedGen != 0
                                  ? Colors.white
                                  : PartnerTheme.primaryBlue,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              _selectedGen == 0
                                  ? 'জেনারেশন'
                                  : _genLabel(_selectedGen),
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                                color: _selectedGen != 0
                                    ? Colors.white
                                    : PartnerTheme.primaryBlue,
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
          ),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
              itemCount: filtered.length,
              separatorBuilder: (_, _) => const SizedBox(height: 9),
              itemBuilder: (_, i) {
                final m = filtered[i];
                final gen = (m['gen'] as num).toInt();
                final col = _genColor(gen);
                final purchaseAmt = (m['purchaseTotal'] as num).toDouble();
                final commAmt = (m['commission'] as num).toDouble();
                return Container(
                  padding: const EdgeInsets.all(13),
                  decoration: BoxDecoration(
                    color: cardBg,
                    borderRadius: BorderRadius.circular(15),
                    border: Border.all(color: borderCol),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          CircleAvatar(
                            radius: 19,
                            backgroundColor: col.withValues(alpha: 0.14),
                            child: Text(
                              m['name'].toString().substring(0, 1),
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                color: col,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  m['name'].toString(),
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                Text(
                                  '${m['phone']} • যোগদান: ${m['joined']}',
                                  style: TextStyle(fontSize: 11, color: mutedCol),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: col.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              _genLabel(gen),
                              style: TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w600,
                                color: col,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: isDark
                              ? const Color(0xFF151E32)
                              : const Color(0xFFF8FAFC),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'পণ্য ক্রয় করেছে',
                                    style: TextStyle(
                                      fontSize: 10.5,
                                      color: mutedCol,
                                    ),
                                  ),
                                  Text(
                                    PartnerFinanceService.formatTaka(
                                      purchaseAmt,
                                    ),
                                    style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    'প্রাপ্ত কমিশন',
                                    style: TextStyle(
                                      fontSize: 10.5,
                                      color: mutedCol,
                                    ),
                                  ),
                                  Text(
                                    '+${PartnerFinanceService.formatTaka(commAmt)}',
                                    style: const TextStyle(
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w700,
                                      color: PartnerTheme.primaryEmerald,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}


// ─────────────────────────────────────────────────────────────────────────────
// 7. PERSONAL INCOME & EXPENSE REPORT SCREEN (শুধু মোট আয় ও মোট ব্যয়)
// ─────────────────────────────────────────────────────────────────────────────
class PersonalIncomeExpenseReportScreen extends StatefulWidget {
  final String initialType; // 'all', 'income', 'expense'

  const PersonalIncomeExpenseReportScreen({
    super.key,
    this.initialType = 'all',
  });

  @override
  State<PersonalIncomeExpenseReportScreen> createState() =>
      _PersonalIncomeExpenseReportScreenState();
}

class _PersonalIncomeExpenseReportScreenState
    extends State<PersonalIncomeExpenseReportScreen> {
  final TextEditingController _searchCtrl = TextEditingController();
  final stt.SpeechToText _speech = stt.SpeechToText();
  bool _isListening = false;
  String _searchQuery = '';
  String _typeFilter = 'all'; // all, income, expense
  String _datePreset = 'month'; // today, month, year, all, custom
  DateTimeRange? _customRange;

  @override
  void initState() {
    super.initState();
    _typeFilter = widget.initialType;
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    if (_isListening) _speech.stop();
    super.dispose();
  }

  Future<void> _toggleVoiceSearch() async {
    if (_isListening) {
      await _speech.stop();
      if (mounted) setState(() => _isListening = false);
      return;
    }
    try {
      final ok = await _speech.initialize(
        onStatus: (status) {
          if ((status == 'done' || status == 'notListening') && mounted) {
            setState(() => _isListening = false);
          }
        },
        onError: (_) {
          if (mounted) setState(() => _isListening = false);
        },
      );
      if (!ok) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('ভয়েস সার্চ চালু করা যায়নি — মাইক্রোফোন অনুমতি যাচাই করুন'),
          ),
        );
        return;
      }
      setState(() => _isListening = true);
      await _speech.listen(
        listenOptions: stt.SpeechListenOptions(
          listenMode: stt.ListenMode.search,
          localeId: 'bn_BD',
        ),
        onResult: (res) {
          if (!mounted) return;
          setState(() {
            _searchQuery = res.recognizedWords;
            _searchCtrl.text = res.recognizedWords;
            _searchCtrl.selection = TextSelection.fromPosition(
              TextPosition(offset: _searchCtrl.text.length),
            );
          });
        },
      );
    } catch (_) {
      if (mounted) setState(() => _isListening = false);
    }
  }

  void _openDateFilterSheet() {
    showModalBottomSheet<void>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(18, 16, 18, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'তারিখ ফিল্টার নির্বাচন করুন',
              style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 12),
            for (final opt in const [
              ('today', 'আজকের হিসাব', Icons.today_rounded),
              ('month', 'এই মাসের হিসাব', Icons.calendar_month_rounded),
              ('year', 'এই বছরের হিসাব', Icons.calendar_today_rounded),
              ('all', 'সব সময়', Icons.all_inclusive_rounded),
            ])
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(
                  opt.$3,
                  color: _datePreset == opt.$1
                      ? PartnerTheme.primaryBlue
                      : Colors.grey,
                ),
                title: Text(
                  opt.$2,
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: _datePreset == opt.$1
                        ? FontWeight.w600
                        : FontWeight.w600,
                    color: _datePreset == opt.$1
                        ? PartnerTheme.primaryBlue
                        : null,
                  ),
                ),
                trailing: _datePreset == opt.$1
                    ? const Icon(
                        Icons.check_circle_rounded,
                        color: PartnerTheme.primaryBlue,
                      )
                    : null,
                onTap: () {
                  setState(() {
                    _datePreset = opt.$1;
                    _customRange = null;
                  });
                  Navigator.pop(ctx);
                },
              ),
            const Divider(),
            ElevatedButton.icon(
              onPressed: () async {
                Navigator.pop(ctx);
                final now = DateTime.now();
                final picked = await showDateRangePicker(
                  context: context,
                  firstDate: DateTime(now.year - 3),
                  lastDate: DateTime(now.year, now.month, now.day, 23, 59, 59),
                  initialDateRange: _customRange ??
                      DateTimeRange(
                        start: DateTime(now.year, now.month, 1),
                        end: now,
                      ),
                  helpText: 'তারিখ নির্বাচন করুন',
                  saveText: 'প্রয়োগ করুন',
                );
                if (picked != null && mounted) {
                  setState(() {
                    _customRange = picked;
                    _datePreset = 'custom';
                  });
                }
              },
              icon: const Icon(Icons.date_range_rounded, size: 18),
              label: const Text(
                'কাস্টম তারিখ নির্বাচন করুন',
                style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      ),
    );
  }

  bool _matchesDate(DateTime d) {
    final now = DateTime.now();
    switch (_datePreset) {
      case 'today':
        return d.year == now.year && d.month == now.month && d.day == now.day;
      case 'month':
        return d.year == now.year && d.month == now.month;
      case 'year':
        return d.year == now.year;
      case 'custom':
        if (_customRange == null) return true;
        final s = DateTime(
          _customRange!.start.year,
          _customRange!.start.month,
          _customRange!.start.day,
        );
        final e = DateTime(
          _customRange!.end.year,
          _customRange!.end.month,
          _customRange!.end.day,
          23,
          59,
          59,
        );
        return !d.isBefore(s) && !d.isAfter(e);
      default:
        return true;
    }
  }

  String get _dateLabel {
    switch (_datePreset) {
      case 'today':
        return 'আজ';
      case 'month':
        return 'এই মাস';
      case 'year':
        return 'এই বছর';
      case 'custom':
        if (_customRange == null) return 'কাস্টম';
        final s = _customRange!.start;
        final e = _customRange!.end;
        return '${PartnerFinanceService.toBn(s.day)}/${PartnerFinanceService.toBn(s.month)} - ${PartnerFinanceService.toBn(e.day)}/${PartnerFinanceService.toBn(e.month)}';
      default:
        return 'সব সময়';
    }
  }

  Future<void> _export(
    List<LedgerTransaction> list,
    double totalIncome,
    double totalExpense, {
    required bool isExcel,
  }) async {
    final rows = list.map((t) {
      final isInc = t.type == TransactionType.cashIn;
      return [
        '${PartnerFinanceService.toBn(t.timestamp.day)}/${PartnerFinanceService.toBn(t.timestamp.month)}/${PartnerFinanceService.toBn(t.timestamp.year)}',
        t.customerName,
        t.note,
        isInc ? 'আয়' : 'ব্যয়',
        PartnerFinanceService.formatTaka(t.amount),
      ];
    }).toList();
    final sub =
        'সময়কাল: $_dateLabel • মোট আয়: ${PartnerFinanceService.formatTaka(totalIncome)} • মোট ব্যয়: ${PartnerFinanceService.formatTaka(totalExpense)}';
    try {
      if (isExcel) {
        await ReportExport.shareExcel(
          title: 'ব্যক্তিগত আয়-ব্যয় রিপোর্ট',
          subtitle: sub,
          headers: const ['তারিখ', 'খাত / নাম', 'বিবরণ', 'ধরন', 'টাকা'],
          rows: rows,
        );
      } else {
        await ReportExport.sharePdf(
          title: 'ব্যক্তিগত আয়-ব্যয় রিপোর্ট',
          subtitle: sub,
          headers: const ['তারিখ', 'খাত / নাম', 'বিবরণ', 'ধরন', 'টাকা'],
          rows: rows,
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('রিপোর্ট তৈরি করা যায়নি: $e'),
          backgroundColor: PartnerTheme.dangerRose,
        ),
      );
    }
  }

  Future<void> _openAddEntryDialog({required bool defaultIncome}) async {
    bool isIncome = defaultIncome;
    final titleCtrl = TextEditingController();
    final amtCtrl = TextEditingController();
    final noteCtrl = TextEditingController();
    String selectedAccount = 'cash';

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDlg) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text(
            isIncome ? 'নতুন আয় যুক্ত করুন' : 'নতুন ব্যয় যুক্ত করুন',
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: ChoiceChip(
                        label: const Text('আয় (পেলাম)'),
                        selected: isIncome,
                        selectedColor: PartnerTheme.primaryEmerald,
                        labelStyle: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: isIncome ? Colors.white : null,
                        ),
                        onSelected: (_) => setDlg(() => isIncome = true),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: ChoiceChip(
                        label: const Text('ব্যয় (খরচ)'),
                        selected: !isIncome,
                        selectedColor: PartnerTheme.dangerRose,
                        labelStyle: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: !isIncome ? Colors.white : null,
                        ),
                        onSelected: (_) => setDlg(() => isIncome = false),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: titleCtrl,
                  autofocus: true,
                  decoration: InputDecoration(
                    labelText: isIncome
                        ? 'আয়ের উৎস (যেমন: বেতন, বোনাস, উপহার)'
                        : 'খরচের খাত (যেমন: বাজার, ভাড়া, যাতায়াত)',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    isDense: true,
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: amtCtrl,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: InputDecoration(
                    labelText: 'টাকার পরিমাণ (৳)',
                    prefixText: '৳ ',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    isDense: true,
                  ),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  initialValue: selectedAccount,
                  decoration: InputDecoration(
                    labelText: 'অ্যাকাউন্ট',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    isDense: true,
                  ),
                  items: const [
                    DropdownMenuItem(value: 'cash', child: Text('ক্যাশ')),
                    DropdownMenuItem(value: 'bank', child: Text('ব্যাংক')),
                    DropdownMenuItem(value: 'mfs', child: Text('বিকাশ / নগদ (MFS)')),
                  ],
                  onChanged: (v) {
                    if (v != null) setDlg(() => selectedAccount = v);
                  },
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: noteCtrl,
                  decoration: InputDecoration(
                    labelText: 'বিবরণ (ঐচ্ছিক)',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    isDense: true,
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('বাতিল'),
            ),
            ElevatedButton(
              onPressed: () {
                final amt = double.tryParse(amtCtrl.text.trim()) ?? 0;
                if (amt <= 0) return;
                Navigator.pop(ctx, true);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: isIncome
                    ? PartnerTheme.primaryEmerald
                    : PartnerTheme.dangerRose,
                foregroundColor: Colors.white,
              ),
              child: const Text('সংরক্ষণ করুন'),
            ),
          ],
        ),
      ),
    );

    if (ok == true) {
      final amt = double.tryParse(amtCtrl.text.trim()) ?? 0;
      final title = titleCtrl.text.trim().isEmpty
          ? (isIncome ? 'ব্যক্তিগত আয়' : 'ব্যক্তিগত খরচ')
          : titleCtrl.text.trim();
      final note = noteCtrl.text.trim().isEmpty ? title : noteCtrl.text.trim();
      await PartnerFinanceService.addAccountEntry(
        accountType: selectedAccount,
        title: title,
        amount: amt,
        isDeposit: isIncome,
        note: note,
        category: title,
      );
      if (mounted) {
        setState(() {});
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '${isIncome ? 'আয়' : 'ব্যয়'} ${PartnerFinanceService.formatTaka(amt)} যুক্ত হয়েছে!',
            ),
            backgroundColor: isIncome
                ? PartnerTheme.primaryEmerald
                : PartnerTheme.primaryBlue,
          ),
        );
      }
    }
    titleCtrl.dispose();
    amtCtrl.dispose();
    noteCtrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = Theme.of(context).cardTheme.color ?? Colors.white;
    final borderCol = isDark ? const Color(0xFF23304A) : const Color(0xFFE6EBF4);
    final mutedCol = isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B);

    final q = _searchQuery.trim().toLowerCase();
    final dateMatched = PartnerFinanceService.transactions.where((t) {
      if (!_matchesDate(t.timestamp)) return false;
      if (q.isNotEmpty) {
        final hit = t.customerName.toLowerCase().contains(q) ||
            t.note.toLowerCase().contains(q);
        if (!hit) return false;
      }
      return true;
    }).toList();

    double totalIncome = 0;
    double totalExpense = 0;
    for (final t in dateMatched) {
      if (t.type == TransactionType.cashIn) {
        totalIncome += t.amount;
      } else {
        totalExpense += t.amount;
      }
    }

    final filtered = dateMatched.where((t) {
      if (_typeFilter == 'income') return t.type == TransactionType.cashIn;
      if (_typeFilter == 'expense') return t.type != TransactionType.cashIn;
      return true;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(
          _typeFilter == 'income'
              ? 'মোট আয় বিবরণী'
              : (_typeFilter == 'expense' ? 'মোট ব্যয় বিবরণী' : 'আয়-ব্যয় রিপোর্ট'),
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
        actions: [
          IconButton(
            tooltip: _typeFilter == 'expense' ? 'ব্যয় যুক্ত করুন' : 'আয় যুক্ত করুন',
            icon: Icon(
              Icons.add_circle_outline_rounded,
              size: 22,
              color: _typeFilter == 'expense'
                  ? PartnerTheme.dangerRose
                  : PartnerTheme.primaryEmerald,
            ),
            onPressed: () =>
                _openAddEntryDialog(defaultIncome: _typeFilter != 'expense'),
          ),
          IconButton(
            tooltip: 'PDF ডাউনলোড',
            icon: const Icon(Icons.picture_as_pdf_outlined, size: 20),
            onPressed: () =>
                _export(filtered, totalIncome, totalExpense, isExcel: false),
          ),
          IconButton(
            tooltip: 'Excel ডাউনলোড',
            icon: const Icon(Icons.table_chart_outlined, size: 20),
            onPressed: () =>
                _export(filtered, totalIncome, totalExpense, isExcel: true),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () =>
            _openAddEntryDialog(defaultIncome: _typeFilter != 'expense'),
        backgroundColor: _typeFilter == 'expense'
            ? PartnerTheme.dangerRose
            : PartnerTheme.primaryEmerald,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_rounded),
        label: Text(
          _typeFilter == 'expense' ? 'ব্যয় যুক্ত করুন' : 'আয় যুক্ত করুন',
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 10, 14, 8),
            child: Column(
              children: [
                // Top Search Bar + Voice Search Icon + Date Filter Button on the side
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _searchCtrl,
                        onChanged: (v) => setState(() => _searchQuery = v),
                        decoration: InputDecoration(
                          hintText: 'আয় বা ব্যয় খুঁজুন...',
                          hintStyle: TextStyle(fontSize: 13, color: mutedCol),
                          prefixIcon: const Icon(Icons.search_rounded, size: 20),
                          suffixIcon: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (_searchQuery.isNotEmpty)
                                IconButton(
                                  icon: const Icon(Icons.close_rounded, size: 17),
                                  onPressed: () {
                                    _searchCtrl.clear();
                                    setState(() => _searchQuery = '');
                                  },
                                ),
                              IconButton(
                                tooltip: 'ভয়েস সার্চ',
                                icon: Icon(
                                  _isListening
                                      ? Icons.mic_rounded
                                      : Icons.mic_none_rounded,
                                  size: 20,
                                  color: _isListening
                                      ? PartnerTheme.dangerRose
                                      : PartnerTheme.primaryBlue,
                                ),
                                onPressed: _toggleVoiceSearch,
                              ),
                            ],
                          ),
                          isDense: true,
                          filled: true,
                          fillColor: cardBg,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: BorderSide(color: borderCol),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: BorderSide(color: borderCol),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    InkWell(
                      onTap: _openDateFilterSheet,
                      borderRadius: BorderRadius.circular(14),
                      child: Container(
                        height: 46,
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        decoration: BoxDecoration(
                          color: PartnerTheme.primaryBlue,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.filter_list_rounded,
                              color: Colors.white,
                              size: 18,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              _dateLabel,
                              style: const TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // ONLY 2 Focused Summary Cards: মোট আয় (পেলাম) & মোট ব্যয় (খরচ)
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: isDark
                              ? PartnerTheme.primaryEmerald.withValues(alpha: 0.14)
                              : const Color(0xFFECFDF5),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: PartnerTheme.primaryEmerald
                                .withValues(alpha: 0.35),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Row(
                              children: [
                                Icon(
                                  Icons.south_west_rounded,
                                  size: 15,
                                  color: PartnerTheme.primaryEmerald,
                                ),
                                SizedBox(width: 5),
                                Text(
                                  'মোট আয় (পেলাম)',
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w600,
                                    color: PartnerTheme.primaryEmerald,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text(
                              PartnerFinanceService.formatTaka(totalIncome),
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                                color: PartnerTheme.primaryEmerald,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: isDark
                              ? PartnerTheme.dangerRose.withValues(alpha: 0.14)
                              : const Color(0xFFFFF1F2),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color:
                                PartnerTheme.dangerRose.withValues(alpha: 0.35),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Row(
                              children: [
                                Icon(
                                  Icons.north_east_rounded,
                                  size: 15,
                                  color: PartnerTheme.dangerRose,
                                ),
                                SizedBox(width: 5),
                                Text(
                                  'মোট ব্যয় (খরচ)',
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w600,
                                    color: PartnerTheme.dangerRose,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text(
                              PartnerFinanceService.formatTaka(totalExpense),
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                                color: PartnerTheme.dangerRose,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                // Type Filter Row: সব | আয় | ব্যয়
                Row(
                  children: [
                    for (final tab in const [
                      ('all', 'সব'),
                      ('income', 'আয়'),
                      ('expense', 'ব্যয়'),
                    ])
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 3),
                          child: InkWell(
                            onTap: () => setState(() => _typeFilter = tab.$1),
                            borderRadius: BorderRadius.circular(10),
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 8),
                              decoration: BoxDecoration(
                                color: _typeFilter == tab.$1
                                    ? PartnerTheme.primaryBlue
                                    : cardBg,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: _typeFilter == tab.$1
                                      ? PartnerTheme.primaryBlue
                                      : borderCol,
                                ),
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                tab.$2,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: _typeFilter == tab.$1
                                      ? Colors.white
                                      : mutedCol,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: filtered.isEmpty
                ? Center(
                    child: Text(
                      'এই সময়কালে কোনো আয়-ব্যয় পাওয়া যায়নি',
                      style: TextStyle(fontSize: 13, color: mutedCol),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(14, 4, 14, 24),
                    itemCount: filtered.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 8),
                    itemBuilder: (_, i) {
                      final t = filtered[i];
                      final isInc = t.type == TransactionType.cashIn;
                      final col = isInc
                          ? PartnerTheme.primaryEmerald
                          : PartnerTheme.dangerRose;
                      return Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: cardBg,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: borderCol),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 38,
                              height: 38,
                              decoration: BoxDecoration(
                                color: col.withValues(alpha: 0.12),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                isInc
                                    ? Icons.south_west_rounded
                                    : Icons.north_east_rounded,
                                size: 18,
                                color: col,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    t.customerName,
                                    style: const TextStyle(
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w600,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  Text(
                                    '${t.note} • ${PartnerFinanceService.toBn(t.timestamp.day)}/${PartnerFinanceService.toBn(t.timestamp.month)}/${PartnerFinanceService.toBn(t.timestamp.year)}',
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: mutedCol,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                            Text(
                              '${isInc ? '+' : '-'}${PartnerFinanceService.formatTaka(t.amount)}',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: col,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}



// ─────────────────────────────────────────────────────────────────────────────
// 8. PERSONAL SAVINGS STORE & REPORT SCREEN (শুধু সঞ্চয়ের জমার হিসাব, সার্চ ও ডাউনলোড)
// ─────────────────────────────────────────────────────────────────────────────
class PersonalSavingsStore {
  static const String _key = 'personal_savings_entries_v1';

  static Future<List<Map<String, dynamic>>> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_key);
      if (raw != null && raw.isNotEmpty) {
        final decoded = jsonDecode(raw);
        if (decoded is List) {
          return decoded
              .whereType<Map>()
              .map((e) => Map<String, dynamic>.from(e))
              .toList();
        }
      }
    } catch (_) {}
    return [];
  }

  static Future<void> save(List<Map<String, dynamic>> list) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_key, jsonEncode(list));
    } catch (_) {}
  }

  static Future<double> totalDeposited() async {
    final list = await load();
    double sum = 0;
    for (final e in list) {
      sum += (e['amount'] as num?)?.toDouble() ?? 0;
    }
    return sum;
  }

  static Future<void> addDeposit({
    required String title,
    required double amount,
    required String note,
  }) async {
    final list = await load();
    final now = DateTime.now();
    list.insert(0, {
      'id': 'SAV-${now.millisecondsSinceEpoch.toString().substring(7)}',
      'title': title,
      'amount': amount,
      'note': note,
      'date':
          '${PartnerFinanceService.toBn(now.day)}/${PartnerFinanceService.toBn(now.month)}/${PartnerFinanceService.toBn(now.year)}',
    });
    await save(list);
  }
}

class PersonalSavingsScreen extends StatefulWidget {
  const PersonalSavingsScreen({super.key});

  @override
  State<PersonalSavingsScreen> createState() => _PersonalSavingsScreenState();
}

class _PersonalSavingsScreenState extends State<PersonalSavingsScreen> {
  final TextEditingController _searchCtrl = TextEditingController();
  final stt.SpeechToText _speech = stt.SpeechToText();
  bool _isListening = false;
  String _searchQuery = '';
  List<Map<String, dynamic>> _entries = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    if (_isListening) _speech.stop();
    super.dispose();
  }

  Future<void> _load() async {
    final list = await PersonalSavingsStore.load();
    if (mounted) setState(() => _entries = list);
  }

  Future<void> _toggleVoice() async {
    if (_isListening) {
      await _speech.stop();
      if (mounted) setState(() => _isListening = false);
      return;
    }
    try {
      final ok = await _speech.initialize(
        onStatus: (s) {
          if ((s == 'done' || s == 'notListening') && mounted) {
            setState(() => _isListening = false);
          }
        },
        onError: (_) {
          if (mounted) setState(() => _isListening = false);
        },
      );
      if (!ok) return;
      setState(() => _isListening = true);
      await _speech.listen(
        listenOptions: stt.SpeechListenOptions(
          listenMode: stt.ListenMode.search,
          localeId: 'bn_BD',
        ),
        onResult: (res) {
          if (!mounted) return;
          setState(() {
            _searchQuery = res.recognizedWords;
            _searchCtrl.text = res.recognizedWords;
            _searchCtrl.selection = TextSelection.fromPosition(
              TextPosition(offset: _searchCtrl.text.length),
            );
          });
        },
      );
    } catch (_) {
      if (mounted) setState(() => _isListening = false);
    }
  }

  Future<void> _openAddDepositDialog() async {
    final titleCtrl = TextEditingController();
    final amtCtrl = TextEditingController();
    final noteCtrl = TextEditingController();

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          'সঞ্চয় জমা দিন',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: titleCtrl,
              autofocus: true,
              decoration: InputDecoration(
                labelText: 'সঞ্চয়ের খাত (যেমন: মাসিক সঞ্চয়, ব্যাংক DPS)',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                isDense: true,
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: amtCtrl,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                labelText: 'জমার পরিমাণ (৳)',
                prefixText: '৳ ',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                isDense: true,
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: noteCtrl,
              decoration: InputDecoration(
                labelText: 'নোট (ঐচ্ছিক)',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                isDense: true,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('বাতিল'),
          ),
          ElevatedButton(
            onPressed: () {
              final amt = double.tryParse(amtCtrl.text.trim()) ?? 0;
              if (amt <= 0) return;
              Navigator.pop(ctx, true);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF0D9488),
              foregroundColor: Colors.white,
            ),
            child: const Text('জমা দিন'),
          ),
        ],
      ),
    );

    if (ok == true) {
      final amt = double.tryParse(amtCtrl.text.trim()) ?? 0;
      final title = titleCtrl.text.trim().isEmpty
          ? 'মাসিক সঞ্চয়'
          : titleCtrl.text.trim();
      await PersonalSavingsStore.addDeposit(
        title: title,
        amount: amt,
        note: noteCtrl.text.trim(),
      );
      await PersonalBudgetStore.refreshSavingsCache();
      await _load();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'সঞ্চয়ে ${PartnerFinanceService.formatTaka(amt)} জমা হয়েছে!',
            ),
            backgroundColor: PartnerTheme.primaryEmerald,
          ),
        );
      }
    }
    titleCtrl.dispose();
    amtCtrl.dispose();
    noteCtrl.dispose();
  }

  Future<void> _export(
    List<Map<String, dynamic>> list,
    double total, {
    required bool isExcel,
  }) async {
    final rows = list.map((e) {
      final amt = (e['amount'] as num?)?.toDouble() ?? 0;
      return [
        e['date']?.toString() ?? '',
        e['title']?.toString() ?? '',
        e['note']?.toString() ?? '',
        PartnerFinanceService.formatTaka(amt),
      ];
    }).toList();
    final sub = 'মোট সঞ্চয় জমা: ${PartnerFinanceService.formatTaka(total)}';
    try {
      if (isExcel) {
        await ReportExport.shareExcel(
          title: 'ব্যক্তিগত সঞ্চয় রিপোর্ট',
          subtitle: sub,
          headers: const ['তারিখ', 'খাত', 'নোট', 'জমার পরিমাণ'],
          rows: rows,
        );
      } else {
        await ReportExport.sharePdf(
          title: 'ব্যক্তিগত সঞ্চয় রিপোর্ট',
          subtitle: sub,
          headers: const ['তারিখ', 'খাত', 'নোট', 'জমার পরিমাণ'],
          rows: rows,
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('রিপোর্ট তৈরি করা যায়নি: $e'),
          backgroundColor: PartnerTheme.dangerRose,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = Theme.of(context).cardTheme.color ?? Colors.white;
    final borderCol = isDark ? const Color(0xFF23304A) : const Color(0xFFE6EBF4);
    final mutedCol = isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B);

    final total = _entries.fold<double>(
      0,
      (s, e) => s + ((e['amount'] as num?)?.toDouble() ?? 0),
    );
    final qLow = _searchQuery.trim().toLowerCase();
    final filtered = qLow.isEmpty
        ? _entries
        : _entries.where((e) {
            final hay =
                '${e['title'] ?? ''} ${e['note'] ?? ''} ${e['date'] ?? ''}'
                    .toLowerCase();
            return hay.contains(qLow);
          }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'সঞ্চয় ও সঞ্চয় রিপোর্ট',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
        actions: [
          IconButton(
            tooltip: 'PDF ডাউনলোড',
            icon: const Icon(Icons.picture_as_pdf_outlined, size: 20),
            onPressed: () => _export(filtered, total, isExcel: false),
          ),
          IconButton(
            tooltip: 'Excel ডাউনলোড',
            icon: const Icon(Icons.table_chart_outlined, size: 20),
            onPressed: () => _export(filtered, total, isExcel: true),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openAddDepositDialog,
        backgroundColor: const Color(0xFF0D9488),
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_rounded),
        label: const Text(
          'সঞ্চয় জমা দিন',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 10, 14, 8),
            child: Column(
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF0F766E), Color(0xFF0D9488)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'মোট সঞ্চয় জমা',
                        style: TextStyle(fontSize: 12, color: Colors.white70),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        PartnerFinanceService.formatTaka(total),
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _searchCtrl,
                  onChanged: (v) => setState(() => _searchQuery = v),
                  decoration: InputDecoration(
                    hintText: 'সঞ্চয় খাত বা তারিখ খুঁজুন...',
                    hintStyle: TextStyle(fontSize: 13, color: mutedCol),
                    prefixIcon: const Icon(Icons.search_rounded, size: 20),
                    suffixIcon: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (_searchQuery.isNotEmpty)
                          IconButton(
                            icon: const Icon(Icons.close_rounded, size: 17),
                            onPressed: () {
                              _searchCtrl.clear();
                              setState(() => _searchQuery = '');
                            },
                          ),
                        IconButton(
                          tooltip: 'ভয়েস সার্চ',
                          icon: Icon(
                            _isListening
                                ? Icons.mic_rounded
                                : Icons.mic_none_rounded,
                            size: 20,
                            color: _isListening
                                ? PartnerTheme.dangerRose
                                : PartnerTheme.primaryBlue,
                          ),
                          onPressed: _toggleVoice,
                        ),
                      ],
                    ),
                    isDense: true,
                    filled: true,
                    fillColor: cardBg,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide(color: borderCol),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide(color: borderCol),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: filtered.isEmpty
                ? Center(
                    child: Text(
                      'এখনো কোনো সঞ্চয় জমা করা হয়নি',
                      style: TextStyle(fontSize: 13, color: mutedCol),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(14, 4, 14, 84),
                    itemCount: filtered.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 8),
                    itemBuilder: (_, i) {
                      final e = filtered[i];
                      final amt = (e['amount'] as num?)?.toDouble() ?? 0;
                      return Container(
                        padding: const EdgeInsets.all(13),
                        decoration: BoxDecoration(
                          color: cardBg,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: borderCol),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 38,
                              height: 38,
                              decoration: BoxDecoration(
                                color: const Color(0xFF0D9488)
                                    .withValues(alpha: 0.12),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.savings_outlined,
                                color: Color(0xFF0D9488),
                                size: 19,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    e['title']?.toString() ?? '',
                                    style: const TextStyle(
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  Text(
                                    '${e['date'] ?? ''}${(e['note'] ?? '').toString().isNotEmpty ? ' • ${e['note']}' : ''}',
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: mutedCol,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Text(
                              '+${PartnerFinanceService.formatTaka(amt)}',
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF0D9488),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

import 'dart:io';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:share_plus/share_plus.dart';
import 'models.dart';

class PdfService {
  static final PdfColor _navyDark = PdfColor.fromHex('#0F172A');
  static final PdfColor _navyMid = PdfColor.fromHex('#1E293B');
  static final PdfColor _amberAccent = PdfColor.fromHex('#F59E0B');
  static final PdfColor _amberDark = PdfColor.fromHex('#B45309');
  static final PdfColor _amberSoft = PdfColor.fromHex('#FFFBEB');
  static final PdfColor _surfaceSoft = PdfColor.fromHex('#F8FAFC');
  static final PdfColor _borderLight = PdfColor.fromHex('#CBD5E1');
  static final PdfColor _textMuted = PdfColor.fromHex('#475569');

  static Future<void> generateAndShareDietPdf({
    required String clientName,
    required String fitnessGoal,
    required String targetCalories,
    required String dailyWater,
    required String coachNotes,
    required FiveMealPlan plan,
    List<List<MealEntry>> extraMeals = const [],
    List<String>? mealTitles,
  }) async {
    final pdf = pw.Document();

    pw.MemoryImage? logoImage;
    try {
      final logoBytes = await rootBundle.load('assets/images/coach_rahul.png');
      logoImage = pw.MemoryImage(logoBytes.buffer.asUint8List());
    } catch (_) {}

    final allMealLists = [
      plan.meal1,
      plan.meal2,
      plan.meal3,
      plan.meal4,
      plan.meal5,
      ...extraMeals,
    ];

    final double actualNum = allMealLists.fold(
      0.0,
      (sum, meal) => sum + meal.fold(0.0, (mSum, e) => mSum + e.calories),
    );
    final double totalPro = allMealLists.fold(
      0.0,
      (sum, meal) => sum + meal.fold(0.0, (mSum, e) => mSum + e.protein),
    );
    final double totalCarbs = allMealLists.fold(
      0.0,
      (sum, meal) => sum + meal.fold(0.0, (mSum, e) => mSum + e.carbs),
    );
    final double totalFats = allMealLists.fold(
      0.0,
      (sum, meal) => sum + meal.fold(0.0, (mSum, e) => mSum + e.fats),
    );

    final double targetNum = double.tryParse(targetCalories) ?? 0;
    final double diffNum = targetNum - actualNum;
    final String diffText = diffNum >= 0
        ? "${diffNum.toStringAsFixed(0)} kcal left"
        : "${diffNum.abs().toStringAsFixed(0)} kcal over";

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(20),
        build: (pw.Context context) {
          return [
            // PREMIUM BRAND BANNER
            pw.Container(
              padding: const pw.EdgeInsets.all(14),
              decoration: pw.BoxDecoration(
                color: _navyDark,
                borderRadius: pw.BorderRadius.circular(10),
                border: pw.Border.all(color: _amberAccent, width: 1.2),
              ),
              child: pw.Row(
                crossAxisAlignment: pw.CrossAxisAlignment.center,
                children: [
                  if (logoImage != null)
                    pw.Container(
                      width: 56,
                      height: 56,
                      decoration: pw.BoxDecoration(
                        shape: pw.BoxShape.circle,
                        border: pw.Border.all(color: _amberAccent, width: 2.0),
                        image: pw.DecorationImage(
                          image: logoImage,
                          fit: pw.BoxFit.cover,
                        ),
                      ),
                    ),
                  if (logoImage != null) pw.SizedBox(width: 12),
                  pw.Expanded(
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text(
                          "fitwithRahul Coaching",
                          style: pw.TextStyle(
                            color: _amberAccent,
                            fontSize: 16.5,
                            fontWeight: pw.FontWeight.bold,
                          ),
                        ),
                        pw.SizedBox(height: 2),
                        pw.Text(
                          "Personalized Nutrition & Hypertrophy Program",
                          style: const pw.TextStyle(
                            color: PdfColors.white,
                            fontSize: 9.5,
                          ),
                        ),
                        pw.SizedBox(height: 2),
                        pw.Text(
                          "Coach Rahul  •  9039783093  •  IG: @fitwithRahul",
                          style: const pw.TextStyle(
                            color: PdfColors.grey300,
                            fontSize: 8.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                  pw.Container(
                    padding: const pw.EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 5,
                    ),
                    decoration: pw.BoxDecoration(
                      color: _amberAccent,
                      borderRadius: pw.BorderRadius.circular(6),
                    ),
                    child: pw.Text(
                      "DIET PLAN",
                      style: pw.TextStyle(
                        color: _navyDark,
                        fontSize: 8.5,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            pw.SizedBox(height: 12),

            // CLIENT PROFILE CARD (NAME + GOAL BELOW NAME)
            pw.Container(
              padding: const pw.EdgeInsets.all(13),
              decoration: pw.BoxDecoration(
                color: PdfColors.white,
                border: pw.Border.all(color: _borderLight, width: 1.0),
                borderRadius: pw.BorderRadius.circular(10),
              ),
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Column(
                        crossAxisAlignment: pw.CrossAxisAlignment.start,
                        children: [
                          pw.Text(
                            clientName.isNotEmpty
                                ? clientName.toUpperCase()
                                : "CLIENT",
                            style: pw.TextStyle(
                              fontWeight: pw.FontWeight.bold,
                              fontSize: 13.5,
                              color: _navyDark,
                            ),
                          ),
                          pw.SizedBox(height: 4),
                          pw.Text(
                            "Goal: $fitnessGoal",
                            style: pw.TextStyle(
                              fontSize: 10.5,
                              fontWeight: pw.FontWeight.bold,
                              color: _amberDark,
                            ),
                          ),
                        ],
                      ),
                      pw.Container(
                        padding: const pw.EdgeInsets.all(9),
                        decoration: pw.BoxDecoration(
                          color: _surfaceSoft,
                          borderRadius: pw.BorderRadius.circular(8),
                          border: pw.Border.all(color: _borderLight, width: 0.8),
                        ),
                        child: pw.Column(
                          crossAxisAlignment: pw.CrossAxisAlignment.end,
                          children: [
                            pw.Text(
                              "Target: $targetCalories kcal",
                              style: pw.TextStyle(
                                fontWeight: pw.FontWeight.bold,
                                fontSize: 10.5,
                                color: _navyDark,
                              ),
                            ),
                            pw.SizedBox(height: 2),
                            pw.Text(
                              "Plan: ${actualNum.toStringAsFixed(0)} kcal",
                              style: pw.TextStyle(
                                fontSize: 9.5,
                                fontWeight: pw.FontWeight.bold,
                                color: _amberDark,
                              ),
                            ),
                            pw.SizedBox(height: 2),
                            pw.Text(
                              diffText,
                              style: pw.TextStyle(
                                fontSize: 8.5,
                                color: diffNum >= 0
                                    ? PdfColors.green800
                                    : PdfColors.red800,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  pw.SizedBox(height: 10),
                  pw.Container(
                    padding: const pw.EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 8,
                    ),
                    decoration: pw.BoxDecoration(
                      color: _navyDark,
                      borderRadius: pw.BorderRadius.circular(8),
                    ),
                    child: pw.Row(
                      mainAxisAlignment: pw.MainAxisAlignment.spaceAround,
                      children: [
                        pw.Text(
                          "Calories: ${actualNum.toStringAsFixed(0)} kcal",
                          style: pw.TextStyle(
                            color: _amberAccent,
                            fontSize: 9.5,
                            fontWeight: pw.FontWeight.bold,
                          ),
                        ),
                        pw.Text(
                          "Protein: ${totalPro.toStringAsFixed(1)}g",
                          style: const pw.TextStyle(
                            color: PdfColors.white,
                            fontSize: 9.5,
                          ),
                        ),
                        pw.Text(
                          "Carbs: ${totalCarbs.toStringAsFixed(1)}g",
                          style: const pw.TextStyle(
                            color: PdfColors.white,
                            fontSize: 9.5,
                          ),
                        ),
                        pw.Text(
                          "Fats: ${totalFats.toStringAsFixed(1)}g",
                          style: const pw.TextStyle(
                            color: PdfColors.white,
                            fontSize: 9.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            pw.SizedBox(height: 12),

            // MEAL CARDS (CLEAN ROWS, NO BADGES)
            ...List.generate(allMealLists.length, (index) {
              final title = (mealTitles != null &&
                      index < mealTitles.length &&
                      mealTitles[index].trim().isNotEmpty)
                  ? mealTitles[index].trim().toUpperCase()
                  : 'MEAL ${index + 1}';
              return _buildMealPdfSection(title, allMealLists[index]);
            }),

            pw.SizedBox(height: 6),

            // COACH GUIDELINES & HYDRATION
            pw.Container(
              width: double.infinity,
              padding: const pw.EdgeInsets.all(12),
              decoration: pw.BoxDecoration(
                color: _amberSoft,
                border: pw.Border.all(color: _amberAccent, width: 1.0),
                borderRadius: pw.BorderRadius.circular(10),
              ),
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(
                    "COACH NOTES & HYDRATION",
                    style: pw.TextStyle(
                      fontWeight: pw.FontWeight.bold,
                      fontSize: 9.5,
                      color: _navyDark,
                    ),
                  ),
                  pw.SizedBox(height: 4),
                  pw.Text(
                    coachNotes.isNotEmpty
                        ? coachNotes
                        : "Progressive overload prioritize karein aur daily targets follow karein.",
                    style: pw.TextStyle(fontSize: 9, color: _navyMid),
                  ),
                  pw.SizedBox(height: 4),
                  pw.Text(
                    "Daily Water Intake: $dailyWater",
                    style: pw.TextStyle(
                      fontSize: 9,
                      fontWeight: pw.FontWeight.bold,
                      color: PdfColor.fromHex('#0284C7'),
                    ),
                  ),
                ],
              ),
            ),
          ];
        },
      ),
    );

    await _saveAndShare(pdf, "${clientName.replaceAll(' ', '_')}_DietPlan.pdf");
  }

  static Future<void> generateAndShareWorkoutPdf({
    required String clientName,
    required String fitnessGoal,
    required Map<String, List<WorkoutExercise>> weeklyWorkout,
  }) async {
    final pdf = pw.Document();

    pw.MemoryImage? logoImage;
    try {
      final logoBytes = await rootBundle.load('assets/images/coach_rahul.png');
      logoImage = pw.MemoryImage(logoBytes.buffer.asUint8List());
    } catch (_) {}

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(20),
        build: (pw.Context context) {
          return [
            pw.Container(
              padding: const pw.EdgeInsets.all(14),
              decoration: pw.BoxDecoration(
                color: _navyDark,
                borderRadius: pw.BorderRadius.circular(10),
                border: pw.Border.all(color: _amberAccent, width: 1.2),
              ),
              child: pw.Row(
                crossAxisAlignment: pw.CrossAxisAlignment.center,
                children: [
                  if (logoImage != null)
                    pw.Container(
                      width: 52,
                      height: 52,
                      decoration: pw.BoxDecoration(
                        shape: pw.BoxShape.circle,
                        border: pw.Border.all(color: _amberAccent, width: 2.0),
                        image: pw.DecorationImage(
                          image: logoImage,
                          fit: pw.BoxFit.cover,
                        ),
                      ),
                    ),
                  if (logoImage != null) pw.SizedBox(width: 12),
                  pw.Expanded(
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text(
                          "fitwithRahul Coaching",
                          style: pw.TextStyle(
                            color: _amberAccent,
                            fontSize: 16,
                            fontWeight: pw.FontWeight.bold,
                          ),
                        ),
                        pw.SizedBox(height: 2),
                        pw.Text(
                          "Client: ${clientName.toUpperCase()}  •  Goal: $fitnessGoal",
                          style: const pw.TextStyle(
                            color: PdfColors.white,
                            fontSize: 9.5,
                          ),
                        ),
                        pw.SizedBox(height: 2),
                        pw.Text(
                          "Coach Rahul  •  9039783093  •  IG: @fitwithRahul",
                          style: const pw.TextStyle(
                            color: PdfColors.grey300,
                            fontSize: 8.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                  pw.Container(
                    padding: const pw.EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 5,
                    ),
                    decoration: pw.BoxDecoration(
                      color: _amberAccent,
                      borderRadius: pw.BorderRadius.circular(6),
                    ),
                    child: pw.Text(
                      "WORKOUT SPLIT",
                      style: pw.TextStyle(
                        color: _navyDark,
                        fontSize: 8.5,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            pw.SizedBox(height: 12),
            ...['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'].map((day) {
              final exercises = weeklyWorkout[day] ?? [];
              if (exercises.isEmpty) return pw.SizedBox.shrink();

              final tableData = exercises
                  .map<List<String>>((e) => [
                        e.name,
                        e.category,
                        "${e.sets} Sets",
                        e.reps,
                        e.restSeconds,
                      ])
                  .toList();

              return pw.Container(
                margin: const pw.EdgeInsets.only(bottom: 12),
                decoration: pw.BoxDecoration(
                  color: PdfColors.white,
                  border: pw.Border.all(color: _borderLight, width: 1.0),
                  borderRadius: pw.BorderRadius.circular(10),
                ),
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Container(
                      width: double.infinity,
                      padding: const pw.EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 7,
                      ),
                      decoration: pw.BoxDecoration(
                        color: _navyMid,
                        borderRadius: const pw.BorderRadius.vertical(
                          top: pw.Radius.circular(9),
                        ),
                      ),
                      child: pw.Row(
                        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                        children: [
                          pw.Text(
                            _getDayFullTitle(day),
                            style: pw.TextStyle(
                              color: _amberAccent,
                              fontWeight: pw.FontWeight.bold,
                              fontSize: 9.5,
                            ),
                          ),
                          pw.Text(
                            "${exercises.length} Exercises",
                            style: const pw.TextStyle(
                              color: PdfColors.grey300,
                              fontSize: 8.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                    pw.TableHelper.fromTextArray(
                      headers: [
                        'Exercise Name',
                        'Category',
                        'Sets',
                        'Reps',
                        'Rest',
                      ],
                      data: tableData,
                      headerStyle: pw.TextStyle(
                        fontWeight: pw.FontWeight.bold,
                        fontSize: 8.5,
                        color: PdfColors.white,
                      ),
                      headerDecoration: pw.BoxDecoration(color: _navyDark),
                      cellStyle: pw.TextStyle(fontSize: 8.5, color: _navyDark),
                      rowDecoration: const pw.BoxDecoration(color: PdfColors.white),
                      oddRowDecoration: pw.BoxDecoration(color: _surfaceSoft),
                      cellAlignment: pw.Alignment.centerLeft,
                      cellPadding: const pw.EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 5,
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ];
        },
      ),
    );

    await _saveAndShare(
        pdf, "${clientName.replaceAll(' ', '_')}_WorkoutPlan.pdf");
  }

  static pw.Widget _buildMealPdfSection(String title, List<MealEntry> entries) {
    if (entries.isEmpty) return pw.SizedBox.shrink();

    double totalMealCal = entries.fold(0.0, (prev, e) => prev + e.calories);
    double totalMealPro = entries.fold(0.0, (prev, e) => prev + e.protein);

    return pw.Container(
      margin: const pw.EdgeInsets.only(bottom: 10),
      decoration: pw.BoxDecoration(
        color: PdfColors.white,
        border: pw.Border.all(color: _borderLight, width: 1.0),
        borderRadius: pw.BorderRadius.circular(10),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Container(
            padding: const pw.EdgeInsets.symmetric(horizontal: 10, vertical: 7),
            decoration: pw.BoxDecoration(
              color: _navyMid,
              borderRadius: const pw.BorderRadius.vertical(
                top: pw.Radius.circular(9),
              ),
            ),
            child: pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Text(
                  title,
                  style: pw.TextStyle(
                    fontWeight: pw.FontWeight.bold,
                    fontSize: 9.5,
                    color: _amberAccent,
                  ),
                ),
                pw.Text(
                  "${totalMealCal.toStringAsFixed(0)} kcal  •  Protein: ${totalMealPro.toStringAsFixed(1)}g",
                  style: const pw.TextStyle(
                    fontSize: 8.5,
                    color: PdfColors.white,
                  ),
                ),
              ],
            ),
          ),
          pw.Container(
            padding: const pw.EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            color: _surfaceSoft,
            child: pw.Row(
              children: [
                pw.Expanded(
                  flex: 4,
                  child: pw.Text(
                    'Food Item',
                    style: pw.TextStyle(
                      fontWeight: pw.FontWeight.bold,
                      fontSize: 8,
                      color: _textMuted,
                    ),
                  ),
                ),
                pw.Expanded(
                  flex: 1,
                  child: pw.Text(
                    'Qty',
                    style: pw.TextStyle(
                      fontWeight: pw.FontWeight.bold,
                      fontSize: 8,
                      color: _textMuted,
                    ),
                  ),
                ),
                pw.Expanded(
                  flex: 1,
                  child: pw.Text(
                    'Calories',
                    style: pw.TextStyle(
                      fontWeight: pw.FontWeight.bold,
                      fontSize: 8,
                      color: _textMuted,
                    ),
                  ),
                ),
                pw.Expanded(
                  flex: 1,
                  child: pw.Text(
                    'Protein',
                    style: pw.TextStyle(
                      fontWeight: pw.FontWeight.bold,
                      fontSize: 8,
                      color: _textMuted,
                    ),
                  ),
                ),
                pw.Expanded(
                  flex: 1,
                  child: pw.Text(
                    'Carbs',
                    style: pw.TextStyle(
                      fontWeight: pw.FontWeight.bold,
                      fontSize: 8,
                      color: _textMuted,
                    ),
                  ),
                ),
                pw.Expanded(
                  flex: 1,
                  child: pw.Text(
                    'Fats',
                    style: pw.TextStyle(
                      fontWeight: pw.FontWeight.bold,
                      fontSize: 8,
                      color: _textMuted,
                    ),
                  ),
                ),
              ],
            ),
          ),
          ...entries.asMap().entries.map((mapEntry) {
            final int rowIdx = mapEntry.key;
            final MealEntry e = mapEntry.value;
            String qtyStr = (e.food.unit == 'pcs' ||
                    e.food.unit == 'tbsp' ||
                    e.food.unit == 'scoop' ||
                    e.food.unit == 'tsp')
                ? "${e.quantity.toStringAsFixed(0)} ${e.food.unit}"
                : "${e.quantity.toStringAsFixed(0)}g";

            return pw.Container(
              padding: const pw.EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: pw.BoxDecoration(
                color: rowIdx.isOdd ? _surfaceSoft : PdfColors.white,
                border: rowIdx < entries.length - 1
                    ? const pw.Border(
                        bottom: pw.BorderSide(
                          color: PdfColors.grey200,
                          width: 0.5,
                        ),
                      )
                    : null,
              ),
              child: pw.Row(
                children: [
                  pw.Expanded(
                    flex: 4,
                    child: pw.Text(
                      e.food.name,
                      style: pw.TextStyle(
                        fontSize: 8.5,
                        fontWeight: pw.FontWeight.bold,
                        color: _navyDark,
                      ),
                    ),
                  ),
                  pw.Expanded(
                    flex: 1,
                    child: pw.Text(
                      qtyStr,
                      style: pw.TextStyle(fontSize: 8.5, color: _navyDark),
                    ),
                  ),
                  pw.Expanded(
                    flex: 1,
                    child: pw.Text(
                      "${e.calories.toStringAsFixed(0)} kcal",
                      style: pw.TextStyle(
                        fontSize: 8.5,
                        fontWeight: pw.FontWeight.bold,
                        color: _amberDark,
                      ),
                    ),
                  ),
                  pw.Expanded(
                    flex: 1,
                    child: pw.Text(
                      "${e.protein.toStringAsFixed(1)}g",
                      style: pw.TextStyle(fontSize: 8.5, color: _navyDark),
                    ),
                  ),
                  pw.Expanded(
                    flex: 1,
                    child: pw.Text(
                      "${e.carbs.toStringAsFixed(1)}g",
                      style: pw.TextStyle(fontSize: 8.5, color: _navyDark),
                    ),
                  ),
                  pw.Expanded(
                    flex: 1,
                    child: pw.Text(
                      "${e.fats.toStringAsFixed(1)}g",
                      style: pw.TextStyle(fontSize: 8.5, color: _navyDark),
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
        ],
      ),
    );
  }

  static String _getDayFullTitle(String day) {
    switch (day) {
      case 'Mon':
        return 'MONDAY SESSION';
      case 'Tue':
        return 'TUESDAY SESSION';
      case 'Wed':
        return 'WEDNESDAY SESSION';
      case 'Thu':
        return 'THURSDAY SESSION';
      case 'Fri':
        return 'FRIDAY SESSION';
      case 'Sat':
        return 'SATURDAY SESSION';
      default:
        return '$day SESSION';
    }
  }

  static Future<void> _saveAndShare(pw.Document pdf, String filename) async {
    final bytes = await pdf.save();
    final output = await getTemporaryDirectory();
    final file = File("${output.path}/$filename");
    await file.writeAsBytes(bytes);
    await Share.shareXFiles([XFile(file.path)], text: 'fitwithRahul Coaching Plan');
  }
}
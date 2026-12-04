import 'package:flutter/material.dart';
import 'models.dart';
import 'pdf_service.dart';

class ClientOverviewScreen extends StatelessWidget {
  final ClientProfile client;
  final VoidCallback? onEdit;

  const ClientOverviewScreen({
    Key? key,
    required this.client,
    this.onEdit,
  }) : super(key: key);

  IconData _getFoodIcon(FoodItem food) {
    if (food.icon != null) return food.icon!;

    final lower = food.name.toLowerCase();
    if (lower.contains('peanut butter') ||
        lower.contains('oats') ||
        lower.contains('muesli')) {
      return Icons.breakfast_dining;
    } else if (lower.contains('whey')) {
      return Icons.fitness_center;
    } else if (lower.contains('egg')) {
      return Icons.egg;
    } else if (lower.contains('rice')) {
      return Icons.rice_bowl;
    } else if (lower.contains('roti') || lower.contains('chapati')) {
      return Icons.circle;
    } else if (lower.contains('daal') ||
        lower.contains('chana') ||
        lower.contains('beans')) {
      return Icons.soup_kitchen;
    } else if (lower.contains('apple') ||
        lower.contains('banana') ||
        lower.contains('orange') ||
        lower.contains('pear') ||
        lower.contains('papaya') ||
        lower.contains('guava')) {
      return Icons.eco;
    } else if (lower.contains('dates') ||
        lower.contains('raisins') ||
        lower.contains('almond') ||
        lower.contains('seed')) {
      return Icons.spa;
    }
    return Icons.restaurant;
  }

  Widget _buildFoodIconBadge(FoodItem food) {
    final iconData = _getFoodIcon(food);
    return Container(
      width: 24,
      height: 24,
      decoration: BoxDecoration(
        color: const Color(0xFFF59E0B).withOpacity(0.15),
        borderRadius: BorderRadius.circular(6),
      ),
      alignment: Alignment.center,
      child: Icon(
        iconData,
        size: 14,
        color: const Color(0xFFD97706),
      ),
    );
  }

  String _formatQty(MealEntry entry) {
    final u = entry.food.unit;
    if (u == 'pcs' || u == 'tbsp' || u == 'tsp' || u == 'scoop') {
      return "${entry.quantity.toStringAsFixed(0)} $u";
    }
    return "${entry.quantity.toStringAsFixed(0)}g";
  }

  Widget _buildMealCard(String title, List<MealEntry> items) {
    if (items.isEmpty) return const SizedBox.shrink();

    final mealCal = items.fold(0.0, (sum, e) => sum + e.calories);
    final mealPro = items.fold(0.0, (sum, e) => sum + e.protein);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    title.toUpperCase(),
                    style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                        color: Color(0xFF0F172A)),
                  ),
                ),
                Text(
                  "${mealCal.toStringAsFixed(0)} kcal | P: ${mealPro.toStringAsFixed(0)}g",
                  style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                      color: Color(0xFFD97706)),
                ),
              ],
            ),
            const Divider(height: 14),
            ...items.map((entry) {
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 5),
                child: Row(
                  children: [
                    _buildFoodIconBadge(entry.food),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        "${entry.food.name} (${_formatQty(entry)})",
                        style: const TextStyle(
                            fontSize: 13, fontWeight: FontWeight.w500),
                      ),
                    ),
                    Text(
                      "${entry.calories.toStringAsFixed(0)} kcal (P: ${entry.protein.toStringAsFixed(0)}g)",
                      style: const TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                  ],
                ),
              );
            }).toList(),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final plan = client.dietPlan;
    final baseMeals = [
      plan.meal1,
      plan.meal2,
      plan.meal3,
      plan.meal4,
      plan.meal5,
    ];
    final extraMeals = client.extraMealEntries ?? const <List<MealEntry>>[];
    final allMeals = [...baseMeals, ...extraMeals];
    final titles = client.customMealTitles ??
        List.generate(allMeals.length, (i) => 'Meal ${i + 1}');

    final totalCal = allMeals.fold(
      0.0,
      (sum, meal) => sum + meal.fold(0.0, (mSum, e) => mSum + e.calories),
    );
    final totalPro = allMeals.fold(
      0.0,
      (sum, meal) => sum + meal.fold(0.0, (mSum, e) => mSum + e.protein),
    );
    final totalCarbs = allMeals.fold(
      0.0,
      (sum, meal) => sum + meal.fold(0.0, (mSum, e) => mSum + e.carbs),
    );
    final totalFats = allMeals.fold(
      0.0,
      (sum, meal) => sum + meal.fold(0.0, (mSum, e) => mSum + e.fats),
    );

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0F172A),
        iconTheme: const IconThemeData(color: Colors.white),
        title: Text(
          "${client.name} - Plan Overview",
          style: const TextStyle(
              color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
        ),
        actions: [
          if (onEdit != null)
            IconButton(
              icon: const Icon(Icons.edit, color: Color(0xFFF59E0B)),
              onPressed: () {
                Navigator.pop(context);
                onEdit!();
              },
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFF0F172A),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      client.name.toUpperCase(),
                      style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 16),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF59E0B),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        client.goal.toUpperCase(),
                        style: const TextStyle(
                            color: Colors.black,
                            fontWeight: FontWeight.bold,
                            fontSize: 10),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  "Age: ${client.age} yrs | Weight: ${client.weightKg.toStringAsFixed(1)} kg | Height: ${client.heightCm.toStringAsFixed(1)} cm",
                  style: const TextStyle(color: Colors.white70, fontSize: 12),
                ),
                if (client.condition != MedicalCondition.none) ...[
                  const SizedBox(height: 4),
                  Text(
                    "Medical / Endocrine Profile: ${client.condition.name.toUpperCase()}",
                    style: const TextStyle(
                        color: Color(0xFF38BDF8),
                        fontSize: 12,
                        fontWeight: FontWeight.w500),
                  ),
                ],
                const Divider(color: Colors.white24, height: 18),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "Target Cal: ${client.targetCalories.toStringAsFixed(0)} kcal",
                      style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 13),
                    ),
                    Text(
                      "Actual Plan: ${totalCal.toStringAsFixed(0)} kcal",
                      style: const TextStyle(
                          color: Color(0xFFF59E0B),
                          fontWeight: FontWeight.bold,
                          fontSize: 13),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  "Daily Macros: P: ${totalPro.toStringAsFixed(0)}g | C: ${totalCarbs.toStringAsFixed(0)}g | F: ${totalFats.toStringAsFixed(0)}g",
                  style: const TextStyle(color: Colors.white70, fontSize: 12),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // MEAL 1 SE MEAL 6+ TAK HAR MEAL KA ALAG CARD
          ...List.generate(allMeals.length, (index) {
            final label = index < titles.length && titles[index].trim().isNotEmpty
                ? titles[index].trim()
                : 'Meal ${index + 1}';
            return _buildMealCard(label, allMeals[index]);
          }),

          Card(
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("Coach Notes & Hydration:",
                      style:
                          TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                  const SizedBox(height: 6),
                  Text(client.notes.isNotEmpty ? client.notes : "-",
                      style: const TextStyle(fontSize: 12)),
                  const SizedBox(height: 4),
                  Text(
                    "Daily Water: ${client.dailyWater}",
                    style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF0284C7)),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        color: Colors.white,
        child: Row(
          children: [
            Expanded(
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFF59E0B),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(6)),
                ),
                icon:
                    const Icon(Icons.edit_note, color: Colors.black, size: 18),
                label: const Text("EDIT / ADJUST",
                    style: TextStyle(
                        color: Colors.black,
                        fontWeight: FontWeight.bold,
                        fontSize: 12)),
                onPressed: () {
                  Navigator.pop(context);
                  if (onEdit != null) onEdit!();
                },
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF10B981),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(6)),
                ),
                icon: const Icon(Icons.share, color: Colors.white, size: 18),
                label: const Text("SHARE PDF",
                    style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 12)),
                onPressed: () async {
                  await PdfService.generateAndShareDietPdf(
                    clientName: client.name,
                    fitnessGoal: client.goal,
                    targetCalories: client.targetCalories.toStringAsFixed(0),
                    dailyWater: client.dailyWater,
                    coachNotes: client.notes,
                    plan: plan,
                    extraMeals: extraMeals,
                    mealTitles: titles,
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
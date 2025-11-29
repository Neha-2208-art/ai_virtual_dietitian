import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter/services.dart';

class RecommendationsScreen extends StatefulWidget {
  const RecommendationsScreen({super.key});

  @override
  State<RecommendationsScreen> createState() => _RecommendationsScreenState();
}

class _RecommendationsScreenState extends State<RecommendationsScreen> with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _ageController = TextEditingController();
  final TextEditingController _weightController = TextEditingController();
  final TextEditingController _heightCmController = TextEditingController();
  final TextEditingController _heightFtController = TextEditingController();
  final TextEditingController _heightInController = TextEditingController();

  String _gender = 'Male';
  String _dietType = 'Vegetarian';
  String _goal = 'Weight Loss';
  String _activity = 'Sedentary';
  String _heightUnit = 'cm';

  bool _hasAllergies = false;
  bool _hasDiseases = false;
  List<String> _selectedAllergies = [];
  List<String> _selectedDiseases = [];
  bool _isLoading = false;
  Map<String, dynamic>? _planData;

  AnimationController? _animController;

  final _allergyList = [
    'Milk', 'Egg', 'Peanut', 'Tree Nuts', 'Fish', 'Shellfish', 'Wheat', 'Soy', 'Gluten',
  ];

  final _diseaseList = [
    'Diabetes', 'Hypertension', 'Thyroid', 'PCOS/PCOD', 'Heart Disease', 'Kidney Disease', 'Liver Disease', 'Celiac', 'Asthma',
  ];

  String get heightValue {
    if (_heightUnit == 'cm') {
      return _heightCmController.text.trim();
    } else {
      int ft = int.tryParse(_heightFtController.text) ?? 0;
      int inch = int.tryParse(_heightInController.text) ?? 0;
      int totalInches = ft * 12 + inch;
      double cm = totalInches * 2.54;
      return cm > 0 ? cm.toStringAsFixed(1) : '';
    }
  }

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..forward();
  }

  @override
  void dispose() {
    _animController?.dispose();
    _ageController.dispose();
    _weightController.dispose();
    _heightCmController.dispose();
    _heightFtController.dispose();
    _heightInController.dispose();
    super.dispose();
  }

  Future<void> fetchRecommendation() async {
    setState(() { _isLoading = true; _planData = null; });

    // IMPORTANT: Use your LAN IP if on device, or 10.0.2.2 for Android emulator
    final url = Uri.parse("http://localhost:8000/diet-recommendation");

    final bodyMap = {
      "age": _ageController.text.trim(),
      "gender": _gender,
      "height": heightValue,
      "weight": _weightController.text.trim(),
      "diet_type": _dietType,
      "activity": _activity,
      "goal": _goal,
      "allergies": _selectedAllergies.join(', '),
      "diseases": _selectedDiseases.join(', '),
    };
    print("Sending body: $bodyMap"); // DEBUG

    try {
      final resp = await http.post(url,
        headers: {"Content-Type": "application/json"},
        body: json.encode(bodyMap),
      );
      print("Response status: ${resp.statusCode}");
      print("Response body: ${resp.body}");
      if (resp.statusCode == 200) {
        final data = json.decode(resp.body);
        setState(() => _planData = data);
      } else {
        setState(() => _planData = {"error": "Error from server (${resp.statusCode})"});
      }
    } catch (e) {
      setState(() => _planData = {"error": "Failed to connect to server."});
    }
    setState(() { _isLoading = false; });
  }

  Widget _buildCheckboxList(String title, List<String> options, List<String> selected) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 6.0, top: 10),
          child: Text(
            title,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17, color: Colors.teal),
          ),
        ),
        ...options.map((option) => CheckboxListTile(
          dense: true,
          title: Text(option, style: TextStyle(color: Colors.teal.shade800)),
          value: selected.contains(option),
          onChanged: (val) {
            setState(() {
              if (val == true) {
                selected.add(option);
              } else {
                selected.remove(option);
              }
            });
          },
          activeColor: Colors.teal,
          controlAffinity: ListTileControlAffinity.leading,
          contentPadding: EdgeInsets.zero,
        )),
      ],
    );
  }

  Widget _heightInput() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "Height",
          style: TextStyle(fontWeight: FontWeight.w600, fontSize: 17, color: Colors.teal),
        ),
        Row(
          children: [
            Radio<String>(
              value: 'cm',
              groupValue: _heightUnit,
              onChanged: (val) => setState(() => _heightUnit = val!),
              activeColor: Colors.teal,
            ),
            const Text('cm'),
            Radio<String>(
              value: 'ft',
              groupValue: _heightUnit,
              onChanged: (val) => setState(() => _heightUnit = val!),
              activeColor: Colors.teal,
            ),
            const Text('ft/in'),
          ],
        ),
        if (_heightUnit == 'cm')
          _formFieldGlass(
            child: TextFormField(
              controller: _heightCmController,
              keyboardType: TextInputType.number,
              style: const TextStyle(fontWeight: FontWeight.w600),
              decoration: const InputDecoration(
                labelText: "Height in cm",
                hintText: "e.g., 170",
                border: InputBorder.none,
              ),
              validator: (v) {
                if (v == null || v.isEmpty) return "Enter height";
                if (double.tryParse(v) == null) return "Enter a valid number";
                return null;
              },
            ),
          ),
        if (_heightUnit == 'ft')
          Row(
            children: [
              Expanded(
                child: _formFieldGlass(
                  child: TextFormField(
                    controller: _heightFtController,
                    keyboardType: TextInputType.number,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                    decoration: const InputDecoration(
                      labelText: "ft",
                      hintText: "e.g., 5",
                      border: InputBorder.none,
                    ),
                    validator: (v) {
                      if ((v == null || v.isEmpty) && (_heightInController.text.isEmpty)) return "Enter ft or in";
                      return null;
                    },
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _formFieldGlass(
                  child: TextFormField(
                    controller: _heightInController,
                    keyboardType: TextInputType.number,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                    decoration: const InputDecoration(
                      labelText: "in",
                      hintText: "e.g., 7",
                      border: InputBorder.none,
                    ),
                  ),
                ),
              ),
            ],
          ),
      ],
    );
  }

  Widget _formFieldGlass({required Widget child}) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.83),
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.teal.withOpacity(0.08),
            blurRadius: 7,
            spreadRadius: 0,
            offset: const Offset(1, 3),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 0),
        child: child,
      ),
    );
  }

  Widget _sectionTitle(String txt, [IconData? icon]) {
    return Padding(
      padding: const EdgeInsets.only(top: 10, bottom: 5),
      child: Row(
        children: [
          if (icon != null)
            Icon(icon, color: Colors.teal, size: 22),
          if (icon != null)
            const SizedBox(width: 7),
          Text(
            txt,
            style: const TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.bold,
              color: Colors.teal,
              letterSpacing: 0.2,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDietPlanCard(Map<String, dynamic> plan) {
    final info = plan['info'] ?? {};
    final macros = plan['macros'] ?? {};
    final meal = plan['sample_meal'] ?? {};
    final tips = (plan['tips'] as List?)?.whereType<String>().toList() ?? [];
    final supplements = (plan['supplements'] as List?)?.whereType<String>().toList() ?? [];
    final quote = plan['motivational_quote'] ?? '';
    final error = plan['error'];

    if (error != null) {
      return Text(error, style: TextStyle(color: Colors.red));
    }

    // If critical data is missing, show helpful debug
    if ((info['age'] == null || info['weight_kg'] == null || info['height_cm'] == null) ||
        (info['age'].toString() == '' || info['weight_kg'].toString() == '' || info['height_cm'].toString() == '')) {
      return Text(
        "Missing or invalid input. Please fill all required fields and try again.",
        style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
      );
    }

    return Card(
      elevation: 3,
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(Icons.health_and_safety, color: Colors.teal.shade700, size: 32),
                SizedBox(width: 8),
                Text("Your Personalized Diet Plan", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20, color: Colors.teal.shade900)),
              ],
            ),
            Divider(thickness: 1.2, height: 28),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _miniInfo("👤 ${info['gender'] ?? ''}", "Age: ${info['age'] ?? '-'}"),
                _miniInfo("⚖️", "${info['weight_kg'] ?? '-'} kg"),
                _miniInfo("📏", "${info['height_cm'] ?? '-'} cm"),
              ],
            ),
            SizedBox(height: 10),
            if (plan['plan'] != null)
              Chip(label: Text(plan['plan'], style: TextStyle(color: Colors.teal.shade800))),
            SizedBox(height: 14),
            Row(
              children: [
                _macroBox("Calories", plan['calories'], Colors.orange.shade200),
                _macroBox("Protein", macros['protein'], Colors.green.shade100),
                _macroBox("Carbs", macros['carbs'], Colors.blue.shade100),
                _macroBox("Fats", macros['fats'], Colors.pink.shade100),
              ],
            ),
            SizedBox(height: 10),
            _iconInfo(Icons.local_drink, "Water Intake: ${plan['water_intake']}"),
            if ((plan['allergies'] as String?)?.isNotEmpty ?? false)
              _iconInfo(Icons.warning_amber, "Allergies: ${plan['allergies']}", color: Colors.redAccent),
            if ((plan['diseases'] as String?)?.isNotEmpty ?? false)
              _iconInfo(Icons.healing, "Diseases: ${plan['diseases']}"),
            if (supplements.isNotEmpty) ...[
              SizedBox(height: 8),
              Row(
                children: [
                  Icon(Icons.medication_liquid, color: Colors.blueAccent),
                  SizedBox(width: 6),
                  Text("Supplements:", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.blueAccent)),
                  SizedBox(width: 8),
                  ...supplements.map((s) => Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 2.0),
                    child: Chip(label: Text(s, style: TextStyle(fontSize: 13))),
                  )),
                ],
              ),
            ],
            if (meal.isNotEmpty) ...[
              SizedBox(height: 10),
              Text("🗓️ Sample Day Plan:", style: TextStyle(fontWeight: FontWeight.w600, fontSize: 17, color: Colors.teal)),
              ...meal.entries.map((e) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 2.0),
                child: Row(
                  children: [
                    Icon(Icons.arrow_right, color: Colors.teal),
                    Text("${_capitalize(e.key)}: ", style: TextStyle(fontWeight: FontWeight.bold)),
                    Expanded(child: Text(e.value, style: TextStyle(fontSize: 15))),
                  ],
                ),
              )),
            ],
            if (tips.isNotEmpty) ...[
              SizedBox(height: 12),
              Text("💡 Tips:", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.deepPurple)),
              ...tips.map((t) => Row(
                children: [
                  Icon(Icons.check_circle_rounded, size: 19, color: Colors.teal),
                  SizedBox(width: 7),
                  Expanded(child: Text(t)),
                ],
              )),
            ],
            if (quote.isNotEmpty) ...[
              SizedBox(height: 12),
              Container(
                decoration: BoxDecoration(
                  color: Colors.teal.shade50,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(10.0),
                  child: Row(
                    children: [
                      Icon(Icons.format_quote_rounded, color: Colors.teal, size: 20),
                      SizedBox(width: 8),
                      Expanded(child: Text(quote, style: TextStyle(fontStyle: FontStyle.italic, color: Colors.teal.shade900))),
                    ],
                  ),
                ),
              ),
            ],
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                IconButton(
                  icon: const Icon(Icons.copy, color: Colors.teal),
                  onPressed: () {
                    Clipboard.setData(ClipboardData(text: plan.toString()));
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Diet plan copied!')),
                    );
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _miniInfo(String label, String val) => Column(
        children: [
          Text(label, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Colors.teal.shade700)),
          Text(val, style: TextStyle(fontSize: 13, color: Colors.black87)),
        ],
      );

  Widget _macroBox(String title, String? value, Color color) => Container(
        margin: EdgeInsets.symmetric(horizontal: 3),
        padding: EdgeInsets.symmetric(horizontal: 9, vertical: 7),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Text(title, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.teal.shade900)),
            Text(value ?? '-', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Colors.black87)),
          ],
        ),
      );

  Widget _iconInfo(IconData icon, String text, {Color color = Colors.teal}) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 2.5),
        child: Row(
          children: [
            Icon(icon, size: 18, color: color),
            SizedBox(width: 6),
            Expanded(child: Text(text, style: TextStyle(color: color))),
          ],
        ),
      );

  String _capitalize(String s) => s.length > 0 ? "${s[0].toUpperCase()}${s.substring(1)}" : s;

  @override
  Widget build(BuildContext context) {
    final gradient = LinearGradient(
      colors: [Colors.teal.shade50, Colors.green.shade50, Colors.teal.shade100],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Diet Recommendations'),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
        elevation: 3,
      ),
      body: Container(
        width: double.infinity,
        decoration: BoxDecoration(gradient: gradient),
        child: Center(
          child: FadeTransition(
            opacity: _animController!,
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 30),
                child: Card(
                  elevation: 15,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
                  shadowColor: Colors.teal.withOpacity(0.14),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 26),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Icon(Icons.local_florist_rounded, size: 60, color: Colors.teal.shade400),
                          const SizedBox(height: 8),
                          Text(
                            'Personalized Diet Plan',
                            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.teal.shade900),
                            textAlign: TextAlign.center,
                          ),
                          Text(
                            'Your details help us craft the healthiest plan for you!',
                            style: TextStyle(fontSize: 15, color: Colors.teal.shade600, fontStyle: FontStyle.italic),
                            textAlign: TextAlign.center,
                          ),
                          const Divider(height: 34, thickness: 1.2, color: Color(0xFFE0E0E0)),
                          _sectionTitle('Personal Details', Icons.person),
                          _formFieldGlass(
                            child: TextFormField(
                              controller: _ageController,
                              keyboardType: TextInputType.number,
                              style: const TextStyle(fontWeight: FontWeight.w600),
                              decoration: const InputDecoration(
                                labelText: "Age",
                                hintText: "e.g., 22",
                                border: InputBorder.none,
                              ),
                              validator: (v) {
                                if (v == null || v.isEmpty) return "Enter age";
                                if (int.tryParse(v) == null) return "Enter a valid number";
                                return null;
                              },
                            ),
                          ),
                          Row(
                            children: [
                              Expanded(
                                child: _formFieldGlass(
                                  child: DropdownButtonFormField<String>(
                                    value: _gender,
                                    items: ["Male", "Female", "Other"].map((g) => DropdownMenuItem(value: g, child: Text(g))).toList(),
                                    onChanged: (v) => setState(() => _gender = v!),
                                    decoration: const InputDecoration(labelText: "Gender", border: InputBorder.none),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: _formFieldGlass(
                                  child: DropdownButtonFormField<String>(
                                    value: _dietType,
                                    items: ["Vegetarian", "Non-Vegetarian", "Vegan"].map((g) => DropdownMenuItem(value: g, child: Text(g))).toList(),
                                    onChanged: (v) => setState(() => _dietType = v!),
                                    decoration: const InputDecoration(labelText: "Diet Type", border: InputBorder.none),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          _heightInput(),
                          const SizedBox(height: 10),
                          _formFieldGlass(
                            child: TextFormField(
                              controller: _weightController,
                              keyboardType: TextInputType.number,
                              style: const TextStyle(fontWeight: FontWeight.w600),
                              decoration: const InputDecoration(
                                labelText: "Weight (kg)",
                                hintText: "e.g., 58",
                                border: InputBorder.none,
                              ),
                              validator: (v) {
                                if (v == null || v.isEmpty) return "Enter weight";
                                if (double.tryParse(v) == null) return "Enter a valid number";
                                return null;
                              },
                            ),
                          ),
                          _sectionTitle('Lifestyle', Icons.run_circle),
                          _formFieldGlass(
                            child: DropdownButtonFormField<String>(
                              value: _activity,
                              items: ["Sedentary", "Lightly Active", "Moderately Active", "Very Active"].map((g) => DropdownMenuItem(value: g, child: Text(g))).toList(),
                              onChanged: (v) => setState(() => _activity = v!),
                              decoration: const InputDecoration(labelText: "Activity Level", border: InputBorder.none),
                            ),
                          ),
                          _formFieldGlass(
                            child: DropdownButtonFormField<String>(
                              value: _goal,
                              items: ["Weight Loss", "Weight Gain", "Muscle Gain", "Healthy Living"].map((g) => DropdownMenuItem(value: g, child: Text(g))).toList(),
                              onChanged: (v) => setState(() => _goal = v!),
                              decoration: const InputDecoration(labelText: "Goal", border: InputBorder.none),
                            ),
                          ),
                          _sectionTitle('Allergies & Diseases', Icons.healing),
                          SwitchListTile(
                            value: _hasAllergies,
                            title: const Text("Do you have any allergies?"),
                            onChanged: (val) => setState(() {
                              _hasAllergies = val;
                              if (!val) _selectedAllergies.clear();
                            }),
                            activeColor: Colors.teal,
                          ),
                          if (_hasAllergies)
                            _buildCheckboxList("Select Allergies:", _allergyList, _selectedAllergies),
                          SwitchListTile(
                            value: _hasDiseases,
                            title: const Text("Do you have any diseases?"),
                            onChanged: (val) => setState(() {
                              _hasDiseases = val;
                              if (!val) _selectedDiseases.clear();
                            }),
                            activeColor: Colors.teal,
                          ),
                          if (_hasDiseases)
                            _buildCheckboxList("Select Diseases:", _diseaseList, _selectedDiseases),
                          const SizedBox(height: 20),
                          ElevatedButton.icon(
                            icon: const Icon(Icons.check_circle_rounded),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.teal,
                              foregroundColor: Colors.white,
                              textStyle: const TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                            ),
                            label: _isLoading
                                ? const Padding(
                                    padding: EdgeInsets.symmetric(horizontal: 12.0),
                                    child: SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)),
                                  )
                                : const Text("Get Diet Plan"),
                            onPressed: _isLoading
                                ? null
                                : () {
                                    if (_formKey.currentState!.validate()) fetchRecommendation();
                                  },
                          ),
                          const SizedBox(height: 26),
                          if (_planData != null)
                            _buildDietPlanCard(_planData!),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

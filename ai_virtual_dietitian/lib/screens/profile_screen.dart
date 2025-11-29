import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:file_picker/file_picker.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});
  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  String _name = '';
  DateTime? _dob;
  String _gender = 'Female';
  double? _heightCm; // Always store as cm internally
  double? _weight;
  String _email = '';
  String _mobile = '';
  String _bio = '';
  String _heightUnit = 'cm'; // or 'ft'

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _heightCmController = TextEditingController();
  final TextEditingController _heightFtController = TextEditingController();
  final TextEditingController _heightInController = TextEditingController();
  final TextEditingController _weightController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _mobileController = TextEditingController();
  final TextEditingController _bioController = TextEditingController();

  Uint8List? _profileImageBytes;

  Future<void> _pickImage() async {
    final result = await FilePicker.platform.pickFiles(type: FileType.image, withData: true);
    if (result != null && result.files.single.bytes != null) {
      setState(() => _profileImageBytes = result.files.single.bytes);
    }
  }

  Future<void> _selectDate(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _dob ?? DateTime(2000, 1, 1),
      firstDate: DateTime(1920),
      lastDate: DateTime.now(),
      helpText: 'Select your date of birth',
    );
    if (picked != null && picked != _dob) setState(() => _dob = picked);
  }

  void _saveProfile() {
    if (_formKey.currentState?.validate() ?? false) {
      setState(() {
        _name = _nameController.text.trim();
        _email = _emailController.text.trim();
        _mobile = _mobileController.text.trim();
        _bio = _bioController.text.trim();

        if (_heightUnit == 'cm') {
          _heightCm = double.tryParse(_heightCmController.text.trim());
        } else {
          final ft = int.tryParse(_heightFtController.text) ?? 0;
          final inch = int.tryParse(_heightInController.text) ?? 0;
          _heightCm = (ft * 12 + inch) * 2.54;
        }
        _weight = double.tryParse(_weightController.text.trim());
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profile updated!'), backgroundColor: Colors.deepPurple),
      );
    }
  }

  String get _heightStr {
    if (_heightCm == null) return '';
    final ft = (_heightCm! / 30.48).floor();
    final inch = ((_heightCm! / 2.54) % 12).round();
    return "$ft' $inch\" / ${_heightCm?.toStringAsFixed(1)} cm";
  }

  @override
  Widget build(BuildContext context) {
    final gradient = LinearGradient(
      colors: [Colors.deepPurple.shade100, Colors.blue.shade50, Colors.white],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    );
    return Scaffold(
      appBar: AppBar(
        title: const Text('Your Profile'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
        elevation: 3,
      ),
      body: Container(
        width: double.infinity,
        decoration: BoxDecoration(gradient: gradient),
        child: Center(
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(28.0),
              child: Card(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
                elevation: 14,
                shadowColor: Colors.deepPurple.withOpacity(0.13),
                child: Padding(
                  padding: const EdgeInsets.all(28.0),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Stack(
                          alignment: Alignment.bottomRight,
                          children: [
                            CircleAvatar(
                              radius: 56,
                              backgroundImage: _profileImageBytes != null
                                  ? MemoryImage(_profileImageBytes!)
                                  : const AssetImage('assets/avatar_placeholder.png') as ImageProvider,
                              backgroundColor: Colors.deepPurple.shade100,
                            ),
                            Positioned(
                              bottom: 4,
                              right: 4,
                              child: GestureDetector(
                                onTap: _pickImage,
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: Colors.deepPurple,
                                    borderRadius: BorderRadius.circular(24),
                                    border: Border.all(color: Colors.white, width: 2),
                                  ),
                                  padding: const EdgeInsets.all(6),
                                  child: const Icon(Icons.camera_alt, color: Colors.white, size: 22),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        _infoBanner(),
                        const SizedBox(height: 14),
                        TextFormField(
                          controller: _nameController,
                          decoration: _dec("Full Name", Icons.person),
                          style: _fancyStyle(),
                          validator: (val) => (val == null || val.trim().isEmpty) ? "Enter your name" : null,
                        ),
                        const SizedBox(height: 13),
                        TextFormField(
                          controller: _emailController,
                          decoration: _dec("Email", Icons.email),
                          style: _fancyStyle(),
                          validator: (val) => (val == null || !val.contains('@')) ? "Enter valid email" : null,
                        ),
                        const SizedBox(height: 13),
                        TextFormField(
                          controller: _mobileController,
                          decoration: _dec("Mobile", Icons.phone),
                          style: _fancyStyle(),
                          validator: (val) => (val == null || val.length < 8) ? "Enter valid number" : null,
                        ),
                        const SizedBox(height: 13),
                        InkWell(
                          onTap: () => _selectDate(context),
                          borderRadius: BorderRadius.circular(15),
                          child: InputDecorator(
                            decoration: _dec('Date of Birth', Icons.cake),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  _dob != null
                                      ? DateFormat('yyyy-MM-dd').format(_dob!)
                                      : 'Select date',
                                  style: TextStyle(
                                    color: _dob != null ? Colors.deepPurple.shade700 : Colors.grey,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 16,
                                  ),
                                ),
                                const Icon(Icons.calendar_today_rounded, color: Colors.deepPurple),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 13),
                        DropdownButtonFormField<String>(
                          value: _gender,
                          items: ['Female', 'Male', 'Other']
                              .map((g) => DropdownMenuItem(value: g, child: Text(g)))
                              .toList(),
                          decoration: _dec("Gender", Icons.wc),
                          style: _fancyStyle(),
                          onChanged: (val) => setState(() => _gender = val!),
                        ),
                        const SizedBox(height: 13),

                        // HEIGHT with toggle cm/ft
                        Row(
                          children: [
                            Expanded(
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 320),
                                curve: Curves.easeInOut,
                                child: _heightUnit == 'cm'
                                    ? TextFormField(
                                        controller: _heightCmController,
                                        keyboardType: TextInputType.numberWithOptions(decimal: true),
                                        decoration: _dec("Height (cm)", Icons.height),
                                        style: _fancyStyle(),
                                        validator: (val) {
                                          if (val == null || val.trim().isEmpty) return "Enter height";
                                          final d = double.tryParse(val);
                                          if (d == null || d < 40 || d > 250) return "Invalid height";
                                          return null;
                                        },
                                      )
                                    : Row(
                                        children: [
                                          Expanded(
                                            child: TextFormField(
                                              controller: _heightFtController,
                                              keyboardType: TextInputType.number,
                                              decoration: _dec("ft", Icons.height),
                                              style: _fancyStyle(),
                                              validator: (val) {
                                                if ((val == null || val.isEmpty) && (_heightInController.text.isEmpty)) return "Enter ft/in";
                                                return null;
                                              },
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          Expanded(
                                            child: TextFormField(
                                              controller: _heightInController,
                                              keyboardType: TextInputType.number,
                                              decoration: _dec("in", Icons.height),
                                              style: _fancyStyle(),
                                            ),
                                          ),
                                        ],
                                      ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            OutlinedButton.icon(
                              onPressed: () {
                                setState(() {
                                  if (_heightUnit == 'cm') {
                                    // Convert cm to ft/in and populate fields
                                    final cm = double.tryParse(_heightCmController.text) ?? 0.0;
                                    int ft = (cm / 30.48).floor();
                                    int inch = ((cm / 2.54) % 12).round();
                                    _heightFtController.text = ft > 0 ? ft.toString() : '';
                                    _heightInController.text = inch > 0 ? inch.toString() : '';
                                    _heightUnit = 'ft';
                                  } else {
                                    // Convert ft/in to cm
                                    int ft = int.tryParse(_heightFtController.text) ?? 0;
                                    int inch = int.tryParse(_heightInController.text) ?? 0;
                                    double cm = (ft * 12 + inch) * 2.54;
                                    _heightCmController.text = cm > 0 ? cm.toStringAsFixed(1) : '';
                                    _heightUnit = 'cm';
                                  }
                                });
                              },
                              icon: Icon(_heightUnit == 'cm' ? Icons.swap_horiz : Icons.swap_horiz, color: Colors.deepPurple),
                              label: Text(_heightUnit == 'cm' ? 'ft/in' : 'cm', style: TextStyle(color: Colors.deepPurple)),
                              style: OutlinedButton.styleFrom(
                                side: BorderSide(color: Colors.deepPurple, width: 1.3),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(11)),
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                                backgroundColor: Colors.white,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 13),

                        TextFormField(
                          controller: _weightController,
                          keyboardType: TextInputType.numberWithOptions(decimal: true),
                          decoration: _dec("Weight (kg)", Icons.monitor_weight),
                          style: _fancyStyle(),
                          validator: (val) {
                            if (val == null || val.trim().isEmpty) return "Enter weight";
                            final d = double.tryParse(val);
                            if (d == null || d < 20 || d > 250) return "Invalid weight";
                            return null;
                          },
                        ),
                        const SizedBox(height: 13),
                        TextFormField(
                          controller: _bioController,
                          maxLines: 2,
                          decoration: _dec("Short Bio", Icons.edit_note),
                          style: _fancyStyle(),
                        ),
                        const SizedBox(height: 25),
                        ElevatedButton.icon(
                          icon: const Icon(Icons.save, color: Colors.white),
                          label: const Text(
                            "Save Profile",
                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.deepPurple.shade600,
                            minimumSize: const Size.fromHeight(52),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          onPressed: _saveProfile,
                        ),
                        const SizedBox(height: 16),

                        if (_name.isNotEmpty && _dob != null && _heightCm != null && _weight != null)
                          Padding(
                            padding: const EdgeInsets.only(top: 16.0),
                            child: Card(
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
                              elevation: 8,
                              margin: EdgeInsets.zero,
                              color: Colors.deepPurple.shade50.withOpacity(0.99),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 22),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  children: [
                                    CircleAvatar(
                                      radius: 44,
                                      backgroundColor: Colors.deepPurple.shade100,
                                      backgroundImage: _profileImageBytes != null
                                          ? MemoryImage(_profileImageBytes!)
                                          : const AssetImage('assets/avatar_placeholder.png') as ImageProvider,
                                    ),
                                    const SizedBox(height: 10),
                                    Text(
                                      _name,
                                      style: TextStyle(fontWeight: FontWeight.bold, color: Colors.deepPurple.shade700, fontSize: 22, letterSpacing: 0.2),
                                    ),
                                    if (_bio.isNotEmpty) ...[
                                      const SizedBox(height: 4),
                                      Text(
                                        _bio,
                                        style: TextStyle(color: Colors.deepPurple.shade400, fontStyle: FontStyle.italic, fontSize: 15),
                                        textAlign: TextAlign.center,
                                      ),
                                    ],
                                    const SizedBox(height: 12),
                                    _infoRow(Icons.email, "Email", _email),
                                    _infoRow(Icons.phone, "Mobile", _mobile),
                                    _infoRow(Icons.cake, "Date of Birth", DateFormat('yyyy-MM-dd').format(_dob!)),
                                    _infoRow(Icons.wc, "Gender", _gender),
                                    _infoRow(Icons.height, "Height", _heightStr),
                                    _infoRow(Icons.monitor_weight, "Weight", "${_weight?.toStringAsFixed(1)} kg"),
                                  ],
                                ),
                              ),
                            ),
                          ),
                      ],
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

  TextStyle _fancyStyle() => const TextStyle(
        fontWeight: FontWeight.w600,
        color: Colors.deepPurple,
        fontSize: 16,
        letterSpacing: 0.1,
      );

  InputDecoration _dec(String label, IconData icon) => InputDecoration(
    labelText: label,
    labelStyle: TextStyle(fontWeight: FontWeight.w600, color: Colors.deepPurple.shade700, fontSize: 15),
    prefixIcon: Icon(icon, color: Colors.deepPurple.shade400),
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
    filled: true,
    fillColor: Colors.deepPurple.shade50.withOpacity(0.74),
  );

  Widget _infoBanner() => Container(
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(13),
      gradient: LinearGradient(
        colors: [Colors.purple.shade50, Colors.deepPurple.shade50.withOpacity(0.74)],
      ),
    ),
    padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 17),
    margin: const EdgeInsets.only(bottom: 8),
    child: Row(
      children: [
        Icon(Icons.info_outline, color: Colors.deepPurple, size: 23),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            "Update your profile to get personalized recommendations.",
            style: TextStyle(color: Colors.deepPurple.shade700, fontWeight: FontWeight.w500, fontSize: 15),
          ),
        ),
      ],
    ),
  );

  Widget _infoRow(IconData icon, String label, String value) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 5),
    child: Row(
      children: [
        Container(
          decoration: BoxDecoration(
            color: Colors.deepPurple.shade100,
            borderRadius: BorderRadius.circular(8),
          ),
          padding: const EdgeInsets.all(7),
          child: Icon(icon, size: 18, color: Colors.deepPurple.shade700),
        ),
        const SizedBox(width: 10),
        Text(
          "$label:",
          style: TextStyle(fontWeight: FontWeight.w600, color: Colors.deepPurple.shade700, fontSize: 15),
        ),
        const SizedBox(width: 7),
        Expanded(
          child: Text(
            value,
            style: TextStyle(fontSize: 15, color: Colors.black87),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    ),
  );
}

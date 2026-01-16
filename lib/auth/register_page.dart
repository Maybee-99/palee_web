import 'package:flutter/material.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:web_palee/utils/responsive_helper.dart';
import 'package:web_palee/widgets/app_text_field.dart';
import 'package:web_palee/widgets/subject_selection_widget.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _studentContactController = TextEditingController();
  final _parentsContactController = TextEditingController();
  final _schoolController = TextEditingController();

  String? _selectedGender;
  String? _selectedProvince;
  String? _selectedDistrict;
  String? _selectedDormitory;
  String? _selectedScholarship;
  bool _isLoading = false;

  // Subject selection - Map<subject, selectedLevel>
  Map<String, String> _selectedSubjects = {};

  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  // Sample data - in real app, these would come from API
  final List<String> _provinces = [
    'ນະຄອນຫຼວງວຽງຈັນ',
    'ວຽງຈັນ',
    'ຫຼວງພະບາງ',
    'ຜົ້ງສາລີ',
    'ຫຼວງນ້ຳທາ',
    'ອຸດົມໄຊ',
    'ບໍ່ແກ້ວ',
    'ຫຼວງພຼວະບາງ',
    'ຊຽງຂວາງ',
    'ຫົວພັນ',
    'ຊຽງຂວາງ',
    'ວຽງຈັນ',
    'ບໍລິຄຳໄຊ',
    'ຄຳມ່ວນ',
    'ສະຫວັນນະເຂດ',
    'ສາລະວັນ',
    'ເຊກອງ',
    'ຈຳປາສັກ',
    'ອັດຕະປື',
  ];

  final List<String> _districts = [
    'ຈັນທະບູລີ',
    'ສີໂຄດຕະບອງ',
    'ສີສັດຕະນາກ',
    'ນາຊາຍທອງ',
    'ຊີໂຄດ',
    'ຫາດຊາຍຟອງ',
    'ສັງທອງ',
    'ປາກງື່ມ',
  ];

  final List<String> _dormitories = ['ຫໍພັກໃນ', 'ຫໍພັກນອກ'];

  final List<String> _scholarships = ['ໄດ້ຮັບທຶນ', 'ບໍ່ໄດ້ຮັບທຶນ'];

  // Subject data structure
  final Map<String, Map<String, dynamic>> _subjectsData = {
    'ຄະນິດສາດ+ເຄມີສາດ+ຟີຊິກສາດ': {
      'icon': Icons.calculate,
      'levels': ['ມ3'],
    },
    'ຄະນິດສາດ': {
      'icon': Icons.calculate,
      'levels': ['ມ4', 'ມ5', 'ມ6', 'ມ7'],
    },
    'ເມີສາດ': {
      'icon': Icons.functions,
      'levels': ['ມ4', 'ມ5', 'ມ6', 'ມ7'],
    },
    'ຟີຊິກສາດ': {
      'icon': Icons.science,
      'levels': ['ມ4', 'ມ5', 'ມ6', 'ມ7'],
    },
    'ພາສາອັງກິດ': {
      'icon': Icons.language,
      'levels': ['ເລີ່ມຕົ້ນ', 'ກາງ', 'ສູງ'],
    },
    'ພາສາຈີນ': {
      'icon': Icons.translate,
      'levels': ['HSK1', 'HSK2', 'HSK3', 'HSK4'],
    },
  };

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
    _slideAnimation =
        Tween<Offset>(begin: const Offset(0, 0.3), end: Offset.zero).animate(
          CurvedAnimation(
            parent: _animationController,
            curve: Curves.easeOutCubic,
          ),
        );
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    _firstNameController.dispose();
    _lastNameController.dispose();
    _studentContactController.dispose();
    _parentsContactController.dispose();
    _schoolController.dispose();
    super.dispose();
  }

  String? _validateRequired(String? value, String fieldName) {
    if (value == null || value.trim().isEmpty) {
      return 'ກະລຸນາປ້ອນ$fieldName';
    }
    return null;
  }

  String? _validatePhone(String? value, String fieldName) {
    if (value == null || value.isEmpty) {
      return 'ກະລຸນາປ້ອນ$fieldName';
    }
    final cleaned = value.replaceAll(RegExp(r'[\s-]'), '');
    if (cleaned.length < 8 || !RegExp(r'^[0-9]+$').hasMatch(cleaned)) {
      return 'ເບີໂທບໍ່ຖືກຕ້ອງ';
    }
    return null;
  }

  Future<void> _handleRegister() async {
    if (_formKey.currentState!.validate()) {
      // Validate dropdown fields
      if (_selectedGender == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('ກະລຸນາເລືອກເພດ'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }
      if (_selectedProvince == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('ກະລຸນາເລືອກແຂວງ'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }
      if (_selectedDistrict == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('ກະລຸນາເລືອກເມືອງ'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }

      // Validate at least one subject is selected
      if (_selectedSubjects.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('ກະລຸນາເລືອກຢ່າງໜ້ອຍ 1 ວິຊາຮຽນ'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }

      setState(() {
        _isLoading = true;
      });

      // Simulate API call
      await Future.delayed(const Duration(seconds: 2));

      if (mounted) {
        setState(() {
          _isLoading = false;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('ລົງທະບຽນສຳເລັດ'),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.all(Radius.circular(10)),
            ),
          ),
        );

        // Navigate back after successful registration
        Navigator.of(context).pop();
      }
    }
  }

  InputDecoration _dropdownDecoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.grey.shade300),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.blue.shade600, width: 2),
      ),
      filled: true,
      fillColor: Colors.grey.shade50,
    );
  }

  Widget _buildSubmitButton() {
    return // Register Button
    SizedBox(
      height: 50,
      child: ElevatedButton(
        onPressed: _isLoading ? null : _handleRegister,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.blue.shade700,
          shadowColor: Colors.black,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: _isLoading
            ? const SizedBox(
                height: 24,
                width: 24,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              )
            : const Text(
                'ລົງທະບຽນ',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isMobile = size.width < 768;
    final isDesktop = ResponsiveHelper.isDesktop(context);
    final titleFontSize = ResponsiveHelper.getResponsiveFontSize(
      context,
      mobile: 26,
      tablet: 30,
      desktop: 32,
    );

    return Scaffold(
      extendBodyBehindAppBar: true,
      body: SingleChildScrollView(
        child: Container(
          padding: ResponsiveHelper.getResponsivePadding(context),
          decoration: BoxDecoration(color: Colors.white),
          child: SafeArea(
            child: Center(
              child: FadeTransition(
                opacity: _fadeAnimation,
                child: SlideTransition(
                  position: _slideAnimation,
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: isDesktop ? 1200 : 700,
                    ),
                    child: Card(
                      elevation: 20,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: Container(
                        padding: EdgeInsets.all(isMobile ? 24.0 : 32.0),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(24),
                        ),
                        child: LayoutBuilder(
                          builder: (context, constraints) {
                            final isWideForm = constraints.maxWidth >= 900;
                            final fieldWidth = isWideForm
                                ? (constraints.maxWidth - 24) / 2
                                : constraints.maxWidth;

                            Widget buildFieldWrapper(Widget child) {
                              return SizedBox(width: fieldWidth, child: child);
                            }

                            final formFields = Wrap(
                              spacing: 16,
                              runSpacing: 20,
                              children: [
                                buildFieldWrapper(
                                  AppTextField(
                                    controller: _firstNameController,
                                    labelText: 'ຊື່',
                                    hintText: 'ປ້ອນຊື່',
                                    prefixIcon: Icons.person,
                                    validator: (value) =>
                                        _validateRequired(value, 'ຊື່'),
                                  ),
                                ),
                                buildFieldWrapper(
                                  AppTextField(
                                    controller: _lastNameController,
                                    labelText: 'ນາມສະກຸນ',
                                    hintText: 'ປ້ອນນາມສະກຸນ',
                                    prefixIcon: Icons.badge,
                                    validator: (value) =>
                                        _validateRequired(value, 'ນາມສະກຸນ'),
                                  ),
                                ),
                                buildFieldWrapper(
                                  DropdownButtonFormField<String>(
                                    value: _selectedGender,
                                    decoration: _dropdownDecoration(
                                      'ເພດ',
                                      Icons.wc,
                                    ),
                                    items: const [
                                      DropdownMenuItem(
                                        value: 'male',
                                        child: Text('ຊາຍ'),
                                      ),
                                      DropdownMenuItem(
                                        value: 'female',
                                        child: Text('ຍິງ'),
                                      ),
                                    ],
                                    onChanged: (value) {
                                      setState(() {
                                        _selectedGender = value;
                                      });
                                    },
                                    validator: (value) {
                                      if (value == null) {
                                        return 'ກະລຸນາເລືອກເພດ';
                                      }
                                      return null;
                                    },
                                  ),
                                ),
                                buildFieldWrapper(
                                  AppTextField(
                                    controller: _studentContactController,
                                    keyboardType: TextInputType.phone,
                                    labelText: 'ເບີໂທນັກຮຽນ',
                                    hintText: '20xxxxxxxx',
                                    prefixIcon: Icons.phone,
                                    validator: (value) =>
                                        _validatePhone(value, 'ເບີໂທນັກຮຽນ'),
                                  ),
                                ),
                                buildFieldWrapper(
                                  AppTextField(
                                    controller: _parentsContactController,
                                    keyboardType: TextInputType.phone,
                                    labelText: 'ເບີໂທພໍ່ແມ່',
                                    hintText: '20xxxxxxxx',
                                    prefixIcon: Icons.phone_android,
                                    validator: (value) =>
                                        _validatePhone(value, 'ເບີໂທພໍ່ແມ່'),
                                  ),
                                ),
                                buildFieldWrapper(
                                  AppTextField(
                                    controller: _schoolController,
                                    labelText: 'ໂຮງຮຽນ',
                                    hintText: 'ປ້ອນຊື່ໂຮງຮຽນ',
                                    prefixIcon: Icons.school,
                                    validator: (value) =>
                                        _validateRequired(value, 'ໂຮງຮຽນ'),
                                  ),
                                ),
                                buildFieldWrapper(
                                  DropdownButtonFormField<String>(
                                    value: _selectedProvince,
                                    decoration: _dropdownDecoration(
                                      'ແຂວງ',
                                      Icons.map,
                                    ),
                                    items: _provinces.map((province) {
                                      return DropdownMenuItem(
                                        value: province,
                                        child: Text(province),
                                      );
                                    }).toList(),
                                    onChanged: (value) {
                                      setState(() {
                                        _selectedProvince = value;
                                        _selectedDistrict = null;
                                      });
                                    },
                                    validator: (value) {
                                      if (value == null) {
                                        return 'ກະລຸນາເລືອກແຂວງ';
                                      }
                                      return null;
                                    },
                                  ),
                                ),
                                buildFieldWrapper(
                                  DropdownButtonFormField<String>(
                                    value: _selectedDistrict,
                                    decoration: _dropdownDecoration(
                                      'ເມືອງ',
                                      Icons.location_city,
                                    ),
                                    items: _districts.map((district) {
                                      return DropdownMenuItem(
                                        value: district,
                                        child: Text(district),
                                      );
                                    }).toList(),
                                    onChanged: _selectedProvince == null
                                        ? null
                                        : (value) {
                                            setState(() {
                                              _selectedDistrict = value;
                                            });
                                          },
                                    validator: (value) {
                                      if (value == null) {
                                        return 'ກະລຸນາເລືອກເມືອງ';
                                      }
                                      return null;
                                    },
                                  ),
                                ),
                                buildFieldWrapper(
                                  DropdownButtonFormField<String>(
                                    value: _selectedDormitory,
                                    decoration: _dropdownDecoration(
                                      'ຫໍພັກ',
                                      Icons.home,
                                    ),
                                    items: _dormitories.map((dormitory) {
                                      return DropdownMenuItem(
                                        value: dormitory,
                                        child: Text(dormitory),
                                      );
                                    }).toList(),
                                    onChanged: (value) {
                                      setState(() {
                                        _selectedDormitory = value;
                                      });
                                    },
                                  ),
                                ),
                                buildFieldWrapper(
                                  DropdownButtonFormField<String>(
                                    value: _selectedScholarship,
                                    decoration: _dropdownDecoration(
                                      'ທຶນ',
                                      Icons.card_giftcard,
                                    ),
                                    items: _scholarships.map((scholarship) {
                                      return DropdownMenuItem(
                                        value: scholarship,
                                        child: Text(scholarship),
                                      );
                                    }).toList(),
                                    onChanged: (value) {
                                      setState(() {
                                        _selectedScholarship = value;
                                      });
                                    },
                                  ),
                                ),
                              ],
                            );

                            final subjectSelection = SubjectSelectionWidget(
                              subjectsData: _subjectsData,
                              selectedSubjects: _selectedSubjects,
                              isLoading: _isLoading,
                              onChanged: (selection) {
                                setState(() {
                                  _selectedSubjects = selection;
                                });
                              },
                            );

                            final formContent = Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(16),
                                  decoration: BoxDecoration(
                                    color: Colors.blue.shade700,
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.people,
                                    size: 48,
                                    color: Colors.white,
                                  ),
                                ),
                                const SizedBox(height: 24),
                                Center(
                                  child: Text(
                                    'ລົງທະບຽນນັກຮຽນ',
                                    style: TextStyle(
                                      fontSize: titleFontSize,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.blue.shade700,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'ກະລຸນາປ້ອນຂໍ້ມູນເພື່ອລົງທະບຽນ',
                                  style: TextStyle(
                                    color: Colors.grey.shade600,
                                    fontSize: 14,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                                const SizedBox(height: 28),
                                Divider(
                                  color: Colors.grey.shade300,
                                  thickness: 1,
                                ),
                                const SizedBox(height: 28),
                                if (isWideForm)
                                  Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Expanded(
                                        flex: 3,
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            formFields,
                                            const SizedBox(height: 12),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(width: 18),
                                      Expanded(
                                        flex: 2,
                                        child: subjectSelection,
                                      ),
                                    ],
                                  )
                                else ...[
                                  formFields,

                                  const SizedBox(height: 20),
                                  subjectSelection,
                                ],
                                const SizedBox(height: 28),
                                _buildSubmitButton(),
                              ],
                            );

                            return Skeletonizer(
                              enabled: _isLoading,
                              child: AbsorbPointer(
                                absorbing: _isLoading,
                                child: Form(key: _formKey, child: formContent),
                              ),
                            );
                          },
                        ),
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

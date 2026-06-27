// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:warsha_app/core/widgets/warsha_logo_widget.dart';

/// EditWorkshopScreen
/// Auto-converted from Figma export.
/// TODO: wire up navigation and API calls.

class EditWorkshopScreen extends StatefulWidget {
  const EditWorkshopScreen({super.key});

  @override
  State<EditWorkshopScreen> createState() => _EditWorkshopScreenState();
}

class _EditWorkshopScreenState extends State<EditWorkshopScreen> {
  late final TextEditingController _workshopNameController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _phoneController;
  late final TextEditingController _addressController;
  late final TextEditingController _autoCarePlusController;
  late final TextEditingController _kingFahdRdAlOlayaController;
  late final TextEditingController _966112345678Controller;

  @override
  void initState() {
    super.initState();
    _workshopNameController = TextEditingController();
    _descriptionController = TextEditingController();
    _phoneController = TextEditingController();
    _addressController = TextEditingController();
    _autoCarePlusController = TextEditingController();
    _kingFahdRdAlOlayaController = TextEditingController();
    _966112345678Controller = TextEditingController();
  }

  @override
  void dispose() {
    super.dispose();
    _workshopNameController.dispose();
    _descriptionController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _autoCarePlusController.dispose();
    _kingFahdRdAlOlayaController.dispose();
    _966112345678Controller.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
          children: [
            Container(
              width: 390,
              height: 844,
              clipBehavior: Clip.antiAlias,
              decoration: ShapeDecoration(
                color: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(44),
                ),
                shadows: [
                  BoxShadow(
                    color: Color(0x3F000000),
                    blurRadius: 50,
                    offset: Offset(0, 25),
                    spreadRadius: -12,
                  ),
                  BoxShadow(
                    color: Color(0x0C000000),
                    blurRadius: 0,
                    offset: Offset(0, 0),
                    spreadRadius: 1,
                  )
                ],
              ),
              child: Stack(
                children: [
                  Positioned(
                    left: 0,
                    top: 0,
                    child: Container(
                      width: 390,
                      height: 844,
                      decoration: BoxDecoration(color: const Color(0xFFF5F5F5)),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.start,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.only(top: 56, left: 24, right: 24),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                                            GestureDetector(
                                  onTap: () => Navigator.of(context).pop(),
                                  child: Container(
                                  width: 40,
                                  height: 40,
                                  decoration: ShapeDecoration(
                                    color: Colors.white,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                    shadows: [
                                      BoxShadow(
                                        color: Color(0x19000000),
                                        blurRadius: 2,
                                        offset: Offset(0, 1),
                                        spreadRadius: -1,
                                      ),
                  BoxShadow(
                                        color: Color(0x19000000),
                                        blurRadius: 3,
                                        offset: Offset(0, 1),
                                        spreadRadius: 0,
                                      )
                                    ],
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    crossAxisAlignment: CrossAxisAlignment.center,
                                    children: [
                                      Container(
                                        width: 20,
                                        height: 20,
                                        clipBehavior: Clip.antiAlias,
                                        decoration: BoxDecoration(),
                                        child: const SizedBox.shrink(),
                                      ),
                                    ],
                                  ),
                                ),
                                ),
                                Column(
                                  mainAxisSize: MainAxisSize.min,
                                  mainAxisAlignment: MainAxisAlignment.start,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Edit Workshop',
                                      style: TextStyle(
                                        color: const Color(0xFF1A1A1A),
                                        fontSize: 17,
                                        fontFamily: 'Inter',
                                        fontWeight: FontWeight.w600,
                                        height: 1.50,
                                      ),
                                    ),
                                  ],
                                ),
                                Container(width: 40, height: 40),
                              ],
                            ),
                          ),
                          Expanded(
                            child: Container(
                              width: double.infinity,
                              padding: const EdgeInsets.only(
                                top: 20,
                                left: 24,
                                right: 24,
                                bottom: 32,
                              ),
                              clipBehavior: Clip.antiAlias,
                              decoration: BoxDecoration(),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                mainAxisAlignment: MainAxisAlignment.start,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    width: 327,
                                    height: 160,
                                    clipBehavior: Clip.antiAlias,
                                    decoration: ShapeDecoration(
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(16),
                                      ),
                                    ),
                                    child: Stack(
                                      children: [
                                        PlaceholderBanner(width: 327.0, height: 160.0),
                                        Positioned(
                                          left: 242.22,
                                          top: 116.50,
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                            decoration: ShapeDecoration(
                                              color: Colors.white.withValues(alpha: 0.90),
                                              shape: RoundedRectangleBorder(
                                                borderRadius: BorderRadius.circular(10),
                                              ),
                                              shadows: [
                                                BoxShadow(
                                                  color: Color(0x19000000),
                                                  blurRadius: 2,
                                                  offset: Offset(0, 1),
                                                  spreadRadius: -1,
                                                ),
                  BoxShadow(
                                                  color: Color(0x19000000),
                                                  blurRadius: 3,
                                                  offset: Offset(0, 1),
                                                  spreadRadius: 0,
                                                )
                                              ],
                                            ),
                                            child: Column(
                                              mainAxisSize: MainAxisSize.min,
                                              mainAxisAlignment: MainAxisAlignment.center,
                                              crossAxisAlignment: CrossAxisAlignment.center,
                                              children: [
                                                Text(
                                                  'Change',
                                                  textAlign: TextAlign.center,
                                                  style: TextStyle(
                                                    color: const Color(0xFF1A1A1A),
                                                    fontSize: 13,
                                                    fontFamily: 'Inter',
                                                    fontWeight: FontWeight.w600,
                                                    height: 1.50,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Container(
                                    width: 342,
                                    padding: const EdgeInsets.only(top: 20),
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      mainAxisAlignment: MainAxisAlignment.start,
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      spacing: 20,
                                      children: [
                                        Container(
                                          width: double.infinity,
                                          child: Column(
                                            mainAxisSize: MainAxisSize.min,
                                            mainAxisAlignment: MainAxisAlignment.start,
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            spacing: 8,
                                            children: [
                                              Container(
                                                width: double.infinity,
                                                child: Column(
                                                  mainAxisSize: MainAxisSize.min,
                                                  mainAxisAlignment: MainAxisAlignment.start,
                                                  crossAxisAlignment: CrossAxisAlignment.start,
                                                  children: [
                                                    Text(
                                                      'Workshop Name',
                                                      style: TextStyle(
                                                        color: const Color(0xFF1A1A1A),
                                                        fontSize: 14,
                                                        fontFamily: 'Inter',
                                                        fontWeight: FontWeight.w500,
                                                        height: 1.50,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                                                                        TextField(
                                                style: const TextStyle(
                                                  fontSize: 15,
                                                  fontFamily: 'Inter',
                                                  color: Color(0xFF1A1A1A),
                                                ),
                                                decoration: InputDecoration(
                                                  hintText: 'AutoCare Plus',
                                                  hintStyle: const TextStyle(color: Color(0xFF9CA3AF)),
                                                  filled: true,
                                                  fillColor: Colors.white,
                                                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                                                  border: OutlineInputBorder(
                                                    borderRadius: BorderRadius.circular(14),
                                                    borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
                                                  ),
                                                  enabledBorder: OutlineInputBorder(
                                                    borderRadius: BorderRadius.circular(14),
                                                    borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
                                                  ),
                                                  focusedBorder: OutlineInputBorder(
                                                    borderRadius: BorderRadius.circular(14),
                                                    borderSide: const BorderSide(color: Color(0xFF2563EB), width: 2),
                                                  ),
                                                )
                                              ),
                                            ],
                                          ),
                                        ),
                                        Container(
                                          width: double.infinity,
                                          child: Column(
                                            mainAxisSize: MainAxisSize.min,
                                            mainAxisAlignment: MainAxisAlignment.start,
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            spacing: 8,
                                            children: [
                                              Container(
                                                width: double.infinity,
                                                child: Column(
                                                  mainAxisSize: MainAxisSize.min,
                                                  mainAxisAlignment: MainAxisAlignment.start,
                                                  crossAxisAlignment: CrossAxisAlignment.start,
                                                  children: [
                                                    Text(
                                                      'Description',
                                                      style: TextStyle(
                                                        color: const Color(0xFF1A1A1A),
                                                        fontSize: 14,
                                                        fontFamily: 'Inter',
                                                        fontWeight: FontWeight.w500,
                                                        height: 1.50,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                              Container(
                                                width: 327,
                                                height: 120,
                                                decoration: ShapeDecoration(
                                                  color: Colors.white,
                                                  shape: RoundedRectangleBorder(
                                                    side: BorderSide(
                                                      width: 1,
                                                      color: const Color(0xFFE5E7EB),
                                                    ),
                                                    borderRadius: BorderRadius.circular(14),
                                                  ),
                                                ),
                                                child: Stack(
                                                  children: [
                                                    Positioned(
                                                      left: 15,
                                                      top: 15,
                                                      child: Container(
                                                        width: 297,
                                                        height: 84,
                                                        clipBehavior: Clip.antiAlias,
                                                        decoration: BoxDecoration(),
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        Container(
                                          width: double.infinity,
                                          child: Column(
                                            mainAxisSize: MainAxisSize.min,
                                            mainAxisAlignment: MainAxisAlignment.start,
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            spacing: 8,
                                            children: [
                                              Container(
                                                width: double.infinity,
                                                child: Column(
                                                  mainAxisSize: MainAxisSize.min,
                                                  mainAxisAlignment: MainAxisAlignment.start,
                                                  crossAxisAlignment: CrossAxisAlignment.start,
                                                  children: [
                                                    Text(
                                                      'Address',
                                                      style: TextStyle(
                                                        color: const Color(0xFF1A1A1A),
                                                        fontSize: 14,
                                                        fontFamily: 'Inter',
                                                        fontWeight: FontWeight.w500,
                                                        height: 1.50,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                                                                        TextField(
                                                style: const TextStyle(
                                                  fontSize: 15,
                                                  fontFamily: 'Inter',
                                                  color: Color(0xFF1A1A1A),
                                                ),
                                                decoration: InputDecoration(
                                                  hintText: 'King Fahd Rd, Al Olaya',
                                                  hintStyle: const TextStyle(color: Color(0xFF9CA3AF)),
                                                  filled: true,
                                                  fillColor: Colors.white,
                                                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                                                  border: OutlineInputBorder(
                                                    borderRadius: BorderRadius.circular(14),
                                                    borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
                                                  ),
                                                  enabledBorder: OutlineInputBorder(
                                                    borderRadius: BorderRadius.circular(14),
                                                    borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
                                                  ),
                                                  focusedBorder: OutlineInputBorder(
                                                    borderRadius: BorderRadius.circular(14),
                                                    borderSide: const BorderSide(color: Color(0xFF2563EB), width: 2),
                                                  ),
                                                )
                                              ),
                                            ],
                                          ),
                                        ),
                                        Container(
                                          width: double.infinity,
                                          child: Column(
                                            mainAxisSize: MainAxisSize.min,
                                            mainAxisAlignment: MainAxisAlignment.start,
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            spacing: 8,
                                            children: [
                                              Container(
                                                width: double.infinity,
                                                child: Column(
                                                  mainAxisSize: MainAxisSize.min,
                                                  mainAxisAlignment: MainAxisAlignment.start,
                                                  crossAxisAlignment: CrossAxisAlignment.start,
                                                  children: [
                                                    Text(
                                                      'Phone Number',
                                                      style: TextStyle(
                                                        color: const Color(0xFF1A1A1A),
                                                        fontSize: 14,
                                                        fontFamily: 'Inter',
                                                        fontWeight: FontWeight.w500,
                                                        height: 1.50,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                                                                        TextField(
                                                style: const TextStyle(
                                                  fontSize: 15,
                                                  fontFamily: 'Inter',
                                                  color: Color(0xFF1A1A1A),
                                                ),
                                                decoration: InputDecoration(
                                                  hintText: '+966 11 234 5678',
                                                  hintStyle: const TextStyle(color: Color(0xFF9CA3AF)),
                                                  filled: true,
                                                  fillColor: Colors.white,
                                                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                                                  border: OutlineInputBorder(
                                                    borderRadius: BorderRadius.circular(14),
                                                    borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
                                                  ),
                                                  enabledBorder: OutlineInputBorder(
                                                    borderRadius: BorderRadius.circular(14),
                                                    borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
                                                  ),
                                                  focusedBorder: OutlineInputBorder(
                                                    borderRadius: BorderRadius.circular(14),
                                                    borderSide: const BorderSide(color: Color(0xFF2563EB), width: 2),
                                                  ),
                                                ),
                                                keyboardType: TextInputType.phone,
                                              ),
                                            ],
                                          ),
                                        ),
                                        Container(
                                          width: double.infinity,
                                          child: Column(
                                            mainAxisSize: MainAxisSize.min,
                                            mainAxisAlignment: MainAxisAlignment.start,
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            spacing: 8,
                                            children: [
                                              Container(
                                                width: double.infinity,
                                                child: Column(
                                                  mainAxisSize: MainAxisSize.min,
                                                  mainAxisAlignment: MainAxisAlignment.start,
                                                  crossAxisAlignment: CrossAxisAlignment.start,
                                                  children: [
                                                    Text(
                                                      'Services Offered',
                                                      style: TextStyle(
                                                        color: const Color(0xFF1A1A1A),
                                                        fontSize: 16,
                                                        fontFamily: 'Inter',
                                                        fontWeight: FontWeight.w600,
                                                        height: 1.50,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                              Container(
                                                width: 327,
                                                height: 174,
                                                child: Stack(
                                                  children: [
                                                    Positioned(
                                                      left: 0,
                                                      top: 0,
                                                      child: Container(
                                                        height: 37.50,
                                                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                                                        decoration: ShapeDecoration(
                                                          color: const Color(0xFF2563EB),
                                                          shape: RoundedRectangleBorder(
                                                            side: BorderSide(
                                                              width: 1,
                                                              color: const Color(0xFF2563EB),
                                                            ),
                                                            borderRadius: BorderRadius.circular(999),
                                                          ),
                                                        ),
                                                        child: Column(
                                                          mainAxisSize: MainAxisSize.min,
                                                          mainAxisAlignment: MainAxisAlignment.start,
                                                          crossAxisAlignment: CrossAxisAlignment.start,
                                                          children: [
                                                            Text(
                                                              'Oil Change',
                                                              style: TextStyle(
                                                                color: Colors.white,
                                                                fontSize: 13,
                                                                fontFamily: 'Inter',
                                                                fontWeight: FontWeight.w600,
                                                                height: 1.50,
                                                              ),
                                                            ),
                                                          ],
                                                        ),
                                                      ),
                                                    ),
                                                    Positioned(
                                                      left: 106.86,
                                                      top: 0,
                                                      child: Container(
                                                        height: 37.50,
                                                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                                                        decoration: ShapeDecoration(
                                                          color: const Color(0xFF2563EB),
                                                          shape: RoundedRectangleBorder(
                                                            side: BorderSide(
                                                              width: 1,
                                                              color: const Color(0xFF2563EB),
                                                            ),
                                                            borderRadius: BorderRadius.circular(999),
                                                          ),
                                                        ),
                                                        child: Column(
                                                          mainAxisSize: MainAxisSize.min,
                                                          mainAxisAlignment: MainAxisAlignment.start,
                                                          crossAxisAlignment: CrossAxisAlignment.start,
                                                          children: [
                                                            Text(
                                                              'Brake Service',
                                                              style: TextStyle(
                                                                color: Colors.white,
                                                                fontSize: 13,
                                                                fontFamily: 'Inter',
                                                                fontWeight: FontWeight.w600,
                                                                height: 1.50,
                                                              ),
                                                            ),
                                                          ],
                                                        ),
                                                      ),
                                                    ),
                                                    Positioned(
                                                      left: 0,
                                                      top: 45.50,
                                                      child: Container(
                                                        height: 37.50,
                                                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                                                        decoration: ShapeDecoration(
                                                          color: Colors.white,
                                                          shape: RoundedRectangleBorder(
                                                            side: BorderSide(
                                                              width: 1,
                                                              color: const Color(0xFFE5E7EB),
                                                            ),
                                                            borderRadius: BorderRadius.circular(999),
                                                          ),
                                                        ),
                                                        child: Column(
                                                          mainAxisSize: MainAxisSize.min,
                                                          mainAxisAlignment: MainAxisAlignment.start,
                                                          crossAxisAlignment: CrossAxisAlignment.start,
                                                          children: [
                                                            Text(
                                                              'Engine Repair',
                                                              style: TextStyle(
                                                                color: const Color(0xFF1A1A1A),
                                                                fontSize: 13,
                                                                fontFamily: 'Inter',
                                                                fontWeight: FontWeight.w500,
                                                                height: 1.50,
                                                              ),
                                                            ),
                                                          ],
                                                        ),
                                                      ),
                                                    ),
                                                    Positioned(
                                                      left: 123.66,
                                                      top: 45.50,
                                                      child: Container(
                                                        height: 37.50,
                                                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                                                        decoration: ShapeDecoration(
                                                          color: const Color(0xFF2563EB),
                                                          shape: RoundedRectangleBorder(
                                                            side: BorderSide(
                                                              width: 1,
                                                              color: const Color(0xFF2563EB),
                                                            ),
                                                            borderRadius: BorderRadius.circular(999),
                                                          ),
                                                        ),
                                                        child: Column(
                                                          mainAxisSize: MainAxisSize.min,
                                                          mainAxisAlignment: MainAxisAlignment.start,
                                                          crossAxisAlignment: CrossAxisAlignment.start,
                                                          children: [
                                                            Text(
                                                              'AC Service',
                                                              style: TextStyle(
                                                                color: Colors.white,
                                                                fontSize: 13,
                                                                fontFamily: 'Inter',
                                                                fontWeight: FontWeight.w600,
                                                                height: 1.50,
                                                              ),
                                                            ),
                                                          ],
                                                        ),
                                                      ),
                                                    ),
                                                    Positioned(
                                                      left: 0,
                                                      top: 91,
                                                      child: Container(
                                                        height: 37.50,
                                                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                                                        decoration: ShapeDecoration(
                                                          color: const Color(0xFF2563EB),
                                                          shape: RoundedRectangleBorder(
                                                            side: BorderSide(
                                                              width: 1,
                                                              color: const Color(0xFF2563EB),
                                                            ),
                                                            borderRadius: BorderRadius.circular(999),
                                                          ),
                                                        ),
                                                        child: Column(
                                                          mainAxisSize: MainAxisSize.min,
                                                          mainAxisAlignment: MainAxisAlignment.start,
                                                          crossAxisAlignment: CrossAxisAlignment.start,
                                                          children: [
                                                            Text(
                                                              'Tire Service',
                                                              style: TextStyle(
                                                                color: Colors.white,
                                                                fontSize: 13,
                                                                fontFamily: 'Inter',
                                                                fontWeight: FontWeight.w600,
                                                                height: 1.50,
                                                              ),
                                                            ),
                                                          ],
                                                        ),
                                                      ),
                                                    ),
                                                    Positioned(
                                                      left: 113.63,
                                                      top: 91,
                                                      child: Container(
                                                        height: 37.50,
                                                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                                                        decoration: ShapeDecoration(
                                                          color: Colors.white,
                                                          shape: RoundedRectangleBorder(
                                                            side: BorderSide(
                                                              width: 1,
                                                              color: const Color(0xFFE5E7EB),
                                                            ),
                                                            borderRadius: BorderRadius.circular(999),
                                                          ),
                                                        ),
                                                        child: Column(
                                                          mainAxisSize: MainAxisSize.min,
                                                          mainAxisAlignment: MainAxisAlignment.start,
                                                          crossAxisAlignment: CrossAxisAlignment.start,
                                                          children: [
                                                            Text(
                                                              'Body Work',
                                                              style: TextStyle(
                                                                color: const Color(0xFF1A1A1A),
                                                                fontSize: 13,
                                                                fontFamily: 'Inter',
                                                                fontWeight: FontWeight.w500,
                                                                height: 1.50,
                                                              ),
                                                            ),
                                                          ],
                                                        ),
                                                      ),
                                                    ),
                                                    Positioned(
                                                      left: 219.83,
                                                      top: 91,
                                                      child: Container(
                                                        height: 37.50,
                                                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                                                        decoration: ShapeDecoration(
                                                          color: Colors.white,
                                                          shape: RoundedRectangleBorder(
                                                            side: BorderSide(
                                                              width: 1,
                                                              color: const Color(0xFFE5E7EB),
                                                            ),
                                                            borderRadius: BorderRadius.circular(999),
                                                          ),
                                                        ),
                                                        child: Column(
                                                          mainAxisSize: MainAxisSize.min,
                                                          mainAxisAlignment: MainAxisAlignment.start,
                                                          crossAxisAlignment: CrossAxisAlignment.start,
                                                          children: [
                                                            Text(
                                                              'Electrical',
                                                              style: TextStyle(
                                                                color: const Color(0xFF1A1A1A),
                                                                fontSize: 13,
                                                                fontFamily: 'Inter',
                                                                fontWeight: FontWeight.w500,
                                                                height: 1.50,
                                                              ),
                                                            ),
                                                          ],
                                                        ),
                                                      ),
                                                    ),
                                                    Positioned(
                                                      left: 0,
                                                      top: 136.50,
                                                      child: Container(
                                                        height: 37.50,
                                                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                                                        decoration: ShapeDecoration(
                                                          color: Colors.white,
                                                          shape: RoundedRectangleBorder(
                                                            side: BorderSide(
                                                              width: 1,
                                                              color: const Color(0xFFE5E7EB),
                                                            ),
                                                            borderRadius: BorderRadius.circular(999),
                                                          ),
                                                        ),
                                                        child: Column(
                                                          mainAxisSize: MainAxisSize.min,
                                                          mainAxisAlignment: MainAxisAlignment.start,
                                                          crossAxisAlignment: CrossAxisAlignment.start,
                                                          children: [
                                                            Text(
                                                              'Transmission',
                                                              style: TextStyle(
                                                                color: const Color(0xFF1A1A1A),
                                                                fontSize: 13,
                                                                fontFamily: 'Inter',
                                                                fontWeight: FontWeight.w500,
                                                                height: 1.50,
                                                              ),
                                                            ),
                                                          ],
                                                        ),
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        Container(
                                          padding: const EdgeInsets.only(top: 8),
                                          child: Column(
                                            mainAxisSize: MainAxisSize.min,
                                            mainAxisAlignment: MainAxisAlignment.start,
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                                                                        GestureDetector(
                                                onTap: () {
                                                  // TODO: handle 'Save Changes'
                                                },
                                                child: Container(
                                                width: 327,
                                                height: 52,
                                                decoration: ShapeDecoration(
                                                  color: const Color(0xFF2563EB),
                                                  shape: RoundedRectangleBorder(
                                                    borderRadius: BorderRadius.circular(14),
                                                  ),
                                                ),
                                                child: Row(
                                                  mainAxisSize: MainAxisSize.min,
                                                  mainAxisAlignment: MainAxisAlignment.center,
                                                  crossAxisAlignment: CrossAxisAlignment.center,
                                                  children: [
                                                    Column(
                                                      mainAxisSize: MainAxisSize.min,
                                                      mainAxisAlignment: MainAxisAlignment.start,
                                                      crossAxisAlignment: CrossAxisAlignment.center,
                                                      children: [
                                                        Text(
                                                          'Save Changes',
                                                          textAlign: TextAlign.center,
                                                          style: TextStyle(
                                                            color: Colors.white,
                                                            fontSize: 16,
                                                            fontFamily: 'Inter',
                                                            fontWeight: FontWeight.w600,
                                                            height: 1.50,
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ],
                                                ),
                                              ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        Container(
                                          width: double.infinity,
                                          child: Column(
                                            mainAxisSize: MainAxisSize.min,
                                            mainAxisAlignment: MainAxisAlignment.start,
                                            crossAxisAlignment: CrossAxisAlignment.center,
                                            children: [
                                              SizedBox(
                                                width: 327,
                                                child: Text(
                                                  'Changes to your workshop will be reviewed by an admin before going live.',
                                                  textAlign: TextAlign.center,
                                                  style: TextStyle(
                                                    color: const Color(0xFF9CA3AF),
                                                    fontSize: 12,
                                                    fontFamily: 'Inter',
                                                    fontWeight: FontWeight.w400,
                                                    height: 1.50,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        Container(
                                          padding: const EdgeInsets.only(bottom: 8),
                                          child: Column(
                                            mainAxisSize: MainAxisSize.min,
                                            mainAxisAlignment: MainAxisAlignment.center,
                                            crossAxisAlignment: CrossAxisAlignment.center,
                                            children: [
                                              Text(
                                                'Delete Workshop',
                                                textAlign: TextAlign.center,
                                                style: TextStyle(
                                                  color: const Color(0xFFEF4444),
                                                  fontSize: 14,
                                                  fontFamily: 'Inter',
                                                  fontWeight: FontWeight.w600,
                                                  height: 1.50,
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
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Positioned(
                    left: 0,
                    top: 0,
                    child: Container(
                      width: 390,
                      height: 48,
                      padding: const EdgeInsets.only(top: 4, left: 28, right: 28),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Column(
                            mainAxisSize: MainAxisSize.min,
                            mainAxisAlignment: MainAxisAlignment.start,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '9:41',
                                style: TextStyle(
                                  color: const Color(0xFF1A1A1A),
                                  fontSize: 15,
                                  fontFamily: 'Inter',
                                  fontWeight: FontWeight.w600,
                                  height: 1.50,
                                ),
                              ),
                            ],
                          ),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            mainAxisAlignment: MainAxisAlignment.start,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            spacing: 6,
                            children: [
                              Container(
                                width: 16,
                                height: 16,
                                clipBehavior: Clip.antiAlias,
                                decoration: BoxDecoration(),
                                child: const SizedBox.shrink(),
                              ),
                              Container(
                                width: 16,
                                height: 16,
                                clipBehavior: Clip.antiAlias,
                                decoration: BoxDecoration(),
                                child: const SizedBox.shrink(),
                              ),
                              Container(
                                width: 20,
                                height: 20,
                                clipBehavior: Clip.antiAlias,
                                decoration: BoxDecoration(),
                                child: const SizedBox.shrink(),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  Positioned(
                    left: 131,
                    top: 8,
                    child: Container(
                      width: 128,
                      height: 28,
                      decoration: ShapeDecoration(
                        color: Colors.black,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(999),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
  }
}
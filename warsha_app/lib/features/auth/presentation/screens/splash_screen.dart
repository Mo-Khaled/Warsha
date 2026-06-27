// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:warsha_app/core/widgets/warsha_logo_widget.dart';

/// SplashScreen
/// Auto-converted from Figma export.
/// TODO: wire up navigation and API calls.

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
          children: [
            Container(
              width: 390,
              height: 844,
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment(0.50, 0.00),
                  radius: 1.20,
                  colors: [const Color(0xFF1C2230), const Color(0xFF14171F), const Color(0xFF0D0F14)],
                ),
              ),
              child: Stack(
                children: [
                  Positioned(
                    left: 35,
                    top: 194.47,
                    child: Container(
                      width: 320,
                      height: 320,
                      decoration: ShapeDecoration(
                        color: const Color(0x4C2563EB),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(999),
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    left: -15,
                    top: -96,
                    child: Container(
                      width: 420,
                      height: 256,
                      decoration: ShapeDecoration(
                        color: Colors.white.withValues(alpha: 0.04),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(999),
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    left: 69.81,
                    top: 299.91,
                    child: Container(
                      width: 250.38,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.start,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        spacing: 20,
                        children: [
                          WarshaLogo(size: 120.0),
                          Column(
                            mainAxisSize: MainAxisSize.min,
                            mainAxisAlignment: MainAxisAlignment.start,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            spacing: 6,
                            children: [
                              Column(
                                mainAxisSize: MainAxisSize.min,
                                mainAxisAlignment: MainAxisAlignment.start,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Warsha',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 32,
                                      fontFamily: 'Inter',
                                      fontWeight: FontWeight.w800,
                                      height: 1,
                                      letterSpacing: -0.96,
                                    ),
                                  ),
                                ],
                              ),
                              Text(
                                '',
                                style: TextStyle(
                                  color: const Color(0xFF9CA3AF),
                                  fontSize: 18,
                                  fontFamily: 'Inter',
                                  fontWeight: FontWeight.w500,
                                  height: 1.40,
                                ),
                              ),
                            ],
                          ),
                          Text(
                            'Your trusted workshop, one tap away.',
                            style: TextStyle(
                              color: const Color(0xFF9CA3AF),
                              fontSize: 14,
                              fontFamily: 'Inter',
                              fontWeight: FontWeight.w400,
                              height: 1.50,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Positioned(
                    left: 0,
                    top: 754,
                    child: Container(
                      width: 390,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.start,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        spacing: 12,
                        children: [
                          Container(
                            width: 112,
                            height: 4,
                            clipBehavior: Clip.antiAlias,
                            decoration: ShapeDecoration(
                              color: Colors.white.withValues(alpha: 0.10),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(999),
                              ),
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              mainAxisAlignment: MainAxisAlignment.start,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  width: 74.66,
                                  height: 4,
                                  decoration: ShapeDecoration(
                                    color: const Color(0xFF2563EB),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Text(
                            'Loading your garage\'85',
                            style: TextStyle(
                              color: const Color(0xFF6B7280),
                              fontSize: 12,
                              fontFamily: 'Inter',
                              fontWeight: FontWeight.w400,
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
        );
  }
}
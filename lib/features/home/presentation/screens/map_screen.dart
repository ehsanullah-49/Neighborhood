import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../../core/theme/app_colors.dart';

class MapScreen extends StatelessWidget {
  const MapScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Map Placeholder
          Container(
            height: double.infinity,
            width: double.infinity,
            decoration: const BoxDecoration(
              image: DecorationImage(
                image: AssetImage('assets/images/map_placeholder.png'), // Placeholder
                fit: BoxFit.cover,
              ),
              color: Colors.grey, // Fallback
            ),
            child: const Center(
              child: Text("Interactive Map Placeholder"),
            ),
          ),
          
          // Pins (Mock)
          const Positioned(
            top: 200,
            left: 150,
            child: _MapPin(icon: Iconsax.verify, color: AppColors.primary),
          ),
          const Positioned(
            top: 400,
            right: 80,
            child: _MapPin(icon: Iconsax.verify, color: AppColors.primary),
          ),
           const Positioned(
            top: 300,
            left: 60,
            child: _MapPin(icon: Iconsax.people, color: AppColors.secondary),
          ),

          // Search Bar on Top
          Positioned(
            top: 50,
            left: 20,
            right: 20,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              height: 50,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(25),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                children: [
                  const Icon(Iconsax.search_normal, color: Colors.grey, size: 20),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      "Search area...",
                      style: GoogleFonts.outfit(color: Colors.grey),
                    ),
                  ),
                  const Icon(Iconsax.setting_4, color: AppColors.primary, size: 20),
                ],
              ),
            ).animate().slideY(begin: -1, end: 0, duration: 500.ms),
          ),

          // Floating Filter Button
          Positioned(
            bottom: 100,
            right: 20,
            child: FloatingActionButton(
              onPressed: () {},
              backgroundColor: Colors.white,
              child: const Icon(Iconsax.layer, color: AppColors.primary),
            ).animate().scale(delay: 500.ms),
          ),
        ],
      ),
    );
  }
}

class _MapPin extends StatelessWidget {
  final IconData icon;
  final Color color;

  const _MapPin({required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 2),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.2),
                blurRadius: 6,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Icon(icon, color: Colors.white, size: 20),
        ),
        Container(
          width: 2,
          height: 10,
          color: color,
        ),
        Container(
          width: 8,
          height: 3,
          decoration: BoxDecoration(
            color: Colors.black.withOpacity(0.3),
            borderRadius: BorderRadius.circular(4),
          ),
        )
      ],
    ).animate().slideY(begin: -0.5, end: 0, curve: Curves.bounceOut);
  }
}

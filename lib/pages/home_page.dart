import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:izin_izin_app/controller/history_controller.dart';
import 'package:izin_izin_app/core/widgets/attendance_history.dart';
import 'package:izin_izin_app/core/widgets/main_card.dart';
import 'package:izin_izin_app/core/widgets/profile_info.dart';
import 'package:izin_izin_app/core/widgets/theme_toggle.dart';
import 'package:izin_izin_app/services/user.services.dart';

class HomePage extends StatelessWidget {
  HomePage({super.key});

  final UserServices userServices = Get.find<UserServices>();
  final HistoryController _historyController = Get.put(HistoryController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: RefreshIndicator(
        onRefresh: () async {
          await _historyController.loadData();
        },
        child: CustomScrollView(
          slivers: [
            // App Bar with gradient
            SliverAppBar(
              floating: true,
              snap: true,
              expandedHeight: 120,
              elevation: 0,
              backgroundColor: Colors.transparent,
              flexibleSpace: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Theme.of(context).colorScheme.primary,
                      Theme.of(context).colorScheme.secondary,
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: const BorderRadius.only(
                    bottomLeft: Radius.circular(30),
                    bottomRight: Radius.circular(30),
                  ),
                ),
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Hello,',
                                  style: TextStyle(
                                    color: Colors.white.withValues(alpha: 0.9),
                                    fontSize: 16,
                                    fontWeight: FontWeight.w400,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  userServices.firestoreUser.value!.displayName,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 24,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                            Row(
                              children: [
                                ThemeToggle(),
                                const SizedBox(width: 8),
                                IconButton(
                                  onPressed: () {
                                    Get.bottomSheet(
                                      ProfileInfo(userServices: userServices),
                                      backgroundColor: Theme.of(context)
                                          .colorScheme
                                          .surface,
                                      shape: const RoundedRectangleBorder(
                                        borderRadius: BorderRadius.only(
                                          topLeft: Radius.circular(24),
                                          topRight: Radius.circular(24),
                                        ),
                                      ),
                                    );
                                  },
                                  icon: const Icon(Icons.person_rounded),
                                  style: IconButton.styleFrom(
                                    backgroundColor: Colors.white.withValues(alpha: 0.2),
                                    foregroundColor: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),

            // Content
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 8),
                    
                    // Main Card
                    MainCard(userServices: userServices),
                    const SizedBox(height: 32),

                    // History Section
                    AttendanceHistory(),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
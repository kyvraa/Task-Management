import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:task_management/common/components/add/add.dart';
import 'package:task_management/common/style/colors/colors.dart';

/// Switches between branches of the navigation shell.
class BottomNav extends StatelessWidget {
 final StatefulNavigationShell shellBranch;

  const BottomNav({Key? key, required this.shellBranch})
      : super(key: key ?? const ValueKey<String>('bottomnav'));
  @override
  Widget build(BuildContext context) {
    return
Scaffold(
      backgroundColor: ColorsApp.body,
      body: shellBranch,
      floatingActionButton: const AddButton() ,
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: BottomAppBar(
        shadowColor: Colors.transparent,
        color: ColorsApp.white,
        shape: const CircularNotchedRectangle(),
        notchMargin: 10.01,
        clipBehavior: Clip.antiAlias,
        child: SizedBox(
          height: 60,
          child: BottomNavigationBar(
            currentIndex: shellBranch.currentIndex,
            onTap: (index) => shellBranch.goBranch(index),
            selectedItemColor: ColorsApp.kPrimary,
            type: BottomNavigationBarType.fixed,
            items: const [
              BottomNavigationBarItem(
                  icon: Icon(LucideIcons.home), label: 'Home'),
              BottomNavigationBarItem(
                  icon: Icon(LucideIcons.barChart2), label: 'Analytics'),
              BottomNavigationBarItem(
                  icon: Icon(LucideIcons.calendar), label: 'Calendar'),
              BottomNavigationBarItem(
                  icon: Icon(LucideIcons.user), label: 'Profile'),
            ],
          ),
        ),
      ),
      resizeToAvoidBottomInset: false,
    );
  }

  }

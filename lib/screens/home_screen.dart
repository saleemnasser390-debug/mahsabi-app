import 'package:flutter/material.dart';
import 'sales_screen.dart';
import 'maintenance_screen.dart';
// بعدين بنضيف هنا باقي الشاشات
// import 'inventory_screen.dart';
// import 'customers_screen.dart';
// import 'settings_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('محاسبي - Mahsabi'),
        centerTitle: true,
        backgroundColor: Colors.blue.shade800,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // ======== البطاقة العلوية - معلومات المحل ========
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Column(
                children: [
                  Text(
                    'أهلاً بك في محاسبي 👋',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 6),
                  Text('مبيعات اليوم: 0 ريال  |  صيانة اليوم: 0 جهاز'),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // ======== هنا أزرار التنقل - هذا هو المكان المهم ========
            Expanded(
              child: GridView.count(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                children: [
                  // 1. زر المبيعات
                  _menuButton(
                    context: context,
                    title: 'المبيعات',
                    icon: Icons.shopping_cart,
                    color: Colors.green,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const SalesScreen(),
                        ),
                      );
                    },
                  ),

                  // 2. زر الصيانة
                  _menuButton(
                    context: context,
                    title: 'الصيانة',
                    icon: Icons.build,
                    color: Colors.teal,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const MaintenanceScreen(),
                        ),
                      );
                    },
                  ),

                  // 3. زر المخزون - لسه ما سويناه
                  _menuButton(
                    context: context,
                    title: 'المخزون',
                    icon: Icons.inventory,
                    color: Colors.orange,
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('شاشة المخزون قريباً...')),
                      );
                    },
                  ),

                  // 4. زر الإعدادات - لسه ما سويناه
                  _menuButton(
                    context: context,
                    title: 'إعدادات المحل',
                    icon: Icons.settings,
                    color: Colors.grey,
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('شاشة الإعدادات قريباً...')),
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ======== دالة الزر - لا تعدل عليها ========
  Widget _menuButton({
    required BuildContext context,
    required String title,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Card(
        elevation: 3,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 40, color: color),
            const SizedBox(height: 10),
            Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'sales_screen.dart';
import 'maintenance_screen.dart';
import 'inventory_screen.dart';
import 'settings_screen.dart';
import 'debts_screen.dart';
import 'app_data.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // نحسب إجمالي المبيعات من الفواتير الحقيقية
  int get totalSales {
    int sum = 0;
    for (var inv in AppData.invoices) {
      // الفاتورة شكلها: "فاتورة #1 - 25000 ريال"
      try {
        final afterDash = inv.split('-')[1].trim();
        final numStr = afterDash.split(' ')[0];
        sum += int.parse(numStr);
      } catch (e) {}
    }
    return sum;
  }

  int get invoiceCount => AppData.invoices.length;
  int get productCount => AppData.inventory.length;
  int get maintenanceCount => AppData.maintenanceList.length;
  int get debtsTotal => AppData.debtsList.fold(0, (s, d) => s + (int.tryParse(d['amount'].toString()) ?? 0));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F7FB),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Row(
          children: [
            Container(
              width: 45, height: 45,
              decoration: BoxDecoration(
                color: Colors.blue.shade800,
                borderRadius: BorderRadius.circular(13),
              ),
              child: const Icon(Icons.store, color: Colors.white),
            ),
            const SizedBox(width: 10),
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('نجم الجملة', style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold, color: Colors.black)),
                Text('أهلاً فيك، نورت المحل 👋', style: TextStyle(fontSize: 12, color: Colors.grey)),
              ],
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings, color: Colors.black54),
            onPressed: () {
              Navigator.push(context, MaterialPageRoute(builder: (_) => const SettingsScreen()));
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // ===== كرت مبيعات اليوم - الآن حقيقي =====
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.blue.shade800, Colors.blue.shade500],
                  begin: Alignment.topRight,
                  end: Alignment.bottomLeft,
                ),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(color: Colors.blue.withOpacity(0.3), blurRadius: 15, offset: const Offset(0, 8)),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('مبيعات اليوم', style: TextStyle(color: Colors.white70, fontSize: 14)),
                  const SizedBox(height: 6),
                  Text(
                    totalSales == 0 ? 'لا توجد مبيعات بعد' : '$totalSales ريال',
                    style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    totalSales == 0 ? 'بيع أول فاتورة وبتظهر هنا' : 'عاش! استمر 💪',
                    style: const TextStyle(color: Colors.white70, fontSize: 13),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      _MiniStat(label: 'فاتورة', value: '$invoiceCount'),
                      const SizedBox(width: 12),
                      _MiniStat(label: 'منتجات', value: '$productCount'),
                      const SizedBox(width: 12),
                      _MiniStat(label: 'صيانة', value: '$maintenanceCount'),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // ===== القائمة =====
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              crossAxisSpacing: 14,
              mainAxisSpacing: 14,
              childAspectRatio: 1.15,
              children: [
                _MenuCard(
                  title: 'المبيعات', subtitle: 'بيع جديد + فاتورة',
                  icon: Icons.point_of_sale, color: Colors.green,
                  onTap: () async {
                    await Navigator.push(context, MaterialPageRoute(builder: (_) => const SalesScreen()));
                    setState(() {}); // تحديث الرئيسية لما ترجع
                  },
                ),
                _MenuCard(
                  title: 'الصيانة', subtitle: 'استلام وتسليم',
                  icon: Icons.build, color: Colors.orange,
                  onTap: () async {
                    await Navigator.push(context, MaterialPageRoute(builder: (_) => const MaintenanceScreen()));
                    setState(() {});
                  },
                ),
                _MenuCard(
                  title: 'المخزون', subtitle: 'البضاعة المتبقية',
                  icon: Icons.inventory_2, color: Colors.purple,
                  onTap: () async {
                    await Navigator.push(context, MaterialPageRoute(builder: (_) => const InventoryScreen()));
                    setState(() {});
                  },
                ),
                _MenuCard(
                  title: 'الديون', subtitle: debtsTotal == 0 ? 'من عليه فلوس؟' : '$debtsTotal ريال',
                  icon: Icons.people, color: Colors.red,
                  onTap: () async {
                    await Navigator.push(context, MaterialPageRoute(builder: (_) => const DebtsScreen()));
                    setState(() {});
                  },
                ),
              ],
            ),
            const SizedBox(height: 16),

            // ===== زر سريع =====
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton.icon(
                onPressed: () async {
                  await Navigator.push(context, MaterialPageRoute(builder: (_) => const SalesScreen()));
                  setState(() {});
                },
                icon: const Icon(Icons.add),
                label: const Text('بيع سريع', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue.shade800,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  final String label; final String value;
  const _MiniStat({required this.label, required this.value});
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), borderRadius: BorderRadius.circular(10)),
      child: Column(children: [
        Text(value, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        Text(label, style: const TextStyle(color: Colors.white70, fontSize: 11)),
      ]),
    );
  }
}

class _MenuCard extends StatelessWidget {
  final String title; final String subtitle; final IconData icon; final Color color;
  final VoidCallback onTap;
  const _MenuCard({required this.title, required this.subtitle, required this.icon, required this.color, required this.onTap});
  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 48, height: 48,
              decoration: BoxDecoration(color: color.withOpacity(0.12), borderRadius: BorderRadius.circular(12)),
              child: Icon(icon, color: color, size: 26),
            ),
            const Spacer(),
            Text(title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
            Text(subtitle, style: const TextStyle(fontSize: 12, color: Colors.grey)),
          ],
        ),
      ),
    );
  }
}

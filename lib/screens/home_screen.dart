ElevatedButton(
  onPressed: () => Navigator.push(
    context,
    MaterialPageRoute(builder: (_) => const SalesScreen()),
  ),
  child: const Text('المبيعات 🛒'),
)

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../features/auth/auth_feature.dart';
import '../features/inventory/inventory_feature.dart';
import '../features/menu/menu_feature.dart';
import '../features/profile/profile_feature.dart';
import '../features/waste/waste_feature.dart';

const green = Color(0xFF176B52);
const canvas = Color(0xFFF5F7F5);

class SmartRefrigeratorApp extends StatelessWidget {
  const SmartRefrigeratorApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Smart Refrigerator',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(seedColor: green, surface: canvas),
      scaffoldBackgroundColor: canvas,
      appBarTheme: const AppBarTheme(backgroundColor: canvas),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
      ),
      cardTheme: CardThemeData(
        color: Colors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),
    ),
    home: const AuthGate(),
  );
}

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) => Consumer<AuthViewModel>(
    builder: (context, auth, _) {
      if (auth.loading) {
        return const Scaffold(body: Center(child: CircularProgressIndicator()));
      }
      return auth.signedIn ? const MainShell() : const LoginScreen();
    },
  );
}

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final username = TextEditingController();
  final password = TextEditingController();
  bool hidePassword = true;

  @override
  void dispose() {
    username.dispose();
    password.dispose();
    super.dispose();
  }

  Future<void> signIn() async {
    await context.read<AuthViewModel>().login(username.text, password.text);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: Consumer<AuthViewModel>(
              builder: (context, auth, _) => Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const _BrandMark(),
                  const SizedBox(height: 34),
                  const Text(
                    'Your fridge, in order.',
                    style: TextStyle(fontSize: 30, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Sign in to manage your food and reduce waste.',
                    style: TextStyle(color: Colors.black54),
                  ),
                  const SizedBox(height: 28),
                  TextField(
                    controller: username,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      labelText: 'Username',
                      prefixIcon: Icon(Icons.person_outline),
                    ),
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: password,
                    obscureText: hidePassword,
                    onSubmitted: (_) => signIn(),
                    decoration: InputDecoration(
                      labelText: 'Password',
                      prefixIcon: const Icon(Icons.lock_outline),
                      suffixIcon: IconButton(
                        onPressed: () =>
                            setState(() => hidePassword = !hidePassword),
                        icon: Icon(
                          hidePassword
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined,
                        ),
                      ),
                    ),
                  ),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: () => _push(context, const ResetScreen()),
                      child: const Text('Forgot password?'),
                    ),
                  ),
                  if (auth.error != null) _ErrorBox(auth.error!),
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: FilledButton(
                      onPressed: auth.loading ? null : signIn,
                      child: auth.loading
                          ? const SizedBox.square(
                              dimension: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Text('Sign in'),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Center(
                    child: TextButton(
                      onPressed: () => _push(context, const RegisterScreen()),
                      child: const Text('New here? Create an account'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});
  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final username = TextEditingController();
  final email = TextEditingController();
  final password = TextEditingController();
  bool busy = false;

  @override
  void dispose() {
    username.dispose();
    email.dispose();
    password.dispose();
    super.dispose();
  }

  Future<void> submit() async {
    setState(() => busy = true);
    final auth = context.read<AuthViewModel>();
    final ok = await auth.register(username.text, email.text, password.text);
    if (!mounted) return;
    setState(() => busy = false);
    if (ok) {
      auth.clearError();
      _toast(context, 'Account created. Sign in to continue.');
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Create account')),
    body: ListView(
      padding: const EdgeInsets.all(24),
      children: [
        const Text(
          'Start with a fresh account',
          style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 20),
        TextField(
          controller: username,
          decoration: const InputDecoration(labelText: 'Username'),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: email,
          keyboardType: TextInputType.emailAddress,
          decoration: const InputDecoration(labelText: 'Email'),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: password,
          obscureText: true,
          decoration: const InputDecoration(labelText: 'Password'),
        ),
        const SizedBox(height: 20),
        Consumer<AuthViewModel>(
          builder: (context, auth, _) => Column(
            children: [
              if (auth.error != null) _ErrorBox(auth.error!),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: FilledButton(
                  onPressed: busy ? null : submit,
                  child: busy
                      ? const CircularProgressIndicator()
                      : const Text('Create account'),
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class ResetScreen extends StatefulWidget {
  const ResetScreen({super.key});
  @override
  State<ResetScreen> createState() => _ResetScreenState();
}

class _ResetScreenState extends State<ResetScreen> {
  final email = TextEditingController();
  final code = TextEditingController();
  final password = TextEditingController();
  bool codeSent = false;
  bool busy = false;

  @override
  void dispose() {
    email.dispose();
    code.dispose();
    password.dispose();
    super.dispose();
  }

  Future<void> submit() async {
    setState(() => busy = true);
    final auth = context.read<AuthViewModel>();
    final ok = codeSent
        ? await auth.resetPassword(email.text, code.text, password.text)
        : await auth.requestReset(email.text);
    if (!mounted) return;
    setState(() => busy = false);
    if (!ok) return;
    if (!codeSent) {
      setState(() => codeSent = true);
      _toast(context, 'If the account exists, a code has been sent.');
    } else {
      _toast(context, 'Password updated. Please sign in.');
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Reset password')),
    body: ListView(
      padding: const EdgeInsets.all(24),
      children: [
        const Text(
          'We’ll email you a one-time code',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        const Text('The code expires after a short time.'),
        const SizedBox(height: 20),
        TextField(
          controller: email,
          keyboardType: TextInputType.emailAddress,
          decoration: const InputDecoration(labelText: 'Email'),
        ),
        if (codeSent) ...[
          const SizedBox(height: 12),
          TextField(
            controller: code,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: 'Email code'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: password,
            obscureText: true,
            decoration: const InputDecoration(labelText: 'New password'),
          ),
        ],
        const SizedBox(height: 18),
        Consumer<AuthViewModel>(
          builder: (context, auth, _) => Column(
            children: [
              if (auth.error != null) _ErrorBox(auth.error!),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: FilledButton(
                  onPressed: busy ? null : submit,
                  child: busy
                      ? const CircularProgressIndicator()
                      : Text(codeSent ? 'Save new password' : 'Send code'),
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class MainShell extends StatefulWidget {
  const MainShell({super.key});
  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int index = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<InventoryViewModel>().load();
      context.read<WasteViewModel>().load();
      context.read<MenuViewModel>().load();
      context.read<ProfileViewModel>().load();
    });
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      OverviewPage(onAddFood: () => setState(() => index = 1)),
      const InventoryPage(),
      const WastePage(),
      const MealsPage(),
      const ProfilePage(),
    ];
    return Scaffold(
      body: SafeArea(child: pages[index]),
      bottomNavigationBar: NavigationBar(
        selectedIndex: index,
        onDestinationSelected: (value) => setState(() => index = value),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.kitchen_outlined),
            selectedIcon: Icon(Icons.kitchen),
            label: 'Food',
          ),
          NavigationDestination(
            icon: Icon(Icons.recycling_outlined),
            selectedIcon: Icon(Icons.recycling),
            label: 'Waste',
          ),
          NavigationDestination(
            icon: Icon(Icons.restaurant_menu),
            label: 'Meals',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}

class OverviewPage extends StatelessWidget {
  const OverviewPage({required this.onAddFood, super.key});
  final VoidCallback onAddFood;

  @override
  Widget build(BuildContext context) => Consumer<InventoryViewModel>(
    builder: (context, vm, _) => RefreshIndicator(
      onRefresh: vm.load,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
        children: [
          const _PageHeading(
            title: 'Good food, less waste',
            subtitle: 'A clear view of what is in your refrigerator.',
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: green,
              borderRadius: BorderRadius.circular(22),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'YOUR INVENTORY',
                  style: TextStyle(
                    color: Colors.white70,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 1,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '${vm.foods.length} items',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '${vm.expiringCount} items expiring soon',
                  style: const TextStyle(color: Colors.white70),
                ),
                const SizedBox(height: 16),
                OutlinedButton.icon(
                  onPressed: onAddFood,
                  icon: const Icon(Icons.add),
                  label: const Text('Add food'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _MetricCard(
                  icon: Icons.kitchen_outlined,
                  value: '${vm.foods.length}',
                  label: 'In stock',
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _MetricCard(
                  icon: Icons.schedule_outlined,
                  value: '${vm.expiringCount}',
                  label: 'Use soon',
                ),
              ),
            ],
          ),
          const SizedBox(height: 22),
          const Text(
            'Coming up',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          if (vm.error != null)
            _ErrorBox(vm.error!)
          else if (vm.foods.isEmpty)
            const _EmptyCard(
              text: 'Your fridge is ready. Add your first food item.',
            )
          else
            ...vm.foods
                .take(4)
                .map((food) => _FoodTile(food: food, compact: true)),
        ],
      ),
    ),
  );
}

class InventoryPage extends StatelessWidget {
  const InventoryPage({super.key});
  @override
  Widget build(BuildContext context) => Consumer<InventoryViewModel>(
    builder: (context, vm, _) => Scaffold(
      appBar: AppBar(
        title: const Text('Food inventory'),
        actions: [
          IconButton(onPressed: vm.load, icon: const Icon(Icons.refresh)),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _addFood(context),
        icon: const Icon(Icons.add),
        label: const Text('Add food'),
      ),
      body: vm.loading && vm.foods.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: vm.load,
              child: vm.foods.isEmpty
                  ? ListView(
                      children: const [
                        SizedBox(height: 100),
                        _EmptyCard(
                          text:
                              'No food recorded yet. Add food with its quantity and unit.',
                        ),
                      ],
                    )
                  : ListView(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 90),
                      children: [
                        if (vm.error != null) _ErrorBox(vm.error!),
                        ...vm.foods.map((food) => _FoodTile(food: food)),
                      ],
                    ),
            ),
    ),
  );
}

class _FoodTile extends StatelessWidget {
  const _FoodTile({required this.food, this.compact = false});
  final FoodItem food;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final days = food.expiryDate.difference(DateTime.now()).inDays;
    final urgent = days <= 2;
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: 14,
          vertical: compact ? 9 : 12,
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: (urgent ? Colors.orange : green).withValues(alpha: .1),
                borderRadius: BorderRadius.circular(13),
              ),
              child: Icon(
                _foodIcon(food.category),
                color: urgent ? Colors.orange : green,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    food.name,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                    ),
                  ),
                  Text(
                    '${_quantity(food.quantity)} ${food.unit} · ${days < 0
                        ? 'Expired'
                        : days == 0
                        ? 'Expires today'
                        : 'Expires in $days days'}',
                    style: TextStyle(
                      color: urgent ? Colors.deepOrange : Colors.black54,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
            if (!compact)
              PopupMenuButton<String>(
                onSelected: (action) => _foodAction(context, food, action),
                itemBuilder: (_) => const [
                  PopupMenuItem(value: 'consume', child: Text('Use some')),
                  PopupMenuItem(value: 'waste', child: Text('Record as waste')),
                  PopupMenuItem(value: 'delete', child: Text('Delete item')),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

class WastePage extends StatelessWidget {
  const WastePage({super.key});
  @override
  Widget build(BuildContext context) => Consumer<WasteViewModel>(
    builder: (context, vm, _) => Scaffold(
      appBar: AppBar(
        title: const Text('Waste history'),
        actions: [
          IconButton(onPressed: vm.load, icon: const Icon(Icons.refresh)),
        ],
      ),
      body: vm.loading && vm.entries.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: vm.load,
              child: vm.entries.isEmpty
                  ? ListView(
                      children: const [
                        SizedBox(height: 100),
                        _EmptyCard(
                          text:
                              'No waste recorded. When food is wasted, it will appear here.',
                        ),
                      ],
                    )
                  : ListView(
                      padding: const EdgeInsets.all(16),
                      children: [
                        if (vm.error != null) _ErrorBox(vm.error!),
                        ...vm.entries.map(
                          (entry) => Card(
                            margin: const EdgeInsets.only(bottom: 10),
                            child: ListTile(
                              leading: const CircleAvatar(
                                backgroundColor: Color(0xFFFFF0E9),
                                child: Icon(
                                  Icons.delete_outline,
                                  color: Colors.deepOrange,
                                ),
                              ),
                              title: Text(
                                entry.name,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              subtitle: Text(
                                '${_quantity(entry.quantity)} ${entry.unit} · ${entry.reason}\n${entry.date.toLocal().toString().split('.').first}',
                              ),
                              isThreeLine: true,
                            ),
                          ),
                        ),
                      ],
                    ),
            ),
    ),
  );
}

class MealsPage extends StatelessWidget {
  const MealsPage({super.key});
  @override
  Widget build(BuildContext context) => Consumer<MenuViewModel>(
    builder: (context, vm, _) => Scaffold(
      appBar: AppBar(
        title: const Text('Meal suggestions'),
        actions: [
          IconButton(onPressed: vm.load, icon: const Icon(Icons.refresh)),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF8E9),
                border: Border.all(color: const Color(0xFFF1D8A8)),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.warning_amber_rounded, color: Color(0xFF9A681E)),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Warning: Menu suggestions and allergy matching are not a guarantee that a meal is safe for someone with an allergy.',
                      style: TextStyle(color: Color(0xFF704D1F), height: 1.4),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: vm.loading && vm.ideas.isEmpty
                ? const Center(child: CircularProgressIndicator())
                : RefreshIndicator(
                    onRefresh: vm.load,
                    child: vm.ideas.isEmpty
                        ? ListView(
                            children: [
                              const SizedBox(height: 100),
                              _EmptyCard(
                                text:
                                    vm.error ??
                                    'Add food to your inventory to get meal suggestions.',
                              ),
                            ],
                          )
                        : ListView(
                            padding: const EdgeInsets.all(16),
                            children: [
                              const Text(
                                'Ideas from what you have',
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 12),
                              ...vm.ideas.map(
                                (idea) => Card(
                                  margin: const EdgeInsets.only(bottom: 12),
                                  child: Padding(
                                    padding: const EdgeInsets.all(16),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            const Icon(
                                              Icons.restaurant,
                                              color: green,
                                            ),
                                            const SizedBox(width: 8),
                                            Expanded(
                                              child: Text(
                                                idea.title,
                                                style: const TextStyle(
                                                  fontSize: 18,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                        if (idea.minutes > 0)
                                          Padding(
                                            padding: const EdgeInsets.only(
                                              top: 6,
                                            ),
                                            child: Text(
                                              '${idea.minutes} min',
                                              style: const TextStyle(
                                                color: Colors.black54,
                                              ),
                                            ),
                                          ),
                                        if (idea.ingredients.isNotEmpty)
                                          Padding(
                                            padding: const EdgeInsets.only(
                                              top: 12,
                                            ),
                                            child: Text(
                                              'Uses: ${idea.ingredients}',
                                            ),
                                          ),
                                        if (idea.steps.isNotEmpty)
                                          Padding(
                                            padding: const EdgeInsets.only(
                                              top: 8,
                                            ),
                                            child: Text(idea.steps),
                                          ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                  ),
          ),
        ],
      ),
    ),
  );
}

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});
  @override
  Widget build(BuildContext context) =>
      Consumer2<ProfileViewModel, AuthViewModel>(
        builder: (context, profile, auth, _) => Scaffold(
          appBar: AppBar(title: const Text('Profile')),
          body: ListView(
            padding: const EdgeInsets.all(18),
            children: [
              Card(
                child: ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: Color(0xFFE6F2ED),
                    child: Icon(Icons.person, color: green),
                  ),
                  title: Text(
                    _displayName(profile.profile, auth.user),
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(
                    profile.profile['email']?.toString() ??
                        auth.user?['username']?.toString() ??
                        '',
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Card(
                child: ListTile(
                  leading: const Icon(Icons.language, color: green),
                  title: const Text('App language'),
                  subtitle: const Text('Choose English or Japanese'),
                  trailing: DropdownButton<String>(
                    value: profile.language == 'ja' ? 'ja' : 'en',
                    items: const [
                      DropdownMenuItem(value: 'en', child: Text('English')),
                      DropdownMenuItem(value: 'ja', child: Text('日本語')),
                    ],
                    onChanged: (value) async {
                      if (value == null) {
                        return;
                      }
                      final ok = await profile.setLanguage(value);
                      if (context.mounted) {
                        _toast(
                          context,
                          ok
                              ? 'Language preference saved'
                              : profile.error ?? 'Could not save language',
                        );
                      }
                    },
                  ),
                ),
              ),
              if (profile.error != null) _ErrorBox(profile.error!),
              const SizedBox(height: 20),
              OutlinedButton.icon(
                onPressed: () => auth.logout(),
                icon: const Icon(Icons.logout),
                label: const Text('Sign out'),
              ),
            ],
          ),
        ),
      );
}

Future<void> _addFood(BuildContext context) async {
  final name = TextEditingController();
  final quantity = TextEditingController(text: '1');
  final unit = TextEditingController(text: 'piece');
  final category = TextEditingController(text: 'Other');
  var expiry = DateTime.now().add(const Duration(days: 7));
  await showDialog<void>(
    context: context,
    builder: (dialogContext) => StatefulBuilder(
      builder: (context, setState) => AlertDialog(
        title: const Text('Add food'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: name,
                decoration: const InputDecoration(labelText: 'Food name'),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: quantity,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: const InputDecoration(labelText: 'Quantity'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: unit,
                      decoration: const InputDecoration(
                        labelText: 'Unit (piece, kg, L)',
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              TextField(
                controller: category,
                decoration: const InputDecoration(labelText: 'Category'),
              ),
              const SizedBox(height: 8),
              TextButton.icon(
                onPressed: () async {
                  final selected = await showDatePicker(
                    context: context,
                    initialDate: expiry,
                    firstDate: DateTime.now().subtract(const Duration(days: 1)),
                    lastDate: DateTime.now().add(const Duration(days: 3650)),
                  );
                  if (selected != null) setState(() => expiry = selected);
                },
                icon: const Icon(Icons.calendar_month),
                label: Text(
                  'Expiry: ${expiry.toIso8601String().split('T').first}',
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () async {
              final amount = double.tryParse(quantity.text);
              if (name.text.trim().isEmpty || amount == null || amount <= 0) {
                _toast(
                  context,
                  'Enter a food name and a quantity greater than zero.',
                );
                return;
              }
              final success = await context.read<InventoryViewModel>().add(
                name: name.text.trim(),
                quantity: amount,
                unit: unit.text.trim().isEmpty ? 'piece' : unit.text.trim(),
                expiry: expiry,
                category: category.text.trim(),
              );
              if (dialogContext.mounted) Navigator.pop(dialogContext);
              if (context.mounted) {
                _toast(context, success ? 'Food added' : 'Could not add food');
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    ),
  );
  name.dispose();
  quantity.dispose();
  unit.dispose();
  category.dispose();
}

Future<void> _foodAction(
  BuildContext context,
  FoodItem food,
  String action,
) async {
  final inventory = context.read<InventoryViewModel>();
  if (action == 'delete') {
    final yes = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: const Text('Delete item?'),
        content: Text('Remove ${food.name} from your inventory?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialog, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (yes == true) {
      final success = await inventory.delete(food.id);
      if (context.mounted) {
        _toast(context, success ? 'Item deleted' : 'Could not delete item');
      }
    }
    return;
  }
  final amount = TextEditingController(text: '1');
  final reason = TextEditingController();
  final isWaste = action == 'waste';
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialog) => AlertDialog(
      title: Text(isWaste ? 'Record food waste' : 'Use some ${food.name}'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('Available: ${_quantity(food.quantity)} ${food.unit}'),
          const SizedBox(height: 12),
          TextField(
            controller: amount,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(labelText: 'Amount in ${food.unit}'),
          ),
          if (isWaste) ...[
            const SizedBox(height: 10),
            TextField(
              controller: reason,
              decoration: const InputDecoration(labelText: 'Reason'),
            ),
          ],
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialog, false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () {
            final value = double.tryParse(amount.text);
            if (value == null || value <= 0 || value > food.quantity) {
              _toast(
                context,
                'Enter an amount up to ${_quantity(food.quantity)} ${food.unit}.',
              );
              return;
            }
            Navigator.pop(dialog, true);
          },
          child: Text(isWaste ? 'Record waste' : 'Use amount'),
        ),
      ],
    ),
  );
  if (confirmed == true) {
    final value = double.parse(amount.text);
    final success = isWaste
        ? await inventory.waste(
            food.id,
            value,
            reason.text.trim().isEmpty ? 'Other' : reason.text.trim(),
          )
        : await inventory.consume(food.id, value);
    if (context.mounted) {
      _toast(
        context,
        success
            ? (isWaste ? 'Waste recorded' : 'Inventory updated')
            : 'Could not update inventory',
      );
    }
  }
  amount.dispose();
  reason.dispose();
}

class _BrandMark extends StatelessWidget {
  const _BrandMark();
  @override
  Widget build(BuildContext context) => Row(
    children: [
      Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          color: green,
          borderRadius: BorderRadius.circular(15),
        ),
        child: const Icon(Icons.kitchen, color: Colors.white),
      ),
      const SizedBox(width: 12),
      const Text(
        'Smart Refrigerator',
        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
      ),
    ],
  );
}

class _PageHeading extends StatelessWidget {
  const _PageHeading({required this.title, required this.subtitle});
  final String title;
  final String subtitle;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        title,
        style: const TextStyle(fontSize: 25, fontWeight: FontWeight.w700),
      ),
      const SizedBox(height: 5),
      Text(subtitle, style: const TextStyle(color: Colors.black54)),
    ],
  );
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.icon,
    required this.value,
    required this.label,
  });
  final IconData icon;
  final String value;
  final String label;
  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: green),
          const SizedBox(height: 12),
          Text(
            value,
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          Text(label, style: const TextStyle(color: Colors.black54)),
        ],
      ),
    ),
  );
}

class _EmptyCard extends StatelessWidget {
  const _EmptyCard({required this.text});
  final String text;
  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          const Icon(Icons.inventory_2_outlined, size: 38, color: green),
          const SizedBox(height: 12),
          Text(
            text,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.black54),
          ),
        ],
      ),
    ),
  );
}

class _ErrorBox extends StatelessWidget {
  const _ErrorBox(this.message);
  final String message;
  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 12),
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: const Color(0xFFFFECE8),
      borderRadius: BorderRadius.circular(12),
    ),
    child: Text(message, style: const TextStyle(color: Color(0xFF9A351E))),
  );
}

IconData _foodIcon(String category) => switch (category.toLowerCase()) {
  'fruit' => Icons.local_grocery_store_outlined,
  'vegetable' || 'vegetables' => Icons.spa_outlined,
  'dairy' => Icons.local_drink_outlined,
  'meat' => Icons.restaurant,
  _ => Icons.lunch_dining_outlined,
};

String _quantity(double value) => value == value.roundToDouble()
    ? value.toInt().toString()
    : value.toString();
String _displayName(Map<String, dynamic> profile, Map<String, dynamic>? user) {
  final name = profile['displayName']?.toString() ?? '';
  return name.isNotEmpty ? name : user?['username']?.toString() ?? 'Account';
}

void _push(BuildContext context, Widget page) =>
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));
void _toast(BuildContext context, String message) =>
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
      );

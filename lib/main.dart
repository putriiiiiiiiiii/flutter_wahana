import 'package:crud_api_sample/api_client.dart';
import 'package:flutter/material.dart';

late Future<List<Data>> futureSongs;

final dataListNotifier = ValueNotifier<DataList>(
  DataList(dataList: List.empty()),
);

final currentPengunjungNotifier = ValueNotifier<Map<String, dynamic>?>(null);
final currentUserNotifier = ValueNotifier<Map<String, dynamic>?>(null);

final ApiClient _apiClient = ApiClient("http://localhost:8000/api");

void main() async {
  await _apiClient.getAll().then((value) {
    if (value != null) {
      dataListNotifier.value = DataList(dataList: value);
    }
  });
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CRUD Demo',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home: ValueListenableBuilder<Map<String, dynamic>?>(
        valueListenable: currentUserNotifier,
        builder: (_, user, __) {
          if (user == null) {
            return const LoginPage();
          }
          return const MyHomePage(title: 'Flutter Demo Home Page');
        },
      ),
    );
  }
}

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  @override
  Widget build(BuildContext context) {
    return const RegisterPengunjungPage();
  }
}

class RegisterPengunjungPage extends StatefulWidget {
  const RegisterPengunjungPage({super.key});

  @override
  State<RegisterPengunjungPage> createState() => _RegisterPengunjungPageState();
}

class _RegisterPengunjungPageState extends State<RegisterPengunjungPage> {
  late TextEditingController namaController;
  late TextEditingController emailController;
  late TextEditingController kontakController;
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    namaController = TextEditingController();
    emailController = TextEditingController();
    kontakController = TextEditingController();
  }

  @override
  void dispose() {
    namaController.dispose();
    emailController.dispose();
    kontakController.dispose();
    super.dispose();
  }

  Future<void> _handleRegister() async {
    if (namaController.text.isEmpty || emailController.text.isEmpty || kontakController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Semua field harus diisi')),
      );
      return;
    }

    setState(() {
      isLoading = true;
    });

    Map<String, dynamic> body = {
      'nama': namaController.text,
      'kontak': kontakController.text,
      'email': emailController.text,
    };

    final resp = await _apiClient.registerPengunjung(body);

    setState(() {
      isLoading = false;
    });

    if (resp != null && resp['success'] == true) {
      currentPengunjungNotifier.value = resp['data'];
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pendaftaran pengunjung berhasil')),
      );
      // Navigate to home page after successful registration
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (context) => const MyHomePage(title: 'Flutter Demo Home Page'),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Gagal mendaftar pengunjung')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Wahana Tiket'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: [
          TextButton.icon(
            onPressed: () {
              _showLoginStaffDialog(context);
            },
            icon: const Icon(Icons.admin_panel_settings, color: Colors.white),
            label: const Text(
              'Staff/Admin',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
      body: Center(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.person_add,
                  size: 80,
                  color: Colors.deepPurple,
                ),
                const SizedBox(height: 32),
                const Text(
                  'Daftar sebagai Pengunjung',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Daftarkan diri Anda untuk memesan tiket wahana',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey,
                  ),
                ),
                const SizedBox(height: 32),
                TextField(
                  controller: namaController,
                  decoration: InputDecoration(
                    labelText: 'Nama Lengkap',
                    hintText: 'Masukkan nama lengkap',
                    prefixIcon: const Icon(Icons.person),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: emailController,
                  decoration: InputDecoration(
                    labelText: 'Email',
                    hintText: 'Masukkan email',
                    prefixIcon: const Icon(Icons.email),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                ),
                keyboardType: TextInputType.emailAddress,
              ),
              const SizedBox(height: 16),
              TextField(
                controller: kontakController,
                decoration: InputDecoration(
                  labelText: 'Nomor Kontak',
                  hintText: 'Masukkan nomor kontak (contoh: 081234567890)',
                  prefixIcon: const Icon(Icons.phone),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                keyboardType: TextInputType.phone,
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: isLoading ? null : _handleRegister,
                  child: isLoading
                      ? const SizedBox(
                          height: 24,
                          width: 24,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                          ),
                        )
                      : const Text('Daftar'),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Setelah mendaftar, Anda dapat langsung memesan tiket wahana',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey,
                ),
              ),
            ],
          ),
        ),
      ),
    ));
  }

  void _showLoginStaffDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return const LoginStaffDialog();
      },
    );
  }
}

class LoginStaffDialog extends StatefulWidget {
  const LoginStaffDialog({super.key});

  @override
  State<LoginStaffDialog> createState() => _LoginStaffDialogState();
}

class _LoginStaffDialogState extends State<LoginStaffDialog> {
  late TextEditingController emailController;
  late TextEditingController passwordController;
  bool isLoading = false;
  bool showPassword = false;

  @override
  void initState() {
    super.initState();
    emailController = TextEditingController();
    passwordController = TextEditingController();
  }

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    if (emailController.text.isEmpty || passwordController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Email dan password harus diisi')),
      );
      return;
    }

    setState(() {
      isLoading = true;
    });

    final response = await _apiClient.login(emailController.text, passwordController.text);

    setState(() {
      isLoading = false;
    });

    if (response != null && response['success'] == true) {
      final userData = response['data']['user'];
      currentUserNotifier.value = userData;
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Login berhasil')),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Login gagal, periksa email dan password')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Login Staff/Admin'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: emailController,
              decoration: InputDecoration(
                labelText: 'Email',
                hintText: 'Masukkan email',
                prefixIcon: const Icon(Icons.email),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              keyboardType: TextInputType.emailAddress,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: passwordController,
              obscureText: !showPassword,
              decoration: InputDecoration(
                labelText: 'Password',
                hintText: 'Masukkan password',
                prefixIcon: const Icon(Icons.lock),
                suffixIcon: IconButton(
                  icon: Icon(
                    showPassword ? Icons.visibility_off : Icons.visibility,
                  ),
                  onPressed: () {
                    setState(() {
                      showPassword = !showPassword;
                    });
                  },
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
            const SizedBox(height: 8),
            const Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Demo: admin@wahana.com / admin123',
                style: TextStyle(fontSize: 11, color: Colors.grey),
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Batal'),
        ),
        ElevatedButton(
          onPressed: isLoading ? null : _handleLogin,
          child: isLoading
              ? const SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                  ),
                )
              : const Text('Login'),
        ),
      ],
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});
  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  Future<void> pesan(BuildContext context, int index) async {
    // Booking flow: ensure pengunjung terdaftar
    if (currentPengunjungNotifier.value == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Silakan daftar sebagai pengunjung terlebih dahulu')),
      );
      return;
    }

    final pengunjung = currentPengunjungNotifier.value;
    if (pengunjung != null) {
      final wahana = dataListNotifier.value.dataList[index].data;
      await showCheckoutScreen(context, wahana, pengunjung, index);
    }
  }

  Future<void> showCheckoutScreen(
    BuildContext context,
    Map<String, dynamic> wahana,
    Map<String, dynamic> pengunjung,
    int wahanaIndex,
  ) async {
    String selectedTipe = 'adult';
    String selectedMetodePembayaran = 'debit';
    int jumlahTiket = 1;

    await showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            final hargaPerTiket = wahana['harga'] ?? 0;
            final totalBayar = hargaPerTiket * jumlahTiket;

            return AlertDialog(
              title: const Text('Checkout Pesanan'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Detail Wahana
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(12.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Detail Wahana',
                              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                            ),
                            const SizedBox(height: 8),
                            Text('Nama: ${wahana['nama'] ?? 'N/A'}'),
                            Text('Harga per tiket: Rp ${hargaPerTiket ?? 0}'),
                            Text('Kapasitas: ${wahana['kapasitas'] ?? 'N/A'}'),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    // Detail Pengunjung
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(12.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Detail Pengunjung',
                              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                            ),
                            const SizedBox(height: 8),
                            Text('Nama: ${pengunjung['nama'] ?? 'N/A'}'),
                            Text('Email: ${pengunjung['email'] ?? 'N/A'}'),
                            Text('Kontak: ${pengunjung['kontak'] ?? 'N/A'}'),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    // Tipe Tiket
                    const Text(
                      'Tipe Tiket:',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    DropdownButton<String>(
                      value: selectedTipe,
                      isExpanded: true,
                      items: const [
                        DropdownMenuItem(value: 'adult', child: Text('Dewasa')),
                        DropdownMenuItem(value: 'child', child: Text('Anak-anak')),
                      ],
                      onChanged: (value) {
                        setState(() {
                          selectedTipe = value ?? 'adult';
                        });
                      },
                    ),
                    const SizedBox(height: 16),
                    // Jumlah Tiket
                    const Text(
                      'Jumlah Tiket:',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    Row(
                      children: [
                        IconButton(
                          onPressed: jumlahTiket > 1
                              ? () {
                                  setState(() {
                                    jumlahTiket--;
                                  });
                                }
                              : null,
                          icon: const Icon(Icons.remove),
                        ),
                        Text(
                          '$jumlahTiket',
                          style: const TextStyle(fontSize: 16),
                        ),
                        IconButton(
                          onPressed: () {
                            setState(() {
                              jumlahTiket++;
                            });
                          },
                          icon: const Icon(Icons.add),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    // Metode Pembayaran
                    const Text(
                      'Metode Pembayaran:',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    DropdownButton<String>(
                      value: selectedMetodePembayaran,
                      isExpanded: true,
                      items: const [
                        DropdownMenuItem(value: 'debit', child: Text('Kartu Debit')),
                        DropdownMenuItem(value: 'kredit', child: Text('Kartu Kredit')),
                        DropdownMenuItem(value: 'transfer', child: Text('Transfer Bank')),
                        DropdownMenuItem(value: 'e-wallet', child: Text('E-Wallet')),
                      ],
                      onChanged: (value) {
                        setState(() {
                          selectedMetodePembayaran = value ?? 'debit';
                        });
                      },
                    ),
                    const SizedBox(height: 24),
                    // Total Bayar
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.blue.shade50,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Total Bayar:',
                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                          ),
                          Text(
                            'Rp $totalBayar',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              color: Colors.blue,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Batal'),
                ),
                ElevatedButton(
                  onPressed: () async {
                    Navigator.pop(context);
                    await _processCheckout(
                      context,
                      pengunjung,
                      wahanaIndex,
                      selectedTipe,
                      selectedMetodePembayaran,
                      totalBayar,
                    );
                  },
                  child: const Text('Lanjutkan Pembayaran'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _processCheckout(
    BuildContext context,
    Map<String, dynamic> pengunjung,
    int wahanaIndex,
    String tipe,
    String metodePembayaran,
    int totalBayar,
  ) async {
    final wahana = dataListNotifier.value.dataList[wahanaIndex].data;

    Map<String, dynamic> ticketBody = {
      'id_pengunjung': pengunjung['id'],
      'id_wahana': int.parse(dataListNotifier.value.dataList[wahanaIndex].key),
      'tipe': tipe,
      'total_bayar': totalBayar,
    };

    final ticketResp = await _apiClient.createTicket(ticketBody);
    if (ticketResp != null && ticketResp['success'] == true) {
      final ticketId = ticketResp['data'] != null ? ticketResp['data']['id'] : null;
      if (ticketId != null) {
        Map<String, dynamic> transaksiBody = {
          'id_tiket': ticketId,
          'metode_pembayaran': metodePembayaran,
          'jumlah_bayar': totalBayar,
        };
        final transResp = await _apiClient.createTransaction(transaksiBody);
        if (transResp != null && transResp['success'] == true) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Pemesanan & pembayaran berhasil')),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Pemesanan berhasil, pembayaran gagal')),
          );
        }
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Gagal membuat tiket')),
      );
    }
  }

  Future<void> showEditWahanaDialog(BuildContext context, int index) async {
    final wahana = dataListNotifier.value.dataList[index].data;
    final wahanaId = int.parse(dataListNotifier.value.dataList[index].key);
    
    final namaController = TextEditingController(text: wahana['nama'] ?? '');
    final kapasitasController = TextEditingController(text: wahana['kapasitas'].toString());
    final hargaController = TextEditingController(text: wahana['harga'].toString());

    await showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Edit Wahana'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: namaController,
                  decoration: const InputDecoration(labelText: 'Nama Wahana'),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: kapasitasController,
                  decoration: const InputDecoration(labelText: 'Kapasitas'),
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: hargaController,
                  decoration: const InputDecoration(labelText: 'Harga'),
                  keyboardType: TextInputType.number,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () async {
                Navigator.pop(context);
                await _processEditWahana(
                  context,
                  wahanaId,
                  namaController.text,
                  int.parse(kapasitasController.text),
                  int.parse(hargaController.text),
                );
              },
              child: const Text('Simpan'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _processEditWahana(
    BuildContext context,
    int wahanaId,
    String nama,
    int kapasitas,
    int harga,
  ) async {
    Map<String, dynamic> body = {
      'nama': nama,
      'kapasitas': kapasitas,
      'harga': harga,
    };

    final response = await _apiClient.updateWahana(wahanaId, body);
    
    if (response != null && response['success'] == true) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Wahana berhasil diperbarui')),
      );
      // Refresh data
      final updatedData = await _apiClient.getAll();
      if (updatedData != null) {
        dataListNotifier.value = DataList(dataList: updatedData);
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Gagal memperbarui wahana')),
      );
    }
  }

  Future<void> deleteWahana(BuildContext context, int index) async {
    final wahanaId = int.parse(dataListNotifier.value.dataList[index].key);

    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Hapus Wahana'),
          content: const Text('Apakah Anda yakin ingin menghapus wahana ini?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Hapus'),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            ),
          ],
        );
      },
    );

    if (confirm == true) {
      final response = await _apiClient.deleteWahana(wahanaId);
      
      if (response != null && response['success'] == true) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Wahana berhasil dihapus')),
        );
        // Refresh data
        final updatedData = await _apiClient.getAll();
        if (updatedData != null) {
          dataListNotifier.value = DataList(dataList: updatedData);
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Gagal menghapus wahana')),
        );
      }
    }
  }

  Future<String?> dialogInputData(
    BuildContext context,
    int id,
  ) async {
    final textFieldController = TextEditingController();

    return showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text("Aksi"),
          content: TextField(
            controller: textFieldController,
          ),
          actions: <Widget>[
            ElevatedButton(
              child: const Text("Batal"),
              onPressed: () => Navigator.pop(context),
            ),
            ElevatedButton(
              child: const Text('OK'),
              onPressed: () => Navigator.pop(context, textFieldController.text),
            ),
          ],
        );
      },
    );
  }

  Future<void> dialogShowTickets(BuildContext context) async {
    final pengunjung = currentPengunjungNotifier.value;
    if (pengunjung == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Silakan daftar pengunjung terlebih dahulu')),
      );
      return;
    }

    final tickets = await _apiClient.getTicketsByPengunjung(pengunjung['id']);
    if (tickets == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Gagal mengambil daftar tiket')),
      );
      return;
    }

    await showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Daftar Tiket'),
          content: SizedBox(
            width: double.maxFinite,
            child: SingleChildScrollView(
              child: Column(
                children: tickets.map<Widget>((t) {
                  final wahana = t['wahana'] ?? {};
                  final peng = t['pengunjung'] ?? {};
                  return Card(
                    child: ListTile(
                      title: Text('Tiket ID: ${t['id'] ?? '-'}'),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Tipe: ${t['tipe'] ?? '-'}'),
                          Text('Total bayar: Rp ${t['total_bayar'] ?? '-'}'),
                          Text('Wahana: ${wahana['nama'] ?? '-'}'),
                          Text('Pengunjung: ${peng['nama'] ?? '-'}'),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
          actions: [
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Tutup'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text(widget.title),
        actions: [
          ValueListenableBuilder<Map<String, dynamic>?>(
            valueListenable: currentUserNotifier,
            builder: (_, user, __) {
              if (user != null && (user['role'] == 'admin' || user['role'] == 'staff')) {
                return PopupMenuButton<String>(
                  icon: const Icon(Icons.admin_panel_settings),
                  onSelected: (value) async {
                    if (value == 'logout') {
                      await _apiClient.logout();
                      currentUserNotifier.value = null;
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Logout berhasil')),
                      );
                    }
                  },
                  itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
                    PopupMenuItem<String>(
                      value: 'info',
                      child: Row(
                        children: [
                          const Icon(Icons.person, size: 20),
                          const SizedBox(width: 8),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(user['name'] ?? 'Unknown'),
                              Text(
                                user['role'] ?? 'user',
                                style: const TextStyle(fontSize: 12, color: Colors.grey),
                              ),
                            ],
                          ),
                        ],
                      ),
                      enabled: false,
                    ),
                    const PopupMenuDivider(),
                    PopupMenuItem<String>(
                      value: 'logout',
                      child: Row(
                        children: const [
                          Icon(Icons.logout, size: 20),
                          SizedBox(width: 8),
                          Text('Logout'),
                        ],
                      ),
                    ),
                  ],
                );
              }
              return SizedBox.shrink();
            },
          ),
          IconButton(
            onPressed: () async {
              await dialogShowTickets(context);
            },
            icon: const Icon(Icons.receipt_long),
            tooltip: 'Lihat Tiket',
          ),
        ],
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            ValueListenableBuilder<DataList>(
              valueListenable: dataListNotifier,
              builder: (_, value, _) {
                return Expanded(
                  child: ListView.builder(
                    shrinkWrap: true,
                    itemCount: value.dataList.length,
                    itemBuilder: (context, index) {
                      final isAdmin = currentUserNotifier.value != null &&
                          (currentUserNotifier.value!['role'] == 'admin' ||
                              currentUserNotifier.value!['role'] == 'staff');

                      return Column(
                        mainAxisSize: MainAxisSize.max,
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: [
                          ListTile(
                            title: Text(value.dataList[index].data['nama'] ?? 'N/A'),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Kapasitas: ${value.dataList[index].data['kapasitas'] ?? 'N/A'}'),
                                Text('Harga: Rp ${value.dataList[index].data['harga'] ?? 'N/A'}'),
                              ],
                            ),
                            trailing: isAdmin
                                ? PopupMenuButton<String>(
                                    onSelected: (value) async {
                                      if (value == 'edit') {
                                        await showEditWahanaDialog(context, index);
                                      } else if (value == 'delete') {
                                        await deleteWahana(context, index);
                                      }
                                    },
                                    itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
                                      PopupMenuItem<String>(
                                        value: 'edit',
                                        child: Row(
                                          children: const [
                                            Icon(Icons.edit, size: 20),
                                            SizedBox(width: 8),
                                            Text('Edit'),
                                          ],
                                        ),
                                      ),
                                      PopupMenuItem<String>(
                                        value: 'delete',
                                        child: Row(
                                          children: const [
                                            Icon(Icons.delete, size: 20, color: Colors.red),
                                            SizedBox(width: 8),
                                            Text('Hapus', style: TextStyle(color: Colors.red)),
                                          ],
                                        ),
                                      ),
                                    ],
                                  )
                                : ElevatedButton.icon(
                                    onPressed: () async {
                                      await pesan(context, index);
                                    },
                                    icon: const Icon(Icons.shopping_cart),
                                    label: const Text('Pesan'),
                                  ),
                          ),
                        ],
                      );
                    },
                  ),
                );
              },
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          dialogInputData(
            context,
            -1,
          ).then((value) {
            if (value != null) {
              Map<String, String> mapNilai = {};
              mapNilai['nama'] = value;

              _apiClient.createItem(mapNilai).then((_) async {
                await _apiClient.getAll().then((value) {
                  dataListNotifier.value = DataList(dataList: value!);
                });
              });
            }
          });
        },
        tooltip: 'Tambahkan',
        child: const Icon(Icons.add),
      ),
    );
  }
}

class Data {
  Data(this.key, this.data);
  final String key;
  final Map<String, dynamic> data;
}

class DataList {
  DataList({required this.dataList});
  final List<Data> dataList;
}

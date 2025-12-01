// Lokasi file: lib/screens/estimasi_panen_page.dart
// KODE FULL (Tanpa Tombol Refresh di AppBar)

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart';
import 'dart:convert';

final supabase = Supabase.instance.client;

class EstimasiPanenPage extends StatefulWidget {
  const EstimasiPanenPage({super.key});

  @override
  State<EstimasiPanenPage> createState() => _EstimasiPanenPageState();
}

class _EstimasiPanenPageState extends State<EstimasiPanenPage> {
  final _beratController = TextEditingController();
  final _hargaController = TextEditingController();
  
  String? _selectedTanaman;
  final List<String> _tanamanList = [
    'Bawang Merah', 
    'Bayam', 
    'Buncis', 
    'Cabai', 
    'Jagung', 
    'Jahe', 
    'Kacang Panjang', 
    'Kacang Tanah', 
    'Kangkung', 
    'Kedelai', 
    'Kentang', 
    'Kunyit', 
    'Labu Siam', 
    'Melon', 
    'Mentimun', 
    'Padi', 
    'Pare', 
    'Pepaya', 
    'Pisang', 
    'Sawi', 
    'Semangka', 
    'Singkong', 
    'Terong', 
    'Tomat', 
    'Ubi Jalar'
  ];

  double _totalIDR = 0;
  double _berat = 0;
  double _harga = 0;

  String _selectedCurrency = 'IDR';
  bool _isFetchingPrice = false; 

  final List<String> _currencyCodes = ['IDR', 'USD', 'EUR', 'JPY', 'CNY', 'MYR', 'SAR', 'SGD'];
  
  Map<String, double> _rates = {
    'IDR': 1.0, 'USD': 0.000064, 'EUR': 0.000059, 'JPY': 0.0096,
    'CNY': 0.00046, 'MYR': 0.00030, 'SAR': 0.00024, 'SGD': 0.000086,
  };

  final Map<String, String> _currencySymbols = {
    'IDR': 'Rp ', 'USD': '\$ ', 'EUR': '€ ', 'JPY': '¥ ', 'CNY': '¥ ', 
    'MYR': 'RM ', 'SAR': '﷼ ', 'SGD': 'S\$ ',
  };

  @override
  void initState() {
    super.initState();
    _fetchExchangeRates();
    _beratController.addListener(_hitungOtomatis);
    _hargaController.addListener(_hitungOtomatis);
  }
  
  @override
  void dispose() {
    _beratController.dispose();
    _hargaController.dispose();
    super.dispose();
  }

  Future<void> _fetchExchangeRates() async {
    try {
      final url = Uri.parse('https://open.er-api.com/v6/latest/IDR');
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (mounted) {
          setState(() {
            for (String code in _currencyCodes) {
              if (code != 'IDR' && data['rates'][code] != null) {
                _rates[code] = (data['rates'][code] as num).toDouble();
              }
            }
          });
        }
      }
    } catch (e) {
      // Silent error
    }
  }

  Future<void> _fetchMarketPrice(String tanamanName) async {
    setState(() => _isFetchingPrice = true);
    try {
      final data = await supabase
          .from('market_prices')
          .select('price_per_kg')
          .eq('commodity_name', tanamanName)
          .maybeSingle();

      if (data != null && mounted) {
        double price = (data['price_per_kg'] as num).toDouble();
        _hargaController.text = price.toStringAsFixed(0);
        _hitungOtomatis();
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Harga pasar $tanamanName: Rp ${_formatRupiah(price)}"),
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 2),
          ),
        );
      } else {
         ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Harga belum tersedia, silakan input manual.")),
        );
      }
    } catch (e) {
      // Error
    } finally {
      if (mounted) setState(() => _isFetchingPrice = false);
    }
  }

  void _hitungOtomatis() {
    double berat = double.tryParse(_beratController.text.replaceAll(',', '.')) ?? 0;
    double harga = double.tryParse(_hargaController.text.replaceAll(',', '.')) ?? 0;

    setState(() {
      _berat = berat;
      _harga = harga;
      _totalIDR = berat * harga;
    });
  }

  String _formatMoney(double idrAmount, String currencyCode) {
    double rate = _rates[currencyCode] ?? 0;
    double convertedValue = idrAmount * rate;
    String symbol = _currencySymbols[currencyCode] ?? '';
    int decimal = (currencyCode == 'IDR' || currencyCode == 'JPY') ? 0 : 2;
    String locale = currencyCode == 'IDR' ? 'id_ID' : 'en_US';

    final format = NumberFormat.currency(
      locale: locale, 
      symbol: symbol, 
      decimalDigits: decimal
    );
    return format.format(convertedValue);
  }
  
  String _formatRupiah(double value) {
    return NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0).format(value);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Estimasi Hasil Panen', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
        // ACTIONS DIHAPUS (Tombol Refresh Hilang)
      ),
      backgroundColor: Colors.white, 
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Pilih Jenis Tanaman", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey),
                borderRadius: BorderRadius.circular(8),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: _selectedTanaman,
                  hint: const Row(children: [Icon(Icons.eco, size: 20, color: Colors.black54), SizedBox(width: 10), Text("Pilih tanaman...")]),
                  isExpanded: true,
                  icon: const Icon(Icons.arrow_drop_down),
                  items: _tanamanList.map((String value) {
                    return DropdownMenuItem<String>(
                      value: value,
                      child: Text(value),
                    );
                  }).toList(),
                  onChanged: (val) {
                    setState(() => _selectedTanaman = val);
                    if (val != null) {
                      _fetchMarketPrice(val);
                    }
                  },
                ),
              ),
            ),
            
            const SizedBox(height: 24),

            const Text("Jumlah Panen", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _beratController,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(
                      hintText: "Masukkan jumlah",
                      prefixIcon: Icon(Icons.shopping_cart_outlined),
                      border: OutlineInputBorder(),
                      contentPadding: EdgeInsets.symmetric(vertical: 0, horizontal: 12),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(color: Colors.grey[200], borderRadius: BorderRadius.circular(8)),
                  child: const Text("kg", style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ],
            ),

            const SizedBox(height: 24),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text("Harga per kg", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                if (_isFetchingPrice) 
                   const Text("Mengambil harga pasar...", style: TextStyle(color: Colors.blue, fontSize: 12, fontStyle: FontStyle.italic))
              ],
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _hargaController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                hintText: "Masukkan harga (Rp)",
                prefixIcon: Icon(Icons.attach_money), 
                border: OutlineInputBorder(),
                contentPadding: EdgeInsets.symmetric(vertical: 0, horizontal: 12),
                helperStyle: TextStyle(fontSize: 10, color: Colors.green),
              ),
            ),

            const SizedBox(height: 40),

            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.green.shade50, 
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.green.shade200),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.calculate, color: Colors.green, size: 28),
                      SizedBox(width: 10),
                      Text("Hasil Kalkulasi", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.green)),
                    ],
                  ),
                  const SizedBox(height: 20),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text("Jumlah", style: TextStyle(color: Colors.grey)),
                          const SizedBox(height: 4),
                          Text("${_berat.toStringAsFixed(0)} kg", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                        ],
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            const Text("Harga/Kg", style: TextStyle(color: Colors.grey)),
                            const SizedBox(height: 4),
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(_formatRupiah(_harga), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  
                  const Divider(height: 30),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text("Total Harga:", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                      
                      const SizedBox(width: 10),

                      Expanded(
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Container(
                              height: 40,
                              padding: const EdgeInsets.symmetric(horizontal: 8),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: Colors.green.shade300),
                              ),
                              child: DropdownButtonHideUnderline(
                                child: DropdownButton<String>(
                                  value: _selectedCurrency,
                                  icon: const Icon(Icons.arrow_drop_down, color: Colors.green),
                                  style: const TextStyle(fontSize: 16, color: Colors.green, fontWeight: FontWeight.bold),
                                  items: _currencyCodes.map((String val) {
                                    return DropdownMenuItem(value: val, child: Text(val));
                                  }).toList(),
                                  onChanged: (val) => setState(() => _selectedCurrency = val!),
                                ),
                              ),
                            ),
                            
                            const SizedBox(width: 12),
                            
                            Expanded(
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: Alignment.centerRight,
                                child: Text(
                                  _formatMoney(_totalIDR, _selectedCurrency),
                                  style: TextStyle(
                                    fontSize: 28, 
                                    fontWeight: FontWeight.bold,
                                    color: Colors.green.shade900,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 50),
          ],
        ),
      ),
    );
  }
}
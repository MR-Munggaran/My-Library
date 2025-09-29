import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:library_mobile/provider/book_provider.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  // Ambil mapping idKategori -> nama_kategori
  Future<Map<String, String>> getKategoriMap() async {
    final snapshot = await FirebaseFirestore.instance
        .collection('categories')
        .get();
    return {
      for (var doc in snapshot.docs)
        doc.id: doc['nama_kategori'] ?? "Tanpa Kategori",
    };
  }

  @override
  Widget build(BuildContext context) {
    final bookProvider = Provider.of<BookProvider>(context);

    final total = bookProvider.totalBooks;
    final sudahDibaca = bookProvider.books
        .where((book) => book.statusBaca.toLowerCase() == "sudah dibaca")
        .length;
    final belumDibaca = total - sudahDibaca;

    // Grouping kategori (pakai ID dulu, nanti diganti nama di FutureBuilder)
    final kategoriMap = <String, int>{};
    for (var book in bookProvider.books) {
      final kategori = book.idKategori.isEmpty
          ? "Tanpa Kategori"
          : book.idKategori;
      kategoriMap[kategori] = (kategoriMap[kategori] ?? 0) + 1;
    }

    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          "My Library",
          style: textTheme.titleLarge?.copyWith(
            color: colorScheme.onPrimary,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        backgroundColor: colorScheme.primary,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Text("Total Buku: $total", style: textTheme.headlineLarge),
            const SizedBox(height: 20),

            // === PIE CHART STATUS BACA ===
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    Text(
                      "Status Baca",
                      style: textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: colorScheme.primary,
                      ),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      height: 200,
                      child: PieChart(
                        PieChartData(
                          sectionsSpace: 2,
                          centerSpaceRadius: 40,
                          sections: [
                            PieChartSectionData(
                              value: sudahDibaca.toDouble(),
                              color: colorScheme.primary,
                              title: "$sudahDibaca\nSelesai",
                              radius: 60,
                              titleStyle: textTheme.labelMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            PieChartSectionData(
                              value: belumDibaca.toDouble(),
                              color: colorScheme.error,
                              title: "$belumDibaca\nBelum",
                              radius: 60,
                              titleStyle: textTheme.labelMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 30),

            // === BAR CHART PER KATEGORI (PAKAI NAMA FIRESTORE) ===
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    Text(
                      "Jumlah Buku per Kategori",
                      style: textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: colorScheme.primary,
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Ganti jadi FutureBuilder
                    FutureBuilder<Map<String, String>>(
                      future: getKategoriMap(),
                      builder: (context, snapshot) {
                        if (!snapshot.hasData) {
                          return const Center(
                            child: CircularProgressIndicator(),
                          );
                        }

                        final kategoriNames = snapshot.data!;

                        return SizedBox(
                          height: 250,
                          child: BarChart(
                            BarChartData(
                              alignment: BarChartAlignment.spaceAround,
                              borderData: FlBorderData(show: false),
                              gridData: FlGridData(show: true),
                              titlesData: FlTitlesData(
                                leftTitles: AxisTitles(
                                  sideTitles: SideTitles(showTitles: true),
                                ),
                                bottomTitles: AxisTitles(
                                  sideTitles: SideTitles(
                                    showTitles: true,
                                    getTitlesWidget: (value, _) {
                                      if (value.toInt() < 0 ||
                                          value.toInt() >= kategoriMap.length) {
                                        return const SizedBox();
                                      }
                                      final kategoriId = kategoriMap.keys
                                          .elementAt(value.toInt());
                                      final namaKategori =
                                          kategoriNames[kategoriId] ??
                                          "Tanpa Kategori";

                                      return Padding(
                                        padding: const EdgeInsets.only(
                                          top: 4.0,
                                        ),
                                        child: Text(
                                          namaKategori.length > 5
                                              ? "${namaKategori.substring(0, 5)}..."
                                              : namaKategori,
                                          style: textTheme.labelSmall,
                                        ),
                                      );
                                    },
                                  ),
                                ),
                                rightTitles: AxisTitles(
                                  sideTitles: SideTitles(showTitles: false),
                                ),
                                topTitles: AxisTitles(
                                  sideTitles: SideTitles(showTitles: false),
                                ),
                              ),
                              barGroups: List.generate(kategoriMap.length, (
                                index,
                              ) {
                                final kategoriId = kategoriMap.keys.elementAt(
                                  index,
                                );
                                final jumlah = kategoriMap[kategoriId]!;
                                return BarChartGroupData(
                                  x: index,
                                  barRods: [
                                    BarChartRodData(
                                      toY: jumlah.toDouble(),
                                      color: colorScheme.secondary,
                                      width: 20,
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                  ],
                                );
                              }),
                            ),
                          ),
                        );
                      },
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
}

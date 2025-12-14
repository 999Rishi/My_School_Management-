import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

class DashboardCharts extends StatelessWidget {
  const DashboardCharts({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const Text(
          'Attendance Overview',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 200,
          child: BarChart(
            BarChartData(
              barGroups: [
                BarChartGroupData(
                  x: 0,
                  barRods: [BarChartRodData(toY: 95, color: Colors.green)],
                ),
                BarChartGroupData(
                  x: 1,
                  barRods: [BarChartRodData(toY: 92, color: Colors.blue)],
                ),
                BarChartGroupData(
                  x: 2,
                  barRods: [BarChartRodData(toY: 88, color: Colors.orange)],
                ),
                BarChartGroupData(
                  x: 3,
                  barRods: [BarChartRodData(toY: 90, color: Colors.purple)],
                ),
              ],
              titlesData: FlTitlesData(
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    getTitlesWidget: (value, meta) {
                      switch (value.toInt()) {
                        case 0:
                          return const Text('Class 1A');
                        case 1:
                          return const Text('Class 2B');
                        case 2:
                          return const Text('Class 3C');
                        case 3:
                          return const Text('Class 4D');
                        default:
                          return const Text('');
                      }
                    },
                  ),
                ),
                leftTitles: AxisTitles(
                  sideTitles: SideTitles(showTitles: true, reservedSize: 40),
                ),
                topTitles: AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
                rightTitles: AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
              ),
              borderData: FlBorderData(show: false),
            ),
          ),
        ),
        const SizedBox(height: 32),
        const Text(
          'Performance Distribution',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 200,
          child: PieChart(
            PieChartData(
              sections: [
                PieChartSectionData(
                  value: 30,
                  title: 'A',
                  color: Colors.green,
                  radius: 50,
                ),
                PieChartSectionData(
                  value: 25,
                  title: 'B',
                  color: Colors.lightGreen,
                  radius: 50,
                ),
                PieChartSectionData(
                  value: 20,
                  title: 'C',
                  color: Colors.yellow,
                  radius: 50,
                ),
                PieChartSectionData(
                  value: 15,
                  title: 'D',
                  color: Colors.orange,
                  radius: 50,
                ),
                PieChartSectionData(
                  value: 10,
                  title: 'F',
                  color: Colors.red,
                  radius: 50,
                ),
              ],
              centerSpaceRadius: 40,
            ),
          ),
        ),
      ],
    );
  }
}

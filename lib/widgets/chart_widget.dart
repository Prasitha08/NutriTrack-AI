import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

class ChartWidget extends StatelessWidget {
  const ChartWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 250,
      child: BarChart(
        BarChartData(
          alignment: BarChartAlignment.spaceAround,
          barGroups: [
            makeGroup(0, 1500),
            makeGroup(1, 1800),
            makeGroup(2, 1700),
            makeGroup(3, 2000),
            makeGroup(4, 1650),
            makeGroup(5, 1900),
            makeGroup(6, 1750),
          ],
        ),
      ),
    );
  }

  BarChartGroupData makeGroup(int x, double y) {
    return BarChartGroupData(
      x: x,
      barRods: [
        BarChartRodData(
          toY: y,
          width: 18,
        )
      ],
    );
  }
}
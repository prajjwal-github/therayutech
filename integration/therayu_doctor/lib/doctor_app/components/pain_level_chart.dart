import 'package:flutter/material.dart';
import 'package:therayu_doctor/utils/colors.dart';

class PainLevelChart extends StatelessWidget {
  const PainLevelChart({super.key});

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final scaleFactor = (screenWidth / 375).clamp(0.8, 1.5);

    return Container(
      padding: EdgeInsets.only(
        left: 19 * scaleFactor,
        right: 22.32 * scaleFactor,
        top: 23 * scaleFactor,
        bottom: 30 * scaleFactor,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Pain Level Chart',
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 18 * scaleFactor,
              fontWeight: FontWeight.w700,
              color: Color(primaryColor),
            ),
          ),
          SizedBox(height: 16 * scaleFactor),
          Container(
            height: 280 * scaleFactor,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16 * scaleFactor),
              boxShadow: [
                BoxShadow(
                  color: const Color.fromARGB(13, 0, 0, 0),
                  blurRadius: 12 * scaleFactor, 
                  spreadRadius: 2 * scaleFactor,
                  offset: Offset(0, 4 * scaleFactor), 
                ),
              ],
            ),

            padding: EdgeInsets.fromLTRB(
              12 * scaleFactor,
              12 * scaleFactor,
              12 * scaleFactor,
              20 * scaleFactor,
            ),
            child: CustomPaint(
              painter: BarChartPainter(scaleFactor: scaleFactor),
              size: Size(double.infinity, 280 * scaleFactor),
            ),
          ),
        ],
      ),
    );
  }
}

class BarChartPainter extends CustomPainter {
  final double scaleFactor;

  BarChartPainter({required this.scaleFactor});

  final List<ChartData> data = [
    ChartData('2-May', 7, const Color(0xFF5b9bd5)),
    ChartData('5-May', 6, const Color(0xFFed7d31)),
    ChartData('10-May', 6, const Color(0xFFa5a5a5)),
    ChartData('15-May', 5, const Color(0xFFffc000)),
    ChartData('21-May', 5, const Color(0xFF4472C4)),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint();
    final textPainter = TextPainter(
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
    );

    final double leftPadding = 12 * scaleFactor;
    final double bottomPadding = 52 * scaleFactor;
    final double topPadding = 30 * scaleFactor;
    final double chartWidth = size.width - leftPadding;
    final double chartHeight = size.height - topPadding - bottomPadding;

    // Chart title
    textPainter.text = TextSpan(
      text: 'Chart Title',
      style: TextStyle(
        color: Color(0xFF595959),
        fontSize: 14 * scaleFactor,
        fontWeight: FontWeight.w500,
      ),
    );
    textPainter.layout();
    textPainter.paint(canvas, Offset((size.width - textPainter.width) / 2, 0));

    // Y-Axis and grid
    final yLabels = [0, 1, 2, 3, 4, 5, 6, 7, 8];
    for (int i = 0; i < yLabels.length; i++) {
      final y = topPadding + chartHeight - (yLabels[i] / 8) * chartHeight;

      textPainter.text = TextSpan(
        text: yLabels[i].toString(),
        style: TextStyle(
          fontSize: 12 * scaleFactor,
          color: Color(0xFF595959),
          fontWeight: FontWeight.w500,
        ),
      );
      textPainter.layout();
      textPainter.paint(
        canvas,
        Offset(
          leftPadding - textPainter.width - (8 * scaleFactor),
          y - (6 * scaleFactor),
        ),
      );

      paint.color = const Color(0xFFD9D9D9);
      paint.strokeWidth = 1;
      canvas.drawLine(Offset(leftPadding, y), Offset(size.width, y), paint);
    }

    // Bars - keeping original proportions
    final barWidth = 42.0 * scaleFactor;
    final spacing = (chartWidth - barWidth * data.length) / (data.length + 1);

    for (int i = 0; i < data.length; i++) {
      final barHeight = (data[i].value / 8) * chartHeight;
      final x = leftPadding + spacing * (i + 1) + barWidth * i;
      final y = topPadding + chartHeight - barHeight;

      paint.color = data[i].color;
      canvas.drawRect(Rect.fromLTWH(x, y, barWidth, barHeight), paint);
    }

    //pain level label
    textPainter.text = TextSpan(
      text: 'Pain Level',
      style: TextStyle(color: Color(0xFF5c5c5c), fontSize: 13 * scaleFactor),
    );
    textPainter.layout();
    textPainter.paint(
      canvas,
      Offset(
        (size.width - textPainter.width) / 2,
        size.height - (43 * scaleFactor),
      ),
    );

    // Legend
    final legendY = size.height - (10 * scaleFactor);
    final double legendSquareSize = 10 * scaleFactor;
    final double gapBetweenSquareAndText = 6 * scaleFactor;
    final double spacingBetweenItems = 16 * scaleFactor;

    // calculate available width for legend
    final double legendPadding = 17 * scaleFactor;
    final double availableWidth = size.width - (2 * legendPadding);

    // calculate individual text widths
    List<double> textWidths = [];
    for (int i = 0; i < data.length; i++) {
      textPainter.text = TextSpan(
        text: data[i].label,
        style: TextStyle(color: Color(0xFF5c5c5c), fontSize: 11 * scaleFactor),
      );
      textPainter.layout();
      textWidths.add(textPainter.width);
    }

    // calculate total width needed
    double totalLegendWidth = 0;
    for (int i = 0; i < data.length; i++) {
      totalLegendWidth +=
          legendSquareSize + gapBetweenSquareAndText + textWidths[i];
      if (i < data.length - 1) totalLegendWidth += spacingBetweenItems;
    }

    // adjust spacing for wide length
    double actualSpacing = spacingBetweenItems;
    if (totalLegendWidth > availableWidth) {
      // maximum possible spacing
      double remainingWidth =
          availableWidth -
          (data.length * (legendSquareSize + gapBetweenSquareAndText)) -
          textWidths.reduce((a, b) => a + b);
      actualSpacing = remainingWidth / (data.length - 1);
      actualSpacing = actualSpacing.clamp(
        8.0 * scaleFactor,
        spacingBetweenItems,
      ); // Minimum 8px spacing scaled
    }

    // recalculate total width with adjusted spacing
    totalLegendWidth = 0;
    for (int i = 0; i < data.length; i++) {
      totalLegendWidth +=
          legendSquareSize + gapBetweenSquareAndText + textWidths[i];
      if (i < data.length - 1) totalLegendWidth += actualSpacing;
    }

    // center horizontally
    double startX = (size.width - totalLegendWidth) / 2;
    double currentX = startX;

    for (int i = 0; i < data.length; i++) {
      // colored square
      paint.color = data[i].color;
      canvas.drawRect(
        Rect.fromLTWH(currentX, legendY, legendSquareSize, legendSquareSize),
        paint,
      );

      // text
      textPainter.text = TextSpan(
        text: data[i].label,
        style: TextStyle(color: Color(0xFF5c5c5c), fontSize: 11 * scaleFactor),
      );
      textPainter.layout();
      textPainter.paint(
        canvas,
        Offset(
          currentX + legendSquareSize + gapBetweenSquareAndText,
          legendY - (1 * scaleFactor),
        ),
      );

      currentX += legendSquareSize + gapBetweenSquareAndText + textWidths[i];
      if (i < data.length - 1) currentX += actualSpacing;
    }
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => true;
}

class ChartData {
  final String label;
  final int value;
  final Color color;

  ChartData(this.label, this.value, this.color);
}

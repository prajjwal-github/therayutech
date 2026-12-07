import 'package:flutter/cupertino.dart';

class Clipper1 extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    Path path = Path();

    path.lineTo(0, size.height - 66); // Updated from -50
    path.quadraticBezierTo(
        size.width / 2, size.height, size.width, size.height - 66); // Updated from -50
    path.lineTo(size.width, 0);

    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) {
    return true;
  }
}

class Clipper2 extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    Path path = Path();

    path.moveTo(size.width / 2, size.height - 33); // Updated from -25
    path.lineTo(size.width / 2, size.height - 33);

    // Bottom curve
    path.quadraticBezierTo(
        size.width / 2 + size.width / 4, size.height - 20, size.width, size.height - 66); // -15 → -20, -50 → -66

    path.lineTo(size.width, size.height - 131); // Updated from -100

    // Upper curve
    path.quadraticBezierTo(
        size.width / 2 + size.width / 4, size.height - 33, size.width / 2, size.height - 33); // -25 → -33

    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) {
    return true;
  }
}

class Clipper3 extends CustomClipper<Path> {
  @override
  // Path getClip(Size size) {
  //   Path path = Path();
  //
  //   path.lineTo(0, size.height - 66);
  //   path.quadraticBezierTo(
  //       66, size.height+66, size.width/8, size.height);
  //   path.quadraticBezierTo(
  //       66, size.height+66, size.width/8, size.height);
  //   path.lineTo(size.width,size.height);
  //   path.lineTo(size.width,0);
  //
  //   return path;
  // }
  Path getClip(Size size) {
    var path = Path();

    // Start from top-left
    path.lineTo(0, size.height - 30);

    // Left curve (small arc)
    path.quadraticBezierTo(
        0, size.height,   // control point
        60, size.height   // end point
    );

    // Bottom middle (straight line across)
    path.lineTo(size.width - 60, size.height);

    // Right curve (mirror of left)
    path.quadraticBezierTo(
        size.width, size.height,      // control point
        size.width, size.height - 30  // end point
    );

    // Close shape at top-right
    path.lineTo(size.width, 0);
    path.close();

    return path;
  }


  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) {
    return true;
  }

}

class SemiCircleClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    Path path = Path();

    // Start from top left
    path.lineTo(0, size.height / 2);

    // Draw a semicircle arc to bottom middle
    path.quadraticBezierTo(
      size.width / 2,
      size.height, // Control point
      size.width,
      size.height / 2, // End point
    );

    // Go to top right
    path.lineTo(size.width, 0);

    // Close the path
    path.close();
    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}

class SemiCircleClipper2 extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    Path path = Path();

    // Start from top left
    path.lineTo(0, size.height / 2);

    // Draw a semicircle arc to bottom middle
    path.quadraticBezierTo(
      size.width / 2,
      3*size.height/4, // Control point
      size.width,
      size.height / 2, // End point
    );

    // Go to top right
    path.lineTo(size.width, 0);

    // Close the path
    path.close();
    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}
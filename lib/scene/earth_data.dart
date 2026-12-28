import 'package:flutter/material.dart';

/// Simplified coastline outlines as [longitude, latitude] degrees.
const List<List<Offset>> kContinents = <List<Offset>>[
  <Offset>[
    Offset(-168, 65), Offset(-155, 71), Offset(-140, 70), Offset(-125, 70),
    Offset(-110, 68), Offset(-95, 68), Offset(-82, 63), Offset(-78, 55),
    Offset(-65, 50), Offset(-55, 47), Offset(-60, 43), Offset(-70, 41),
    Offset(-75, 35), Offset(-81, 25), Offset(-83, 29), Offset(-90, 29),
    Offset(-97, 26), Offset(-97, 18), Offset(-88, 16), Offset(-83, 10),
    Offset(-78, 8), Offset(-82, 15), Offset(-92, 15), Offset(-105, 20),
    Offset(-110, 24), Offset(-117, 32), Offset(-124, 40), Offset(-125, 49),
    Offset(-135, 57), Offset(-150, 60), Offset(-165, 60),
  ],
  <Offset>[
    Offset(-78, 9), Offset(-70, 12), Offset(-60, 10), Offset(-50, 2),
    Offset(-35, -6), Offset(-38, -15), Offset(-43, -23), Offset(-48, -28),
    Offset(-55, -35), Offset(-63, -42), Offset(-68, -55), Offset(-74, -52),
    Offset(-73, -40), Offset(-71, -30), Offset(-70, -18), Offset(-76, -14),
    Offset(-81, -5), Offset(-80, 3),
  ],
  <Offset>[
    Offset(-17, 15), Offset(-10, 30), Offset(0, 35), Offset(10, 37),
    Offset(20, 32), Offset(32, 31), Offset(35, 25), Offset(43, 12),
    Offset(51, 11), Offset(41, -2), Offset(40, -15), Offset(35, -24),
    Offset(25, -34), Offset(18, -34), Offset(12, -18), Offset(9, -2),
    Offset(3, 5), Offset(-8, 5), Offset(-16, 12),
  ],
  <Offset>[
    Offset(-10, 36), Offset(-9, 43), Offset(-2, 43), Offset(-5, 48),
    Offset(2, 51), Offset(8, 54), Offset(10, 57), Offset(5, 60),
    Offset(12, 65), Offset(20, 70), Offset(30, 70), Offset(40, 65),
    Offset(45, 55), Offset(40, 45), Offset(30, 41), Offset(24, 38),
    Offset(16, 40), Offset(12, 44), Offset(5, 43), Offset(-2, 37),
  ],
  <Offset>[
    Offset(40, 65), Offset(55, 70), Offset(75, 73), Offset(95, 75),
    Offset(115, 73), Offset(140, 70), Offset(165, 68), Offset(175, 65),
    Offset(160, 60), Offset(142, 54), Offset(135, 43), Offset(128, 38),
    Offset(122, 31), Offset(120, 22), Offset(110, 20), Offset(105, 10),
    Offset(100, 5), Offset(95, 15), Offset(88, 22), Offset(80, 8),
    Offset(72, 20), Offset(65, 25), Offset(58, 25), Offset(50, 30),
    Offset(45, 38), Offset(40, 45), Offset(45, 55),
  ],
  <Offset>[
    Offset(113, -22), Offset(122, -17), Offset(131, -12), Offset(142, -11),
    Offset(153, -25), Offset(150, -37), Offset(140, -38), Offset(130, -32),
    Offset(115, -34),
  ],
  <Offset>[
    Offset(-52, 60), Offset(-42, 60), Offset(-20, 70), Offset(-22, 82),
    Offset(-45, 83), Offset(-60, 76), Offset(-55, 66),
  ],
];

/// Major city light positions as [longitude, latitude].
const List<Offset> kCityLights = <Offset>[
  Offset(-74, 40.7), Offset(-118, 34), Offset(-87, 41.8), Offset(-99, 19.4),
  Offset(-46.6, -23.5), Offset(-0.1, 51.5), Offset(2.3, 48.8),
  Offset(13.4, 52.5), Offset(37.6, 55.7), Offset(31.2, 30), Offset(3.4, 6.5),
  Offset(55.3, 25.2), Offset(77.2, 28.6), Offset(103.8, 1.3),
  Offset(116.4, 39.9), Offset(121.5, 31.2), Offset(139.7, 35.7),
  Offset(151.2, -33.8), Offset(18.4, -33.9),
];

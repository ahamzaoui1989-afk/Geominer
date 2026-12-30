import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'dart:math';

void main() => runApp(const MaterialApp(home: GeoApp()));

class GeoApp extends StatefulWidget {
  const GeoApp({super.key});
  @override State<GeoApp> createState() => _GeoAppState();
}

class _GeoAppState extends State<GeoApp> {
  LatLng? me;
  String result = "شعل GPS وكليكي على زر التحليل";
  final mines = [
    ["خريبكة","فوسفاط ⚪",32.88,-6.91],
    ["بو عازر","كوبالت 🔵",30.52,-6.85],
    ["إميضر","فضة ⚪",31.32,-5.65],
    ["جبل عوام","رصاص وزنك ⚫",33.65,-5.45],
    ["بليدة","نحاس 🟠",30.35,-6.45],
  ];

  Future<void> analyze() async {
    await Geolocator.requestPermission();
    var pos = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(accuracy: LocationAccuracy.best));
    var near = mines.map((m){
      double d = Geolocator.distanceBetween(pos.latitude,pos.longitude,m[2] as double,m[3] as double)/1000;
      return [m[0],m[1],d];
    }).toList()..sort((a,b)=>(a[2] as double).compareTo(b[2] as double));
    setState(() {
      me = LatLng(pos.latitude, pos.longitude);
      result = "📍 ${pos.latitude.toStringAsFixed(6)}, ${pos.longitude.toStringAsFixed(6)}\n"
        "🎯 دقة GPS: ±${pos.accuracy.toStringAsFixed(0)} متر\n"
        "⬜ منطقة التحليل: 1 كم × 1 كم\n"
        "⛏️ أقرب منطقة معدنية: ${near[0][0]} - ${near[0][1]}\n"
        "📏 المسافة: ${(near[0][2] as double).toStringAsFixed(1)} كم";
    });
  }

  List<LatLng> square1km(LatLng c) {
    double dLat = 0.5 / 111.0;
    double dLng = 0.5 / (111.0 * cos(c.latitude * pi / 180));
    return [LatLng(c.latitude+dLat,c.longitude-dLng),LatLng(c.latitude+dLat,c.longitude+dLng),
            LatLng(c.latitude-dLat,c.longitude+dLng),LatLng(c.latitude-dLat,c.longitude-dLng)];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("GeoMiner - تحليل 1km")),
      body: Column(children: [
        Expanded(child: FlutterMap(
          options: MapOptions(initialCenter: me ?? const LatLng(31.8,-6.5), initialZoom: 13),
          children: [
            TileLayer(urlTemplate: "https://tile.openstreetmap.org/{z}/{x}/{y}.png"),
            if (me != null) PolygonLayer(polygons: [
              Polygon(points: square1km(me!), color: Colors.green.withOpacity(.25),
                      borderColor: Colors.green, borderStrokeWidth: 3)]),
            MarkerLayer(markers: [
              ...mines.map((m)=>Marker(point: LatLng(m[2] as double,m[3] as double),
                child: const Icon(Icons.location_on,color: Colors.orange,size:32))),
              if (me != null) Marker(point: me!,
                child: const Icon(Icons.my_location,color: Colors.red,size:36)),
            ]),
          ])),
        Padding(padding: const EdgeInsets.all(14), child: Text(result)),
        Padding(padding: const EdgeInsets.only(bottom: 18),
          child: ElevatedButton(onPressed: analyze,
            child: const Text("شعل GPS وحلل 1 كيلومتر مربع"))),
      ]));
  }
}

import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'dart:math';

class MapPage extends StatefulWidget{
  const MapPage ({super.key});

  @override
  State<MapPage> createState() => _MapPageState();
}

class _MapPageState extends State<MapPage> {
  Position? _currentPosition;

  //nilai bersarkan ukuran pada peta
  static const double minX = 515000; //sisi kiri peta
  static const double maxX = 535000; //sisi akanan peta
  static const double minY = 9450000; //sisi bawah peta
  static const double maxY = 9470000; //susu atas peta

  //ukuran pada gambar peta
  static const double mapWidth = 2000;
  static const double mapHeight = 1414;

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    _getCurrentLocation();
  }

  Future<void> _getCurrentLocation() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled){
      await Geolocator.openLocationSettings();
      return;
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied){
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) return;
    }

    if (permission == LocationPermission.deniedForever) return;

    Geolocator.getPositionStream().listen((Position position) {
      setState(() {
        _currentPosition = position;
      });
    });
  }

  Offset convertUTMtoPixel(double x, double y) {
        // Konversi koordinat UTM ke posisi pixel dalam gambar
        double px = ((x - minX) / (maxX - minX) * mapWidth);
        double py = mapHeight - ((y - minY) / (maxY - minY)) * mapHeight;
        return Offset(px, py);
      }


  @override
  Widget build(BuildContext context) {
    //titik UTM manual (nanti diganti dari GPS atau CSV)
    double userX = 525000; //nilai UTM X
    double userY = 9460000; //nilai UTM Y

    Offset pixelPos = convertUTMtoPixel(userX, userY);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Peta PG 1"),
        backgroundColor: Colors.green,
      ),
      body: Stack(
        children: [
          //Peta Statis
          Positioned.fill(child: Image.asset('assets/peta_PG1.png', 
          fit: BoxFit.contain,
            ),
          ),
        
        // Posisi Pengguna
        Positioned(
              left: pixelPos.dx, //mapping ke koordinat gambar
              top: pixelPos.dy,  //posisi awal
              child:  const Icon(Icons.location_on, color: Colors.red, size: 40),
          ),

        // Info Lokasi
        Positioned (
          bottom: 20, left: 20, child: Container (
            padding: const EdgeInsets.all(8),
            color: Colors.white.withOpacity(0.8),
            child: Text(
              _currentPosition == null
                ? "Mencari lokasi..."
                : "Lat: ${_currentPosition!.latitude}, Lng: ${_currentPosition!.longitude}",
                style: const TextStyle(fontSize: 14),
            ),
            ),
          ),
        ],
      )    
    );
  }
}
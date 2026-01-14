import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';
import 'package:geocoding/geocoding.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:zero_pin/components/color.dart';

class ComponentFakeGPS extends StatefulWidget {
  final Function(bool) onFakeGpsStatusChanged;
  const ComponentFakeGPS({super.key, required this.onFakeGpsStatusChanged});
  @override
  State<ComponentFakeGPS> createState() => _ComponentFakeGPSState();
}

class _ComponentFakeGPSState extends State<ComponentFakeGPS> {
  LatLng? _currentPosition;
  String _currentAddress = "Belum ada lokasi";

  LatLng? _selectedPosition;

  final TextEditingController _latLngController = TextEditingController();
  final MapController _mapController = MapController();

  bool _isFakeGpsActive = false;

  @override
  void initState() {
    super.initState();
    _getCurrentLocation();
  }

  void _searchByLatLng() {
    String input = _latLngController.text.trim();

    if (input.isEmpty) return;

    try {
      List<String> parts = input.split(',');

      if (parts.length != 2) throw Exception("Format salah");

      double lat = double.parse(parts[0].trim());
      double lng = double.parse(parts[1].trim());

      LatLng target = LatLng(lat, lng);

      setState(() {
        _selectedPosition = target;
      });
      _mapController.move(target, 15);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Format salah. Gunakan: -6.20113, 106.79275"),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _getCurrentLocation() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) return;
    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) return;
    }
    if (permission == LocationPermission.deniedForever) return;
    Position position = await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );
    LatLng latLng = LatLng(position.latitude, position.longitude);
    setState(() {
      _currentPosition = latLng;
      _selectedPosition = latLng;
    });
    _mapController.move(latLng, 15); // ✅ Map ikut geser
    _getAddressFromLatLng(latLng);
  }

  Future<void> _getAddressFromLatLng(LatLng latLng) async {
    try {
      List<Placemark> placemarks = await placemarkFromCoordinates(
        latLng.latitude,
        latLng.longitude,
      );
      if (placemarks.isNotEmpty) {
        Placemark place = placemarks.first;

        String address =
            "${place.street}, ${place.subLocality}, ${place.locality}, ${place.administrativeArea}, ${place.country}";

        setState(() {
          _currentAddress = address;
        });
      }
    } catch (e) {
      setState(() {
        _currentAddress = "Gagal mendapatkan alamat";
      });
    }
  }

  void _applyFakeLocation() {
    setState(() {
      _currentPosition = _selectedPosition;
      _isFakeGpsActive = true;
    });
    widget.onFakeGpsStatusChanged(true);
    _mapController.move(_selectedPosition!, 15);
    _getAddressFromLatLng(_selectedPosition!);
    AwesomeDialog(
      context: context,
      dialogType: DialogType.success,
      animType: AnimType.scale,
      title: 'Berhasil',
      desc: 'Fake GPS telah diaktifkan!',
      btnOkText: 'OK',
      btnOkColor: Colors.teal,
      btnOkOnPress: () {},
    ).show();
  }

  void _confirmSetFakeLocation() {
    if (_selectedPosition == null) return;
    AwesomeDialog(
      context: context,
      dialogType: DialogType.question,
      animType: AnimType.scale,
      title: 'Konfirmasi',
      desc: 'Yakin ingin pasang lokasi ini?',
      btnCancelText: 'Batal',
      btnOkText: 'Ya, Pasang',
      btnOkColor: Colors.teal,
      btnCancelOnPress: () {},
      btnOkOnPress: () {
        _applyFakeLocation();
      },
    ).show();
  }

  Future<void> _disableFakeGps() async {
    await _getCurrentLocation();
    setState(() {
      _isFakeGpsActive = false;
    });

    widget.onFakeGpsStatusChanged(false);

    AwesomeDialog(
      context: context,
      dialogType: DialogType.success,
      animType: AnimType.scale,
      title: 'Berhasil',
      desc: 'Fake GPS berhasil dimatikan!',
      btnOkText: 'OK',
      btnOkColor: Colors.red,
      btnOkOnPress: () {},
    ).show();
  }

  void _confirmDisableFakeGps() {
    if (!_isFakeGpsActive) {
      AwesomeDialog(
        context: context,
        dialogType: DialogType.warning,
        animType: AnimType.scale,
        title: 'Info',
        desc: 'Fake GPS belum diaktifkan',
        btnOkText: 'OK',
        btnOkColor: Colors.orange,
        btnOkOnPress: () {},
      ).show();
      return;
    }
    AwesomeDialog(
      context: context,
      dialogType: DialogType.question,
      animType: AnimType.scale,
      title: 'Konfirmasi',
      desc: 'Yakin ingin mematikan Fake GPS?',
      btnCancelText: 'Batal',
      btnOkText: 'Ya, Matikan',
      btnOkColor: Colors.red,
      btnCancelOnPress: () {},
      btnOkOnPress: () {
        _disableFakeGps();
      },
    ).show();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          margin: const EdgeInsets.only(left: 10, top: 30),
          child: const Text(
            "Lokasi saat ini:",
            style: TextStyle(
              fontSize: 16,
              color: whiteColor,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        Container(
          padding: const EdgeInsets.all(10),
          margin: const EdgeInsets.only(left: 15, right: 15, top: 10),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _currentPosition != null
                    ? "[${_currentPosition!.latitude.toStringAsFixed(5)}, ${_currentPosition!.longitude.toStringAsFixed(5)}]"
                    : "Belum ada koordinat",
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                _currentAddress,
                textAlign: TextAlign.start,
                style: const TextStyle(fontSize: 13),
              ),
            ],
          ),
        ),
        Container(
          margin: const EdgeInsets.only(top: 10, left: 15),
          child: ElevatedButton(
            onPressed: _getCurrentLocation,
            style: ElevatedButton.styleFrom(
              backgroundColor: primaryColor,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: const Text(
              "Cari Lokasi Sekarang",
              style: TextStyle(
                fontSize: 14,
                color: whiteColor,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
        Container(
          margin: const EdgeInsets.only(left: 10, bottom: 10, top: 20),
          child: const Text(
            "Cari Koordinat Lokasi (Latitude, Longitude):",
            style: TextStyle(
              fontSize: 14,
              color: whiteColor,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        Container(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                margin: const EdgeInsets.only(right: 15, left: 15),
                child: TextField(
                  maxLines: null,
                  autofocus: false,
                  textAlign: TextAlign.start,
                  cursorColor: primaryColor,
                  controller: _latLngController,
                  keyboardType: TextInputType.text,
                  scrollPhysics: const ScrollPhysics(),
                  style: TextStyle(
                    fontSize: 15,
                    color: whiteColor,
                    fontWeight: FontWeight.bold,
                  ),
                  decoration: InputDecoration(
                    hoverColor: whiteColor,
                    alignLabelWithHint: true,
                    label: const Text('contoh: -1.12345, 123.12345'),
                    labelStyle: TextStyle(
                      fontSize: 15,
                      color: whiteColor,
                      fontWeight: FontWeight.bold,
                    ),
                    prefixIcon: const Icon(Icons.search),
                    prefixIconColor: primaryColor,
                    border: OutlineInputBorder(
                      borderSide: BorderSide(color: whiteColor, width: 3),
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  onSubmitted: (value) => _searchByLatLng(),
                ),
              ),
              Container(
                margin: const EdgeInsets.only(top: 10, left: 15),
                child: ElevatedButton(
                  onPressed: _searchByLatLng,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryColor,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: Text(
                    "Termukan Koordinat",
                    style: TextStyle(
                      fontSize: 14,
                      color: whiteColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        Container(
          margin: const EdgeInsets.only(left: 10, bottom: 15, top: 20),
          child: const Text(
            "Pilih Peta:",
            style: TextStyle(
              fontSize: 14,
              color: whiteColor,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        Container(
          height: 400,
          margin: const EdgeInsets.only(left: 15, right: 15),
          decoration: BoxDecoration(
            color: whiteColor,
            borderRadius: BorderRadius.circular(20),
          ),
          child: _selectedPosition == null
              ? const Center(child: CircularProgressIndicator())
              : Stack(
                  children: [
                    FlutterMap(
                      mapController: _mapController,
                      options: MapOptions(
                        initialCenter: _selectedPosition!,
                        initialZoom: 15,
                        onPositionChanged: (position, hasGesture) {
                          if (hasGesture) {
                            setState(() {
                              _selectedPosition = position.center;
                            });
                          }
                        },
                      ),
                      children: [
                        TileLayer(
                          urlTemplate:
                              "https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png",
                          subdomains: const ['a', 'b', 'c'],
                        ),
                        MarkerLayer(
                          markers: [
                            Marker(
                              point: _selectedPosition!,
                              width: 40,
                              height: 40,
                              child: const Icon(
                                Icons.location_pin,
                                size: 40,
                                color: Colors.red,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    Positioned(
                      top: 10,
                      left: 10,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.black,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          _selectedPosition != null
                              ? "Lat: ${_selectedPosition!.latitude.toStringAsFixed(5)}\n"
                                    "Lng: ${_selectedPosition!.longitude.toStringAsFixed(5)}"
                              : "Lat: -\nLng: -",
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
        ),
        Container(
          alignment: Alignment.center,
          margin: const EdgeInsets.only(
            left: 15,
            right: 15,
            top: 15,
            bottom: 30,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              Container(
                width: 300,
                decoration: BoxDecoration(
                  color: primaryColor,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: TextButton(
                  onPressed: _confirmSetFakeLocation,
                  child: Text(
                    "SET LOKASI",
                    style: TextStyle(
                      fontSize: 14,
                      color: whiteColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              Container(
                alignment: Alignment.center,
                margin: const EdgeInsets.only(top: 5),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Container(
                      child: Icon(
                        Icons.power_settings_new_rounded,
                        size: 30,
                        color: Colors.red,
                      ),
                    ),
                    Container(
                      child: TextButton(
                        onPressed: _confirmDisableFakeGps,
                        child: Text(
                          "Matikan Fake GPS",
                          style: TextStyle(
                            fontSize: 15,
                            color: whiteColor,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

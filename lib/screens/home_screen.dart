import 'package:flutter/material.dart';
import 'package:zero_pin/components/color.dart';
import 'package:zero_pin/screens/components/component_fake_gps.dart'
    show ComponentFakeGPS;

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});
  static String routes = '/home';

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: HomeScreenBody());
  }
}

class HomeScreenBody extends StatefulWidget {
  const HomeScreenBody({super.key});

  @override
  State<HomeScreenBody> createState() => _HomeScreenBodyState();
}

class _HomeScreenBodyState extends State<HomeScreenBody> {
  bool _isFakeGpsActive = false;

  void _onFakeGpsStatusChanged(bool status) {
    setState(() {
      _isFakeGpsActive = status;
    });
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      shrinkWrap: true,
      physics: const ScrollPhysics(),
      children: <Widget>[
        Container(
          margin: const EdgeInsets.only(left: 15, right: 15),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                margin: const EdgeInsets.only(top: 20),
                child: Row(
                  children: [
                    Container(
                      margin: const EdgeInsets.only(right: 10),
                      child: Image.asset(
                        'assets/images/logos.png',
                        height: 35,
                        fit: BoxFit.cover,
                      ),
                    ),
                    Text(
                      "Zero PIN",
                      style: TextStyle(
                        fontSize: 14,
                        color: whiteColor,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                margin: const EdgeInsets.only(top: 10),
                child: Icon(
                  Icons.power_settings_new_rounded,
                  size: 35,
                  color: _isFakeGpsActive ? Colors.teal : Colors.red,
                ),
              ),
            ],
          ),
        ),
        ComponentFakeGPS(onFakeGpsStatusChanged: _onFakeGpsStatusChanged),
      ],
    );
  }
}

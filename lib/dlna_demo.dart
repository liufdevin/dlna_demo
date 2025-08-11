import 'package:flutter/material.dart';
import 'package:dlna_dart/dlna.dart';
import 'dart:async';
import 'device_control_page.dart';
class DLNADevicePage extends StatefulWidget {
  @override
  _DLNADevicePageState createState() => _DLNADevicePageState();
}

class _DLNADevicePageState extends State<DLNADevicePage> {
  final DLNAManager _manager = DLNAManager();
  final List<DLNADevice> _devices = [];
  StreamSubscription? _subscription;

  @override
  void initState() {
    super.initState();
    _startSearch();
  }

  void _startSearch() async {
    final m = await _manager.start();

    _subscription = m.devices.stream.listen((deviceMap) {
      setState(() {
        _devices.clear();
        _devices.addAll(deviceMap.values.where(
              (device) => !device.info.friendlyName.contains('Wireless'),
        ));
      });
    });

    Timer(Duration(seconds: 30), () {
      _manager.stop();
      _subscription?.cancel();
      print('DLNA search stopped.');
    });
  }

  @override
  void dispose() {
    _subscription?.cancel();
    _manager.stop();
    super.dispose();
  }

  String _getDeviceType(DLNADevice device) {
    try {
      return device.info.deviceType;
    } catch (e) {
      return "未知类型";
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('DLNA 设备列表'),
      ),
      body: _devices.isEmpty
          ? Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 10),
            Text('正在搜索 DLNA 设备...'),
          ],
        ),
      ) : ListView.separated(
        itemCount: _devices.length,
        separatorBuilder: (context, index) => Divider(height: 1),
        itemBuilder: (context, index) {
          final device = _devices[index];
          return ListTile(
            leading: Icon(Icons.cast),
            title: Text(device.info.friendlyName),
            subtitle: Text(
              '${device.info.URLBase}\n类型: ${_getDeviceType(device)}',
            ),
            isThreeLine: true,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => DeviceControlPage(device: device),
                ),
              );
            },
          );
        },
      )
    );
  }
}

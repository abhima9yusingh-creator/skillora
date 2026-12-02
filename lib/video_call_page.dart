import 'package:flutter/material.dart';
import 'package:zego_uikit_prebuilt_call/zego_uikit_prebuilt_call.dart';

class VideoCallPage extends StatelessWidget {
  const VideoCallPage({
    super.key,
    required this.callID,
    required this.userID,
    required this.userName,
  });

  final String callID;
  final String userID;
  final String userName;

  static const int appID = 1354567541;
  static const String appSign =
      '26903690c2437791576edc78ad13e0e0697071a5a2a98ed5564736272572f7c1';

  @override
  Widget build(BuildContext context) {
    if (appID == 0 || appSign.isEmpty) {
      return const Scaffold(
        backgroundColor: Color(0xFF10131D),
        body: Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Text(
              'Configure your ZEGOCLOUD App ID and App Sign.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white, fontSize: 17),
            ),
          ),
        ),
      );
    }

    return ZegoUIKitPrebuiltCall(
      appID: appID,
      appSign: appSign,
      userID: userID,
      userName: userName,
      callID: callID,
      config: ZegoUIKitPrebuiltCallConfig.oneOnOneVideoCall()
        ..turnOnCameraWhenJoining = true
        ..turnOnMicrophoneWhenJoining = true
        ..bottomMenuBar = ZegoCallBottomMenuBarConfig(
          buttons: [
            ZegoCallMenuBarButtonName.toggleMicrophoneButton,
            ZegoCallMenuBarButtonName.toggleCameraButton,
            ZegoCallMenuBarButtonName.hangUpButton,
            ZegoCallMenuBarButtonName.toggleScreenSharingButton,
          ],
          style: ZegoCallMenuBarStyle.dark,
        ),
    );
  }
}

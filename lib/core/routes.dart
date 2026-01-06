import 'package:get/get.dart';
import 'package:izin_izin_app/pages/attendance_page.dart';
import 'package:izin_izin_app/pages/enroll_page.dart';
import 'package:izin_izin_app/pages/home_page.dart';
import 'package:izin_izin_app/pages/login_page.dart';
import 'package:izin_izin_app/pages/register_page.dart';
import 'package:izin_izin_app/pages/request_camera_page.dart';
import 'package:izin_izin_app/pages/request_location_page.dart';
import 'package:izin_izin_app/pages/root_page.dart';
import 'package:izin_izin_app/utils/binding.dart';

class AppRouter {
  static const String root = '/';
  static const String home = '/home';
  static const String login = '/login';
  static const String register = '/register';
  static const String requestCamera = '/request-camera';
  static const String enroll = '/enroll';
  static const String requestLocation = '/request-location';
  static const String attendance = '/attendance';

  static const String initialRoute = root;

  static final List<GetPage> routes = [
    GetPage(name: root, page: () => RootPage()),
    GetPage(name: home, page: () => HomePage()),
    GetPage(name: login, page: () => LoginPage(), binding: AuthBinding()),
    GetPage(name: register, page: () => RegisterPage(), binding: AuthBinding()),
    GetPage(
      name: requestCamera,
      page: () {
        final String nextRoute = Get.arguments as String;
        return RequestCameraPage(nextRoute: nextRoute);
      },
    ),
    GetPage(name: enroll, page: () => EnrollPage()),
    GetPage(
      name: requestLocation,
      page: () {
        final ReqLocationProps args = Get.arguments as ReqLocationProps;
        return RequestLocationPage(props: args);
      },
    ),
    GetPage(name: attendance, page: () => AttendancePage()),
  ];
}

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:izin_izin_app/controller/req_location_controller.dart';
import 'package:izin_izin_app/core/widgets/theme_toggle.dart';
import 'package:izin_izin_app/services/permission_service.dart';

class ReqLocationProps {
  final String nextRoute;
  final String? targetRoute;

  ReqLocationProps({required this.nextRoute, this.targetRoute});
}

class RequestLocationPage extends StatelessWidget {
  final ReqLocationProps props;
  RequestLocationPage({super.key, required this.props});

  final ReqLocationController controller = Get.put(ReqLocationController());
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        actions: [ThemeToggle()],
        actionsPadding: const EdgeInsets.only(right: 16),
        forceMaterialTransparency: true,
      ),
      body: Center
      (
        child: Obx(
          () => Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.location_on_outlined,
                size: 76,
                color: controller.locationPermissionStatus.value ==
                        PermissionState.granted
                    ? Colors.green
                    : Colors.red,
              ),
              const SizedBox(height: 16),
              Text(
                controller.feedbackMessage.value,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              OutlinedButton(
                onPressed: () => controller.next(props),
                child: Text(
                  controller.locationPermissionStatus.value ==
                          PermissionState.granted
                      ? 'Continue'
                      : 'Request Location Permission',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

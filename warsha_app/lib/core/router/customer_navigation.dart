import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

const customerProfilePath = '/customer/profile';

void pushCustomerProfile(BuildContext context) =>
    context.push(customerProfilePath);

/// Disposes Settings before Profile paints its first frame.
void replaceWithCustomerProfile(BuildContext context) =>
    context.replace(customerProfilePath);

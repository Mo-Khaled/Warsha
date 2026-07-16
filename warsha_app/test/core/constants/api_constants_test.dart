import 'package:flutter_test/flutter_test.dart';
import 'package:warsha_app/core/constants/api_constants.dart';

void main() {
  group('ApiConstants - Auth endpoints', () {
    test('register path is correct', () {
      expect(ApiConstants.register, '/Auth/register');
    });

    test('verifyOtp path is correct', () {
      expect(ApiConstants.verifyOtp, '/Auth/verify-otp');
    });

    test('resendOtp path is correct', () {
      expect(ApiConstants.resendOtp, '/Auth/resend-otp');
    });

    test('login path is correct', () {
      expect(ApiConstants.login, '/Auth/login');
    });

    test('refresh path is correct', () {
      expect(ApiConstants.refresh, '/Auth/refresh');
    });

    test('logout path is correct', () {
      expect(ApiConstants.logout, '/Auth/logout');
    });

    test('logoutAll path is correct', () {
      expect(ApiConstants.logoutAll, '/Auth/logout-all');
    });

    test('changePassword path is correct', () {
      expect(ApiConstants.changePassword, '/Auth/change-password');
    });
  });

  group('ApiConstants - Admin management endpoints', () {
    test('adminWorkshops path is correct', () {
      expect(ApiConstants.adminWorkshops, '/Admin/workshops');
    });

    test('adminPendingWorkshops path is correct', () {
      expect(ApiConstants.adminPendingWorkshops, '/Admin/workshops/pending');
    });

    test('adminApproveWorkshop generates correct path', () {
      expect(ApiConstants.adminApproveWorkshop('abc'), '/Admin/workshops/abc/approve');
    });

    test('adminRejectWorkshop generates correct path', () {
      expect(ApiConstants.adminRejectWorkshop('abc'), '/Admin/workshops/abc/reject');
    });

    test('adminSuspendWorkshop generates correct path', () {
      expect(ApiConstants.adminSuspendWorkshop('abc'), '/Admin/workshops/abc/suspend');
    });

    test('adminRestoreWorkshop generates correct path', () {
      expect(ApiConstants.adminRestoreWorkshop('abc'), '/Admin/workshops/abc/restore');
    });

    test('adminPendingUpdates path is correct', () {
      expect(ApiConstants.adminPendingUpdates, '/Admin/workshops/pending-updates');
    });

    test('adminApproveUpdate generates correct path', () {
      expect(ApiConstants.adminApproveUpdate('xyz'), '/Admin/workshops/pending-updates/xyz/approve');
    });

    test('adminRejectUpdate generates correct path', () {
      expect(ApiConstants.adminRejectUpdate('xyz'), '/Admin/workshops/pending-updates/xyz/reject');
    });

    test('adminUsers path is correct', () {
      expect(ApiConstants.adminUsers, '/Admin/users');
    });

    test('adminDisableUser generates correct path', () {
      expect(ApiConstants.adminDisableUser('u1'), '/Admin/users/u1/disable');
    });

    test('adminEnableUser generates correct path', () {
      expect(ApiConstants.adminEnableUser('u1'), '/Admin/users/u1/enable');
    });

    test('adminDeleteReview generates correct path', () {
      expect(ApiConstants.adminDeleteReview('r1'), '/Admin/reviews/r1');
    });

    test('adminBroadcast path is correct', () {
      expect(ApiConstants.adminBroadcast, '/Admin/notifications/broadcast');
    });
  });

  group('ApiConstants - renamed reviews constant', () {
    test('reviews path uses plain noun without suffix', () {
      expect(ApiConstants.reviews, '/Review');
    });
  });

  group('ApiConstants - dynamic path generators', () {
    test('vehicle generates correct path', () {
      expect(ApiConstants.vehicle('123'), '/Vehicle/123');
    });

    test('vehicleMileage generates correct path', () {
      expect(ApiConstants.vehicleMileage('123'), '/Vehicle/123/mileage');
    });

    test('vehiclePhoto generates correct path', () {
      expect(ApiConstants.vehiclePhoto('123'), '/Vehicle/123/photo');
    });

    test('brandModels generates correct path', () {
      expect(ApiConstants.brandModels('b1'), '/Lookup/brands/b1/models');
    });

    test('workshop generates correct path', () {
      expect(ApiConstants.workshop('w1'), '/Workshop/w1');
    });

    test('workshopToggleOpen generates correct path', () {
      expect(ApiConstants.workshopToggleOpen('w1'), '/Workshop/w1/toggle-open');
    });

    test('workshopWorkingHours generates correct path', () {
      expect(ApiConstants.workshopWorkingHours('w1'), '/Workshop/w1/working-hours');
    });

    test('booking generates correct path', () {
      expect(ApiConstants.booking('b1'), '/Booking/b1');
    });

    test('cancelBooking generates correct path', () {
      expect(ApiConstants.cancelBooking('b1'), '/Booking/b1/cancel');
    });

    test('confirmBooking generates correct path', () {
      expect(ApiConstants.confirmBooking('b1'), '/Booking/b1/confirm');
    });

    test('rejectBooking generates correct path', () {
      expect(ApiConstants.rejectBooking('b1'), '/Booking/b1/reject');
    });

    test('job generates correct path', () {
      expect(ApiConstants.job('j1'), '/Job/j1');
    });

    test('jobStatus generates correct path', () {
      expect(ApiConstants.jobStatus('j1'), '/Job/j1/status');
    });

    test('jobNotes generates correct path', () {
      expect(ApiConstants.jobNotes('j1'), '/Job/j1/notes');
    });

    test('review generates correct path', () {
      expect(ApiConstants.review('r1'), '/Review/r1');
    });

    test('workshopReviews generates correct path', () {
      expect(ApiConstants.workshopReviews('w1'), '/Review/workshop/w1');
    });

    test('reviewReply generates correct path', () {
      expect(ApiConstants.reviewReply('r1'), '/Review/r1/reply');
    });

    test('notification generates correct path', () {
      expect(ApiConstants.notification('n1'), '/Notification/n1');
    });

    test('notificationRead generates correct path', () {
      expect(ApiConstants.notificationRead('n1'), '/Notification/n1/read');
    });

    test('aiConversation generates correct path', () {
      expect(ApiConstants.aiConversation('c1'), '/Ai/conversations/c1');
    });
  });
}

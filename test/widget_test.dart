import 'package:flutter_test/flutter_test.dart';
import 'package:teamsync/data/models.dart';
import 'package:teamsync/viewmodels/report_form_viewmodel.dart';

void main() {
  group('Mandatory tagging (US004)', () {
    test('Kirim ditahan bila tag wajib kosong', () {
      final vm = ReportFormViewModel();
      vm.set(() {
        vm.title = 'Ketepatan pengiriman';
        vm.target = '95';
        vm.realisasi = '88';
      });
      expect(vm.canSubmit, isFalse);
      expect(vm.missingTags.length, 4);
    });

    test('Kirim aktif bila 4 tag wajib lengkap', () {
      final vm = ReportFormViewModel(deptId: 'OPS-01');
      vm.set(() {
        vm.title = 'Ketepatan pengiriman';
        vm.category = 'Kinerja operasional';
        vm.priority = Priority.tinggi;
        vm.pic = 'Sari Wijaya';
        vm.target = '95';
        vm.realisasi = '88';
      });
      expect(vm.missingTags, isEmpty);
      expect(vm.canSubmit, isTrue);
    });
  });

  group('Product Backlog (Agile)', () {
    test('Label status dari Sheet & Kanban dikenali', () {
      expect(BacklogStatusX.fromLabel('Selesai'), BacklogStatus.done);
      expect(BacklogStatusX.fromLabel('Sedang dikerjakan'),
          BacklogStatus.inProgress);
      expect(BacklogStatusX.fromLabel('To Do'), BacklogStatus.todo);
    });

    test('Prioritas dari label', () {
      expect(priorityFromLabel('Tinggi'), Priority.tinggi);
      expect(priorityFromLabel('Rendah'), Priority.rendah);
    });
  });
}

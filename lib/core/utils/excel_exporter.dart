import 'dart:io';
import 'package:excel/excel.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../../data/models/class_model.dart';
import '../../data/models/attendance_model.dart';
import '../../data/models/user_model.dart';
import 'package:intl/intl.dart';

class ExcelExporter {
  static Future<void> exportAttendanceToExcel(ClassModel classData, List<AttendanceModel> attendances, Map<String, UserModel> profilesMap) async {
    var excel = Excel.createExcel();
    Sheet sheetObject = excel['Sheet1'];

    sheetObject.appendRow([TextCellValue('DATA ABSENSI - ${classData.namaMatkul}')]);
    final dateStr = DateFormat('dd MMM yyyy').format(classData.tanggal);
    sheetObject.appendRow([TextCellValue('Kelas: ${classData.kodeKelas} | Tanggal: $dateStr | Dosen: ${profilesMap[classData.dosenId]?.fullName ?? '-'}')]);
    sheetObject.appendRow([TextCellValue('')]);
    
    sheetObject.appendRow([
      TextCellValue('No'),
      TextCellValue('NPM'),
      TextCellValue('Nama Mahasiswa'),
      TextCellValue('Jam Hadir'),
      TextCellValue('Jarak GPS'),
      TextCellValue('Status'),
    ]);

    int hadirCount = 0;
    int tidakHadirCount = 0;

    for (int i = 0; i < attendances.length; i++) {
      final att = attendances[i];
      final profile = profilesMap[att.mahasiswaId];
      
      if (att.status == 'hadir') {
        hadirCount++;
      } else {
        tidakHadirCount++;
      }

      sheetObject.appendRow([
        TextCellValue('${i + 1}'),
        TextCellValue(profile?.nimNidn ?? '-'),
        TextCellValue(profile?.fullName ?? '-'),
        TextCellValue(att.timestampHadir != null ? DateFormat('HH:mm').format(att.timestampHadir!.toLocal()) : '-'),
        TextCellValue('${att.distanceMeters ?? '-'} m'),
        TextCellValue(att.status.toUpperCase()),
      ]);
    }

    sheetObject.appendRow([TextCellValue('')]);
    final percentage = attendances.isEmpty ? 0.0 : (hadirCount / attendances.length * 100);
    sheetObject.appendRow([TextCellValue('Total Hadir: $hadirCount | Total Tidak Hadir: $tidakHadirCount | Persentase: ${percentage.toStringAsFixed(1)}%')]);

    var fileBytes = excel.save();
    if (fileBytes != null) {
      final directory = await getTemporaryDirectory();
      final fileDateStr = DateFormat('yyyyMMdd').format(classData.tanggal);
      final file = File('${directory.path}/Absensi_${classData.kodeKelas}_$fileDateStr.xlsx');
      
      await file.writeAsBytes(fileBytes);
      
      await Share.shareXFiles([XFile(file.path)], text: 'Data Absensi ${classData.namaMatkul}');
    }
  }
}

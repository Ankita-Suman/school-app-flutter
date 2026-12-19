// external_marks_controller.dart

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../device/device_constants.dart';
import '../../../device/repositories/device_repositories.dart';
import '../../../domain/models/exam_group_response.dart';
import '../../../domain/models/exam_term_response.dart';
import '../../../domain/models/external_marks_response.dart';
import '../../../domain/models/term_class_response.dart';
import '../../../domain/models/term_section_response.dart';
import '../../../domain/models/subject_response.dart';
import 'external_marks_presenter.dart';

class MarkColumn {
  final String key;      // internal key: theory / practical / written / oral
  final String label;    // TH / PR / W / O
  final int maxMarks;
  final String apiField; // json field name for saving

  MarkColumn({
    required this.key,
    required this.label,
    required this.maxMarks,
    required this.apiField,
  });
}

class ExternalMarksController extends GetxController {
  final ExternalMarksPresenter presenter;

  ExternalMarksController(this.presenter);

  var isLoading = false.obs;
  var hasChanges = false.obs;
  var isSaving = false.obs;

  // ========== EXAM GROUPS ==========
  var examGroupData = Rxn<ExaminationGroupResponse>();
  var selectedExamGroupId = ''.obs;
  var selectedExamGroupName = ''.obs;

  // ========== EXAM TERMS ==========
  var examTermData = Rxn<ExaminationTermResponse>();
  var selectedTermId = ''.obs;
  var selectedTermName = ''.obs;

  // ========== CLASSES ==========
  var termClassData = Rxn<TermClassResponse>();
  var selectedClassId = ''.obs;
  var selectedClassName = ''.obs;

  // ========== SECTIONS ==========
  var termSectionData = Rxn<TermSectionResponse>();
  var selectedSectionId = ''.obs;
  var selectedSectionName = ''.obs;

  // ========== SUBJECTS ==========
  var subjectData = Rxn<SubjectResponse>();
  var externalMarksData = Rxn<ExternalMarksResponse>();
  var subjects = <Subjects>[].obs;
  var selectedSubjectId = ''.obs;
  var selectedSubjectName = ''.obs;

  // ========== DYNAMIC COLUMNS (1 or 2 only) ==========
  var markColumns = <MarkColumn>[].obs;

  // ========== STUDENTS ==========
  var studentList = <Map<String, dynamic>>[].obs;
  final _isLoadingStudents = false.obs;

  String _lastRequestSubjectId = '';

  @override
  void onInit() {
    super.onInit();
    _fetchAllData();
  }

  Future<void> _fetchAllData() async {
    await Future.wait([
      getExamGroupData(),
      getTermClassData(),
    ]);
  }

  void _clearStudentData() {
    studentList.clear();
    markColumns.clear();
    externalMarksData.value = null;
    hasChanges.value = false;
  }

  // ========== GET EXAM GROUPS ==========
  Future<void> getExamGroupData() async {
    try {
      isLoading.value = true;
      var deviceRepo = Get.find<DeviceRepository>();
      var token = await deviceRepo.getSecuredValue(DeviceConstants.token);
      var branchId = await deviceRepo.getSecuredValue(DeviceConstants.branchId);

      if (token.isEmpty || branchId.isEmpty) {
        Get.snackbar('Error', 'Authentication failed. Please login again.',
            snackPosition: SnackPosition.TOP,
            backgroundColor: Colors.red,
            colorText: Colors.white);
        return;
      }

      var res = await presenter.getExamGroupData(
        isLoading: false,
        token: token,
        branchId: branchId,
      );
      if (res != null && res.status == true && res.data != null) {
        examGroupData.value = res;
        if (res.data.isNotEmpty) {
          selectedExamGroupId.value = res.data.first.id;
          selectedExamGroupName.value = res.data.first.groupName;
          await getExamTermData(examinationGroupId: selectedExamGroupId.value);
        }
      }
    } catch (e) {
      debugPrint("❌ Error in getExamGroupData: $e");
    } finally {
      isLoading.value = false;
    }
  }

  // ========== GET EXAM TERMS ==========
  Future<void> getExamTermData({required String examinationGroupId}) async {
    try {
      isLoading.value = true;
      var deviceRepo = Get.find<DeviceRepository>();
      var token = await deviceRepo.getSecuredValue(DeviceConstants.token);
      var branchId = await deviceRepo.getSecuredValue(DeviceConstants.branchId);

      if (token.isEmpty || branchId.isEmpty) return;

      var res = await presenter.getExamTermData(
        isLoading: false,
        token: token,
        branchId: branchId,
        examinationGroupId: examinationGroupId,
      );
      if (res != null && res.status == true && res.data != null) {
        examTermData.value = res;
        if (res.data.isNotEmpty) {
          selectedTermId.value = res.data.first.id;
          selectedTermName.value = res.data.first.term;
        }
      }
    } catch (e) {
      debugPrint("❌ Error in getExamTermData: $e");
    } finally {
      isLoading.value = false;
    }
  }

  // ========== GET CLASSES ==========
  Future<void> getTermClassData() async {
    try {
      isLoading.value = true;
      var deviceRepo = Get.find<DeviceRepository>();
      var token = await deviceRepo.getSecuredValue(DeviceConstants.token);
      var branchId = await deviceRepo.getSecuredValue(DeviceConstants.branchId);

      if (token.isEmpty || branchId.isEmpty) return;

      var res = await presenter.getTermClassData(
        isLoading: false,
        token: token,
        branchId: branchId,
      );
      if (res != null && res.status == true && res.data != null) {
        termClassData.value = res;
        if (res.data.isNotEmpty) {
          selectedClassId.value = res.data.first.id;
          selectedClassName.value = res.data.first.name;
          await getTermSectionData(classId: selectedClassId.value);
        }
      }
    } catch (e) {
      debugPrint("❌ Error in getTermClassData: $e");
    } finally {
      isLoading.value = false;
    }
  }

  // ========== GET SECTIONS ==========
  Future<void> getTermSectionData({required String classId}) async {
    try {
      isLoading.value = true;
      var deviceRepo = Get.find<DeviceRepository>();
      var token = await deviceRepo.getSecuredValue(DeviceConstants.token);
      var branchId = await deviceRepo.getSecuredValue(DeviceConstants.branchId);

      if (token.isEmpty || branchId.isEmpty) return;

      var res = await presenter.getTermSectionData(
        isLoading: false,
        token: token,
        branchId: branchId,
        classId: classId,
      );
      if (res != null && res.status == true && res.data != null) {
        termSectionData.value = res;
        if (res.data.isNotEmpty) {
          selectedSectionId.value = res.data.first.id;
          selectedSectionName.value = res.data.first.name;
          await getSubjectData(
            classId: selectedClassId.value,
            sectionId: selectedSectionId.value,
          );
        }
      }
    } catch (e) {
      debugPrint("❌ Error in getTermSectionData: $e");
    } finally {
      isLoading.value = false;
    }
  }

  // ========== GET SUBJECTS ==========
  Future<void> getSubjectData({
    required String classId,
    required String sectionId,
  }) async {
    try {
      if (classId.isEmpty || sectionId.isEmpty) return;
      isLoading.value = true;
      var deviceRepo = Get.find<DeviceRepository>();
      var token = await deviceRepo.getSecuredValue(DeviceConstants.token);
      var branchId = await deviceRepo.getSecuredValue(DeviceConstants.branchId);

      if (token.isEmpty || branchId.isEmpty) return;

      var res = await presenter.getSubjectData(
        isLoading: false,
        token: token,
        branchId: branchId,
        classId: classId,
        sectionId: sectionId,
      );
      if (res != null && res.status == true && res.data != null) {
        subjectData.value = res;
        subjects.value = res.data;
        if (res.data.isNotEmpty) {
          selectedSubjectId.value = res.data.first.id;
          selectedSubjectName.value = res.data.first.name;
          await getExternalMarks();
        } else {
          selectedSubjectId.value = '';
          selectedSubjectName.value = '';
          _clearStudentData();
        }
      } else {
        subjects.clear();
        subjectData.value = null;
        selectedSubjectId.value = '';
        selectedSubjectName.value = '';
        _clearStudentData();
      }
    } catch (e) {
      debugPrint("❌ Error in getSubjectData: $e");
      subjects.clear();
      subjectData.value = null;
      selectedSubjectId.value = '';
      selectedSubjectName.value = '';
      _clearStudentData();
    } finally {
      isLoading.value = false;
    }
  }

  // ========== BUILD DYNAMIC COLUMNS (MAX 2) ==========
  void _buildMarkColumns(ExternalMarksData data) {
    final cols = <MarkColumn>[];

    // 1) Theory -> TH
    if (data.hasTheory) {
      cols.add(MarkColumn(
        key: 'theory',
        label: 'TH',
        maxMarks: data.theoryMaxMarks ?? 0,
        apiField: 'theory_obtained',
      ));
    }

    // 2) Practical -> PR
    if (data.hasPractical) {
      cols.add(MarkColumn(
        key: 'practical',
        label: 'PR',
        maxMarks: data.practicalMaxMarks ?? 0,
        apiField: 'practical_obtained',
      ));
    }

    // 3) Written -> W
    if (data.hasWritten) {
      cols.add(MarkColumn(
        key: 'written',
        label: 'W',
        maxMarks: data.writtenMaxMarks ?? 0,
        apiField: 'written_obtained',
      ));
    }

    // 4) Oral -> O
    if (data.hasOral) {
      cols.add(MarkColumn(
        key: 'oral',
        label: 'O',
        maxMarks: data.oralMaxMarks ?? 0,
        apiField: 'oral_obtained',
      ));
    }

    // Fallback: agar koi bhi flag true na ho par maxMarks > 0 ho
    if (cols.isEmpty && (data.maxMarks ?? 0) > 0) {
      cols.add(MarkColumn(
        key: 'theory',
        label: 'TH',
        maxMarks: data.maxMarks!,
        apiField: 'theory_obtained',
      ));
    }

    // Max 2 columns only
    if (cols.length > 2) {
      cols.removeRange(2, cols.length);
    }

    markColumns.assignAll(cols);
  }

  // ========== GET EXTERNAL MARKS ==========
  Future<void> getExternalMarks() async {
    try {
      if (selectedExamGroupId.isEmpty ||
          selectedTermId.isEmpty ||
          selectedClassId.isEmpty ||
          selectedSectionId.isEmpty ||
          selectedSubjectId.isEmpty) {
        _clearStudentData();
        return;
      }

      final String requestSubjectId = selectedSubjectId.value;
      _lastRequestSubjectId = requestSubjectId;

      _isLoadingStudents.value = true;
      var deviceRepo = Get.find<DeviceRepository>();
      var token = await deviceRepo.getSecuredValue(DeviceConstants.token);
      var branchId = await deviceRepo.getSecuredValue(DeviceConstants.branchId);

      if (token.isEmpty || branchId.isEmpty) return;

      var res = await presenter.getExternalMarks(
        isLoading: false,
        token: token,
        branchId: branchId,
        examinationGroupId: selectedExamGroupId.value,
        examinationTermId: selectedTermId.value,
        classId: selectedClassId.value,
        sectionId: selectedSectionId.value,
        subjectId: selectedSubjectId.value,
        markType: 'EXTERNAL',
        internalCount: '1',
      );

      if (_lastRequestSubjectId != selectedSubjectId.value) {
        debugPrint("⏳ Ignoring stale response for subject: $requestSubjectId");
        return;
      }

      if (res != null && res.status == true && res.data != null) {
        externalMarksData.value = res;
        final data = res.data!;
        _buildMarkColumns(data);

        final students = data.students;
        if (students.isEmpty) {
          studentList.clear();
        } else {
          studentList.assignAll(students.map((student) {
            final map = <String, dynamic>{
              'id': student.id,
              'name': student.fullName,
              'reg': student.registrationNumber,
              'roll': student.rollNumber,
              'isAbsent': student.isStudentAbsent,
            };

            for (final col in markColumns) {
              int? val;
              switch (col.key) {
                case 'theory':
                  val = student.theoryObtained;
                  break;
                case 'practical':
                  val = student.practicalObtained;
                  break;
                case 'written':
                  val = student.writtenObtained;
                  break;
                case 'oral':
                  val = student.oralObtained;
                  break;
              }
              map[col.key] = (val ?? 0).toString();
            }

            return map;
          }).toList());
        }
        hasChanges.value = false;
      } else {
        _clearStudentData();
      }
    } catch (e) {
      debugPrint("❌ Error in getExternalMarks: $e");
      _clearStudentData();
    } finally {
      _isLoadingStudents.value = false;
    }
  }

  // ========== SAVE EXTERNAL MARKS ==========
  Future<void> saveExternalMarks() async {
    try {
      if (studentList.isEmpty) {
        Get.snackbar('Error', 'No students to save.',
            snackPosition: SnackPosition.TOP,
            backgroundColor: Colors.red,
            colorText: Colors.white);
        return;
      }

      final marks = studentList.map((student) {
        final map = <String, dynamic>{
          'student_id': student['id'],
          'is_student_absent': student['isAbsent'] as bool? ?? false,
        };

        for (final col in markColumns) {
          final val = int.tryParse(student[col.key]?.toString() ?? '') ?? 0;
          map[col.apiField] = val;
        }
        return map;
      }).toList();

      final payload = {
        'examination_group_id': selectedExamGroupId.value,
        'examination_term_id': selectedTermId.value,
        'class_id': selectedClassId.value,
        'section_id': selectedSectionId.value,
        'subject_id': selectedSubjectId.value,
        'mark_type': 'EXTERNAL',
        'has_practical': markColumns.any((c) => c.key == 'practical'),
        'marks': marks,
      };

      isSaving.value = true;
      var deviceRepo = Get.find<DeviceRepository>();
      var token = await deviceRepo.getSecuredValue(DeviceConstants.token);
      var branchId = await deviceRepo.getSecuredValue(DeviceConstants.branchId);

      if (token.isEmpty || branchId.isEmpty) return;

      var res = await presenter.saveExternalMarks(
        isLoading: false,
        token: token,
        branchId: branchId,
        payload: payload,
      );

      if (res != null && res.status == true) {
        Get.snackbar('Success', res.message ?? 'Marks saved successfully!',
            snackPosition: SnackPosition.TOP,
            backgroundColor: Colors.green,
            colorText: Colors.white);
        hasChanges.value = false;
        Future.delayed(const Duration(milliseconds: 500), () {
          Get.back(closeOverlays: true);
        });
      } else {
        Get.snackbar('Error', res?.message ?? 'Failed to save marks.',
            snackPosition: SnackPosition.TOP,
            backgroundColor: Colors.red,
            colorText: Colors.white);
      }
    } catch (e) {
      Get.snackbar('Error', 'Something went wrong.',
          snackPosition: SnackPosition.TOP,
          backgroundColor: Colors.red,
          colorText: Colors.white);
    } finally {
      isSaving.value = false;
    }
  }

  void markChanges() {
    hasChanges.value = true;
  }

  // ========== MAX MARKS HEADER ==========
  int get maxMarks {
    final data = externalMarksData.value?.data;
    if (data == null) return 0;
    return data.maxMarks ??
        ((data.theoryMaxMarks ?? 0) + (data.practicalMaxMarks ?? 0));
  }

  // ========== VALIDATION ==========
  bool get hasInvalidMarks {
    for (final col in markColumns) {
      final max = col.maxMarks;
      if (max <= 0) continue;
      for (var student in studentList) {
        if (student['isAbsent'] == true) continue;
        final markStr = student[col.key]?.toString();
        if (markStr != null && markStr.isNotEmpty) {
          final mark = int.tryParse(markStr);
          if (mark != null && mark > max) {
            return true;
          }
        }
      }
    }
    return false;
  }

  // ========== DROPDOWN HANDLERS ==========
  void onExamGroupChanged(String newGroupId) {
    selectedExamGroupId.value = newGroupId;
    _clearStudentData();
    final group = examGroupData.value?.data.firstWhereOrNull((g) => g.id == newGroupId);
    if (group != null) {
      selectedExamGroupName.value = group.groupName;
      getExamTermData(examinationGroupId: newGroupId)
          .then((_) => _checkAndFetchSubjectsAndMarks());
    }
  }

  void onTermChanged(String newTermId) {
    selectedTermId.value = newTermId;
    _clearStudentData();
    final term = examTermData.value?.data.firstWhereOrNull((t) => t.id == newTermId);
    if (term != null) {
      selectedTermName.value = term.term;
      _checkAndFetchSubjectsAndMarks();
    }
  }

  void onClassChanged(String newClassId) {
    selectedClassId.value = newClassId;
    _clearStudentData();
    final classItem = termClassData.value?.data.firstWhereOrNull((c) => c.id == newClassId);
    if (classItem != null) {
      selectedClassName.value = classItem.name;
      getTermSectionData(classId: newClassId)
          .then((_) => _checkAndFetchSubjectsAndMarks());
    }
  }

  void onSectionChanged(String newSectionId) {
    selectedSectionId.value = newSectionId;
    _clearStudentData();
    final section = termSectionData.value?.data.firstWhereOrNull((s) => s.id == newSectionId);
    if (section != null) {
      selectedSectionName.value = section.name;
      getSubjectData(
        classId: selectedClassId.value,
        sectionId: selectedSectionId.value,
      ).then((_) => _checkAndFetchSubjectsAndMarks());
    }
  }

  void onSubjectChanged(String newSubjectId) {
    selectedSubjectId.value = newSubjectId;
    _clearStudentData();
    final subject = subjects.firstWhereOrNull((s) => s.id == newSubjectId);
    if (subject != null) {
      selectedSubjectName.value = subject.name;
      getExternalMarks();
    }
  }

  void _checkAndFetchSubjectsAndMarks() async {
    if (selectedExamGroupId.isNotEmpty &&
        selectedTermId.isNotEmpty &&
        selectedClassId.isNotEmpty &&
        selectedSectionId.isNotEmpty) {
      await getSubjectData(
        classId: selectedClassId.value,
        sectionId: selectedSectionId.value,
      );
    } else {
      subjects.clear();
      subjectData.value = null;
      selectedSubjectId.value = '';
      selectedSubjectName.value = '';
      _clearStudentData();
    }
  }

  // ========== GETTERS ==========
  List<ExaminationGroup> get examGroups => examGroupData.value?.data ?? [];
  List<ExaminationTerm> get examTerms => examTermData.value?.data ?? [];
  List<SimpleClass> get termClasses => termClassData.value?.data ?? [];
  List<SimpleSection> get termSections => termSectionData.value?.data ?? [];
  List<Subjects> get subjectList => subjects;
  bool get isLoadingData => isLoading.value;
  bool get isLoadingStudents => _isLoadingStudents.value;
  bool get canSave => hasChanges.value && !isSaving.value && !hasInvalidMarks;

  String get externalExamName {
    final name = externalMarksData.value?.data?.term.externalCustomName;
    if (name != null && name.isNotEmpty) return name;
    return selectedTermName.value.isNotEmpty ? selectedTermName.value : 'EXTERNAL';
  }
}
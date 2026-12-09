import "@typespec/http";
import "@typespec/openapi3";

import "../../common.tsp";
import "../../routes/common/exams.tsp";
import "../../examples/faculty/exams.tsp";

using Http;

namespace PolitoAPI;

model FacultyExamTeacher {
  /** Teacher's ID number (matricola). | Matricola del docente. */
  @example(1847)
  id: integer;

  /** Teacher's full name. | Nome completo del docente. */
  @example("Antonio Lioy")
  name: string;
}

model FacultyExamAggregatedCourse {
  teacher: FacultyExamTeacher;

  /** Alphabetical surname range assigned to this course instance. | Intervallo alfabetico dei cognomi assegnato a questa istanza dell'insegnamento. */
  @example("AAA-MMM")
  surnameRange: string;

  /** Instance number assigned to the course (num_cor). | Numero di istanza dell'insegnamento (num_cor). */
  @example(0)
  courseInstanceId: integer;
}

model FacultyExam extends OmitProperties<Exam, "teacherId" | "surnameRange" | "courseInstanceId"> {
  /** Teacher of this exam call. | Docente di questo appello. */
  teacher: FacultyExamTeacher;

  /** Alphabetical surname range assigned to this course instance. | Intervallo alfabetico dei cognomi assegnato a questa istanza dell'insegnamento. */
  @example("AAA-MMM")
  surnameRange: string;

  /** Instance number assigned to the course (num_cor). | Numero di istanza dell'insegnamento (num_cor). */
  @example(0)
  courseInstanceId: integer;

  /** Courses aggregated in this exam call. | Insegnamenti aggregati in questo appello. */
  aggregatedCourses: FacultyExamAggregatedCourse[];
}

model Student {
  @example("290683")
  studentId: string;

  @example("Mario")
  name: string;

  @example("Rossi")
  surname: string;

  /** Whether the student is entitled to extra time (DSA/BES) */
  @example(true)
  hasSpecialNeeds: boolean;

  /** Whether the student is marked as present at the exam. Null means the teacher has not yet marked the student as present or absent. | Indica se lo studente è segnato come presente all'esame. Null indica che il docente non ha ancora segnato lo studente come presente o assente. */
  @example(false)
  isPresent: boolean | null;

  /** Whether the student withdrew from the exam. | Indica se lo studente si è ritirato dall'esame. */
  @example(false)
  isWithdrawn: boolean;

  /** Whether the student is about to graduate */
  @example(false)
  isGraduating: boolean;

  /** Additional notes about the student for this exam */
  @example(#["Necessita di supporto per la lettura"])
  notes: string[];
}

model ExamEnrolledStudentCourse {
  teacher: FacultyExamTeacher;

  /** Alphabetical surname range assigned to this course instance. | Intervallo alfabetico dei cognomi assegnato a questa istanza dell'insegnamento. */
  @example("AAA-MMM")
  surnameRange: string;

  /** Instance number assigned to the course (num_cor). | Numero di istanza dell'insegnamento (num_cor). */
  @example(0)
  courseInstanceId: integer;
}

model ExamEnrolledStudent extends Student {
  /** Course instance assigned to this student for the exam. | Istanza dell'insegnamento assegnata allo studente per l'appello. */
  course: ExamEnrolledStudentCourse;

  /** Four-digit academic year of attendance for the course (YYYY). | Anno accademico di frequenza dell'insegnamento espresso con quattro cifre (YYYY). */
  @example("2026")
  attendanceYear: string;
}

model ExamStudentsSummary {
  /** Students with attendance debt (debito di frequenza) */
  @example(10)
  attendanceDebtCount: integer;

  /** Students attending the course for the first time */
  @example(70)
  firstAttendanceCount: integer;

  /** Students entitled to extra time (DSA/BES) */
  @example(19)
  extraTimeCount: integer;

  /** Students about to graduate */
  @example(2)
  graduatingCount: integer;
}

model ExamStudents {
  summary: ExamStudentsSummary;
  students: ExamEnrolledStudent[];
}

model ExamStudentAttendance {
  /** Student ID (matricola). | Matricola dello studente. */
  @example("290683")
  studentId: string;

  /** Whether the student is marked as present at the exam. Null means the teacher has not yet marked the student as present or absent. | Indica se lo studente è segnato come presente all'esame. Null indica che il docente non ha ancora segnato lo studente come presente o assente. */
  @example(true)
  isPresent: boolean | null;

  /** Whether the student withdrew from the exam. | Indica se lo studente si è ritirato dall'esame. */
  @example(false)
  isWithdrawn: boolean;
}

model CheckAttendanceRequest {
  /** Complete list of students enrolled in the exam, each exactly once. Include both statuses for every student. | Elenco completo degli iscritti all'appello, ciascuno una sola volta. Includere entrambi gli stati per ogni studente. */
  students: ExamStudentAttendance[];
}

union NotificationChannel {
  email: "email",
  notification: "notification",
}

model ExamNotificationSpecialNeedsRecipients {
  type: "specialNeeds";
}

model ExamNotificationGraduatingRecipients {
  type: "graduating";
}

model ExamNotificationCourseRecipients {
  type: "courses";

  /** Course instances whose enrolled students receive the message. | Istanze degli insegnamenti i cui iscritti ricevono il messaggio. */
  @example(#[0, 1])
  @minItems(1)
  courseInstanceIds: integer[];
}

@discriminated(#{ envelope: "none", discriminatorPropertyName: "type" })
union ExamNotificationRecipients {
  specialNeeds: ExamNotificationSpecialNeedsRecipients,
  graduating: ExamNotificationGraduatingRecipients,
  courses: ExamNotificationCourseRecipients,
}

model ExamNotificationRequest {
  /** Subject of the message. Null when sending a notification only */
  @example("Importante: modifica orario esame")
  subject: string | null;

  /** Body of the message */
  @example("Si comunica che l'orario dell'esame è stato spostato alle ore 14:00.")
  message: string;

  /** Delivery channels for the message */
  @example(#[NotificationChannel.email, NotificationChannel.notification])
  channels: NotificationChannel[];

  /** Students booked for the exam who should receive the message. | Studenti iscritti all'appello a cui inviare il messaggio. */
  @example(#{ type: "courses", courseInstanceIds: #[0, 1] })
  recipients: ExamNotificationRecipients;
}

model EnrollmentCheckResult {
  /** Whether the student can be enrolled to the exam */
  @example(true)
  checkPassed: boolean;

  /** Outcome message of the enrollment check */
  @example("Lo studente può essere iscritto all'appello")
  message: string;
}

model AcceptedData {
  @example("accepted")
  status: string;

  @example("track-abc-123")
  trackingId: string;
}

@tag("Faculty - Exams")
@route("/exams")
interface FacultyExams extends Exams<FacultyExam> {
  @route("/{examId}/students")
  @get
  @summary("List students in exam | Elenca studenti nell'esame")
  @doc("Restituisce la lista degli studenti iscritti a un appello specifico, preceduta da un riepilogo con i contatori.")
  @opExample(_ex_listStudentsInExam_resp)
  listStudentsInExam(@path examId: integer):
    | OkDataResponse<ExamStudents>
    | NotAuthorized
    | NotFound
    | ServerError;

  @route("/{examId}/attendance")
  @post
  @summary("Record exam attendance and withdrawals | Registra presenze e ritiri all'esame")
  @doc("Submit the complete list of students enrolled in the exam, with presence and withdrawal status for each. The response returns their updated statuses. | Invia l'elenco completo degli iscritti all'appello, con lo stato di presenza e ritiro di ciascuno. La risposta restituisce gli stati aggiornati.")
  @opExample(_ex_checkAttendance_resp)
  checkAttendance(@path examId: integer, @body body: CheckAttendanceRequest):
    | OkDataResponse<Student[]>
    | NotAuthorized
    | NotFound
    | ServerError;

  @route("/{examId}/notify")
  @post
  @summary("Notify exam subscribers | Invia comunicazione agli iscritti all'esame")
  @doc("Invia un messaggio/avviso agli studenti iscritti a un appello specifico, permettendo l'invio sia all'intera lista sia a un sottoinsieme selezionato.")
  @opExample(_ex_notifyExamSubscribers_resp)
  notifyExamSubscribers(
    @path examId: integer,
    @body body: ExamNotificationRequest,
  ): AcceptedResponse<{
    data: AcceptedData;
  }> | NotAuthorized | BaseErrors;

  @route("/{examId}/students/{studentId}")
  @get
  @summary("Check if student registration for the exam is possible | Verifica se possibile l'iscrizione studente all'esame")
  @opExample(_ex_checkStudentEnrollment_resp)
  checkStudentEnrollment(@path examId: integer, @path studentId: integer):
    | OkDataResponse<EnrollmentCheckResult>
    | NotAuthorized
    | NotFound
    | ServerError;

  @route("/{examId}/students/{studentId}")
  @post
  @summary("Enroll student to exam | Iscrivi studente all'esame")
  @doc("Iscrive uno studente a un appello specifico. Operazione")
  @opExample(_ex_enrollStudentToExam_resp)
  enrollStudentToExam(@path examId: integer, @path studentId: integer):
    | NoContentResponse
    | NotAuthorized
    | NotFound
    | ServerError;
}

@@opExample(FacultyExams.getExams, _ex_getExams_resp);
